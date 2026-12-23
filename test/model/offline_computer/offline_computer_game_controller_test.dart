import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_controller.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_storage.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';

import '../../test_container.dart';
import '../engine/fake_engine.dart';

void main() {
  /// A game in which the player is sente, unless told otherwise.
  Future<ProviderContainer> startGame({Side playerSide = Side.sente}) async {
    final container = await makeContainer();
    container.listen(offlineComputerGameControllerProvider, (_, _) {});
    _startNewGame(container, playerSide: playerSide);
    return container;
  }

  group('OfflineComputerGameController', () {
    testWidgets('the computer never plays an illegal move', (tester) async {
      fakeEngine = AnsweringEngine(['5a5e', '8c8d']);
      final container = await startGame();

      _controller(container).makeMove(MoveOrDrop.parse('7g7f')!);
      await tester.pump(const Duration(seconds: 1));

      final state = container.read(offlineComputerGameControllerProvider);
      expect(state.game.steps.map((step) => step.playedMove?.usi), [null, '7g7f', '8c8d']);
      expect(state.isEngineThinking, isFalse);
    });

    testWidgets('tells the player that the computer cannot play', (tester) async {
      fakeEngine = AnsweringEngine(['5a5e', '5a5e', '3c3d']);
      final container = await startGame();
      final events = <UiEvent>[];
      container.read(uiEventBusProvider).stream.listen(events.add);

      _controller(container).makeMove(MoveOrDrop.parse('7g7f')!);
      await tester.pump(const Duration(seconds: 1));

      var state = container.read(offlineComputerGameControllerProvider);
      expect(state.game.steps, hasLength(2));
      expect(state.isEngineThinking, isFalse);
      expect(events.single, isA<ShowErrorEvent>());

      // Opening the game again makes the computer try again.
      _controller(container).loadGame(
        SavedOfflineComputerGame(
          game: state.game,
          clockConfig: const ClockConfig.infinite(),
          senteClock: null,
          goteClock: null,
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      state = container.read(offlineComputerGameControllerProvider);
      expect(state.game.steps.map((step) => step.playedMove?.usi), [null, '7g7f', '3c3d']);
    });

    testWidgets('a move found for the previous game is not played in the new one', (tester) async {
      final engine = ThrottleTestEngine();
      fakeEngine = engine;
      final container = await startGame(playerSide: Side.gote);
      await tester.pump();
      expect(container.read(offlineComputerGameControllerProvider).isEngineThinking, isTrue);

      _startNewGame(container, playerSide: Side.sente);
      engine.emitBestMove();
      await tester.pump(const Duration(seconds: 1));

      final state = container.read(offlineComputerGameControllerProvider);
      expect(state.game.steps, hasLength(1));
      expect(state.isEngineThinking, isFalse);
    });

    testWidgets('the computer goes on thinking when a new game replaces another', (tester) async {
      final engine = ThrottleTestEngine();
      fakeEngine = engine;
      final container = await startGame(playerSide: Side.gote);
      await tester.pump();

      _startNewGame(container, playerSide: Side.gote);
      await tester.pump();

      expect(container.read(offlineComputerGameControllerProvider).isEngineThinking, isTrue);
    });
  });
}

OfflineComputerGameController _controller(ProviderContainer container) =>
    container.read(offlineComputerGameControllerProvider.notifier);

void _startNewGame(ProviderContainer container, {required Side playerSide}) =>
    _controller(container).startNewGame(
      stockfishLevel: StockfishLevel.level1,
      playerSide: playerSide,
      // Without hints, so that only the opponent uses the engine.
      casual: false,
      practiceMode: false,
    );
