import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_session.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_solve_limit.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_session_widget.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/puzzle/example_data.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

class MockPuzzleBatchStorage() extends Mock implements PuzzleBatchStorage;

class MockPuzzleStorage() extends Mock implements PuzzleStorage;

class MockPuzzlePreferences(final bool _rated) extends PuzzlePreferences with Mock {
  @override
  PuzzlePrefs build() {
    return PuzzlePrefs(
      id: fakeAuthUser.user.id,
      difficulty: PuzzleDifficulty.normal,
      autoNext: false,
      rated: _rated,
    );
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle])));
    registerFallbackValue(puzzle);
    registerFallbackValue(PuzzleThemeKey.mix);
  });

  final mockBatchStorage = MockPuzzleBatchStorage();
  final mockHistoryStorage = MockPuzzleStorage();

  group('PuzzleScreen', () {
    // iOS skipped: the liquid glass app bar wraps each `GlassBarItem.custom` in an unlabelled
    // button (https://github.com/sdegenaar/liquid_glass_widgets/issues/432). Run it on iOS again
    // once that is fixed.
    testWidgets(
      'meets accessibility guidelines',
      variant: const TargetPlatformVariant({TargetPlatform.android}),
      (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();

        final app = await makeTestProviderScopeApp(
          tester,
          home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle.puzzle.id),
          overrides: {
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => mockBatchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          },
        );

        when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
            .thenAnswer((_) async => puzzle);

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        await meetsTapTargetGuideline(tester);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('Loads puzzle directly by passing a puzzleId', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle.puzzle.id),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
          .thenAnswer((_) async => puzzle);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('Moves the puzzle board to the preferred side in landscape', (tester) async {
      when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
          .thenAnswer((_) async => puzzle);
      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle.puzzle.id),
        surfaceSize: const Size(1280, 800),
        overrides: {
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));
      final board = find.byType(Shogiboard);
      final feedback = find.text('Your turn');
      expect(tester.getRect(board).right, lessThan(tester.getRect(feedback).left));

      final container = ProviderScope.containerOf(tester.element(board));
      await container.read(boardPreferencesProvider.notifier).setLandscapeBoardPosition(.right);
      await tester.pump();
      expect(tester.getRect(board).left, greaterThan(tester.getRect(feedback).right));
    }, variant: kPlatformVariant);

    testWidgets('Warns the user when the server rate-limits solve submissions', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle.puzzle.id),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
          .thenAnswer((_) async => puzzle);

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      // arm the solve back-off, as a 429 on a solve flush would; the screen
      // watches it and warns the user with the rejected count.
      final container = ProviderScope.containerOf(tester.element(find.byType(PuzzleScreen)));
      container.read(puzzleSolveLimiterProvider.notifier).markLimited(7);
      await tester.pump();

      expect(find.textContaining('You solved 7 puzzles'), findsOneWidget);
    });

    testWidgets(
      'Changing the offline puzzles setting updates the displayed value and fills the queue',
      variant: kPlatformVariant,
      (tester) async {
        // The offline-puzzles setting change triggers a one-time queue fill, so
        // the mocks must serve the fill's storage reads/writes and a batch
        // response for the deficit request.
        int nbSelectReq = 0;
        final mockClient = MockClient((request) {
          if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
            nbSelectReq++;
            return mockResponse(batchOf1, 200);
          }
          return mockResponse('', 404);
        });

        // Use fresh mocks local to this test so the fill's `any`-matcher stubs
        // don't leak into other tests sharing the module-level mocks.
        final batchStorage = MockPuzzleBatchStorage();
        final historyStorage = MockPuzzleStorage();

        final app = await makeTestProviderScopeApp(
          tester,
          home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle.puzzle.id),
          overrides: {
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => batchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
            lichessClientProvider: lichessClientProvider.overrideWith(
              (ref) => LichessClient(mockClient, ref),
            ),
          },
          // The offline-puzzles setting is a logged-in-only feature, so the
          // tile is only rendered for an authenticated user.
          authUser: fakeAuthUser,
        );

        when(() => historyStorage.fetch(puzzleId: puzzle.puzzle.id))
            .thenAnswer((_) async => puzzle);
        // Queue starts full enough for the deficit fetch to append once.
        when(
          () => batchStorage.fetch(
            userId: any(named: 'userId'),
            angle: any(named: 'angle'),
          ),
        ).thenAnswer((_) async => PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle])));
        when(
          () => batchStorage.save(
            userId: any(named: 'userId'),
            angle: any(named: 'angle'),
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        // open settings
        // The pinned app bar buttons are drawn a frame later.
        await tester.pump();
        await tester.tap(find.byIcon(Icons.settings).hitTestable());
        await tester.pumpAndSettle();

        // the offline puzzles tile shows the default value
        final tileFinder = find.widgetWithText(SettingsListTile, 'Offline puzzles');
        expect(tileFinder, findsOneWidget);
        expect(tester.widget<SettingsListTile>(tileFinder).settingsValue, '100');

        // open the choice picker and select a larger value
        await tester.tap(tileFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('200').last);
        await tester.pumpAndSettle();

        // the tile reflects the new value
        expect(tester.widget<SettingsListTile>(tileFinder).settingsValue, '200');

        // the change triggered the offline queue fill
        expect(nbSelectReq, greaterThan(0));
      },
    );

    testWidgets(
      'Offline puzzles setting is hidden for anonymous players',
      variant: kPlatformVariant,
      (tester) async {
        final batchStorage = MockPuzzleBatchStorage();
        final historyStorage = MockPuzzleStorage();

        final app = await makeTestProviderScopeApp(
          tester,
          home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle.puzzle.id),
          overrides: {
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => batchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
          },
          // No authUser: an anonymous player must not see the setting, because
          // the larger offline queue is a logged-in-only feature.
        );

        when(() => historyStorage.fetch(puzzleId: puzzle.puzzle.id))
            .thenAnswer((_) async => puzzle);
        when(
          () => batchStorage.fetch(
            userId: any(named: 'userId'),
            angle: any(named: 'angle'),
          ),
        ).thenAnswer((_) async => PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle])));

        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 200));

        // open settings
        // The pinned app bar buttons are drawn a frame later.
        await tester.pump();
        await tester.tap(find.byIcon(Icons.settings).hitTestable());
        await tester.pumpAndSettle();

        // the offline puzzles tile is not shown for an anonymous player
        expect(find.widgetWithText(SettingsListTile, 'Offline puzzles'), findsNothing);
      },
    );

    testWidgets('Offline puzzles setting is hidden for non-mix angles', variant: kPlatformVariant, (
      tester,
    ) async {
      // Enter through the puzzle-stream path (no puzzleId) so the loaded context
      // keeps the requested angle; loading a puzzle by id always tags the
      // context as mix. The configurable queue is limited to mix, so the tile
      // must not show for a theme angle, even for a logged-in user.
      final batchStorage = MockPuzzleBatchStorage();
      final historyStorage = MockPuzzleStorage();

      // stored queue already covers the non-mix cap, so nextPuzzle needs no fetch
      final fullQueue = PuzzleBatch(
        solved: IList(const []),
        unsolved: IList([for (var i = 0; i < kFixedOfflineQueueLength; i++) puzzle]),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.fork),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => batchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
        },
        authUser: fakeAuthUser,
      );

      when(
        () => batchStorage.fetch(
          userId: any(named: 'userId'),
          angle: any(named: 'angle'),
        ),
      ).thenAnswer((_) async => fullQueue);

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      // The pinned app bar buttons are drawn a frame later.
      await tester.pump();
      await tester.tap(find.byIcon(Icons.settings).hitTestable());
      await tester.pumpAndSettle();

      expect(find.widgetWithText(SettingsListTile, 'Offline puzzles'), findsNothing);
    });

    testWidgets('Loads next puzzle when no puzzleId is passed', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.mix),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      expect(find.byType(Shogiboard), findsNothing);
      expect(find.text('Your turn'), findsNothing);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('solves a puzzle and loads the next one', variant: kPlatformVariant, (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // before the first move is played, puzzle is not interactable
      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      final boardRect = tester.getRect(find.byType(Shogiboard));
      await tester.tapAt(squareOffset(Square.parse('7c')!, boardRect, orientation: Side.sente));
      await tester.pump();
      expect(getBoardSelectedSquare(tester), isNull);

      // wait for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      // in play mode we don't see the continue button
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsNothing);
      // in play mode we see the solution button
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);

      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      expect(
        boardHasPiece(tester, Square.parse('5a')!, const Piece(side: .gote, role: .king)),
        isTrue,
      );

      await playMove(tester, '7c', '5c');

      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      expect(find.text('Best move!'), findsOneWidget);

      // wait for line reply and move animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        boardHasPiece(tester, Square.parse('5b')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      await playDrop(tester, .sente, .silver, '4b');

      expect(
        boardHasPiece(tester, Square.parse('4b')!, const Piece(side: .sente, role: .silver)),
        isTrue,
      );
      expect(find.text('Success!'), findsOneWidget);

      // wait for move animation
      await tester.pumpAndSettle();

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);

      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsNothing);

      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

      // await for new puzzle load
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Success!'), findsNothing);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('plays a premove once the opponent has replied', variant: kPlatformVariant, (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);
      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load and the first move to be played
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1500));

      await playMove(tester, '7c', '5c');
      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      // premove the mating drop while waiting for the opponent's reply
      await playDrop(tester, .sente, .silver, '4b');
      expect(boardHasPremove(tester, MoveOrDrop.parse('S*4b')!), isTrue);

      // the opponent blocks the check with a pawn and the premove is played right away
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(boardHasPremove(tester, MoveOrDrop.parse('S*4b')!), isFalse);
      expect(
        boardHasPiece(tester, Square.parse('4b')!, const Piece(side: .sente, role: .silver)),
        isTrue,
      );
      expect(
        boardHasPiece(tester, Square.parse('5b')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );
      expect(find.text('Success!'), findsOneWidget);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    testWidgets('clears the premove when a wrong move is taken back', variant: kPlatformVariant, (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);
      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load and the first move to be played
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1500));

      await playMove(tester, '7c', '6c');
      expect(find.text("That's not the move!"), findsOneWidget);

      expect(find.image(const AssetImage('assets/images/board-glyphs/fail.webp')), findsOneWidget);

      // premove before the wrong move is taken back
      await playMove(tester, '6c', '6b');
      expect(boardHasPremove(tester, MoveOrDrop.parse('6c6b')!), isTrue);

      // the wrong move is taken back: the position is not a continuation, so the premove is
      // dropped instead of being played
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      expect(
        boardHasPiece(tester, Square.parse('6b')!, const Piece(side: .sente, role: .dragon)),
        isFalse,
      );
      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).controller.premove, isNull);
      expect(find.image(const AssetImage('assets/images/board-glyphs/fail.webp')), findsNothing);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    testWidgets('can be left right after a wrong move', (tester) async {
      // Not those of the other tests, which count the calls.
      final batchStorage = MockPuzzleBatchStorage();
      final historyStorage = MockPuzzleStorage();
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => historyStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return batchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
        },
      );

      Future<void> saveDBReq() => batchStorage.save(
        userId: null,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => batchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);
      when(() => historyStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load and the first move to be played
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1500));

      await playMove(tester, '7c', '6c');
      expect(find.text("That's not the move!"), findsOneWidget);

      // leave before the wrong move is taken back
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacement(
            PageRouteBuilder<void>(
              transitionDuration: Duration.zero,
              pageBuilder: (_, _, _) => const SizedBox(),
            ),
          );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.byType(PuzzleScreen), findsNothing);
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
    });

    testWidgets('fails a puzzle', variant: kPlatformVariant, (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // await for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      await playMove(tester, '7c', '6c');

      expect(find.text("That's not the move!"), findsOneWidget);

      // wait for move cancel and animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // can still play the puzzle
      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      await playMove(tester, '7c', '5c');

      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      expect(find.text('Best move!'), findsOneWidget);

      // wait for line reply and move animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      await playDrop(tester, .sente, .silver, '4b');

      expect(
        boardHasPiece(tester, Square.parse('4b')!, const Piece(side: .sente, role: .silver)),
        isTrue,
      );
      expect(find.text('Puzzle complete!'), findsOneWidget);
      final expectedPlayedXTimes =
          'Played ${puzzle2.puzzle.plays.toString().localizeNumbers()} times.';
      expect(find.text('Rating: ${puzzle2.puzzle.rating}. $expectedPlayedXTimes'), findsOneWidget);

      // wait for move animation
      await tester.pumpAndSettle();

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    testWidgets('shows the source of a solved puzzle and takes a vote', (tester) async {
      // Not those of the other tests, which count the calls.
      final batchStorage = MockPuzzleBatchStorage();
      final historyStorage = MockPuzzleStorage();
      final votes = <Map<String, String>>[];
      final mockClient = MockClient((request) {
        switch (request.url.path) {
          case '/training/mobile/mix':
            return mockResponse(batchOf1, 200);
          case '/training/mobile-solve':
            return mockResponse('[{"id":"6Sz3s","win":true,"ratingDiff":7}]', 200);
          case '/training/6Sz3s/vote':
            votes.add(request.bodyFields);
            return votes.length == 1 ? mockResponse('{"ok":true}', 200) : mockResponse('', 404);
          default:
            return mockResponse('', 404);
        }
      });
      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: PuzzleThemeKey.mix,
          puzzle: puzzle.copyWith.puzzle(description: 'Weekly, 1962'),
        ),
        authUser: fakeAuthUser,
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(mockClient, ref),
          ),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => batchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
        },
      );
      when(() => historyStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});
      when(
        () => batchStorage.save(
          userId: fakeAuthUser.user.id,
          angle: PuzzleThemeKey.mix,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async {});
      when(() => batchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));
      // The source could tell the solution.
      expect(find.textContaining('Kanju', findRichText: true), findsNothing);
      expect(find.byIcon(Icons.thumb_up_outlined), findsNothing);

      await playDrop(tester, .gote, .gold, '5h', orientation: .gote);
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Success!'), findsOneWidget);
      expect(find.textContaining('Source: Kanju', findRichText: true), findsOneWidget);
      expect(find.text('Weekly, 1962'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.thumb_up_outlined));
      await tester.pump(const Duration(milliseconds: 100));
      expect(votes, [
        {'vote': 'true'},
      ]);
      expect(find.byIcon(Icons.thumb_up), findsOneWidget);

      // The server refuses the second one: the first stays.
      await tester.tap(find.byIcon(Icons.thumb_down_outlined));
      await tester.pump(const Duration(milliseconds: 100));
      expect(votes, hasLength(2));
      expect(find.byIcon(Icons.thumb_up), findsOneWidget);
      expect(find.text('Could not send the vote'), findsOneWidget);
    });

    testWidgets('view solution', variant: kPlatformVariant, (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // await for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      // Help button should still be disabled
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      expect(
        tester
            .firstWidget<BottomBarButton>(
              find.ancestor(
                of: find.byIcon(Icons.flag_outlined),
                matching: find.byType(BottomBarButton),
              ),
            )
            .enabled,
        isFalse,
      );

      // wait for the solution button to be enabled
      await tester.pump(const Duration(seconds: 4));

      await tester.tap(find.byIcon(Icons.flag_outlined));

      // wait for solution replay animation to finish
      await tester.pump(const Duration(seconds: 1));

      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      expect(
        boardHasPiece(tester, Square.parse('5a')!, const Piece(side: .gote, role: .king)),
        isTrue,
      );
      expect(find.text('Puzzle complete!'), findsOneWidget);
      expect(find.image(const AssetImage('assets/images/board-glyphs/good.webp')), findsOneWidget);

      final nextMoveBtnEnabled = find.byWidgetPredicate(
        (widget) =>
            widget is BottomBarButton &&
            widget.icon == CupertinoIcons.chevron_forward &&
            widget.enabled,
      );
      expect(nextMoveBtnEnabled, findsOneWidget);

      // advance to next move of solution
      await tester.tap(nextMoveBtnEnabled);
      await tester.pump();
      expect(find.image(const AssetImage('assets/images/board-glyphs/good.webp')), findsNothing);

      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    for (final isRatedPreference in [true, false]) {
      testWidgets(
        'puzzle rating is saved correctly, (isRatedPreference: $isRatedPreference)',
        variant: kPlatformVariant,
        (WidgetTester tester) async {
          final mockClient = MockClient((request) {
            if (request.url.path == '/training/mobile/mix') {
              return mockResponse(batchOf1, 200);
            }
            return mockResponse('', 404);
          });

          final app = await makeTestProviderScopeApp(
            tester,
            home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
            overrides: {
              lichessClientProvider: lichessClientProvider.overrideWith((ref) {
                return LichessClient(mockClient, ref);
              }),
              puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
                (ref) => mockBatchStorage,
              ),
              puzzleStorageProvider: puzzleStorageProvider.overrideWith(
                (ref) => mockHistoryStorage,
              ),
              puzzlePreferencesProvider: puzzlePreferencesProvider.overrideWith(
                () => MockPuzzlePreferences(isRatedPreference),
              ),
            },
            authUser: fakeAuthUser,
          );

          Future<void> saveDBReq() => mockBatchStorage.save(
            userId: fakeAuthUser.user.id,
            angle: PuzzleThemeKey.mix,
            data: captureAny(named: 'data'),
          );
          when(saveDBReq).thenAnswer((_) async {});
          when(
            () => mockBatchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix),
          ).thenAnswer((_) async => batch);

          when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle')))
              .thenAnswer((_) async {});

          await tester.pumpWidget(app);

          // wait for the puzzle to load
          await tester.pump(const Duration(milliseconds: 200));

          // wait for first move to be played and view solution button to appear
          await tester.pump(const Duration(seconds: 5));

          // view solution
          expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
          await tester.tap(find.byIcon(Icons.flag_outlined));

          // wait for solution replay animation to finish
          await tester.pump(const Duration(seconds: 1));

          // check puzzle was saved as isRatedPreference
          final captured = verify(saveDBReq).captured.map((e) => e as PuzzleBatch).toList();
          expect(captured.length, 2);
          expect(captured[0].solved, [
            PuzzleSolution(id: puzzle2.puzzle.id, win: false, rated: isRatedPreference),
          ]);
          expect(captured[1].solved.length, 0);
        },
      );
    }

    testWidgets('a replayed puzzle shows its new result in the session, not the old rating diff', (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
        defaultPreferences: {
          // the puzzle was already solved in this session, as a rated attempt
          'puzzle_session.${fakeAuthUser.user.id}': jsonEncode(
            PuzzleSessionData(
              angle: PuzzleThemeKey.mix,
              attempts: IList([PuzzleAttempt(id: puzzle2.puzzle.id, win: true, ratingDiff: 8)]),
              lastUpdatedAt: DateTime.now(),
            ).toJson(),
          ),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);
      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      final session = find.byType(PuzzleSessionWidget);
      expect(find.descendant(of: session, matching: find.text('+8')), findsOneWidget);

      // wait for first move to be played, then for the solution button to be enabled
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(seconds: 4));

      // give up on the replay
      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pump(const Duration(seconds: 1));

      expect(find.descendant(of: session, matching: find.text('+8')), findsNothing);
      expect(find.descendant(of: session, matching: find.byIcon(Icons.close)), findsOneWidget);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    testWidgets('puzzle rating is saved correctly when hint is used', variant: kPlatformVariant, (
      WidgetTester tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          puzzlePreferencesProvider: puzzlePreferencesProvider.overrideWith(
            () => MockPuzzlePreferences(true),
          ),
        },
        authUser: fakeAuthUser,
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: PuzzleThemeKey.mix,
        data: captureAny(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // wait for first move to be played and hint/view solution buttons to appear
      await tester.pump(const Duration(seconds: 5));

      // check possible hint widgets before hint is set
      final customPaintWidgetsBefore = find.byType(CustomPaint).evaluate().toSet();

      // get hint and wait for it to show
      expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
      await tester.tap(find.byIcon(Icons.lightbulb_outline));
      await tester.pump(const Duration(milliseconds: 100));

      // check hint is set
      final customPaintWidgetsAfter = find.byType(CustomPaint).evaluate();
      expect(customPaintWidgetsAfter.length, customPaintWidgetsBefore.length + 1);
      final diff = customPaintWidgetsAfter.toSet().difference(customPaintWidgetsBefore);
      expect(diff.length, 1);
      expect((diff.first.widget as CustomPaint).painter.runtimeType.toString(), '_CirclePainter');

      // view solution
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.flag_outlined));

      // wait for solution replay animation to finish
      await tester.pump(const Duration(seconds: 1));

      // go to next puzzle
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);
      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // wait for first move to be played and hint/view solution buttons to appear
      await tester.pump(const Duration(seconds: 5));

      // view solution
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.flag_outlined));

      // wait for solution replay animation to finish
      await tester.pump(const Duration(seconds: 1));

      // check first puzzle was unrated due to hint
      // and following puzzles are still rated when not using the hint
      final captured = verify(saveDBReq).captured.map((e) => e as PuzzleBatch).toList();
      expect(captured.length, 4);
      expect(captured[0].solved, [PuzzleSolution(id: puzzle2.puzzle.id, win: false, rated: false)]);
      expect(captured[1].solved.length, 0);
      expect(captured[2].solved, [PuzzleSolution(id: puzzle.puzzle.id, win: false, rated: true)]);
      expect(captured[3].solved.length, 0);
    });
  });

  testWidgets('Open as casual to not send the result', variant: kPlatformVariant, (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) {
      if (request.url.path == '/training/mobile/mix') {
        return mockResponse(emptyBatch, 200);
      }
      return mockResponse('', 404);
    });

    final app = await makeTestProviderScopeApp(
      tester,
      home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id, openCasual: true),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith((ref) {
          return LichessClient(mockClient, ref);
        }),
        puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
          (ref) => mockBatchStorage,
        ),
        puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
      },
      authUser: fakeAuthUser,
    );

    Future<void> saveDBReq() => mockBatchStorage.save(
      userId: fakeAuthUser.user.id,
      angle: PuzzleThemeKey.mix,
      data: captureAny(named: 'data'),
    );
    when(saveDBReq).thenAnswer((_) async {});
    when(() => mockBatchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix))
        .thenAnswer((_) async => batch);

    when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

    await tester.pumpWidget(app);

    // wait for the puzzle to load
    await tester.pump(const Duration(milliseconds: 200));

    // open settings
    // The pinned app bar buttons are drawn a frame later.
    await tester.pump();
    await tester.tap(find.byIcon(Icons.settings).hitTestable());
    await tester.pumpAndSettle();

    // see the disabled rating switch
    expect(find.widgetWithText(SwitchSettingTile, 'Rated'), findsOneWidget);
    expect(
      tester.widget<SwitchSettingTile>(find.widgetWithText(SwitchSettingTile, 'Rated')).value,
      isFalse,
    );
    // the switch is disabled
    expect(
      tester.widget<SwitchSettingTile>(find.widgetWithText(SwitchSettingTile, 'Rated')).onChanged,
      null,
    );

    // close the settings sheet
    await tester.tap(
      find
          .byIcon(
            debugDefaultTargetPlatformOverride == TargetPlatform.iOS
                ? Icons.close_rounded
                : Icons.close,
          )
          .hitTestable(),
    );

    // wait for first move to be played and view solution button to appear
    await tester.pump(const Duration(seconds: 5));

    // view solution
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.flag_outlined));

    // wait for solution replay animation to finish
    await tester.pump(const Duration(seconds: 1));

    // check puzzle was not added to the solved list
    final captured = verify(saveDBReq).captured.map((e) => e as PuzzleBatch).toList();
    expect(captured.length, 1);
    expect(captured[0].solved.length, 0);
  });
  testWidgets(
    'can navigate backward and forward through history during play',
    variant: kPlatformVariant,
    (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: puzzle2.puzzle.id),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // wait for previous opponent's move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      bool isPrevEnabled() {
        return tester
                .widget<BottomBarButton>(
                  find.widgetWithIcon(BottomBarButton, CupertinoIcons.chevron_back),
                )
                .onTap !=
            null;
      }

      bool isNextEnabled() {
        return tester
                .widget<BottomBarButton>(
                  find.widgetWithIcon(BottomBarButton, CupertinoIcons.chevron_forward),
                )
                .onTap !=
            null;
      }

      expect(isNextEnabled(), isFalse);

      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();

      expect(isPrevEnabled(), isFalse);
      expect(isNextEnabled(), isTrue);
      await tester.tap(find.byIcon(CupertinoIcons.chevron_forward));
      await tester.pump();

      // user plays the first correct move
      await playMove(tester, '7c', '5c');

      // wait for computer reply and move animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // computer blocked the check with a pawn
      expect(
        boardHasPiece(tester, Square.parse('5b')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      expect(isPrevEnabled(), isTrue);

      // tap "Previous" once to undo the computer's reply
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();

      // verify we see our own move (dragon on 5c)
      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      // tap "Previous" again to undo our first move
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();

      // verify we are back at the start (dragon on 7c)
      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      // check that the user can not play a different move in the starting position
      await playMove(tester, '7c', '7d');
      // check that the dragon stayed on 7c
      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      // check that the "Next" button is now enabled
      expect(isNextEnabled(), isTrue);

      // tap "Next" twice to return to the active game node
      await tester.tap(find.byIcon(CupertinoIcons.chevron_forward));
      await tester.pump();
      await tester.tap(find.byIcon(CupertinoIcons.chevron_forward));
      await tester.pump();

      // verify we are back to the current state (pawn of the computer on 5b)
      expect(
        boardHasPiece(tester, Square.parse('5b')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );
    },
  );

  group('Puzzle Replay', () {
    testWidgets('Loads a replay puzzle', variant: kPlatformVariant, (tester) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: PuzzleThemeKey.mix,
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.mix, replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('Shows error when no puzzles to replay', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.mix, replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return null;
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      // wait for the provider to resolve
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('No more puzzles to replay.'), findsOneWidget);
    });

    testWidgets('Solves replay puzzle and loads the next one', variant: kPlatformVariant, (
      tester,
    ) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: PuzzleThemeKey.mix,
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/6Sz3s') {
          return mockResponse(makePuzzleBatchJson([puzzle]), 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.mix, replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // wait for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      await playMove(tester, '7c', '5c');

      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      expect(find.text('Best move!'), findsOneWidget);

      // wait for line reply and move animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        boardHasPiece(tester, Square.parse('5b')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      await playDrop(tester, .sente, .silver, '4b');

      expect(
        boardHasPiece(tester, Square.parse('4b')!, const Piece(side: .sente, role: .silver)),
        isTrue,
      );
      expect(find.text('Success!'), findsOneWidget);

      // wait for move animation
      await tester.pumpAndSettle();

      // continue button should appear to load next replay puzzle
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

      // await for new puzzle load
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Success!'), findsNothing);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('Continue button disabled when replay is exhausted', variant: kPlatformVariant, (
      tester,
    ) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: PuzzleThemeKey.mix,
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const []),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.mix, replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // wait for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      // solve the puzzle
      await playMove(tester, '7c', '5c');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await playDrop(tester, .sente, .silver, '4b');

      expect(find.text('Success!'), findsOneWidget);
      await tester.pumpAndSettle();

      // continue button should be present but disabled since no more replay puzzles
      final continueBtn = find.byWidgetPredicate(
        (widget) =>
            widget is BottomBarButton &&
            widget.icon == CupertinoIcons.play_arrow_solid &&
            !widget.enabled,
      );
      expect(continueBtn, findsOneWidget);
    });

    testWidgets('Fails a replay puzzle and can continue', variant: kPlatformVariant, (
      tester,
    ) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: PuzzleThemeKey.mix,
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/6Sz3s') {
          return mockResponse(makePuzzleBatchJson([puzzle]), 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.mix, replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: PuzzleThemeKey.mix,
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: fakeAuthUser.user.id, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // wait for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      // play a wrong move
      await playMove(tester, '7c', '6c');

      expect(find.text("That's not the move!"), findsOneWidget);

      // wait for move cancel and animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // solve the puzzle correctly
      await playMove(tester, '7c', '5c');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await playDrop(tester, .sente, .silver, '4b');

      expect(find.text('Puzzle complete!'), findsOneWidget);
      await tester.pumpAndSettle();

      // continue button should be enabled to load next replay puzzle
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));
      await tester.pump(const Duration(milliseconds: 500));

      // next puzzle loaded
      expect(find.text('Puzzle complete!'), findsNothing);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('Settings hide difficulty and rated in replay mode', variant: kPlatformVariant, (
      tester,
    ) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: PuzzleThemeKey.mix,
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleThemeKey.mix, replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // open settings
      // The pinned app bar buttons are drawn a frame later.
      await tester.pump();
      await tester.tap(find.byIcon(Icons.settings).hitTestable());
      await tester.pumpAndSettle();

      // the difficulty selector should not be visible in replay mode
      expect(find.text('Difficulty'), findsNothing);

      // the rated switch should not be visible in replay mode
      expect(find.widgetWithText(SwitchSettingTile, 'Rated'), findsNothing);
    });
  });
}

final batchOf1 = makePuzzleBatchJson([makePuzzle(const PuzzleId('20yWT'))]);

const emptyBatch = '''
{"puzzles":[]}
''';
