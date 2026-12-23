import 'dart:async';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_state.dart';
import 'package:lichess_mobile/src/model/analysis/server_analysis_mixin.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:logging/logging.dart';

part 'retro_controller.freezed.dart';

typedef RetroOptions = ({GameId id, Side initialSide});

final Logger _logger = Logger('RetroController');

@freezed
sealed class const Mistake._() with _$Mistake {
  const factory({required ViewBranch branch}) = _Mistake;

  ViewBranch get userBranch => branch.children[0];
  MoveOrDrop get userMove => userBranch.playedMove.move;

  ViewBranch get serverBranch => branch.children[1];
  MoveOrDrop get serverMove => serverBranch.playedMove.move;

  bool isSolution(RetroCurrentNode node) =>
      node.position == serverBranch.position || node.position.isCheckmate;
}

/// Depth needed to evaluate alternative solution moves.
const double _kEvalDepthThreshold = 16;

const Duration _kLowerDepthThresholdTime = Duration(seconds: 6);

/// If we don't reach [_kEvalDepthThreshold] after [_kLowerDepthThresholdTime], we lower the depth threshold to this value.
const double _kEvalDepthThresholdAfterLongEvalTime = _kEvalDepthThreshold - 4;

/// Threshold for considering a move a correct alternative solution.
///
/// When checking a move that is not the server solution,
/// consider it a correct move if the eval difference is above this threshold,
/// i.e. the move does not make the position significantly worse.
const double _kCorrectMovePovDiffThreshold = -0.04;

/// Threshold for considering a move a mistake due to how it affected the evaluation.
const double _kEvalSwingThreshold = 0.1;

/// A provider for [RetroController].
final retroControllerProvider = AsyncNotifierProvider.autoDispose
    .family<RetroController, RetroState, RetroOptions>(
      RetroController.new,
      name: 'RetroControllerProvider',
    );

class RetroController(final RetroOptions options)
    extends AsyncNotifier<RetroState>
    with EngineEvaluationMixin, ServerAnalysisMixin {
  late Root _root;

  late ExportedGame _game;

  final Completer<void> _serverAnalysisCompleter = Completer<void>();

  bool _serverAnalysisStarted = false;

  Timer? _incorrectMoveTimer;

  @override
  @protected
  late SocketClient socketClient;

  @override
  @protected
  Root get positionTree => _root;

  @override
  Future<RetroState> build() async {
    ref.onDispose(() {
      _incorrectMoveTimer?.cancel();
      currentServerAnalysis.removeListener(_onCurrentServerAnalysisChanged);
    });

    socketClient = ref.watch(socketPoolProvider).open(AnalysisController.socketUri);

    // Don't use archivedGameProvider, as its value gets cached when we watch it in AnalysisController,
    // so when a server analysis is already running, _game.serverAnalysis would still be null.
    // Request directly from the API instead to get the latest value.
    _game = await ref.read(gameRepositoryProvider).getGame(options.id);

    _root = _game.makeTree();

    if (_game.playersAnalysis == null) {
      final retroState = RetroState(
        gameId: options.id,
        serverAnalysisAvailable: false,
        mistakes: const IList.empty(),
        currentMistakeIndex: 0,
        feedback: RetroFeedback.findMove,
        mainlinePath: _root.mainlinePath,
        pov: options.initialSide,
        currentNode: RetroCurrentNode.fromNode(_root),
        variant: _game.meta.variant,
        currentPath: UsiPath.empty,
        root: _root.view,
        evaluationContext: EvaluationContext(
          id: options.id,
          variant: _game.meta.variant,
          initialPosition: _root.position,
        ),
      );

      state = AsyncValue.data(retroState);

      _serverAnalysisStarted =
          currentServerAnalysis.value == ServerAnalysisSource.game(gameId: options.id);
      currentServerAnalysis.addListener(_onCurrentServerAnalysisChanged);

      if (!_serverAnalysisStarted) {
        requestServerAnalysis().catchError((Object e, StackTrace st) {
          _logger.warning('Failed to request server analysis', e, st);
          state = AsyncError(e, st);
        });
      }

      return state.requireValue;
    }

    state = AsyncData(_computeMistakes(options.initialSide));

    socketClient.firstConnection.then((_) {
      if (!ref.mounted) return;
      requestEval();
    });

    return state.requireValue;
  }

  RetroState _computeMistakes(Side side) {
    final mistakes = _root.mainline
        .map((branch) {
          if (branch.position.turn != side || branch.children.isEmpty) {
            return null;
          }

          final eval = branch.serverEval;
          final newEval = branch.children.first.serverEval;

          if (eval == null || newEval == null) {
            return null;
          }

          final bigEvalSwing =
              Eval.winningChancesPovDiff(side, eval, newEval).abs() > _kEvalSwingThreshold;

          final lostEasyMate = eval.mate != null && newEval.mate == null && eval.mate!.abs() <= 3;

          final hasSolution = branch.children.length > 1;

          final isMistake = (bigEvalSwing || lostEasyMate) && hasSolution;
          if (!isMistake) return null;

          return Mistake(branch: branch.view);
        })
        .nonNulls
        .toIList();

    return RetroState(
      gameId: options.id,
      serverAnalysisAvailable: true,
      mistakes: mistakes,
      currentMistakeIndex: 0,
      feedback: mistakes.isNotEmpty ? RetroFeedback.findMove : RetroFeedback.done,
      mainlinePath: _root.mainlinePath,
      pov: side,
      currentNode: RetroCurrentNode.fromNode(mistakes.firstOrNull?.branch.branch ?? _root),
      lastMove: mistakes.firstOrNull?.branch.playedMove.move,
      variant: _game.meta.variant,
      root: _root.view,
      evaluationContext: EvaluationContext(
        id: options.id,
        variant: _game.meta.variant,
        initialPosition: _root.position,
      ),
      currentPath: mistakes.isNotEmpty ? _pathTo(mistakes[0]) : UsiPath.empty,
    );
  }

  /// The path of the position in which [mistake] was made.
  UsiPath _pathTo(Mistake mistake) =>
      _root.mainlinePath.truncate(mistake.branch.position.ply - _root.position.ply);

  void onUserMove(MoveOrDrop move) {
    if (!state.hasValue) return;

    if (!state.requireValue.currentPosition.isLegal(move)) return;

    final (newPath, isNewNode) = _root.addMoveAt(state.requireValue.currentPath, move);
    if (newPath != null) {
      _setPath(newPath);
    }
  }

  void userNext() {
    if (!state.hasValue) return;

    _setPath(
      state.requireValue.currentPath +
          _root.nodeAt(state.requireValue.currentPath).children.first.id,
      isNavigating: true,
    );
  }

  void userPrevious() {
    if (!state.hasValue) return;

    _setPath(state.requireValue.currentPath.penultimate, isNavigating: true);
  }

  void viewSolution() {
    if (!state.hasValue) return;

    final currentMistake = state.value?.currentMistake;
    if (currentMistake != null) {
      onUserMove(currentMistake.serverMove);
      state = AsyncValue.data(state.requireValue.copyWith(feedback: RetroFeedback.viewingSolution));
    }
  }

  Future<void> flipSide() async {
    if (!state.hasValue) return;

    state = AsyncValue.data(_computeMistakes(state.requireValue.pov.opposite));
  }

  void restart() {
    if (!state.hasValue) return;

    _showMistake(0);
  }

  void nextMistake() {
    if (!state.hasValue) return;

    _showMistake(state.requireValue.currentMistakeIndex + 1);
  }

  void _showMistake(int index) {
    final mistake = state.requireValue.mistakes.getOrNull(index);
    final lastMistake = state.requireValue.mistakes.lastOrNull;

    _setPath(switch (mistake ?? lastMistake) {
      final shown? => _pathTo(shown),
      null => _root.mainlinePath,
    });

    state = AsyncValue.data(
      state.requireValue.copyWith(
        currentMistakeIndex: index,
        currentNode: RetroCurrentNode.fromNode(
          mistake?.branch.branch ?? lastMistake?.branch.branch ?? _root,
        ),
        feedback: mistake != null ? RetroFeedback.findMove : RetroFeedback.done,
      ),
    );
  }

  void _setPath(
    UsiPath path, {

    /// Whether the user is navigating through the moves (as opposed to playing a move).
    bool isNavigating = false,
  }) {
    final state = this.state.value;
    if (state == null) return;

    final pathChange = state.currentPath != path;
    final currentNode = _root.nodeAt(path);

    final isForward = path.size > state.currentPath.size;
    if (currentNode is Branch) {
      if (pathChange) {
        final moveFeedbackService = ref.read(moveFeedbackServiceProvider);
        if (!isNavigating && isForward) {
          moveFeedbackService.playedMove(currentNode.playedMove);
        } else {
          moveFeedbackService.replayedMove(currentNode.playedMove);
        }
      }

      this.state = AsyncValue.data(
        state.copyWith(
          currentPath: path,
          currentNode: RetroCurrentNode.fromNode(currentNode),
          lastMove: currentNode.playedMove.move,
          root: isNavigating ? state.root : _root.view,
        ),
      );
    } else {
      this.state = AsyncValue.data(
        state.copyWith(
          currentPath: path,
          currentNode: RetroCurrentNode.fromNode(currentNode),
          lastMove: null,
          root: isNavigating ? state.root : _root.view,
        ),
      );
    }

    if (pathChange) {
      this.state = AsyncValue.data(this.state.requireValue.copyWith(engineInThreatMode: false));
      requestEval();
    }

    _updateFeedback();
  }

  void _onIncorrectMove() {
    if (!state.hasValue) return;

    state = AsyncValue.data(state.requireValue.copyWith(feedback: RetroFeedback.incorrect));
    userPrevious();
  }

  void _onCorrectMove() {
    state = AsyncValue.data(state.requireValue.copyWith(feedback: RetroFeedback.correct));
  }

  @override
  void onCurrentPathEvalChanged(bool isSameEvalString) {
    if (!state.hasValue) return;

    _refreshCurrentNode(recomputeRootView: !isSameEvalString);

    if (state.requireValue.feedback == RetroFeedback.evalMove) {
      final eval = state.requireValue.currentNode.eval;
      if (eval == null) return;

      if (eval.depth >= _kEvalDepthThreshold ||
          (eval.depth >= _kEvalDepthThresholdAfterLongEvalTime &&
              state.requireValue.evalTime! > _kLowerDepthThresholdTime)) {
        final diff = Eval.winningChancesPovDiff(
          state.requireValue.pov,
          eval,
          state.requireValue.currentMistake!.branch.serverEval!,
        );

        if (diff > _kCorrectMovePovDiffThreshold) {
          _onCorrectMove();

          // We used unlimited search time during Feedback.evalMove,
          // now restart evaluation with normal search time
          requestEval();
        } else {
          _onIncorrectMove();
        }
      }
    }
  }

  void _refreshCurrentNode({bool recomputeRootView = false}) {
    state = AsyncData(
      state.requireValue.copyWith(
        root: recomputeRootView ? _root.view : state.requireValue.root,
        currentNode: RetroCurrentNode.fromNode(_root.nodeAt(state.requireValue.currentPath)),
      ),
    );
  }

  void _updateFeedback() {
    final state = this.state.requireValue;
    switch (state.feedback) {
      case RetroFeedback.incorrect:
      case RetroFeedback.findMove:
        if (state.currentPosition.ply == state.currentMistake!.serverBranch.position.ply) {
          if (state.currentMistake!.isSolution(state.currentNode)) {
            _onCorrectMove();
          } else if (state.currentPosition == state.currentMistake!.userBranch.position) {
            _incorrectMoveTimer?.cancel();
            _incorrectMoveTimer = Timer(const Duration(milliseconds: 500), () {
              _onIncorrectMove();
            });
          } else {
            this.state = AsyncValue.data(
              state.copyWith(feedback: RetroFeedback.evalMove, evalRequestedAt: DateTime.now()),
            );
            // Be sure to get enough depth to evaluate the move properly
            requestEval(goDeeper: true);
          }
        }
      case _:
    }
  }

  @override
  Future<void> onServerAnalysisEvent(ServerEvalEvent event) async {
    if (!state.hasValue) return;

    final progress = event.evals.where((e) => e.hasEval).length / _root.mainline.length;
    state = AsyncValue.data(state.requireValue.copyWith(serverAnalysisProgress: progress));

    if (event.isAnalysisComplete) {
      if (_serverAnalysisCompleter.isCompleted == false) {
        _serverAnalysisCompleter.complete();
      }
      state = AsyncData(_computeMistakes(options.initialSide));
      requestEval();
    }
  }

  void _onCurrentServerAnalysisChanged() {
    if (currentServerAnalysis.value == ServerAnalysisSource.game(gameId: options.id)) {
      _serverAnalysisStarted = true;
    } else if (_serverAnalysisStarted && !_serverAnalysisCompleter.isCompleted) {
      _logger.warning('Server analysis was interrupted for game ${options.id}');
      state = AsyncError(Exception('Server analysis was interrupted'), StackTrace.current);
    }
  }
}

enum RetroFeedback() {
  findMove,
  evalMove,
  correct,
  incorrect,
  viewingSolution,
  done,
}

@freezed
sealed class const RetroState._()
    with _$RetroState, EvaluationMixinState<RetroState>, ServerAnalysisMixinState
    implements CommonAnalysisState {
  @override
  RetroState withThreatMode(bool engineInThreatMode) =>
      copyWith(engineInThreatMode: engineInThreatMode);

  const factory({
    required GameId gameId,
    required bool serverAnalysisAvailable,

    /// Progress of server analysis for the whole game, from 0.0 to 1.0.
    double? serverAnalysisProgress,
    required IList<Mistake> mistakes,
    required int currentMistakeIndex,
    required RetroFeedback feedback,
    required UsiPath mainlinePath,
    required Side pov,
    required RetroCurrentNode currentNode,
    required Variant variant,
    required UsiPath currentPath,
    required EvaluationContext evaluationContext,
    required ViewRoot root,
    DateTime? evalRequestedAt,
    MoveOrDrop? lastMove,
    @Default(false) bool engineInThreatMode,
  }) = _RetroState;

  @override
  ServerAnalysisSource get serverAnalysisSource => ServerAnalysisSource.game(gameId: gameId);

  bool get isSolving =>
      feedback == RetroFeedback.findMove ||
      feedback == RetroFeedback.incorrect ||
      feedback == RetroFeedback.evalMove;

  Duration? get evalTime =>
      evalRequestedAt != null ? DateTime.now().difference(evalRequestedAt!) : null;

  double get evalProgress => feedback == RetroFeedback.evalMove && currentNode.eval != null
      ? min(1.0, currentNode.eval!.depth / _kEvalDepthThreshold)
      : 0.0;

  @override
  Position get currentPosition => currentNode.position;

  @override
  bool isEngineAvailable(EngineEvaluationPrefState prefs) => true;

  bool get hasMistakes => mistakes.isNotEmpty;

  Mistake? get currentMistake => mistakes.getOrNull(currentMistakeIndex);

  /// Options to analyse the game from the position of the current mistake, before the move that was
  /// played.
  AnalysisOptions get currentMistakeAnalysisOptions => AnalysisOptions.archivedGame(
    gameId: gameId,
    orientation: pov,
    initialMoveCursor: switch (currentMistake) {
      final mistake? => mistake.branch.position.ply - root.position.ply,
      null => null,
    },
  );

  EngineGaugeParams get engineGaugeParams => (
    isLocalEngineAvailable: true,
    orientation: pov,
    position: currentPosition,
    savedEval: currentNode.eval,
    serverEval: currentNode.serverEval,
    filters: (context: evaluationContext, path: currentPath),
  );

  bool get canGoNext => !isSolving && currentNode.hasChild;
  bool get canGoBack => !isSolving && currentPath.size > UsiPath.empty.size;
}

@freezed
sealed class const RetroCurrentNode._()
    with _$RetroCurrentNode
    implements AnalysisCurrentNodeInterface {
  const factory({
    required Position position,
    required bool isRoot,
    required bool hasChild,
    PlayedMove? playedMove,
    ClientEval? eval,
    ExternalEval? serverEval,
    @Default(IListConst([])) IList<Glyph> glyphs,
  }) = _RetroCurrentNode;

  factory fromNode(Node node) {
    return RetroCurrentNode(
      playedMove: node is Branch ? node.playedMove : null,
      position: node.position,
      isRoot: node is Root,
      eval: node.eval,
      serverEval: node.serverEval,
      glyphs: node.annotations.glyphs,
      hasChild: node.children.isNotEmpty,
    );
  }
}
