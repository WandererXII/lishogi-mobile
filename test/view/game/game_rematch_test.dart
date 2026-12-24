import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/game/game_body.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/game/round_example_data.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

/// The round of a finished game viewed as sente, with configurable correspondence/real-time mode
/// and opponent `onGame` flag.
String finishedGameJson({required bool opponentOnGame, bool isCorrespondence = true}) =>
    makeRoundJson(
      const GameId('qVChCOTc'),
      '7g7f 3c3d',
      senteUserName: 'Homer',
      goteUserName: 'Moe',
      youAre: Side.sente,
      status: .resign,
      winner: Side.sente,
      clock: isCorrespondence
          ? null
          : roundTestClock(
              const ClockConfig(180, increment: 2),
              sente: const Duration(seconds: 150),
              gote: const Duration(seconds: 140),
            ),
      correspondenceClock: isCorrespondence
          ? (sente: const Duration(days: 1), gote: const Duration(days: 1), daysPerTurn: 1)
          : null,
      gote: {'onGame': opponentOnGame},
    );

String rematchOfferEvent(String? side, {int version = 1}) => jsonEncode({
  'v': version,
  't': 'reload',
  'd': {'t': 'rematchOffer', 'd': side},
});

void main() {
  const testGameFullId = GameFullId('qVChCOTcHSeW');
  final testGameSocketUri = GameController.socketUri(testGameFullId);
  const rematchPath = '/challenge/rematch-of/qVChCOTc';

  /// Builds a [MockClient] that records every request path and returns
  /// [rematchStatus] for the rematch-of endpoint.
  ({MockClient client, List<String> requestedPaths}) makeRecordingClient({
    int rematchStatus = 200,
    required String round,
  }) {
    final requestedPaths = <String>[];
    final client = MockClient((request) async {
      requestedPaths.add('${request.method} ${request.url.path}');
      if (request.url.path == '/$testGameFullId') return await mockResponse(round, 200);
      if (request.url.path == rematchPath) {
        return rematchStatus == 200
            ? http.Response('{"ok":true}', 200)
            : http.Response('{"error":"Sorry, couldn\'t create the rematch."}', rematchStatus);
      }
      return await mockResponse('', 404);
    });
    return (client: client, requestedPaths: requestedPaths);
  }

  /// Loads a finished game into a [GameScreen] and returns the recorded request paths list.
  Future<List<String>> pumpFinishedGame(
    WidgetTester tester, {
    required MockClient client,
    required List<String> requestedPaths,
    WebSocketChannelFactory? webSocketChannelFactory,
  }) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const GameScreen(source: ExistingGameSource(testGameFullId)),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(client, ref),
        ),
        if (webSocketChannelFactory != null)
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
            webSocketChannelFactory,
          ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(kFakeWebSocketConnectionLag);
    return requestedPaths;
  }

  /// Loads a finished game with socket recording and dismisses the auto-opened result dialog.
  Future<({List<String> sentSocket, List<String> requestedPaths})> pumpDismissedFinishedGame(
    WidgetTester tester, {
    bool isCorrespondence = false,
  }) async {
    final (:client, :requestedPaths) = makeRecordingClient(
      round: finishedGameJson(opponentOnGame: true, isCorrespondence: isCorrespondence),
    );
    final sentSocket = <String>[];
    final factory = ListenableFakeWebSocketChannelFactory(createDefaultFakeWebSocketChannel);
    final sub = factory.outgoingMessages(testGameSocketUri).listen((msg) {
      sentSocket.add(msg.toString());
    });
    addTearDown(() {
      sub.cancel();
      factory.dispose();
    });

    await pumpFinishedGame(
      tester,
      client: client,
      requestedPaths: requestedPaths,
      webSocketChannelFactory: factory,
    );

    await tester.pump(kGameEndDialogDelay);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    return (sentSocket: sentSocket, requestedPaths: requestedPaths);
  }

  group('Correspondence rematch (offline opponent)', () {
    testWidgets('result dialog enables the rematch button and posts a challenge', (tester) async {
      final (:client, :requestedPaths) = makeRecordingClient(
        round: finishedGameJson(opponentOnGame: false),
      );
      await pumpFinishedGame(tester, client: client, requestedPaths: requestedPaths);

      // The result dialog is shown after kGameEndDialogDelay, then its buttons
      // activate after a further second.
      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(seconds: 1));

      final rematchButton = find.widgetWithText(FilledButton, 'Rematch');
      expect(rematchButton, findsOneWidget);
      expect(
        tester.widget<FilledButton>(rematchButton).onPressed,
        isNotNull,
        reason: 'rematch must be enabled for a finished correspondence game vs an offline opponent',
      );

      await tester.tap(rematchButton);
      await tester.pump();

      expect(requestedPaths, contains('POST $rematchPath'));
    });

    testWidgets('result dialog shows an error snackbar when the challenge fails', (tester) async {
      final (:client, :requestedPaths) = makeRecordingClient(
        round: finishedGameJson(opponentOnGame: false),
        rematchStatus: 400,
      );
      await pumpFinishedGame(tester, client: client, requestedPaths: requestedPaths);

      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.widgetWithText(FilledButton, 'Rematch'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not send the rematch challenge'), findsOneWidget);
    });

    testWidgets('a reopened result dialog posts a challenge and shows an error on failure', (
      tester,
    ) async {
      final (:client, :requestedPaths) = makeRecordingClient(
        round: finishedGameJson(opponentOnGame: false),
        rematchStatus: 400,
      );
      await pumpFinishedGame(tester, client: client, requestedPaths: requestedPaths);

      // Let the auto result dialog appear, then pop it to reach the bottom bar underneath.
      await tester.pump(kGameEndDialogDelay);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Flip board'), findsOneWidget);
      expect(find.text('Rematch'), findsNothing);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.info_outline));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      final rematchButton = find.widgetWithText(FilledButton, 'Rematch');
      expect(rematchButton, findsOneWidget);

      await tester.tap(rematchButton);
      await tester.pumpAndSettle();

      expect(requestedPaths, contains('POST $rematchPath'));
      expect(find.text('Could not send the rematch challenge'), findsOneWidget);
    });
  });

  group('Correspondence rematch (online opponent)', () {
    testWidgets('rematch uses the socket path and does not post a challenge', (tester) async {
      final (:client, :requestedPaths) = makeRecordingClient(
        round: finishedGameJson(opponentOnGame: true),
      );
      await pumpFinishedGame(tester, client: client, requestedPaths: requestedPaths);

      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(seconds: 1));

      final rematchButton = find.widgetWithText(FilledButton, 'Rematch');
      expect(tester.widget<FilledButton>(rematchButton).onPressed, isNotNull);

      await tester.tap(rematchButton);
      await tester.pump();

      // The online-opponent path goes over the websocket, never the HTTP endpoint.
      expect(requestedPaths, isNot(contains('POST $rematchPath')));
    });
  });

  group('Incoming rematch offer in result dialog', () {
    testWidgets('shows Accept and Decline and sends rematch-yes on accept', (tester) async {
      final (:sentSocket, requestedPaths: _) = await pumpDismissedFinishedGame(tester);

      sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('gote')]);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.info_outline));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(FilledButton, 'Accept'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Decline'), findsOneWidget);
      expect(find.text('Rematch'), findsNothing);

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(sentSocket.any((m) => m.contains('rematch-yes')), isTrue);
    }, variant: kPlatformVariant);

    testWidgets('sends rematch-no on decline', (tester) async {
      final (:sentSocket, requestedPaths: _) = await pumpDismissedFinishedGame(tester);

      sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('gote')]);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.info_outline));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();

      expect(sentSocket.any((m) => m.contains('rematch-no')), isTrue);
    }, variant: kPlatformVariant);

    testWidgets(
      'correspondence game accepts pending rematch via socket even after opponent leaves',
      (tester) async {
        final (:sentSocket, :requestedPaths) = await pumpDismissedFinishedGame(
          tester,
          isCorrespondence: true,
        );

        sendServerSocketMessages(testGameSocketUri, [
          rematchOfferEvent('gote'),
          jsonEncode({
            't': 'crowd',
            'd': {'sente': true, 'gote': false},
          }),
        ]);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.info_outline));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
        await tester.pumpAndSettle();

        expect(sentSocket.any((m) => m.contains('rematch-yes')), isTrue);
        expect(requestedPaths, isNot(contains('POST $rematchPath')));
      },
      variant: kPlatformVariant,
    );
  });

  group('Incoming rematch offer in bottom bar', () {
    testWidgets(
      'highlights Show result on incoming offer, clears on cancel, and opens Accept/Decline dialog',
      (tester) async {
        final (:sentSocket, requestedPaths: _) = await pumpDismissedFinishedGame(tester);

        final showResultFinder = find.widgetWithIcon(BottomBarButton, Icons.info_outline);
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isFalse);

        sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('gote', version: 1)]);
        await tester.pumpAndSettle();
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isTrue);

        sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent(null, version: 2)]);
        await tester.pumpAndSettle();
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isFalse);

        sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('gote', version: 3)]);
        await tester.pumpAndSettle();
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isTrue);

        await tester.tap(showResultFinder);
        await tester.pumpAndSettle();

        expect(find.text('Your opponent wants to play a new game with you'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
        await tester.pump();

        expect(sentSocket.any((m) => m.contains('rematch-yes')), isTrue);
      },
      variant: kPlatformVariant,
    );
  });
}
