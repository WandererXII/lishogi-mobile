import 'dart:convert';
import 'dart:io';
import 'dart:math' show max;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_tab_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/puzzle/example_data.dart';
import '../../model/puzzle/mock_server_responses.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  /// Shows the tab with [saved] puzzles in the storage, and returns the requests it makes.
  Future<List<Uri>> openTab(
    WidgetTester tester, {
    Map<PuzzleThemeKey, PuzzleBatch> saved = const {},
    bool isOnline = true,
    bool isServerDown = false,
    AuthUser? authUser,
    Size size = const Size(412, 915),
  }) async {
    final requests = <Uri>[];
    final client = MockClient((request) {
      if (!isOnline) throw const SocketException('No network');
      requests.add(request.url);
      if (isServerDown) return mockResponse('', 500);
      return switch (request.url.path) {
        '/api/puzzle/daily' => mockResponse(mockDailyPuzzleResponse, 200),
        '/training/mobile-solve' => mockResponse('[]', 200),
        '/training/themes' => mockResponse(_themesResponse, 200),
        '/training/mobile/mix' || '/training/mobile/fork' => mockResponse(_batchResponse(50), 200),
        _ => mockResponse('', 404),
      };
    });
    final db = await openAppDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
    for (final MapEntry(key: angle, value: data) in saved.entries) {
      await db.insert('puzzle_batchs', {
        'userId': authUser?.user.id.value ?? '**anon**',
        'angle': angle.name,
        'data': jsonEncode(data.toJson()),
        'lastModified': '2021-01-01T00:00:00Z',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleTabScreen(),
      surfaceSize: size,
      authUser: authUser,
      overrides: {
        databaseProvider: databaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => client),
        ),
        isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(isOnline),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    return requests;
  }

  final queue = makePuzzleBatch(unsolved: const [PuzzleId('one'), PuzzleId('two')]);

  /// The card of a theme or of a tool, once scrolled into view.
  Future<Finder> findCard(WidgetTester tester, String title) async {
    final card = find.widgetWithText(InkWell, title);
    await tester.scrollUntilVisible(card, 200);
    await tester.pumpAndSettle();
    return card;
  }

  bool isEnabled(WidgetTester tester, Finder card) => tester.widget<InkWell>(card).onTap != null;

  for (final isOnline in [true, false]) {
    testWidgets('meets accessibility guidelines ${isOnline ? 'online' : 'offline'}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openTab(tester, saved: {.mix: queue}, isOnline: isOnline, authUser: fakeAuthUser);

      await meetsTapTargetGuideline(tester);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Without a network, some cards are dimmed since they are disabled.
      if (isOnline) await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('shows the puzzles, that of the day and the themes', (tester) async {
    await openTab(tester);

    expect(find.text('Puzzles'), findsOneWidget);
    expect(find.text('Solve puzzles'), findsOneWidget);
    expect(find.text('All themes'), findsOneWidget);
    expect(find.text('Healthy mix'), findsNothing);
    // They were downloaded when the tab was opened for the first time.
    expect(find.text('50 puzzles downloaded'), findsOneWidget);
    expect(find.widgetWithText(DailyPuzzleTile, 'Puzzle of the day'), findsOneWidget);
    expect(find.text('Puzzle themes'), findsOneWidget);
    // Only a signed in user has them.
    expect(find.text('Puzzle dashboard'), findsNothing);
    expect(find.text('Puzzle history'), findsNothing);

    final fork = await findCard(tester, 'Fork');
    expect(find.descendant(of: fork, matching: find.text('1,234')), findsOneWidget);
    expect(isEnabled(tester, fork), isTrue);
    await findCard(tester, 'Mate in 1');
    await tester.scrollUntilVisible(find.widgetWithText(ListTile, 'Settings'), 200);
  });

  testWidgets('the puzzle of the day opens', (tester) async {
    await openTab(tester);
    await tester.tap(find.byType(DailyPuzzleTile));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PuzzleScreen), findsOneWidget);
    expect(find.text('Your turn'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('shows the progress of a signed in user', (tester) async {
    await openTab(tester, authUser: fakeAuthUser);
    expect(isEnabled(tester, find.widgetWithText(InkWell, 'Puzzle dashboard')), isTrue);
    expect(isEnabled(tester, find.widgetWithText(InkWell, 'Puzzle history')), isTrue);
  });

  testWidgets('without a network, only the saved puzzles can be opened', (tester) async {
    await openTab(
      tester,
      isOnline: false,
      authUser: fakeAuthUser,
      saved: {
        .mix: queue,
        .fork: makePuzzleBatch(unsolved: const [PuzzleId('a'), PuzzleId('b'), PuzzleId('c')]),
      },
    );

    expect(find.text('2 puzzles downloaded'), findsOneWidget);
    expect(find.text('Ready to play offline'), findsOneWidget);
    expect(find.byIcon(Icons.download), findsNothing);
    expect(find.text('Puzzle of the day'), findsNothing);
    expect(isEnabled(tester, find.widgetWithText(InkWell, 'Puzzle dashboard')), isFalse);
    expect(isEnabled(tester, find.widgetWithText(InkWell, 'Puzzle history')), isFalse);

    // From the mix of all themes.
    final endgame = await findCard(tester, 'Endgame');
    expect(isEnabled(tester, endgame), isTrue);
    expect(find.descendant(of: endgame, matching: find.text('2')), findsOneWidget);
    expect(isEnabled(tester, await findCard(tester, 'Pin')), isFalse);
    final fork = await findCard(tester, 'Fork');
    expect(find.descendant(of: fork, matching: find.text('3')), findsOneWidget);
    await tester.tap(fork);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PuzzleScreen), findsOneWidget);
    expect(find.text('Your turn'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('says how to get puzzles when there is none and no network', (tester) async {
    await openTab(tester, isOnline: false);

    final card = find.widgetWithText(InkWell, 'Solve puzzles');
    expect(isEnabled(tester, card), isFalse);
    expect(
      find.descendant(of: card, matching: find.text('No more puzzles. Go online to get more.')),
      findsOneWidget,
    );
    expect(find.textContaining('downloaded'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(isEnabled(tester, await findCard(tester, 'Fork')), isFalse);
  });

  testWidgets('says when a download fails, and lets the user try again', (tester) async {
    await openTab(tester, saved: {.mix: queue}, isServerDown: true);
    expect(find.text('2 puzzles downloaded'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.download));
    await tester.pumpAndSettle();
    await tester.tap(find.text('100'));
    await tester.pumpAndSettle();

    expect(find.text('2 puzzles downloaded'), findsOneWidget);
    expect(find.text('The download failed. Try again.'), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);
  });

  testWidgets('sends what was solved offline once online', (tester) async {
    final requests = await openTab(
      tester,
      authUser: fakeAuthUser,
      saved: {
        .mix: queue,
        .fork: makePuzzleBatch(
          unsolved: const [PuzzleId('a')],
          solved: const [PuzzleSolution(id: PuzzleId('b'), win: true, rated: true)],
        ),
      },
    );
    expect(requests.map((uri) => uri.path), contains('/training/mobile-solve'));
  });

  testWidgets('a theme only downloads its puzzles once opened', (tester) async {
    // Each saved theme used to ask for its puzzles as soon as it was shown, and the server answered
    // 429.
    final requests = await openTab(
      tester,
      authUser: fakeAuthUser,
      saved: {
        .mix: queue,
        .fork: makePuzzleBatch(unsolved: const []),
        .pin: makePuzzleBatch(unsolved: const [PuzzleId('pin')]),
      },
    );
    Iterable<String> batchPaths() =>
        requests.map((uri) => uri.path).where((path) => path.startsWith('/training/mobile/'));

    final fork = await findCard(tester, 'Fork');
    expect(batchPaths(), isEmpty);

    await tester.tap(fork);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byType(PuzzleScreen), findsOneWidget);
    expect(batchPaths().where((path) => path.endsWith('/fork')), hasLength(1));
  });

  for (final (name, size, textScale) in [
    ('a small phone with large text', const Size(360, 640), 1.3),
    ('a phone with very large text', const Size(412, 915), 2.0),
    ('a phone in landscape', const Size(800, 360), 1.0),
    ('a tablet', const Size(800, 1280), 1.0),
    ('a tablet in landscape', const Size(1280, 800), 1.3),
  ]) {
    testWidgets('fits on $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openTab(tester, authUser: fakeAuthUser, size: size);
      expect(tester.takeException(), isNull);

      // Every card is built on the way, and an overflow is an exception.
      await tester.scrollUntilVisible(
        find.widgetWithText(ListTile, 'Settings'),
        200,
        maxScrolls: 100,
      );
      expect(tester.takeException(), isNull);
      // On a wide screen, the content stays in the middle.
      final settings = tester.getRect(find.widgetWithText(ListTile, 'Settings'));
      expect(settings.width, lessThanOrEqualTo(960.0));
      expect(settings.center.dx, moreOrLessEquals(size.width / 2, epsilon: 1.0));
    });
  }

  testWidgets('downloading more puzzles does not start a concurrent queue sync', (
    WidgetTester tester,
  ) async {
    // Regression test: the puzzle tab watches [nextPuzzleProvider]. If that provider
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
        return await mockResponse(_batchResponse(50, nextPuzzleNumber += 50), 200);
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

    await tester.tap(find.byIcon(Icons.download));
    await tester.pumpAndSettle();
    await tester.tap(find.text('200'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.text('Downloading puzzles…'), findsOneWidget);
    expect(find.text('50 / 200'), findsOneWidget);
    // Nothing is animated between two requests, so there is nothing to settle.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('200 puzzles downloaded'), findsOneWidget);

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

/// A batch of [count] puzzles with ids of their own, numbered from [first].
String _batchResponse(int count, [int first = 0]) =>
    makePuzzleBatchJson([for (var i = first; i < first + count; i++) makePuzzle(PuzzleId('p$i'))]);

/// The response of `/training/themes`.
final _themesResponse = jsonEncode({
  'themes': {
    'Motifs': [
      {'key': 'fork', 'name': 'Fork', 'desc': 'A move that attacks two pieces.', 'count': 1234},
    ],
  },
});
