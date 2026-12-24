import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_session.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_feedback_widget.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_session_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/puzzle/example_data.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final _onlineClient = MockClient(
  (request) => switch (request.url.path) {
    '/training/mobile/mix' => mockResponse(
      makePuzzleBatchJson([
        for (final id in ['next0', 'next1']) makePuzzle(PuzzleId(id)),
      ], userRating: 1512),
      200,
    ),
    '/training/mobile-solve' => mockResponse('[{"id":"2nNdI","win":true,"ratingDiff":7}]', 200),
    _ => mockResponse('', 404),
  },
);

final _offlineClient = MockClient((_) async => throw const SocketException('No network'));

void main() {
  /// Opens [screen] after a session of [nbAttempts] puzzles.
  Future<void> openScreen(
    WidgetTester tester, {
    required PuzzleScreen screen,
    Size size = const Size(412, 915),
    MockClient? client,
    int nbAttempts = 0,
  }) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: screen,
      surfaceSize: size,
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => client ?? _onlineClient),
        ),
        if (client == _offlineClient)
          isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(false),
      },
      defaultPreferences: {
        'puzzle_session.${fakeAuthUser.user.id}': jsonEncode(
          PuzzleSessionData(
            angle: PuzzleThemeKey.mix,
            attempts: IList([
              for (var i = 0; i < nbAttempts; i++)
                PuzzleAttempt(id: PuzzleId('old$i'), win: i.isEven, ratingDiff: i.isEven ? 12 : -9),
            ]),
            lastUpdatedAt: DateTime.now(),
          ).toJson(),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 200));
  }

  for (final (name, size, textScale) in [
    ('a small phone', const Size(360, 640), 1.0),
    ('a small phone with large text', const Size(360, 640), 1.3),
    ('a phone', const Size(412, 915), 1.0),
    ('a phone with large text', const Size(412, 915), 1.3),
    ('a phone in landscape', const Size(800, 360), 1.0),
    ('a phone in landscape with large text', const Size(800, 360), 1.3),
    ('a tablet', const Size(800, 1280), 1.0),
    ('a tablet in landscape', const Size(1280, 800), 1.3),
  ]) {
    testWidgets('nothing moves from the start to the end of a puzzle on $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openScreen(
        tester,
        screen: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzle: puzzle2),
        size: size,
        nbAttempts: 8,
      );

      final board = find.byType(Shogiboard);
      final feedback = find.byType(PuzzleFeedbackWidget);
      final session = find.byType(PuzzleSessionWidget);
      final boardRect = tester.getRect(board);
      final feedbackRect = tester.getRect(feedback);
      final sessionRect = tester.getRect(session);
      final isLandscape = size.width > size.height;
      final centerX = isLandscape ? feedbackRect.center.dx : size.width / 2;

      void expectSameLayout(String title, String subtitle) {
        expect(tester.takeException(), isNull);
        expect(tester.getRect(board), boardRect);
        expect(tester.getRect(feedback), feedbackRect);
        expect(tester.getRect(session), sessionRect);
        expect(tester.getCenter(find.text(subtitle)).dx, moreOrLessEquals(centerX, epsilon: 1.0));
        final icon = find.descendant(of: feedback, matching: find.byType(Icon));
        final titleRect = tester.getRect(find.text(title));
        final heading = icon.evaluate().isEmpty
            ? titleRect
            : titleRect.expandToInclude(tester.getRect(icon));
        expect(heading.center.dx, moreOrLessEquals(centerX, epsilon: 1.0));
      }

      expect(sessionRect.center.dx, moreOrLessEquals(centerX, epsilon: 1.0));
      expect(sessionRect.height, PuzzleSessionWidget.height);
      expectSameLayout('Your turn', 'Find the best move for Sente.');

      await tester.pump(const Duration(seconds: 1));
      expectSameLayout('Your turn', 'Find the best move for Sente.');
      // The current mark is in view.
      expect(tester.getRect(session).contains(tester.getCenter(find.byIcon(Icons.circle))), isTrue);
      expect(find.text('Rating'), findsNothing);
      expect(find.byIcon(Icons.thumb_up_outlined), findsNothing);

      await playMove(tester, '7c', '7d');
      await tester.pump(const Duration(milliseconds: 100));
      expectSameLayout("That's not the move!", 'Try something else.');
      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, '7c', '5c');
      await tester.pump(const Duration(milliseconds: 100));
      expectSameLayout('Best move!', 'Keep going…');
      await tester.pump(const Duration(seconds: 1));

      await playDrop(tester, .sente, .silver, '4b');
      await tester.pump(const Duration(seconds: 1));
      expectSameLayout('Puzzle complete!', 'Rating: 1090. Played 23,890 times.');
      expect(find.text('Rating').hitTestable(), findsOneWidget);
      expect(find.text('1512'), findsOneWidget);
      expect(find.byIcon(Icons.thumb_up_outlined).hitTestable(), findsOneWidget);
      expect(find.byIcon(Icons.thumb_down_outlined).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('without a network, a puzzle ends without the votes', (tester) async {
    await openScreen(
      tester,
      screen: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzle: puzzle2),
      client: _offlineClient,
    );
    await tester.pump(const Duration(seconds: 1));
    await playMove(tester, '7c', '5c');
    await tester.pump(const Duration(seconds: 1));
    await playDrop(tester, .sente, .silver, '4b');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Success!'), findsOneWidget);
    expect(find.byIcon(Icons.thumb_up_outlined), findsNothing);
    expect(find.byIcon(Icons.thumb_down_outlined), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a mark of the session opens its puzzle, or says that it cannot', (tester) async {
    await openScreen(
      tester,
      screen: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzle: puzzle2),
      nbAttempts: 2,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('+12'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Could not load the puzzle'), findsOneWidget);
    expect(find.text('Your turn'), findsOneWidget);
  });

  testWidgets('says why a puzzle cannot be opened without a network', (tester) async {
    await openScreen(
      tester,
      screen: const PuzzleScreen(angle: PuzzleThemeKey.mix, puzzleId: PuzzleId('abcde')),
      client: _offlineClient,
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('says when there is no other puzzle, and looks again when asked', (tester) async {
    await openScreen(
      tester,
      screen: PuzzleScreen(angle: PuzzleThemeKey.mix, puzzle: puzzle),
      client: _offlineClient,
    );
    await playDrop(tester, .gote, .gold, '5h', orientation: .gote);
    await tester.pump(const Duration(seconds: 1));
    const message = 'No more puzzles. Go online to get more.';
    expect(find.text('Success!'), findsOneWidget);
    expect(find.text(message), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));
    await tester.pump(const Duration(seconds: 1));
    expect(find.widgetWithText(SnackBar, message), findsOneWidget);

    final container = ProviderScope.containerOf(tester.element(find.byType(PuzzleScreen)));
    final storage = await container.read(puzzleBatchStorageProvider.future);
    await storage.save(
      userId: fakeAuthUser.user.id,
      data: PuzzleBatch(
        solved: IList(const []),
        unsolved: IList([makePuzzle(const PuzzleId('next0'))]),
      ),
    );
    await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Your turn'), findsOneWidget);
  });
}
