import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/over_the_board_game.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_clock.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_storage.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/over_the_board/over_the_board_screen.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shogiground/shogiground.dart';

import '../../example_data.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

// The position after 7g7f 3c3d
const _customSfen = 'lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL b - 3';

// Sente mates with G*5b.
const _senteMatesSfen = '4k4/9/4P4/9/9/9/9/9/4K4 b G 1';

// Gote mates with G*5h, once sente has moved the lance.
const _goteMatesSfen = '4k4/9/9/9/9/9/4p4/L8/4K4 b g 1';

class MockOverTheBoardGameStorage() extends Mock implements OverTheBoardGameStorage;

void main() {
  registerFallbackValue(
    OverTheBoardGame(
      id: const StringId('otb_test00'),
      steps: makeSteps(''),
      meta: GameMeta(
        createdAt: DateTime.now(),
        rated: false,
        variant: Variant.standard,
        perf: Perf.realTime,
      ),
      initialSfen: null,
      status: GameStatus.unknown,
    ),
  );
  registerFallbackValue(const ClockConfig(0));
  registerFallbackValue(const SideClock(timeLeft: Duration.zero));

  group('Playing over the board (offline)', () {
    for (final (variant, name) in [
      (Variant.minishogi, 'Minishogi'),
      (Variant.chushogi, 'Chushogi'),
      (Variant.annanshogi, 'Annanshogi'),
      (Variant.kyotoshogi, 'Kyotoshogi'),
      (Variant.checkshogi, 'Checkshogi'),
      (Variant.dobutsu, 'Dobutsu'),
    ]) {
      testWidgets('starts a game of $name', (tester) async {
        await initOverTheBoardGame(tester, const ClockConfig(300), variantName: name);

        expect(tester.takeException(), isNull);
        final board = tester.widget<Shogiboard>(find.byType(Shogiboard));
        expect(board.controller.game.rule, variant.rule);
        expect(board.controller.sfen, variant.initialSfen);
      });
    }

    testWidgets('Checkmate and Rematch', (tester) async {
      await initOverTheBoardGame(
        tester,
        const ClockConfig(60, increment: 5),
        initialSfen: _senteMatesSfen,
      );

      // Default orientation is sente at the bottom
      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).orientation, Side.sente);

      await playDrop(tester, .sente, .gold, '5b');

      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(find.text('Sente is victorious'), findsOneWidget);
      expect(find.text('Checkmate'), findsOneWidget);

      await tester.tap(find.text('Rematch'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(Shogiboard)));
      final gameState = container.read(overTheBoardGameControllerProvider);
      expect(gameState.game.steps.length, 1);
      expect(gameState.game.steps.first.position.sfen, _senteMatesSfen);

      // Rematch should flip orientation
      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).orientation, Side.gote);

      expect(activeClock(tester), null);
    });

    testWidgets('Resigning and Rematch', (tester) async {
      await initOverTheBoardGame(tester, const ClockConfig(60, increment: 5));

      await playMove(tester, '7g', '7f');
      await playMove(tester, '3c', '3d');
      await tester.tap(findByTooltip('Resign'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to resign as Sente?'), findsOneWidget);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(find.text('Gote is victorious'), findsOneWidget);
      expect(find.text('Sente resigned'), findsOneWidget);

      await tester.tap(find.text('Rematch'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(Shogiboard)));
      final gameState = container.read(overTheBoardGameControllerProvider);
      expect(gameState.game.steps.length, 1);
      expect(gameState.game.steps.first.position, Variant.standard.initialPosition);
    });

    testWidgets('Captures, promotes and drops pieces for both sides', (tester) async {
      await initOverTheBoardGame(tester, const ClockConfig(60, byoyomi: 10));

      await playMove(tester, '7g', '7f');
      await playMove(tester, '3c', '3d');
      await playMove(tester, '8h', '2b');
      await choosePromotion(tester, '2b', promote: true);
      expect(
        boardHasPiece(tester, Square.parse('2b')!, const Piece(side: .sente, role: .horse)),
        isTrue,
      );
      await playMove(tester, '3a', '2b');
      await playDrop(tester, .sente, .bishop, '4e');
      expect(getBoardLastMove(tester), MoveOrDrop.parse('B*4e'));
      await playDrop(tester, .gote, .bishop, '5d');
      expect(getBoardLastMove(tester), MoveOrDrop.parse('B*5d'));

      // Bishops cannot be dropped anymore.
      final container = ProviderScope.containerOf(tester.element(find.byType(Shogiboard)));
      final position = container.read(overTheBoardGameControllerProvider).currentPosition;
      expect(position.hands.sente.countOf(.bishop), 0);
      expect(position.hands.gote.countOf(.bishop), 0);
    });

    testWidgets('The game ends when a position comes for the fourth time', (tester) async {
      await initOverTheBoardGame(tester, const ClockConfig(60, byoyomi: 10));

      for (var i = 0; i < 3; i++) {
        expect(find.text('Repetition'), findsNothing);
        await playMove(tester, '4i', '4h');
        await playMove(tester, '6a', '6b');
        await playMove(tester, '4h', '4i');
        await playMove(tester, '6b', '6a');
      }

      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(find.textContaining('Repetition'), findsOneWidget);
      expect(activeClock(tester), null);
    });

    testWidgets('Clock stops after checkmate when dismissing the result dialog', (tester) async {
      // Regression test for https://github.com/lichess-org/mobile/issues/3346
      await initOverTheBoardGame(
        tester,
        const ClockConfig(60, increment: 5),
        initialSfen: _goteMatesSfen,
      );

      await playMove(tester, '9h', '9g');
      await playDrop(tester, .gote, .gold, '5h');

      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(find.text('Gote is victorious'), findsOneWidget);
      expect(find.text('Checkmate'), findsOneWidget);
      expect(activeClock(tester), null);

      // Dismiss the dialog by tapping the barrier instead of using Rematch.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('Gote is victorious'), findsNothing);
      expect(find.text('Checkmate'), findsNothing);
      expect(activeClock(tester), null);
    });

    testWidgets('Game ends when out of time', (tester) async {
      const time = Duration(seconds: 1);
      await initOverTheBoardGame(tester, ClockConfig(time.inSeconds));

      await playMove(tester, '7g', '7f');
      await playMove(tester, '3c', '3d');

      // The clock measures system time internally, so we need to actually sleep in order
      // for the clock to reach 0, instead of using tester.pump()
      sleep(time + const Duration(milliseconds: 100));

      // Now for game result dialog to show up
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(find.text('Gote is victorious'), findsOneWidget);
      expect(find.text('Time out'), findsOneWidget);

      await tester.tap(find.text('Rematch'));
      expect(activeClock(tester), null);
    });

    testWidgets('A move in byoyomi gives the whole period back', (tester) async {
      const period = Duration(seconds: 2);
      await initOverTheBoardGame(tester, ClockConfig(1, byoyomi: period.inSeconds));

      await playMove(tester, '7g', '7f');
      sleep(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(findGoteClock(tester).timeLeft, lessThan(period));
      await playMove(tester, '3c', '3d');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(findGoteClock(tester).timeLeft, period);

      // The time, then the only period of sente run out.
      sleep(const Duration(seconds: 1) + period + const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(find.text('Gote is victorious'), findsOneWidget);
      expect(find.text('Time out'), findsOneWidget);
    });

    testWidgets('Previous and next are the two rightmost buttons', (tester) async {
      await initOverTheBoardGame(tester, const ClockConfig(60));
      expectNavigationRightmost(tester);
    });

    testWidgets('A finished game has buttons for its result and its analysis', (tester) async {
      await initOverTheBoardGame(
        tester,
        const ClockConfig(60, increment: 5),
        initialSfen: _senteMatesSfen,
      );
      expect(findByTooltip('Resign'), findsOneWidget);
      expect(findByTooltip('Show result'), findsNothing);
      expect(findByTooltip('Analysis board'), findsNothing);

      await playDrop(tester, .sente, .gold, '5b');
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Sente is victorious'), findsNothing);
      expect(findByTooltip('Resign'), findsNothing);
      expect(findByTooltip('Pause'), findsNothing);
      expect(findByTooltip('Analysis board'), findsOneWidget);

      await tester.tap(findByTooltip('Show result'));
      await tester.pumpAndSettle();
      expect(find.text('Sente is victorious'), findsOneWidget);
    });

    testWidgets('The button to play is in view on a small screen', (tester) async {
      final gameStorage = MockOverTheBoardGameStorage();
      when(() => gameStorage.fetchOngoingGame()).thenAnswer((_) async => null);
      final app = await makeTestProviderScopeApp(
        tester,
        home: const OverTheBoardScreen(),
        surfaceSize: const Size(360, 640),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final play = find.widgetWithText(FilledButton, 'Play');
      expect(tester.getRect(play).bottom, lessThanOrEqualTo(640));
      expect(play.hitTestable(), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('Pausing the clock', (tester) async {
      const time = Duration(seconds: 10);

      await initOverTheBoardGame(tester, ClockConfig(time.inSeconds));

      await playMove(tester, '7g', '7f');
      await playMove(tester, '3c', '3d');

      await tester.tap(findByTooltip('Pause'));
      await tester.pump();

      expect(activeClock(tester), null);

      await tester.tap(findByTooltip('Resume'));
      await tester.pump();

      expect(activeClock(tester), Side.sente);

      // Going back a move should not unpause...
      await tester.tap(findByTooltip('Pause'));
      await tester.pump();
      await tester.tap(findByTooltip('Previous'));
      await tester.pump();

      expect(activeClock(tester), null);

      // ... but playing a move resumes the clock
      await playMove(tester, '8c', '8d');

      expect(activeClock(tester), Side.sente);
    });

    testWidgets('Last move is highlighted after playing a move', (tester) async {
      // Regression test: interactive boards read the last move from
      // InteractiveBoardParams.lastMove. If the screen passes lastMove to
      // GameLayout.lastMove (only used for readonly boards) instead, the move
      // highlight never reaches the board controller.
      await initOverTheBoardGame(tester, const ClockConfig(60));

      // No last move highlight before any move is played.
      expect(getBoardLastMove(tester), isNull);

      await playMove(tester, '7g', '7f');
      await tester.pumpAndSettle();

      expect(getBoardLastMove(tester), MoveOrDrop.parse('7g7f'));

      await playMove(tester, '3c', '3d');
      await tester.pumpAndSettle();

      expect(getBoardLastMove(tester), MoveOrDrop.parse('3c3d'));
    });

    testWidgets('Last move is highlighted when loading a saved game', (tester) async {
      // Regression test: the last move of a restored game must be highlighted on
      // the interactive board right away (via InteractiveBoardParams.lastMove).
      final gameStorage = MockOverTheBoardGameStorage();

      when(() => gameStorage.fetchOngoingGame()).thenAnswer(
        (_) async => SavedOtbGame(
          game: OverTheBoardGame(
            id: const StringId('otb_test01'),
            steps: makeSteps('7g7f 3c3d'),
            meta: GameMeta(
              createdAt: DateTime.now(),
              rated: false,
              variant: Variant.standard,
              perf: Perf.realTime,
            ),
            initialSfen: null,
            status: GameStatus.started,
          ),
          senteClock: const SideClock(timeLeft: Duration(minutes: 2)),
          goteClock: const SideClock(timeLeft: Duration(minutes: 1)),
          clockConfig: const ClockConfig(5, increment: 3),
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OverTheBoardScreen(),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // The last move (3c3d) must be highlighted on the restored board.
      expect(getBoardLastMove(tester), MoveOrDrop.parse('3c3d'));
    });

    testWidgets('Go back and Forward', (tester) async {
      const time = Duration(seconds: 10);

      await initOverTheBoardGame(tester, ClockConfig(time.inSeconds));

      await playMove(tester, '7g', '7f');
      await playMove(tester, '3c', '3d');

      await tester.tap(findByTooltip('Previous'));
      await tester.pumpAndSettle();
      expect(
        boardHasPiece(tester, Square.parse('3c')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      expect(activeClock(tester), Side.gote);

      await tester.tap(findByTooltip('Next'));
      await tester.pumpAndSettle();
      expect(
        boardHasPiece(tester, Square.parse('3d')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      expect(activeClock(tester), Side.sente);

      // Go back all the way to the initial position
      await tester.tap(findByTooltip('Previous'));
      await tester.pumpAndSettle();
      await tester.tap(findByTooltip('Previous'));
      await tester.pumpAndSettle();
      await tester.tap(findByTooltip('Previous'));
      await tester.pumpAndSettle();
      expect(
        boardHasPiece(tester, Square.parse('7g')!, const Piece(side: .sente, role: .pawn)),
        isTrue,
      );
      expect(
        boardHasPiece(tester, Square.parse('3c')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      expect(activeClock(tester), Side.sente);

      await playMove(tester, '7g', '7f');
      expect(
        boardHasPiece(tester, Square.parse('7f')!, const Piece(side: .sente, role: .pawn)),
        isTrue,
      );

      expect(activeClock(tester), Side.gote);
    });

    testWidgets('No clock if time is infinite', (tester) async {
      await initOverTheBoardGame(tester, const ClockConfig(0));

      expect(find.byType(Clock), findsNothing);
    });

    testWidgets('Clock logic', (tester) async {
      const time = Duration(minutes: 5);

      await initOverTheBoardGame(tester, ClockConfig(time.inSeconds, increment: 3));

      expect(activeClock(tester), null);

      expect(findSenteClock(tester).timeLeft, time);
      expect(findGoteClock(tester).timeLeft, time);

      await playMove(tester, '7g', '7f');

      const moveTime = Duration(milliseconds: 500);
      await tester.pumpAndSettle(moveTime);

      expect(activeClock(tester), Side.gote);

      expect(findSenteClock(tester).timeLeft, time);
      expect(findGoteClock(tester).timeLeft, lessThan(time));

      await playMove(tester, '3c', '3d');
      await tester.pumpAndSettle();

      expect(activeClock(tester), Side.sente);

      // Expect increment to be added
      expect(findGoteClock(tester).timeLeft, greaterThan(time));

      expect(findSenteClock(tester).timeLeft, lessThan(time));
    });

    testWidgets('Moves record the clock they were played on', (tester) async {
      const time = Duration(minutes: 5);

      await initOverTheBoardGame(tester, ClockConfig(time.inSeconds, increment: 3));

      await playMove(tester, '7g', '7f');
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await playMove(tester, '3c', '3d');
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      final container = ProviderScope.containerOf(tester.element(find.byType(Shogiboard)));
      final game = container.read(overTheBoardGameControllerProvider).game;

      final clocks = game.clocks;
      expect(clocks, isNotNull);
      expect(clocks!.length, 2);
      // Sente's move is what starts the clock, so it costs sente nothing — and, since the clock
      // was not running, earns no increment either.
      expect(clocks[0], time);
      // Gote thought for less than the increment it is given back.
      expect(clocks[1], greaterThan(time));
    });

    testWidgets('Moves of an untimed game record no clock', (tester) async {
      await initOverTheBoardGame(tester, const ClockConfig.infinite());

      await playMove(tester, '7g', '7f');
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(Shogiboard)));
      final game = container.read(overTheBoardGameControllerProvider).game;

      expect(game.clocks, isNull);
    });

    testWidgets('Loading saved game', (tester) async {
      final gameStorage = MockOverTheBoardGameStorage();

      when(() => gameStorage.fetchOngoingGame()).thenAnswer(
        (_) async => SavedOtbGame(
          game: OverTheBoardGame(
            id: const StringId('otb_test01'),
            steps: makeSteps('7g7f 3c3d'),
            meta: GameMeta(
              createdAt: DateTime.now(),
              rated: false,
              variant: Variant.standard,
              perf: Perf.realTime,
            ),
            initialSfen: null,
            status: GameStatus.started,
          ),
          senteClock: const SideClock(timeLeft: Duration(minutes: 2)),
          goteClock: const SideClock(timeLeft: Duration(minutes: 1)),
          clockConfig: const ClockConfig(5, increment: 3),
        ),
      );
      when(
        () => gameStorage.save(
          any(),
          clockConfig: any(named: 'clockConfig'),
          senteClock: any(named: 'senteClock'),
          goteClock: any(named: 'goteClock'),
        ),
      ).thenAnswer((_) async {});

      final app = await makeTestProviderScopeApp(
        tester,
        home: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Test OTB Screen')),
            body: FilledButton(
              child: const Text('OTB'),
              onPressed: () =>
                  Navigator.of(context)
                      .push(buildScreenRoute<void>(screen: const OverTheBoardScreen())),
            ),
          ),
        ),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);

      await tester.tap(find.text('OTB'));

      // Wait for previous game to be loaded
      await tester.pumpAndSettle();

      verify(() => gameStorage.fetchOngoingGame()).called(1);

      // Should not show bottom sheet if we loaded a previous game
      expect(find.text('Play'), findsNothing);

      // Should load the game's current position, i.e. 7g7f and 3c3d were played
      expect(
        boardHasPiece(tester, Square.parse('7g')!, const Piece(side: .sente, role: .pawn)),
        isFalse,
      );
      expect(
        boardHasPiece(tester, Square.parse('7f')!, const Piece(side: .sente, role: .pawn)),
        isTrue,
      );

      expect(
        boardHasPiece(tester, Square.parse('3c')!, const Piece(side: .gote, role: .pawn)),
        isFalse,
      );
      expect(
        boardHasPiece(tester, Square.parse('3d')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      expect(activeClock(tester), null);
      expect(findSenteClock(tester).timeLeft, const Duration(minutes: 2));
      expect(findGoteClock(tester).timeLeft, const Duration(minutes: 1));

      // Start sente's clock
      await tester.tap(findByTooltip('Resume'));
      await tester.pump();
      expect(activeClock(tester), Side.sente);

      // Close OTB screen to trigger save
      await tester.pageBack();
      await tester.pumpAndSettle();

      verify(
        () => gameStorage.save(
          any(),
          clockConfig: const ClockConfig(5, increment: 3),
          // Sente's clock was left running, so at most a tick's worth of time has been charged
          // to sente since the last reading.
          senteClock: any(
            named: 'senteClock',
            that: isA<SideClock>().having(
              (clock) => clock.timeLeft,
              'timeLeft',
              allOf(
                lessThanOrEqualTo(const Duration(minutes: 2)),
                greaterThan(const Duration(minutes: 1, seconds: 59)),
              ),
            ),
          ),
          goteClock: const SideClock(timeLeft: Duration(minutes: 1)),
        ),
      ).called(1);
    });
  });

  group('Custom starting position (initialSfen)', () {
    testWidgets('Configure sheet shows mini board preview when initialSfen is provided', (
      tester,
    ) async {
      final gameStorage = MockOverTheBoardGameStorage();
      when(() => gameStorage.fetchOngoingGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OverTheBoardScreen(initialSfen: _customSfen),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(StaticShogiboard), findsOneWidget);
    });

    testWidgets('Configure sheet does not show mini board without initialSfen', (tester) async {
      final gameStorage = MockOverTheBoardGameStorage();
      when(() => gameStorage.fetchOngoingGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OverTheBoardScreen(),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(StaticShogiboard), findsNothing);
    });

    testWidgets('initialSfen bypasses saved game and shows configure sheet immediately', (
      tester,
    ) async {
      final gameStorage = MockOverTheBoardGameStorage();
      // A saved game exists, but it should be ignored when initialSfen is provided
      when(() => gameStorage.fetchOngoingGame()).thenAnswer(
        (_) async => SavedOtbGame(
          game: OverTheBoardGame(
            id: const StringId('otb_saved'),
            steps: makeSteps('7g7f'),
            meta: GameMeta(
              createdAt: DateTime.now(),
              rated: false,
              variant: Variant.standard,
              perf: Perf.realTime,
            ),
            initialSfen: null,
            status: GameStatus.started,
          ),
          senteClock: const SideClock(timeLeft: Duration(minutes: 5)),
          goteClock: const SideClock(timeLeft: Duration(minutes: 5)),
          clockConfig: const ClockConfig(5),
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OverTheBoardScreen(initialSfen: _customSfen),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Configure sheet must be shown (not the saved game)
      expect(find.text('Play'), findsOneWidget);
      // Mini board preview must be visible
      expect(find.byType(StaticShogiboard), findsOneWidget);
      // fetchOngoingGame must NOT have been called
      verifyNever(() => gameStorage.fetchOngoingGame());
    });

    testWidgets('Game starts from the custom initial position', (tester) async {
      final gameStorage = MockOverTheBoardGameStorage();
      when(() => gameStorage.fetchOngoingGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OverTheBoardScreen(initialSfen: _customSfen);
          },
        ),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Play'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(overTheBoardGameControllerProvider);
      expect(gameState.game.meta.variant, Variant.standard);
      expect(gameState.game.initialSfen, _customSfen);
      // Board should show the custom position (pawns on 7f and 3d)
      expect(
        boardHasPiece(tester, Square.parse('7g')!, const Piece(side: .sente, role: .pawn)),
        isFalse,
      );
      expect(
        boardHasPiece(tester, Square.parse('7f')!, const Piece(side: .sente, role: .pawn)),
        isTrue,
      );
      expect(
        boardHasPiece(tester, Square.parse('3c')!, const Piece(side: .gote, role: .pawn)),
        isFalse,
      );
      expect(
        boardHasPiece(tester, Square.parse('3d')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );
    });

    testWidgets('A new game after one from a custom position starts from the initial position', (
      tester,
    ) async {
      final gameStorage = MockOverTheBoardGameStorage();
      when(() => gameStorage.fetchOngoingGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OverTheBoardScreen(initialSfen: _customSfen);
          },
        ),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Play'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      expect(ref.read(overTheBoardGameControllerProvider).game.initialSfen, _customSfen);

      // Now open the configure sheet again without an initialSfen (normal new game).
      await tester.tap(findByTooltip('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New game'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Play'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(overTheBoardGameControllerProvider);
      expect(gameState.game.meta.variant, Variant.standard);
      expect(gameState.game.initialSfen, isNull);
      expect(gameState.game.steps.length, 1);
      expect(gameState.game.steps.first.position, Variant.standard.initialPosition);
    });

    testWidgets('Rematch from custom position restarts from the same SFEN', (tester) async {
      final gameStorage = MockOverTheBoardGameStorage();
      when(() => gameStorage.fetchOngoingGame()).thenAnswer((_) async => null);
      when(
        () => gameStorage.save(
          any(),
          clockConfig: any(named: 'clockConfig'),
          senteClock: any(named: 'senteClock'),
          goteClock: any(named: 'goteClock'),
        ),
      ).thenAnswer((_) async {});

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OverTheBoardScreen(initialSfen: _senteMatesSfen),
        overrides: {
          overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Play'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      await playDrop(tester, .sente, .gold, '5b');

      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(find.textContaining('Sente is victorious'), findsOneWidget);

      await tester.tap(find.text('Rematch'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(Shogiboard)));
      final gameState = container.read(overTheBoardGameControllerProvider);

      // Rematch should restart from the same custom SFEN
      expect(gameState.game.initialSfen, _senteMatesSfen);
      expect(gameState.game.steps.length, 1);
      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .pawn)),
        isTrue,
      );
    });
  });
}

Future<Rect> initOverTheBoardGame(
  WidgetTester tester,
  ClockConfig clockConfig, {
  String? initialSfen,

  /// The name of the variant to choose, if it is not standard shogi.
  String? variantName,
}) async {
  final gameStorage = MockOverTheBoardGameStorage();

  when(() => gameStorage.fetchOngoingGame()).thenAnswer((_) async => null);
  when(
    () => gameStorage.save(
      any(),
      clockConfig: any(named: 'clockConfig'),
      senteClock: any(named: 'senteClock'),
      goteClock: any(named: 'goteClock'),
    ),
  ).thenAnswer((_) async {});

  final app = await makeTestProviderScopeApp(
    tester,
    home: OverTheBoardScreen(initialSfen: initialSfen),
    overrides: {
      overTheBoardGameStorageProvider: overTheBoardGameStorageProvider.overrideWith(
        (_) => gameStorage,
      ),
    },
  );
  await tester.pumpWidget(app);

  // Wait for bottom sheet to show up
  await tester.pumpAndSettle();

  if (variantName != null) {
    await tester.tap(find.text('Variant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(variantName).last);
    await tester.pumpAndSettle();
  }

  // User taps Play to start game now
  await tester.ensureVisible(find.text('Play'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Play'));

  // Wait for bottom sheet to disappear
  await tester.pumpAndSettle();

  await tester.tap(find.byIcon(CupertinoIcons.play));

  final container = ProviderScope.containerOf(tester.element(find.byType(Shogiboard)));
  container.read(overTheBoardClockProvider.notifier).setupClock(clockConfig);
  await tester.pumpAndSettle();

  return tester.getRect(find.byType(Shogiboard));
}

Side? activeClock(WidgetTester tester, {Side orientation = Side.sente}) {
  final senteClock = findSenteClock(tester, orientation: orientation);
  final goteClock = findGoteClock(tester, orientation: orientation);

  if (senteClock.active) {
    expect(goteClock.active, false);
    return Side.sente;
  }

  if (goteClock.active) {
    expect(senteClock.active, false);
    return Side.gote;
  }

  return null;
}

Clock findSenteClock(WidgetTester tester, {Side orientation = Side.sente}) {
  return tester.widget<Clock>(
    find.descendant(
      of: find.byKey(ValueKey(orientation == Side.sente ? 'bottomClock' : 'topClock')),
      matching: find.byType(Clock),
    ),
  );
}

Clock findGoteClock(WidgetTester tester, {Side orientation = Side.sente}) {
  return tester.widget<Clock>(
    find.descendant(
      of: find.byKey(ValueKey(orientation == Side.sente ? 'topClock' : 'bottomClock')),
      matching: find.byType(Clock),
    ),
  );
}
