import 'dart:convert';
import 'dart:math' show max;

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_tab_screen.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:lichess_mobile/src/widgets/swipe_actions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shogiground/shogiground.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/puzzle/example_data.dart';
import '../../model/puzzle/mock_server_responses.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final mockClient = MockClient((request) {
  if (request.url.path == '/api/puzzle/daily') {
    return mockResponse(mockDailyPuzzleResponse, 200);
  }
  return mockResponse('', 404);
});

class MockPuzzleBatchStorage() extends Mock implements PuzzleBatchStorage;

void main() {
  setUpAll(() {
    registerFallbackValue(PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle])));
  });

  final mockBatchStorage = MockPuzzleBatchStorage();

  testWidgets('meets accessibility guidelines', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
        .thenAnswer((_) async => batch);
    when(() => mockBatchStorage.fetchAllAngles(userId: null))
        .thenAnswer((_) async => IList(const []));

    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleTabScreen(),
      overrides: {
        puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
          (ref) => mockBatchStorage,
        ),
      },
    );

    await tester.pumpWidget(app);

    // wait for connectivity and storage
    await tester.pump(const Duration(milliseconds: 100));

    // wait for the puzzles to load
    await tester.pump(const Duration(milliseconds: 100));

    await meetsTapTargetGuideline(tester);

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await expectLater(tester, meetsGuideline(textContrastGuideline));

    handle.dispose();
  });

  testWidgets('shows puzzle menu', (WidgetTester tester) async {
    when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
        .thenAnswer((_) async => batch);
    when(() => mockBatchStorage.fetchAllAngles(userId: null))
        .thenAnswer((_) async => IList(const []));
    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleTabScreen(),
      overrides: {
        puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
          (ref) => mockBatchStorage,
        ),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(() => mockClient);
        }),
      },
    );

    await tester.pumpWidget(app);

    // wait for connectivity and storage
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Puzzle themes'), findsOneWidget);
    expect(find.text('Tsume Storm'), findsOneWidget);
  });

  testWidgets('shows puzzle menu even if saved batches cannot be loaded', (
    WidgetTester tester,
  ) async {
    when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
        .thenAnswer((_) async => batch);
    when(() => mockBatchStorage.fetchAllAngles(userId: null))
        .thenThrow(const FormatException('cannot fetch puzzles'));
    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleTabScreen(),
      overrides: {
        puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
          (ref) => mockBatchStorage,
        ),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(() => mockClient);
        }),
      },
    );

    await tester.pumpWidget(app);

    // wait for connectivity and storage
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Puzzle themes'), findsOneWidget);
    expect(find.text('Tsume Storm'), findsOneWidget);

    // the user is warned once with a snackbar
    expect(find.widgetWithText(SnackBar, 'Could not load the puzzles.'), findsOneWidget);
  });

  testWidgets('shows daily puzzle', (WidgetTester tester) async {
    when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
        .thenAnswer((_) async => batch);
    when(() => mockBatchStorage.fetchAllAngles(userId: null))
        .thenAnswer((_) async => IList(const []));
    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleTabScreen(),
      overrides: {
        puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
          (ref) => mockBatchStorage,
        ),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(() => mockClient);
        }),
      },
    );

    await tester.pumpWidget(app);

    // wait for connectivity and storage
    await tester.pump(const Duration(milliseconds: 100));

    // wait for the puzzles to load
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(DailyPuzzle), findsOneWidget);
    expect(find.widgetWithText(DailyPuzzle, 'Puzzle of the day'), findsOneWidget);
    expect(find.widgetWithText(DailyPuzzle, 'Played 23,890 times'), findsOneWidget);
    expect(find.widgetWithText(DailyPuzzle, 'Sente to play'), findsOneWidget);
  });

  group('tactical training preview', () {
    testWidgets('shows first puzzle from unsolved batch', (WidgetTester tester) async {
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);
      when(() => mockBatchStorage.fetchAllAngles(userId: null))
          .thenAnswer((_) async => IList(const []));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );

      await tester.pumpWidget(app);

      // wait for connectivity and storage
      await tester.pump(const Duration(milliseconds: 100));

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(PuzzleAnglePreview), findsOneWidget);
      expect(find.widgetWithText(PuzzleAnglePreview, 'Healthy mix'), findsOneWidget);
      final shogiboard =
          find
                  .descendant(
                    of: find.byType(PuzzleAnglePreview),
                    matching: find.byType(StaticShogiboard),
                  )
                  .evaluate()
                  .first
                  .widget
              as StaticShogiboard;

      expect(shogiboard.sfen, puzzle.puzzle.initialSfen);
    });

    testWidgets('shows saved puzzle batches', (WidgetTester tester) async {
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => batch);
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.strikingPawn))
          .thenAnswer((_) async => batch);
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.fork))
          .thenAnswer((_) async => batch);
      when(() => mockBatchStorage.fetchAllAngles(userId: null))
          .thenAnswer((_) async => IList(const [PuzzleThemeKey.strikingPawn, PuzzleThemeKey.fork]));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );

      await tester.pumpWidget(app);

      // wait for connectivity and storage
      await tester.pump(const Duration(milliseconds: 100));

      // wait for the puzzles to load
      await tester.pump(const Duration(milliseconds: 100));

      await tester.scrollUntilVisible(find.widgetWithText(PuzzleAnglePreview, 'Fork'), 200);
      expect(find.byType(PuzzleAnglePreview), findsNWidgets(3));
      expect(find.widgetWithText(PuzzleAnglePreview, 'Healthy mix'), findsOneWidget);
      expect(find.widgetWithText(PuzzleAnglePreview, 'Striking pawn'), findsOneWidget);
      expect(find.widgetWithText(PuzzleAnglePreview, 'Fork'), findsOneWidget);
    });

    testWidgets('shows the number of remaining puzzles when offline', (WidgetTester tester) async {
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => twoPuzzlesBatch);
      when(() => mockBatchStorage.fetchNbUnsolved(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => twoPuzzlesBatch.unsolved.length);
      when(() => mockBatchStorage.fetchAllAngles(userId: null))
          .thenAnswer((_) async => IList(const []));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
          isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(false),
        },
      );

      await tester.pumpWidget(app);

      // wait for connectivity and storage
      await tester.pump(const Duration(milliseconds: 100));

      // wait for the puzzles to load
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.widgetWithText(PuzzleAnglePreview, '2'), findsOneWidget);
    });

    testWidgets('the preview of a puzzle fits next to its board with large text', (
      WidgetTester tester,
    ) async {
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => twoPuzzlesBatch);
      when(() => mockBatchStorage.fetchNbUnsolved(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => twoPuzzlesBatch.unsolved.length);
      when(() => mockBatchStorage.fetchAllAngles(userId: null))
          .thenAnswer((_) async => IList(const []));

      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        surfaceSize: const Size(360, 780),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
          isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(false),
        },
      );

      await tester.pumpWidget(app);

      // wait for connectivity and storage
      await tester.pump(const Duration(milliseconds: 100));

      // wait for the puzzles to load
      await tester.pump(const Duration(milliseconds: 100));

      // an overflow would fail the test
      expect(find.widgetWithText(PuzzleAnglePreview, '2'), findsOneWidget);
    });

    testWidgets('does not show the number of remaining puzzles when online', (
      WidgetTester tester,
    ) async {
      when(() => mockBatchStorage.fetch(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => twoPuzzlesBatch);
      when(() => mockBatchStorage.fetchNbUnsolved(userId: null, angle: PuzzleThemeKey.mix))
          .thenAnswer((_) async => twoPuzzlesBatch.unsolved.length);
      when(() => mockBatchStorage.fetchAllAngles(userId: null))
          .thenAnswer((_) async => IList(const []));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
          isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(true),
        },
      );

      await tester.pumpWidget(app);

      // wait for connectivity and storage
      await tester.pump(const Duration(milliseconds: 100));

      // wait for the puzzles to load
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(PuzzleAnglePreview), findsOneWidget);
      expect(find.widgetWithText(PuzzleAnglePreview, '2'), findsNothing);
    });

    testWidgets('delete a saved puzzle batch', (WidgetTester tester) async {
      final testDb = await openAppDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);

      for (final (angle, timestamp) in [
        (PuzzleThemeKey.mix, '2021-01-01T00:00:00Z'),
        (PuzzleThemeKey.strikingPawn, '2021-01-01T00:00:00Z'),
        (PuzzleThemeKey.fork, '2021-01-02T00:00:00Z'),
      ]) {
        await testDb.insert('puzzle_batchs', {
          'userId': '**anon**',
          'angle': angle.name,
          'data': jsonEncode(onePuzzleBatch.toJson()),
          'lastModified': timestamp,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
          databaseProvider: databaseProvider.overrideWith((ref) {
            ref.onDispose(testDb.close);
            return testDb;
          }),
        },
      );

      await tester.pumpWidget(app);

      // wait for connectivity and storage
      await tester.pump(const Duration(milliseconds: 100));

      // wait for the puzzles to load
      await tester.pump(const Duration(milliseconds: 100));

      await tester.scrollUntilVisible(
        find.widgetWithText(PuzzleAnglePreview, 'Striking pawn'),
        200,
      );

      expect(find.byType(PuzzleAnglePreview), findsNWidgets(3));

      await tester.drag(
        find.descendant(
          of: find.widgetWithText(PuzzleAnglePreview, 'Fork'),
          matching: find.byType(SwipeActions),
        ),
        const Offset(-150, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.text('Delete'));

      await tester.pumpAndSettle();

      expect(find.widgetWithText(PuzzleAnglePreview, 'Fork'), findsNothing);
    }, variant: kPlatformVariant);

    testWidgets('listing angles does not download puzzles', (WidgetTester tester) async {
      // Regression test: the previews used to read [nextPuzzleProvider], which refills the offline
      // queue as a side effect of reading it. Every saved angle whose queue was short then fired
      // its own batch request as soon as its tile was built, so opening the tab burst one request
      // per angle and the server answered 429.
      int nbBatchReq = 0;
      final client = MockClient((request) {
        if (request.url.path == '/api/puzzle/daily') {
          return mockResponse(mockDailyPuzzleResponse, 200);
        }
        if (request.url.path.startsWith('/training/mobile/')) {
          nbBatchReq++;
          return mockResponse(_batchResponse(50, () => nbBatchReq), 200);
        }
        return mockResponse('', 404);
      });

      final testDb = await openAppDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
      // every queue holds a single puzzle, far below the target length: the old preview would have
      // synced all three
      for (final angle in const <PuzzleThemeKey>[
        PuzzleThemeKey.mix,
        PuzzleThemeKey.strikingPawn,
        PuzzleThemeKey.fork,
      ]) {
        await testDb.insert('puzzle_batchs', {
          'userId': fakeAuthUser.user.id.value,
          'angle': angle.name,
          'data': jsonEncode(batch.toJson()),
          'lastModified': '2021-01-01T00:00:00Z',
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        overrides: {
          databaseProvider: databaseProvider.overrideWith((ref) {
            ref.onDispose(testDb.close);
            return testDb;
          }),
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => client);
          }),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      await tester.scrollUntilVisible(find.widgetWithText(PuzzleAnglePreview, 'Fork'), 200);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      // all three previews show their locally stored puzzle...
      expect(find.byType(PuzzleAnglePreview), findsNWidgets(3));
      // ...and nothing was downloaded to display them
      expect(nbBatchReq, isZero);
    });

    testWidgets('an angle with an empty queue only downloads once opened', (
      WidgetTester tester,
    ) async {
      int nbBatchReq = 0;
      final client = MockClient((request) {
        if (request.url.path == '/api/puzzle/daily') {
          return mockResponse(mockDailyPuzzleResponse, 200);
        }
        if (request.url.path == '/training/mobile/strikingPawn') {
          nbBatchReq++;
          return mockResponse(_batchResponse(50, () => nbBatchReq), 200);
        }
        // the rating probe made on puzzle controller build asks for nb=0
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse('{"puzzles":[]}', 200);
        }
        return mockResponse('', 404);
      });

      final testDb = await openAppDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
      for (final (angle, data) in [
        // mix keeps a puzzle, so its preview needs no fetch of its own
        (PuzzleThemeKey.mix, batch),
        (
          PuzzleThemeKey.strikingPawn,
          const PuzzleBatch(solved: IListConst([]), unsolved: IListConst([])),
        ),
      ]) {
        await testDb.insert('puzzle_batchs', {
          'userId': fakeAuthUser.user.id.value,
          'angle': angle.name,
          'data': jsonEncode(data.toJson()),
          'lastModified': '2021-01-01T00:00:00Z',
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleTabScreen(),
        overrides: {
          databaseProvider: databaseProvider.overrideWith((ref) {
            ref.onDispose(testDb.close);
            return testDb;
          }),
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => client);
          }),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      final preview = find.widgetWithText(PuzzleAnglePreview, 'Striking pawn');
      await tester.scrollUntilVisible(preview, 200);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      // an empty queue is a tappable invitation to fetch, not a dead end
      expect(find.widgetWithText(PuzzleAnglePreview, 'Tap to fetch new puzzles.'), findsOneWidget);
      expect(nbBatchReq, isZero);

      await tester.tap(preview);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(find.byType(PuzzleScreen), findsOneWidget);
      expect(nbBatchReq, equals(1), reason: 'the puzzle screen is what refills the queue');
    });
  });

  testWidgets('changing the offline puzzles setting does not start a concurrent queue sync', (
    WidgetTester tester,
  ) async {
    // Regression test: the puzzle tab stays mounted under the pushed
    // [PuzzleScreen] and keeps watching [nextPuzzleProvider]. If that provider
    // watched the offline queue length, changing the setting would rebuild it
    // and run a queue sync — a writer that saves a batch built from a snapshot
    // taken before its own request, without merging — at the very moment
    // [PuzzleQueueFiller] starts filling the queue up to the new length. The
    // two overwrite each other: puzzles are downloaded and thrown away, and
    // depending on the interleaving the fill stops early on its "the queue did
    // not grow" check, below the configured count. The fill must be the only
    // writer.
    int nbBatchReq = 0;
    int inFlight = 0;
    int maxInFlight = 0;
    int nextPuzzleNumber = 0;

    final client = MockClient((request) async {
      if (request.url.path == '/api/puzzle/daily') {
        return await mockResponse(mockDailyPuzzleResponse, 200);
      }
      if (request.url.path == '/training/mobile/mix') {
        // the rating probe made on puzzle controller build asks for nb=0
        if (request.url.queryParameters['nb'] == '0') {
          return await mockResponse('{"puzzles":[]}', 200);
        }
        nbBatchReq++;
        inFlight++;
        maxInFlight = max(maxInFlight, inFlight);
        // keep the request in flight long enough for an overlapping sync to
        // start before the response is stored
        await Future<void>.delayed(const Duration(milliseconds: 20));
        inFlight--;
        // the server caps each batch at 50 puzzles, whatever `nb` asks for
        return await mockResponse(_batchResponse(50, () => nextPuzzleNumber++), 200);
      }
      return await mockResponse('', 404);
    });

    final testDb = await openAppDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);

    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleTabScreen(),
      overrides: {
        databaseProvider: databaseProvider.overrideWith((ref) {
          ref.onDispose(testDb.close);
          return testDb;
        }),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(() => client);
        }),
      },
      // the offline puzzles setting is a logged-in-only feature
      authUser: fakeAuthUser,
    );

    await tester.pumpWidget(app);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    // the tab preview synced the queue once, up to the server cap
    expect(nbBatchReq, equals(1));

    final container = ProviderScope.containerOf(tester.element(find.byType(PuzzleTabScreen)));
    Future<int> queueLength() async {
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final data = await storage.fetch(userId: fakeAuthUser.user.id);
      return data?.unsolved.length ?? 0;
    }

    expect(await queueLength(), equals(50));

    // open the puzzle screen from the tab: the tab screen stays mounted below it
    await tester.ensureVisible(find.widgetWithText(PuzzleAnglePreview, 'Healthy mix'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PuzzleAnglePreview, 'Healthy mix'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byType(PuzzleScreen), findsOneWidget);

    // open the puzzle settings and raise the offline puzzles count
    await tester.tap(
      find.descendant(of: find.byType(PuzzleScreen), matching: find.byIcon(Icons.settings)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SettingsListTile, 'Offline puzzles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('200').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(
      maxInFlight,
      equals(1),
      reason: 'the queue fill must be the only writer: no sync may run alongside it',
    );
    // the fill reached the newly configured count: 50 -> 200 in three batches,
    // and nothing overwrote what it stored on the way.
    expect(await queueLength(), equals(200));
    expect(nbBatchReq, equals(4), reason: 'the initial sync, then three fill batches');
  });
}

/// Builds a batch response of [count] puzzles with distinct ids.
String _batchResponse(int count, int Function() nextPuzzleNumber) => makePuzzleBatchJson([
  for (int i = 0; i < count; i++) makePuzzle(PuzzleId('p${nextPuzzleNumber()}')),
]);

final twoPuzzlesBatch = PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle, puzzle2]));

final onePuzzleBatch = PuzzleBatch(
  solved: IList(const [
    PuzzleSolution(id: PuzzleId('pId'), win: true, rated: true),
    PuzzleSolution(id: PuzzleId('pId2'), win: false, rated: true),
  ]),
  unsolved: IList([makePuzzle(const PuzzleId('pId3'))]),
);
