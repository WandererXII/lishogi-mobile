import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/local_game_clock.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_opponent.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/practice_analyser.dart';
import 'package:lichess_mobile/src/model/engine/practice_comment.dart';
import 'package:lichess_mobile/src/model/engine/work.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/offline_computer_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/offline_computer/computer_analysis.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_clock.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_storage.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:logging/logging.dart';

part 'offline_computer_game_controller.freezed.dart';

final _random = Random();

final _logger = Logger('OfflineComputerGameController');

/// How long the player's move waits for the analysis of the position it was played in.
///
/// The analysis has normally been running for as long as the player was thinking, so this only
/// bites when the move came faster than the search did.
const _kPreMoveEvalWait = Duration(seconds: 4);

/// How long the hints wait to become available before the spinner gives up.
///
/// The search's own [kPracticeMaxSearchTime] is what ends it; starting the engine is not in it, as
/// the wait only begins once the engine is searching.
final _kHintWait = kPracticeMaxSearchTime + const Duration(seconds: 1);

/// Max search time for a move evaluation in practice mode when the move is not in the pre-move PVs.
///
/// We want a fast feedback here, and since multipv=1 the search should be fast.
const _kMoveEvalMaxSearchTime = Duration(milliseconds: 2000);

/// How long the verdict on such a move waits for that evaluation.
///
/// The search's own [_kMoveEvalMaxSearchTime] limit is what actually ends it; this only has to
/// outlast that, so that giving up is the engine's decision and not a race between two clocks.
final _kMoveEvalWait = _kMoveEvalMaxSearchTime + const Duration(seconds: 1);

/// Extra breathing room after the configured piece animation before starting local engine work.
const _kEngineMoveAnimationBuffer = Duration(milliseconds: 50);

/// The message shown when the engine could not play, which leaves the game waiting for its move.
const _kNoEngineMoveMessage =
    'The computer could not play. Take a move back, or leave the game and open it again.';

/// Depth threshold for using an engine evaluation for move evaluation in practice mode.
///
/// The search is done with multipv=1 here, so we can reach higher depths.
const _kMoveEvalMinDepth = 14;

final offlineComputerGameControllerProvider =
    NotifierProvider.autoDispose<OfflineComputerGameController, OfflineComputerGameState>(
      OfflineComputerGameController.new,
      name: 'OfflineComputerGameControllerProvider',
    );

class OfflineComputerGameController() extends Notifier<OfflineComputerGameState> {
  /// The analysis socket, held open for as long as the game is.
  ///
  /// Nothing here reads from it: the cloud evals go over the same pooled connection from
  /// [PracticeAnalyser], and this is what has it connected before the first one is asked for.
  late SocketClient socketClient;
  StreamSubscription<SocketEvent>? _socketSubscription;

  /// What keeps the evaluator and the opponent — and through them, their engines — alive.
  ///
  /// Acquired lazily rather than watched in [build], because both are keyed by something that
  /// only exists once the state does: the game being played, and the level it is played at.
  ProviderSubscription<EngineEvaluationState>? _evaluatorSubscription;
  EvaluationContext? _evaluatorContext;
  ProviderSubscription<EngineOpponent>? _opponentSubscription;
  StockfishLevel? _opponentLevel;

  /// Stops whatever the engines are doing for this game: the opponent's search, and any hint or
  /// move evaluation in flight.
  void _stopThinking() {
    _stopOpponent();
    _analyser.yieldEngine();
    _evaluator.stop();
  }

  /// Stops the opponent's search, whose move would otherwise be played in whatever game comes next.
  void _stopOpponent() => _opponentSubscription?.read().stop();

  /// How the engine shares the device with the app.
  EngineBudget get _budget => ref.read(engineBudgetProvider);

  /// The clock of the game, which only runs when the game is played with a time control.
  LocalGameClock get _clock => ref.read(offlineComputerClockProvider.notifier);

  /// The analysis that runs on the position the game is at, for hints and move feedback.
  late final PracticeAnalyser _analyser = PracticeAnalyser(
    ref: ref,
    evaluator: () => _evaluator,
    // A game leaves the book behind, and past that point nobody has ever reached the position for
    // the server to have an evaluation of it.
    onEval: _onAnalysisEval,
  );

  void suspendAnalysis() {
    if (!ref.mounted) return;
    _analyser.yieldEngine();
  }

  void resumeAnalysis() {
    if (!ref.mounted) return;
    _analyseCurrentPosition();
  }

  void suspendClock() {
    if (!ref.mounted) return;
    _clock.pause();
  }

  void resumeClock() {
    if (!ref.mounted) return;
    final clock = ref.read(offlineComputerClockProvider);
    if (clock.config.isInfinite || clock.flagSide != null) return;
    if (!state.game.playable || state.game.steps.length <= 1) return;
    _clock.resume(state.turn);
  }

  void _onAnalysisEval(Position position, ClientEval eval) {
    if (!ref.mounted) return;
    final index = state.game.steps.lastIndexWhere((step) => step.position == position);
    // A takeback may have removed the step while the search was running.
    if (index == -1) return;
    _setStepEval(index, eval);
  }

  EvaluationContext get _evaluationContext => EvaluationContext(
    id: state.game.id,
    variant: state.game.meta.variant,
    initialPosition: state.game.initialPosition,
  );

  PositionEvaluator get _evaluator {
    final context = _evaluationContext;
    if (_evaluatorContext != context) {
      _evaluatorSubscription?.close();
      _evaluatorContext = context;
      // The analysis needs to hear when the engine stops searching: it may have run out of its
      // search time before saying anything usable about the position
      _evaluatorSubscription = ref.listen(
        positionEvaluatorProvider(context),
        _analyser.onEvaluatorStateChanged,
      );
    }
    return ref.read(positionEvaluatorProvider(context).notifier);
  }

  EngineOpponent get _opponent {
    final level = state.game.stockfishLevel;
    if (_opponentLevel != level) {
      _opponentSubscription?.close();
      _opponentLevel = level;
      _opponentSubscription = ref.listen(engineOpponentProvider(level), (_, _) {});
    }
    return ref.read(engineOpponentProvider(level));
  }

  @override
  OfflineComputerGameState build() {
    socketClient = ref.watch(socketPoolProvider).open(AnalysisController.socketUri);
    _socketSubscription?.cancel();
    _socketSubscription = socketClient.stream.listen(_handleSocketEvent);
    // Listened to rather than watched: this both keeps the clock alive for as long as the game is,
    // and is how a game ends on time — the clock is the only thing that knows.
    ref.listen<Side?>(offlineComputerClockProvider.select((clock) => clock.flagSide), (
      previous,
      flagSide,
    ) {
      if (previous == null && flagSide != null) _onFlag(flagSide);
    });
    ref.onDispose(() {
      _socketSubscription?.cancel();
      _analyser.dispose();
      _evaluatorSubscription?.close();
      _opponentSubscription?.close();
    });
    return OfflineComputerGameState.initial(
      stockfishLevel: StockfishLevel.defaultLevel,
      playerSide: Side.sente,
      humanPlayer: Player(onGame: true, user: ref.read(authControllerProvider)?.user),
    );
  }

  void startNewGame({
    required StockfishLevel stockfishLevel,
    required Side playerSide,
    required bool casual,
    required bool practiceMode,
    String? initialSfen,
    ClockConfig clockConfig = const ClockConfig.infinite(),
  }) {
    _stopOpponent();
    _analyser.clear();
    // Practice mode has no clock: thinking about the feedback it gives is the point of it, and a
    // move there waits on an evaluation the player did not ask for.
    final effectiveClockConfig = practiceMode ? const ClockConfig.infinite() : clockConfig;
    state = OfflineComputerGameState.initial(
      stockfishLevel: stockfishLevel,
      playerSide: playerSide,
      casual: casual,
      practiceMode: practiceMode,
      initialSfen: initialSfen,
      clockConfig: effectiveClockConfig,
      humanPlayer: Player(onGame: true, user: ref.read(authControllerProvider)?.user),
    );
    _clock.setupClock(effectiveClockConfig);

    if (state.turn != playerSide) {
      _playEngineMove();
    } else if (casual || practiceMode) {
      _analyseCurrentPosition();
    }
  }

  /// Load a game from storage.
  void loadGame(SavedOfflineComputerGame savedGame) {
    _stopOpponent();
    _analyser.clear();
    final game = savedGame.game;
    state = OfflineComputerGameState(game: game, stepCursor: game.steps.length - 1);
    _clock.setupClock(
      savedGame.clockConfig,
      sente: savedGame.senteClock,
      gote: savedGame.goteClock,
    );

    if (game.playable && state.turn == game.playerSide && (game.casual || game.practiceMode)) {
      _analyseCurrentPosition();
    } else if (game.playable && state.turn != game.playerSide) {
      _playEngineMove();
    }
  }

  void makeMove(MoveOrDrop move) {
    if (state.isEngineThinking || state.isEvaluatingMove || !state.game.playable) return;

    if (state.game.practiceMode) {
      _makeMoveWithEvaluation(move);
    } else {
      _applyMove(move);
      if (state.game.playable) {
        _playEngineMoveAfterPlayerAnimation();
      }
    }
  }

  PlayedMove _applyMove(MoveOrDrop move) {
    final (newPos, playedMove) = state.currentPosition.playMove(move);
    final movedSide = state.currentPosition.turn;

    // The clock changes hands before the step is built, so that the step records the time the
    // mover is left with once their increment has been added — the same reading the server stores.
    _clock.onMove(newSideToMove: newPos.turn);

    final newStep = GameStep(
      position: newPos,
      playedMove: playedMove,
      clock: ref.read(offlineComputerClockProvider).timeLeft(movedSide),
    );

    state = state.copyWith(
      game: state.game.copyWith(steps: state.game.steps.add(newStep)),
      stepCursor: state.stepCursor + 1,
      hintMove: null,
      // Whatever the analysis was about to unlock, it was for the position before this move.
      isLoadingHint: false,
      showingSuggestedMove: null,
    );

    if (newPos.outcome() case final outcome?) {
      state = state.copyWith(
        game: state.game.copyWith(
          status: GameStatus.fromResult(outcome.result),
          winner: outcome.winner,
        ),
      );
    }

    if (!state.game.playable) {
      _clock.pause();
    }

    ref.read(moveFeedbackServiceProvider).playedMove(playedMove);

    return playedMove;
  }

  /// Make a player move with practice mode evaluation.
  ///
  /// The "before" state is the analysis that has been running on the position the player was
  /// thinking in; the move is judged against it, either from the lines it already holds or, when
  /// the move was not one of them, from an evaluation of the position it leads to.
  Future<void> _makeMoveWithEvaluation(MoveOrDrop move) async {
    if (!state.game.practiceMode || !state.game.playable) return;

    final positionBefore = state.currentPosition;

    state = state.copyWith(isEvaluatingMove: true);

    final playedMove = _applyMove(move);

    final stepCursorAfterMove = state.stepCursor;

    if (!state.game.playable) {
      _analyser.yieldEngine();
      state = state.copyWith(isEvaluatingMove: false);
      return;
    }

    // Normally already in hand: the analysis has been running on this position for as long as the
    // player was thinking. It only waits when the move came faster than the search.
    final preMoveEval = await _analyser.usableEval(positionBefore, timeout: _kPreMoveEvalWait);

    if (!ref.mounted) return;

    // Without a pre-move evaluation there is nothing to judge the move against.
    if (preMoveEval == null || preMoveEval.pvs.isEmpty) {
      state = state.copyWith(isEvaluatingMove: false);
      if (state.turn != state.game.playerSide) {
        _playEngineMoveAfterPlayerAnimation();
      }
      return;
    }

    final playerSide = state.game.playerSide;
    final matchingPv = preMoveEval.pvs.firstWhereOrNull((pv) {
      if (pv.moves.isEmpty) return false;
      return MoveOrDrop.parse(pv.moves.first) == playedMove.move;
    });

    // Fast path: move was in the pre-move PVs.
    if (matchingPv != null) {
      final comment = _createPracticeComment(
        playedMove: playedMove,
        preMoveEval: preMoveEval,
        winningChancesAfter: matchingPv.winningChances(playerSide),
        evalAfterString: matchingPv.evalString,
        playerSide: playerSide,
      );

      _setComment(stepCursorAfterMove, comment);
      state = state.copyWith(isEvaluatingMove: false);

      if (state.game.playable && state.turn != state.game.playerSide) {
        _playEngineMoveAfterPlayerAnimation();
      }
      return;
    }

    // Slow path: the move was not one of the analysed lines, so the position it leads to has to be
    // evaluated on its own.
    _logger.info('Move not in computed hints PVs, evaluating: ${move.usi}');

    try {
      final stepsAfter = state.game.steps
          .skip(1)
          .map((s) => Step(position: s.position, playedMove: s.playedMove!))
          .toIList();

      final workAfter = _makeMoveEvalWork(stepsAfter);

      final positionAfterMove = state.currentPosition;

      // The same two sources the analysis always runs against — the engine and a cloud eval — asked
      // for the position the move led to. [PracticeAnalyser.analyse]
      // takes the engine over from whatever it was searching, so no hand-off is needed here.
      _analyser.analyse(workAfter);

      final evalAfter = await _analyser.usableEval(
        positionAfterMove,
        minDepth: _kMoveEvalMinDepth,
        timeout: _kMoveEvalWait,
      );

      if (!ref.mounted) return;

      if (evalAfter != null) {
        _logger.info(
          'Move eval computed for ply=${workAfter.position.ply} depth=${evalAfter.depth}, searchTime=${evalAfter is LocalEval ? evalAfter.searchTime : null} nodes=${evalAfter.nodes} score=${evalAfter.evalString}',
        );

        final comment = _createPracticeComment(
          playedMove: playedMove,
          preMoveEval: preMoveEval,
          winningChancesAfter: -evalAfter.winningChances(playerSide.opposite),
          evalAfterString: evalAfter.evalString,
          playerSide: playerSide,
        );

        _setComment(stepCursorAfterMove, comment);
      }

      state = state.copyWith(isEvaluatingMove: false);

      if (state.game.playable && state.turn != state.game.playerSide) {
        _playEngineMoveAfterPlayerAnimation();
      }
    } catch (e, st) {
      _logger.warning('Error evaluating move:', e, st);
      if (ref.mounted) {
        state = state.copyWith(isEvaluatingMove: false);
        if (state.game.playable && state.turn != state.game.playerSide) {
          _playEngineMoveAfterPlayerAnimation();
        }
      }
    }
  }

  EvalWork _makeMoveEvalWork(IList<Step> steps) {
    return EvalWork(
      id: state.game.id,
      variant: state.game.meta.variant,
      threads: _budget.offlineThreads,
      searchTime: _kMoveEvalMaxSearchTime,
      // We want the fastest search here and we only need the eval
      multiPv: 1,
      threatMode: false,
      initialPosition: state.game.initialPosition,
      steps: steps,
    );
  }

  void _handleSocketEvent(SocketEvent event) {
    // not handling any events for now, but we keep the connection open
    _logger.finer('Received socket event: ${event.topic}');
  }

  /// Creates a practice comment based on pre-move PV data and the post-move eval.
  PracticeComment _createPracticeComment({
    required PlayedMove playedMove,
    required ClientEval preMoveEval,
    required double winningChancesAfter,
    required String? evalAfterString,
    required Side playerSide,
  }) {
    final winningChancesBefore = preMoveEval.winningChances(playerSide);
    final shift = winningChancesBefore - winningChancesAfter;

    final bestMove = preMoveEval.bestMove;
    final positionBeforeMove = preMoveEval.position;
    final playedMoveIsBest = bestMove == playedMove.move;

    final isGoodMove = shift < kGoodMoveThreshold;

    // Find alternative good move if the played move was good
    MoveOrDrop? alternativeGoodMove;
    if (isGoodMove && preMoveEval.pvs.length > 1) {
      for (final pv in preMoveEval.pvs.skip(1)) {
        if (pv.moves.isEmpty) continue;
        final candidate = MoveOrDrop.parse(pv.moves.first);
        if (candidate == null) continue;
        if (winningChancesBefore - pv.winningChances(playerSide) < kGoodMoveThreshold &&
            candidate != playedMove.move) {
          alternativeGoodMove = candidate;
          break;
        }
      }
    }

    final verdict = MoveVerdict.fromShift(
      shift,
      hasBetterMove: !playedMoveIsBest,
      winningChancesBefore: winningChancesBefore,
      winningChancesAfter: winningChancesAfter,
    );

    final suggestions = [if (!playedMoveIsBest) bestMove, alternativeGoodMove].nonNulls;

    return PracticeComment(
      verdict: verdict,
      moveSuggestion: suggestions.firstWhereOrNull(positionBeforeMove.isLegal),
      evalAfter: evalAfterString,
    );
  }

  Future<void> _playEngineMove() async {
    if (!state.game.playable) return;

    // The opponent has the floor: it plays on the very engine the analysis runs on.
    _analyser.yieldEngine();

    state = state.copyWith(isEngineThinking: true);

    final game = state.game;
    final MoveOrDrop move;
    try {
      move = await _opponent.findMove(
        initialPosition: game.initialPosition,
        moves: IList([for (final step in game.steps.skip(1)) step.playedMove!.usi]),
        position: game.lastPosition,
        variant: game.meta.variant,
        // The same game the hints beside it are computed for, so the two roles share the table
        // they build up rather than clearing it from each other; a new game is a new id, and the
        // engine both of them run on hears about it on the first move either one asks for.
        game: _evaluationContext,
      );
    } on MoveSearchCancelled {
      // Expected when the search is superseded or stopped. The state belongs to who did it: the engine
      // may already be thinking about another move.
      return;
    } catch (e, st) {
      _logger.warning('Failed to play engine move!', e, st);
      if (!ref.mounted) return;
      state = state.copyWith(isEngineThinking: false);
      ref.read(uiEventBusProvider).emit(const ShowErrorEvent(_kNoEngineMoveMessage));
      return;
    }

    if (!ref.mounted) return;
    state = state.copyWith(isEngineThinking: false);
    if (!state.game.playable) return;

    _applyMove(move);
    // After engine move, precompute hints for player's turn (in casual or practice mode)
    // Wait for the engine move animation to complete before computing hints to avoid stuttering.
    if (state.game.playable && (state.game.casual || state.game.practiceMode)) {
      await _waitForPlayerMoveAnimation();
      if (ref.mounted && state.game.playable) _analyseCurrentPosition();
    }
  }

  Future<void> _playEngineMoveAfterPlayerAnimation() async {
    await _waitForPlayerMoveAnimation();
    if (!ref.mounted) return;
    if (!state.game.playable || state.turn == state.game.playerSide) return;
    await _playEngineMove();
  }

  Future<void> _waitForPlayerMoveAnimation() {
    final animationDuration = ref.read(boardPreferencesProvider).pieceAnimationDuration;
    if (animationDuration <= Duration.zero) {
      return Future<void>.value();
    }
    return Future<void>.delayed(animationDuration + _kEngineMoveAnimationBuffer);
  }

  void resign() {
    if (!state.game.resignable) return;
    _stopThinking();
    _clock.pause();
    state = state.copyWith(
      game: state.game.copyWith(status: GameStatus.resign, winner: state.game.playerSide.opposite),
      isEngineThinking: false,
    );
  }

  /// Ends the game on time, [side] having run out of it.
  void _onFlag(Side side) {
    if (!state.game.playable) return;
    _stopThinking();
    _clock.pause();
    state = state.copyWith(
      game: state.game.copyWith(status: GameStatus.outoftime, winner: side.opposite),
      isEngineThinking: false,
    );
  }

  void takeback() {
    if (!state.canTakeback) return;
    if (!state.game.casual && !state.game.practiceMode) return;

    _stopThinking();

    int stepsToRemove = 1;
    if (state.game.steps.length > 2 && state.turn == state.game.playerSide) {
      // If it's the player's turn, remove both moves
      stepsToRemove = 2;
    }

    final newSteps = state.game.steps.removeLast();
    final finalSteps = stepsToRemove == 2 && newSteps.length > 1 ? newSteps.removeLast() : newSteps;

    state = state.copyWith(
      game: state.game.copyWith(steps: finalSteps),
      stepCursor: finalSteps.length - 1,
      isEngineThinking: false,
      isEvaluatingMove: false,
      hintMove: null,
      showingSuggestedMove: null,
    );

    if (ref.read(offlineComputerClockProvider).active) {
      _clock.switchSide(newSideToMove: state.turn, creditMove: false);
    }

    if (state.turn != state.game.playerSide && state.game.playable) {
      _playEngineMove();
    } else if (state.game.playable && (state.game.casual || state.game.practiceMode)) {
      _analyseCurrentPosition();
    }
  }

  void goForward() {
    if (state.canGoForward) {
      state = state.copyWith(stepCursor: state.stepCursor + 1);
    }
  }

  void goBack() {
    if (state.canGoBack) {
      state = state.copyWith(stepCursor: state.stepCursor - 1);
    }
  }

  /// Show or cycle through hints.
  ///
  /// Hints are precomputed when it's the player's turn (in casual or practice mode).
  /// This method just cycles through the available hints.
  void hint() {
    if (!state.game.casual && !state.game.practiceMode) return;
    if (!state.game.playable || state.isEngineThinking || state.isLoadingHint) return;
    if (state.turn != state.game.playerSide) return;

    final existingHints = state.hintMoves;
    if (existingHints == null || existingHints.isEmpty) return;

    final current = state.hintMove;
    final currentIndex = current != null ? existingHints.indexOf(current) : -1;
    state = state.copyWith(hintMove: existingHints[(currentIndex + 1) % existingHints.length]);
  }

  /// Analyses the position the player is thinking about, and unlocks the hints once it is deep
  /// enough to be worth showing.
  ///
  /// Called whenever it becomes the player's turn (in casual or practice mode). The analysis runs
  /// on past that point, deepening the evaluation for as long as the player thinks — it is ended
  /// by the opponent taking the engine, not by this returning.
  Future<void> _analyseCurrentPosition() async {
    if (!state.game.casual && !state.game.practiceMode) return;
    if (!state.game.playable || state.turn != state.game.playerSide) return;

    final position = state.currentPosition;
    _analysePosition();

    if (state.currentAnalysis?.eval case final eval? when eval.depth >= kPracticeUsableDepth) {
      return;
    }

    state = state.copyWith(isLoadingHint: true, hintMove: null);
    await _analyser.usableEval(position, timeout: _kHintWait);
    // The wait may have outlived the position it was for, and the hints for the position the game
    // is at now are somebody else's to unlock.
    if (!ref.mounted || state.currentPosition != position) return;
    state = state.copyWith(isLoadingHint: false);
  }

  /// Starts the continuous analysis of the position the game is at.
  void _analysePosition() {
    final steps = state.game.steps
        .skip(1)
        .map((s) => Step(position: s.position, playedMove: s.playedMove!))
        .toIList();

    final work = EvalWork(
      id: state.game.id,
      variant: state.game.meta.variant,
      threads: _budget.offlineThreads,
      searchTime: kPracticeMaxSearchTime,
      multiPv: _budget.offlineEvalMultiPv, // extra lines, for the alternatives a hint offers
      threatMode: false,
      initialPosition: state.game.initialPosition,
      steps: steps,
    );

    _analyser.analyse(work);
  }

  /// Toggle showing a suggested move on the board.
  void toggleSuggestedMove(MoveOrDrop? move) {
    if (state.showingSuggestedMove == move) {
      state = state.copyWith(showingSuggestedMove: null);
    } else {
      state = state.copyWith(showingSuggestedMove: move);
    }
  }

  /// Updates the computer analysis on the game step at [stepIndex].
  void _setStepAnalysis(int stepIndex, ComputerAnalysis analysis) {
    final updatedStep = state.game.steps[stepIndex].copyWith(computerAnalysis: analysis);
    state = state.copyWith(
      game: state.game.copyWith(steps: state.game.steps.put(stepIndex, updatedStep)),
    );
  }

  /// Stores an evaluation on the game step at [stepIndex], keeping whatever else is on it.
  void _setStepEval(int stepIndex, ClientEval eval) {
    final analysis = state.game.steps[stepIndex].computerAnalysis ?? const ComputerAnalysis();
    _setStepAnalysis(stepIndex, analysis.copyWith(eval: eval));
  }

  /// Saves a practice comment on the game step at [stepIndex], keeping whatever else is on it.
  void _setComment(int stepIndex, PracticeComment comment) {
    final analysis = state.game.steps[stepIndex].computerAnalysis ?? const ComputerAnalysis();
    _setStepAnalysis(stepIndex, analysis.copyWith(practiceComment: comment));
  }
}

@freezed
sealed class const OfflineComputerGameState._() with _$OfflineComputerGameState {
  const factory({
    required OfflineComputerGame game,
    @Default(0) int stepCursor,
    @Default(false) bool isEngineThinking,
    @Default(false) bool isLoadingHint,

    /// The hint move currently shown on the board. Null means no hint is shown yet.
    @Default(null) MoveOrDrop? hintMove,

    /// Whether the engine is evaluating the player's move in practice mode.
    @Default(false) bool isEvaluatingMove,

    /// The suggested move to show on the board (when user taps on "Best was X" in practice mode).
    @Default(null) MoveOrDrop? showingSuggestedMove,
  }) = _OfflineComputerGameState;

  factory initial({
    required StockfishLevel stockfishLevel,
    required Side playerSide,
    bool casual = true,
    bool practiceMode = false,
    String? initialSfen,
    ClockConfig clockConfig = const ClockConfig.infinite(),
    Player humanPlayer = const Player(onGame: true),
  }) {
    const variant = Variant.standard;
    final position = initialSfen != null ? positionFromSfen(initialSfen) : variant.initialPosition;

    final sessionId = StringId('ocg_${_random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0')}');
    return OfflineComputerGameState(
      game: OfflineComputerGame(
        id: sessionId,
        steps: [GameStep(position: position)].lock,
        status: GameStatus.started,
        initialSfen: initialSfen,
        meta: GameMeta(
          createdAt: DateTime.now(),
          rated: false,
          variant: variant,
          perf: Perf.realTime,
          clock: clockMetaOf(clockConfig),
        ),
        playerSide: playerSide,
        stockfishLevel: stockfishLevel,
        casual: casual,
        practiceMode: practiceMode,
        humanPlayer: humanPlayer,
        enginePlayer: enginePlayerFor(stockfishLevel),
      ),
    );
  }

  /// The computer analysis for the current step.
  ComputerAnalysis? get currentAnalysis => game.steps[stepCursor].computerAnalysis;

  /// The practice comment which can be on the last step or the previous step (after computer played a move).
  PracticeComment? get practiceComment =>
      game.steps.last.computerAnalysis?.practiceComment ??
      (game.steps.length >= 2
          ? game.steps[game.steps.length - 2].computerAnalysis?.practiceComment
          : null);

  /// The hint moves for the current position.
  IList<MoveOrDrop>? get hintMoves => currentAnalysis?.hintMoves;

  Position get currentPosition => game.stepAt(stepCursor).position;
  Side get turn => currentPosition.turn;
  bool get finished => game.finished;

  MoveOrDrop? get lastMove => stepCursor > 0 ? game.steps[stepCursor].playedMove!.move : null;

  bool get canGoForward => stepCursor < game.steps.length - 1;
  bool get canGoBack => stepCursor > 0;

  /// Player can take back if it's their turn and there are moves to take back.
  bool get canTakeback =>
      game.playable && game.steps.length > 1 && !isEngineThinking && !isEvaluatingMove;
}
