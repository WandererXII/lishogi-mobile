import 'dart:async';
import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/retro_controller.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:lichess_mobile/src/view/analysis/retro_screen.dart';
import 'package:material_ui/material_ui.dart' show Icons, TabBarView;
import 'package:mocktail/mocktail.dart';

import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import '../../tree_helpers.dart';

const testId = GameId('abcdefgh');

const sentePawn = Piece(side: Side.sente, role: Role.pawn);
const gotePawn = Piece(side: Side.gote, role: Role.pawn);

class MockServerAnalysisService() extends Mock implements ServerAnalysisService;

Future<Widget> makeTestApp(
  WidgetTester tester, {
  required String moves,
  Iterable<ExternalEval>? evals,
  bool alreadyHasServerAnalysis = true,
  bool gameLoadFails = false,
  Map<ProviderOrFamily, Override> overrides = const {},
}) async {
  final mockClient = MockClient((request) {
    if (request.url.path == '/game/export/$testId') {
      if (gameLoadFails) {
        return mockResponse('game unavailable', 500);
      }
      return mockResponse('''
{
  "id": "${testId.value}",
  "rated": true,
  "source": "lobby",
  "variant": "standard",
  "perf": "realTime",
  "createdAt": 1706185945680,
  "lastMoveAt": 1706186170504,
  "status": "resign",
  "players": {
    "sente": {
      ${alreadyHasServerAnalysis ? '"analysis": {"inaccuracy": 2, "mistake": 1, "blunder": 3, "acpl": 90},' : ""}
      "user": {
        "name": "veloce",
        "id": "veloce"
      },
      "rating": 1789,
      "ratingDiff": 9
    },
    "gote": {
      ${alreadyHasServerAnalysis ? '"analysis": {"inaccuracy": 3, "mistake": 0, "blunder": 5, "acpl": 135},' : ""}
      "user": {
        "name": "chabrot",
        "id": "chabrot"
      },
      "rating": 1810,
      "ratingDiff": -9
    }
  },
  "winner": "sente",
  "moves": "$moves",
  "clocks": [${Iterable.generate(moves.split(' ').length, (_) => '1000').join(',')}],
  "analysis": [
    ${evals?.map((eval) => jsonEncode({if (eval.cp != null) 'eval': eval.cp, if (eval.mate != null) 'mate': eval.mate, if (eval.bestMove != null) 'best': eval.bestMove, if (eval.variation != null) 'variation': eval.variation})).join(',') ?? ''}
  ],
  "clock": {
    "initial": 120,
    "increment": 0,
    "byoyomi": 10,
    "periods": 1,
    "totalTime": 370
  }
}
        ''', 200);
    }
    return mockResponse('', 404);
  });

  return await makeTestProviderScopeApp(
    tester,
    home: const RetroScreen(options: (id: testId, initialSide: Side.sente)),
    overrides: {
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(() => mockClient);
      }),
      ...overrides,
    },
    defaultPreferences: {},
  );
}

String makeEvalHitEvent({
  required Iterable<MoveOrDrop> moves,
  required MoveOrDrop bestMove,
  required int cp,
}) => jsonEncode({
  't': 'evalHit',
  'd': {
    'sfen': moves
        .fold(Variant.standard.initialPosition, (pos, move) => pos.playUnchecked(move))
        .sfen,
    'path': UsiPath.fromUsiMoves(moves.map((move) => move.usi)).value,
    'knodes': 1,
    'depth': 20,
    'pvs': [
      {'moves': bestMove.usi, 'cp': cp},
    ],
  },
});

void main() {
  group('retro screen', () {
    testWidgets('No mistakes on both sides', (WidgetTester tester) async {
      await tester.pumpWidget(await makeTestApp(tester, moves: '7g7f 3c3d'));

      // Wait for retro to load
      await tester.pump();

      expect(find.text('No mistakes found for Sente'), findsOneWidget);
      expect(find.text('Review Gote mistakes'), findsOneWidget);

      await tester.tap(find.text('Review Gote mistakes'));
      await tester.pump(); // Wait for side to flip

      expect(find.text('No mistakes found for Gote'), findsOneWidget);
      expect(find.text('Review Sente mistakes'), findsOneWidget);
    });

    testWidgets('the sound and the settings are in the menu of the bar', (tester) async {
      await tester.pumpWidget(await makeTestApp(tester, moves: '7g7f 3c3d'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.more_horiz), findsNothing);

      await tester.tap(findByTooltip('Menu'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.volume_up));
      await tester.pumpAndSettle();
      await tester.tap(findByTooltip('Menu'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.volume_off), findsOneWidget);
    });

    testWidgets('the bottom bar floats over the tab view on iOS only', variant: kPlatformVariant, (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(await makeTestApp(tester, moves: '7g7f 3c3d'));
      await tester.pump();

      final bottomInset = expectBottomBarOverTabView(tester);
      // The feedback is centered above the bar.
      final feedback = find.text('No mistakes found for Sente');
      final tabViewRect = tester.getRect(find.byType(TabBarView));
      expect(
        tester.getCenter(feedback).dy,
        moreOrLessEquals((tabViewRect.top + tabViewRect.bottom - bottomInset) / 2, epsilon: 30),
      );
    });

    testWidgets('One mistake by both sides', (WidgetTester tester) async {
      await tester.pumpWidget(
        await makeTestApp(
          tester,
          moves: '7g7f 3c3d 2g2f',
          evals: [
            const ExternalEval(cp: 0, mate: null),
            // Pretend 3c3d was a mistake
            const ExternalEval(cp: 2000, mate: null, bestMove: '8c8d', variation: '8c8d'),
            // ... and sente should've played 6g6f instead of 2g2f
            const ExternalEval(cp: -2000, mate: null, bestMove: '6g6f', variation: '6g6f'),
          ],
        ),
      );

      // Wait for retro to load
      await tester.pump();

      expect(find.text('3. P-26 was played'), findsOneWidget);
      expect(find.text('Find a better move for Sente'), findsOneWidget);
      expect(find.text('Skip this move'), findsOneWidget);

      await playMove(tester, '2g', '2f');
      // Wait for failure message to appear and move to be taken back
      await tester.pump(const Duration(milliseconds: 500));
      expect(boardHasPiece(tester, Square.parse('2g')!, sentePawn), isTrue);

      expect(find.text('You can do better'), findsOneWidget);
      expect(find.text('Try another move for Sente'), findsOneWidget);

      await playMove(tester, '1g', '1f');

      expect(find.text('Evaluating your move ...'), findsOneWidget);

      // Should not be able to interact with the board while waiting for eval
      await playMove(tester, '1c', '1d');
      await tester.pump();
      expect(boardHasPiece(tester, Square.parse('1c')!, gotePawn), isTrue);

      // Pretend 1g1f isn't a good move either
      sendServerSocketMessages(AnalysisController.socketUri, [
        makeEvalHitEvent(
          moves: ['7g7f', '3c3d', '1g1f'].map((usi) => MoveOrDrop.parse(usi)!),
          bestMove: MoveOrDrop.parse('8c8d')!,
          cp: -2000,
        ),
      ]);

      await tester.pump(); // Wait for eval to be processed

      // Move should be taken back
      expect(boardHasPiece(tester, Square.parse('1g')!, sentePawn), isTrue);

      expect(find.text('You can do better'), findsOneWidget);
      expect(find.text('Try another move for Sente'), findsOneWidget);

      await playMove(tester, '6g', '6f');
      await tester.pump(); // Wait for success message to appear

      expect(find.text('Good move'), findsOneWidget);
      expect(find.byKey(const Key('goto-next')), findsOneWidget);

      await tester.tap(findByTooltip('Next mistake'));
      await tester.pump();

      expect(find.text('Done reviewing Sente mistakes'), findsOneWidget);
      expect(find.text('Review Gote mistakes'), findsOneWidget);

      await tester.tap(find.text('Review Gote mistakes'));
      await tester.pump(); // Wait for side to flip

      expect(find.text('2. P-34 was played'), findsOneWidget);
      expect(find.text('Find a better move for Gote'), findsOneWidget);
      expect(find.text('View the solution'), findsOneWidget);

      await tester.tap(find.text('View the solution'));
      await tester.pump();

      expect(find.text('Best was 2. P-84'), findsOneWidget);
      // Correct move should be on the board
      expect(boardHasPiece(tester, Square.parse('8d')!, gotePawn), isTrue);

      expect(findByTooltip('Next mistake'), findsOneWidget);
      await tester.tap(findByTooltip('Next mistake'));
      await tester.pump();

      expect(find.text('Done reviewing Gote mistakes'), findsOneWidget);
      expect(find.text('Review Sente mistakes'), findsOneWidget);
    });

    testWidgets('Requests server analysis if not already running', (WidgetTester tester) async {
      final mockAnalysisService = MockServerAnalysisService();
      final currentAnalysis = ValueNotifier<ServerAnalysisSource?>(null);
      final evalEvents = ValueNotifier<(ServerAnalysisSource, ServerEvalEvent)?>(null);
      when(() => mockAnalysisService.currentAnalysis).thenReturn(currentAnalysis);
      when(() => mockAnalysisService.lastAnalysisEvent).thenReturn(evalEvents);
      when(
        () => mockAnalysisService.requestAnalysis(const ServerAnalysisSource.game(gameId: testId)),
      ).thenAnswer((_) async {
        currentAnalysis.value = const ServerAnalysisSource.game(gameId: testId);
      });

      await tester.pumpWidget(
        await makeTestApp(
          tester,
          moves: '7g7f 3c3d',
          alreadyHasServerAnalysis: false,
          overrides: {
            serverAnalysisServiceProvider: serverAnalysisServiceProvider.overrideWithValue(
              mockAnalysisService,
            ),
          },
        ),
      );

      // Wait for loading screen to appear
      await tester.pump();

      expect(find.text('Calculating moves...'), findsOneWidget);

      expect(currentAnalysis.value, const ServerAnalysisSource.game(gameId: testId));

      // Finish analysis
      evalEvents.value = (
        const ServerAnalysisSource.game(gameId: testId),
        ServerEvalEvent(tree: treeFromText('7g7f 3c3d'), isAnalysisComplete: true),
      );
      await tester.pump(); // Wait for eval event to be processed
      expect(find.text('No mistakes found for Sente'), findsOneWidget);
    });

    testWidgets('Does not request analysis if already running', (WidgetTester tester) async {
      final mockAnalysisService = MockServerAnalysisService();
      final currentAnalysis = ValueNotifier<ServerAnalysisSource?>(
        const ServerAnalysisSource.game(gameId: testId),
      );
      final evalEvents = ValueNotifier<(ServerAnalysisSource, ServerEvalEvent)?>(null);
      when(() => mockAnalysisService.currentAnalysis).thenReturn(currentAnalysis);
      when(() => mockAnalysisService.lastAnalysisEvent).thenReturn(evalEvents);

      await tester.pumpWidget(
        await makeTestApp(
          tester,
          moves: '7g7f 3c3d',
          alreadyHasServerAnalysis: false,
          overrides: {
            serverAnalysisServiceProvider: serverAnalysisServiceProvider.overrideWithValue(
              mockAnalysisService,
            ),
          },
        ),
      );

      // Wait for loading screen to appear
      await tester.pump();

      expect(find.text('Calculating moves...'), findsOneWidget);

      // Finish analysis
      evalEvents.value = (
        const ServerAnalysisSource.game(gameId: testId),
        ServerEvalEvent(tree: treeFromText('7g7f 3c3d'), isAnalysisComplete: true),
      );
      await tester.pump(); // Wait for eval event to be processed
      expect(find.text('No mistakes found for Sente'), findsOneWidget);

      verifyNever(
        () => mockAnalysisService.requestAnalysis(const ServerAnalysisSource.game(gameId: testId)),
      );
    });

    testWidgets('A refused analysis request shows the reason, not the retry screen', (
      WidgetTester tester,
    ) async {
      final mockAnalysisService = MockServerAnalysisService();
      final currentAnalysis = ValueNotifier<ServerAnalysisSource?>(null);
      final evalEvents = ValueNotifier<(ServerAnalysisSource, ServerEvalEvent)?>(null);
      when(() => mockAnalysisService.currentAnalysis).thenReturn(currentAnalysis);
      when(() => mockAnalysisService.lastAnalysisEvent).thenReturn(evalEvents);
      when(
        () => mockAnalysisService.requestAnalysis(const ServerAnalysisSource.game(gameId: testId)),
      ).thenAnswer(
        (_) async => throw ServerAnalysisRequestException(
          ServerAnalysisRequestError.limitReached,
          'You have reached the analysis limit',
        ),
      );

      await tester.pumpWidget(
        await makeTestApp(
          tester,
          moves: '7g7f 3c3d',
          alreadyHasServerAnalysis: false,
          overrides: {
            serverAnalysisServiceProvider: serverAnalysisServiceProvider.overrideWithValue(
              mockAnalysisService,
            ),
          },
        ),
      );

      // Let the refused request reject.
      await tester.pump();
      await tester.pump();
      await tester.pump();

      // Retro is unusable without evals, so the screen has to report why. A retry cannot help
      // here: the refusal is the server's answer, not a flaky request.
      expect(find.text('You have reached the analysis limit'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('A failed game load still offers a retry', (WidgetTester tester) async {
      await tester.pumpWidget(await makeTestApp(tester, moves: '7g7f 3c3d', gameLoadFails: true));

      await tester.pump();
      await tester.pump();
      await tester.pump();

      // The game failing to load is worth retrying, so the retry screen stays.
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('Controller entry points are no-ops while state has no value', (
      WidgetTester tester,
    ) async {
      final gameRequest = Completer<http.Response>();
      await tester.pumpWidget(
        await makeTestApp(
          tester,
          moves: '7g7f 3c3d',
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
              // Hang the game request so the controller stays in the loading state,
              // where the AsyncValue has no value at all.
              return FakeHttpClientFactory(() => MockClient((request) => gameRequest.future));
            }),
          },
        ),
      );

      await tester.pump();

      final container = ProviderScope.containerOf(tester.element(find.byType(RetroScreen)));
      final provider = retroControllerProvider((id: testId, initialSide: Side.sente));

      expect(container.read(provider), isA<AsyncLoading<RetroState>>());

      final controller = container.read(provider.notifier);

      // All entry points must be no-ops instead of throwing a StateError
      expect(() => controller.onUserMove(MoveOrDrop.parse('7g7f')!), returnsNormally);
      expect(() => controller.userNext(), returnsNormally);
      expect(() => controller.userPrevious(), returnsNormally);
      expect(() => controller.viewSolution(), returnsNormally);
      expect(() => controller.restart(), returnsNormally);
      expect(() => controller.nextMistake(), returnsNormally);
      await expectLater(controller.flipSide(), completes);

      // Unblock the hanging request (a 404 maps to ServerException, which is never
      // retried) so no timer is left pending when the test ends.
      gameRequest.complete(mockResponse('', 404));
      await tester.pump();
    });
  });
}
