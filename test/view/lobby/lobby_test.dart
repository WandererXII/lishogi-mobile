import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/app.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/lobby/lobby_offer_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus_platform_interface/messages.g.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  const myHook = '{"id":"myhook00","sri":"test-sri","clock":"5|0","perf":"realTime"}';

  late List<Map<String, String>> posts;

  Future<void> pumpHome(
    WidgetTester tester, {
    bool signedIn = false,
    (String, int) postResponse = ('{"ok":true,"hook":{"id":"myhook00"}}', 200),
    String seeks = '[]',
  }) async {
    posts = [];
    final app = await makeTestProviderScope(
      tester,
      child: const Application(),
      authUser: signedIn ? fakeAuthUser : null,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(
            () => MockClient((request) {
              if (request.url.path == '/setup/hook/test-sri') {
                posts.add(request.bodyFields);
                return mockResponse(postResponse.$1, postResponse.$2);
              }
              if (request.url.path == '/lobby/seeks') return mockResponse(seeks, 200);
              if (request.url.path == '/tournament/featured') {
                return mockResponse('{"featured":[]}', 200);
              }
              return mockResponse('', 404);
            }),
          ),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    // The home screen joins the lobby once it knows that it is visible.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(kFakeWebSocketConnectionLag * 4);
  }

  Future<void> receive(WidgetTester tester, String message) async {
    sendServerSocketMessages(LobbyController.socketUri, [message]);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('a preset offers a game in the lobby, where it can be cancelled', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('5|0'));
    await tester.pumpAndSettle();

    expect(posts.single, containsPair('time', '5.0'));
    expect(posts.single, containsPair('mode', '0'));
    expect(find.byType(MyOfferTile), findsOneWidget);

    await receive(tester, '{"t":"had","d":$myHook}');
    expect(find.widgetWithText(MyOfferTile, 'Waiting for opponent'), findsOneWidget);
    expect(find.text('5|0 • Casual'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(MyOfferTile), findsNothing);
    expect(find.text('Nobody is waiting for a game'), findsOneWidget);
  }, variant: kPlatformVariant);

  testWidgets('the screen stays on while the user waits, in all the tabs of the home', (
    tester,
  ) async {
    bool? isAwake;
    const channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
      WakelockPlusApi.pigeonChannelCodec,
    );
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockDecodedMessageHandler(channel, (message) async {
      isAwake = ((message! as List<Object?>).single! as ToggleMessage).enable;
      return <Object?>[null];
    });
    addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));

    await pumpHome(tester);
    expect(isAwake, isNot(isTrue));
    await tester.tap(find.text('5|0'));
    await tester.pumpAndSettle();
    await receive(tester, '{"t":"had","d":$myHook}');
    expect(isAwake, isTrue);

    for (final tab in ['Correspondence', 'Presets']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(isAwake, isTrue);
    }

    await tester.tap(find.text('Lobby'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(isAwake, isFalse);
  });

  testWidgets('the game opens when it starts', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('5|0'));
    await tester.pumpAndSettle();
    sendServerSocketMessages(LobbyController.socketUri, [
      '{"t":"redirect","d":{"id":"qVChCOTcHSeW","url":"/qVChCOTcHSeW"}}',
    ]);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('a refused game goes back to the presets and tells why', (tester) async {
    await pumpHome(tester, postResponse: ('{"error":"You are already playing"}', 403));
    await tester.tap(find.text('5|0'));
    await tester.pumpAndSettle();

    expect(find.text('Game was not created: You are already playing'), findsOneWidget);
    expect(find.text('5|0'), findsOneWidget);
    expect(find.byType(MyOfferTile), findsNothing);
  });

  testWidgets('tells which presets are ready to play', (tester) async {
    await pumpHome(tester);
    expect(find.text('Ready to play').hitTestable(), findsNothing);

    await receive(tester, '{"t":"hooks","d":[{"id":"other000","clock":"5|0","perf":"realTime"}]}');
    expect(find.text('Ready to play').hitTestable(), findsOneWidget);
  });

  testWidgets('joins the game of another player', (tester) async {
    await pumpHome(tester);
    await receive(
      tester,
      '{"t":"hooks","d":['
      '{"id":"other000","clock":"3+2","i":2,"perf":"realTime","c":"sente"},'
      '{"id":"rated000","clock":"10|0","perf":"realTime","u":"Veloce","rating":1600,"ra":1}]}',
    );
    await tester.tap(find.text('Lobby'));
    await tester.pumpAndSettle();
    expect(find.byType(LobbyOfferTile), findsNWidgets(2));

    // Not for anonymous users.
    await tester.tap(find.textContaining('Veloce', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('Only registered users'), findsOneWidget);
    expect(find.byType(JoinOfferSheet), findsNothing);

    // A game with an increment, created on the website.
    await tester.tap(find.text('3+2'));
    await tester.pumpAndSettle();
    expect(find.text('You play as Gote'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Join the game'), findsOneWidget);

    await receive(tester, '{"t":"hrm","d":"other000"}');
    expect(find.widgetWithText(FilledButton, 'Offer no longer available'), findsOneWidget);
  });

  testWidgets('correspondence needs an account', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('3 days'));
    await tester.pumpAndSettle();
    expect(posts, isEmpty);

    await tester.tap(find.text('Correspondence'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('a correspondence preset creates a seek, and shows mine', (tester) async {
    await pumpHome(
      tester,
      signedIn: true,
      seeks:
          '[{"id":"myseek00","username":"testUser","rating":1500,"mode":1,"days":3,'
          '"perf":"correspondence"},'
          '{"id":"other000","username":"Veloce","rating":1600,"mode":0,"days":5,'
          '"perf":"correspondence"}]',
    );
    await tester.tap(find.text('3 days'));
    await tester.pumpAndSettle();

    expect(posts.single, containsPair('timeMode', '2'));
    expect(posts.single, containsPair('days', '3'));
    expect(find.widgetWithText(MyOfferTile, '3 days • Rated'), findsOneWidget);
    expect(find.widgetWithText(LobbyOfferTile, '5 days'), findsOneWidget);
  });
}
