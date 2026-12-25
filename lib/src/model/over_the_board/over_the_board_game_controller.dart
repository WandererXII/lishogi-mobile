import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/local_game_clock.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/over_the_board_game.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_clock.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';

part 'over_the_board_game_controller.freezed.dart';

final _random = Random();

final overTheBoardGameControllerProvider =
    NotifierProvider.autoDispose<OverTheBoardGameController, OverTheBoardGameState>(
      OverTheBoardGameController.new,
      name: 'OverTheBoardGameControllerProvider',
    );

class OverTheBoardGameController() extends Notifier<OverTheBoardGameState> {
  /// The clock of the game, which only runs when the game is played with a time control.
  LocalGameClock get _clock => ref.read(overTheBoardClockProvider.notifier);

  @override
  OverTheBoardGameState build() =>
      OverTheBoardGameState.initial(.standard, const ClockConfig.infinite());

  void startNewGame(Variant variant, ClockConfig clockConfig, {String? initialSfen}) {
    state = OverTheBoardGameState.initial(variant, clockConfig, initialSfen: initialSfen);
  }

  void loadOngoingGame(OverTheBoardGame game) {
    state = OverTheBoardGameState(game: game, stepCursor: game.steps.length - 1);
  }

  void rematch() {
    state = OverTheBoardGameState.initial(
      state.game.meta.variant,
      state.game.clockConfig,
      initialSfen: state.game.initialSfen,
    );
  }

  void resign() {
    state = state.copyWith(
      game: state.game.copyWith(status: GameStatus.resign, winner: state.turn.opposite),
    );
  }

  void makeMove(MoveOrDrop move) {
    final (newPos, playedMove) = state.currentPosition.playMove(move);
    final movedSide = state.currentPosition.turn;

    // The clock changes hands before the step is built, so that the step records the time the
    // mover is left with once their increment has been added — the same reading the server stores.
    _clock.onMove(newSideToMove: newPos.turn);

    final newStep = GameStep(
      position: newPos,
      playedMove: playedMove,
      clock: ref.read(overTheBoardClockProvider).timeLeft(movedSide),
    );

    // In an over-the-board game, we support "implicit takebacks":
    // When going back one or more steps (i.e. stepCursor < game.steps.length - 1),
    // a new move can be made, removing all steps after the current stepCursor.
    state = state.copyWith(
      game: state.game.copyWith(
        steps: state.game.steps
            .removeRange(state.stepCursor + 1, state.game.steps.length)
            .add(newStep),
      ),
      stepCursor: state.stepCursor + 1,
    );

    if (newPos.outcome() case final outcome?) {
      state = state.copyWith(
        game: state.game.copyWith(
          status: GameStatus.fromResult(outcome.result),
          winner: outcome.winner,
        ),
      );
    }

    // Don't let the clock keep running on a game-ending move.
    if (!state.game.playable) {
      _clock.pause();
    }

    ref.read(moveFeedbackServiceProvider).playedMove(playedMove);
  }

  void onFlag(Side side) {
    state = state.copyWith(
      game: state.game.copyWith(status: GameStatus.outoftime, winner: side.opposite),
    );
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
}

@freezed
sealed class const OverTheBoardGameState._() with _$OverTheBoardGameState {
  const factory({required OverTheBoardGame game, @Default(0) int stepCursor}) =
      _OverTheBoardGameState;

  factory initial(Variant variant, ClockConfig clockConfig, {String? initialSfen}) {
    final position = initialSfen != null
        ? positionFromSfen(initialSfen, rule: variant.rule)
        : variant.initialPosition;
    final sessionId = StringId('otb_${_random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0')}');
    return OverTheBoardGameState(
      game: OverTheBoardGame(
        id: sessionId,
        steps: [GameStep(position: position)].lock,
        status: GameStatus.started,
        initialSfen: initialSfen,
        meta: GameMeta(
          createdAt: DateTime.now(),
          rated: false,
          variant: variant,
          perf: Perf.of(variant, hasClock: true),
          clock: clockMetaOf(clockConfig),
        ),
      ),
    );
  }

  Position get currentPosition => game.stepAt(stepCursor).position;
  Side get turn => currentPosition.turn;
  bool get finished => game.finished;
  MoveOrDrop? get lastMove => stepCursor > 0 ? game.steps[stepCursor].playedMove!.move : null;

  bool get canGoForward => stepCursor < game.steps.length - 1;
  bool get canGoBack => stepCursor > 0;
}
