import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';

import '../../test_container.dart';

void main() {
  void play(OverTheBoardGameController controller, String moves) {
    for (final usi in moves.split(' ')) {
      final move = MoveOrDrop.parse(usi)!;
      expect(controller.state.currentPosition.isLegal(move), isTrue, reason: 'illegal move $usi');
      controller.makeMove(move);
    }
  }

  /// Starts a game from [sfen] (or the initial position) and plays [moves] in order.
  Future<OverTheBoardGameController> playGame(
    String moves, {
    String? sfen,
    Variant variant = Variant.standard,
  }) async {
    final container = await makeContainer();
    final controller = container.read(overTheBoardGameControllerProvider.notifier);
    controller.startNewGame(variant, const ClockConfig.infinite(), initialSfen: sfen);
    play(controller, moves);
    return controller;
  }

  group('Variants', () {
    Future<OverTheBoardGameState> play(Variant variant, String moves) async =>
        (await playGame(moves, variant: variant)).state;

    test('start from their own initial position, also in a rematch', () async {
      for (final variant in Variant.values) {
        final container = await makeContainer();
        final controller = container.read(overTheBoardGameControllerProvider.notifier);
        controller.startNewGame(variant, const ClockConfig.infinite());
        expect(controller.state.currentPosition.sfen, variant.initialSfen);
        controller.rematch();
        expect(controller.state.game.meta.variant, variant);
        expect(controller.state.currentPosition.rule, variant.rule);
      }
    });

    test('a check wins in checkshogi', () async {
      final state = await play(Variant.checkshogi, '7g7f 3c3d 8h3c+');
      expect(state.game.finished, isTrue);
      expect(state.game.winner, Side.sente);
    });

    test('taking the lion wins in dobutsu', () async {
      final state = await play(Variant.dobutsu, '2c2b 3a3b 2b2a+');
      expect(state.game.finished, isTrue);
      expect(state.game.winner, Side.sente);
    });
  });

  group('Repetition', () {
    // Four moves after which the initial position is back.
    const shuffle = '4i4h 6a6b 4h4i 6b6a';

    test('the same position four times is a repetition', () async {
      final controller = await playGame('$shuffle $shuffle 4i4h 6a6b 4h4i');
      expect(controller.state.game.status, GameStatus.started);

      play(controller, '6b6a');
      expect(controller.state.game.status, GameStatus.repetition);
      expect(controller.state.game.winner, isNull);
      expect(controller.state.finished, isTrue);
    });

    test('positions with different hands are not the same', () async {
      // Gote takes the pawn that sente drops, then the same board comes back.
      const cycle = 'P*9d 9a9d 5i4i 9d9b 4i5i 9b9a';
      final controller = await playGame(
        '$cycle $cycle $cycle $cycle',
        sfen: 'r3k4/9/9/9/9/9/9/9/4K4 b 4P 1',
      );
      final game = controller.state.game;
      expect(game.lastPosition.board, game.initialPosition.board);
      expect(game.handAt(game.steps.length - 1, Side.gote).countOf(Role.pawn), 4);
      expect(game.status, GameStatus.started);
    });

    test('positions with a different side to move are not the same', () async {
      // The gold loses a tempo with a triangle: the start board comes back with gote to move.
      const sfen = '4k4/9/9/9/9/9/9/9/G3K4 b - 1';
      const waiting = '5a4a 9i8i 4a5a 8i9i';
      final controller = await playGame('9i8i 5a4a 8i9h 4a5a 9h9i $waiting $waiting', sfen: sfen);
      // The board has been there four times, but only three with gote to move.
      expect(controller.state.game.status, GameStatus.started);

      play(controller, waiting);
      expect(controller.state.game.status, GameStatus.repetition);
    });

    test('the side that gave check all along loses', () async {
      const chase = '5a4a 5i4i 4a5a 4i5i';
      final controller = await playGame(
        '6i5i $chase $chase $chase',
        sfen: '4k4/9/9/9/9/9/9/9/3R4K b - 1',
      );
      expect(controller.state.game.status, GameStatus.perpetualCheck);
      expect(controller.state.game.winner, Side.gote);
    });
  });

  group('End of the game', () {
    test('a checkmate with a drop', () async {
      final controller = await playGame('G*5b', sfen: '4k4/9/4P4/9/9/9/9/9/4K4 b G 1');
      expect(controller.state.game.status, GameStatus.mate);
      expect(controller.state.game.winner, Side.sente);
    });

    test('a side without a legal move loses', () async {
      final controller = await playGame('8c8b', sfen: 'k8/9/1G7/9/9/9/9/9/1R2K4 b - 1');
      expect(controller.state.finished, isTrue);
      expect(controller.state.game.winner, Side.sente);
    });

    test('a king that entered with enough points wins', () async {
      final controller = await playGame(
        '8e8b',
        sfen: '2SGS4/+B1GKGLLRB/3G5/9/1+R5pp/8k/9/9/9 b - 1',
      );
      // It is only over once the opponent had a chance to prevent it.
      expect(controller.state.game.status, GameStatus.started);

      play(controller, '1f1g');
      expect(controller.state.game.status, GameStatus.impasse27);
      expect(controller.state.game.winner, Side.sente);
    });
  });
}
