import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';

import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const seek = GameSeek(clock: ClockConfig(300, byoyomi: 30), rated: false);
  const myHook = '{"id":"myhook00","sri":"test-sri","clock":"5|30","perf":"realTime"}';
  const otherHook = '{"id":"other000","clock":"10|0","perf":"realTime"}';

  late ProviderContainer container;
  late List<http.Request> posts;
  late List<Object?> sent;
  late List<FakeWebSocketChannel> channels;
  late FutureOr<http.Response> Function() onPost;

  Future<void> settle() => Future<void>.delayed(kFakeWebSocketConnectionLag * 4);

  Future<void> receive(String message) async {
    sendServerSocketMessages(LobbyController.socketUri, [message]);
    await settle();
  }

  Future<LobbyController> makeLobby() async {
    posts = [];
    sent = [];
    channels = [];
    onPost = () => http.Response('{"ok":true,"hook":{"id":"myhook00"}}', 200);
    container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(
            () => MockClient((request) async {
              if (request.method != 'POST') return http.Response('[]', 200);
              posts.add(request);
              return await onPost();
            }),
          ),
        ),
        webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
          (ref) => FakeWebSocketChannelFactory((uri) {
            final channel = FakeWebSocketChannel(uri);
            channels.add(channel);
            channel.sentMessagesExceptPing.listen(sent.add);
            return channel;
          }),
        ),
      },
    );
    return await container.read(lobbyControllerProvider.notifier);
  }

  LobbyState state() => container.read(lobbyControllerProvider);

  test('lists the hooks, and follows their changes', () async {
    final lobby = await makeLobby();
    lobby.enter();
    await settle();
    expect(sent, ['{"t":"hookIn"}']);

    // One that this version cannot read does not hide the others.
    await receive('{"t":"hooks","d":[$otherHook,{"id":"unknown0","clock":"1|0","perf":"go"}]}');
    expect(state().hooks!.map((hook) => hook.id), ['other000']);

    await receive('{"t":"had","d":{"id":"another0","clock":"3|0","perf":"realTime"}}');
    await receive('{"t":"had","d":{"id":"third000","clock":"3|0","perf":"realTime"}}');
    expect(state().hooks!.map((hook) => hook.id), ['other000', 'another0', 'third000']);

    await receive('{"t":"hrm","d":"other000another0"}');
    expect(state().hooks!.map((hook) => hook.id), ['third000']);

    await receive('{"t":"hli","d":""}');
    expect(state().hooks, isEmpty);
  });

  test('offers a game, then opens it when it starts', () async {
    final lobby = await makeLobby();
    lobby.enter();
    await settle();

    final creation = lobby.create(seek);
    expect(state().pending, seek);
    await creation;
    expect(posts.single.url.path, '/setup/hook/test-sri');
    expect(posts.single.bodyFields, containsPair('time', '5.0'));
    expect(posts.single.bodyFields, containsPair('byoyomi', '30'));

    await receive('{"t":"had","d":$myHook}');
    expect(state().pending, isNull);
    expect(state().myHook?.id, 'myhook00');

    await receive('{"t":"redirect","d":{"id":"qVChCOTcHSeW","url":"/qVChCOTcHSeW"}}');
    expect(state().startedGame, const GameFullId('qVChCOTcHSeW'));
    expect(state().myHook, isNull);
    expect(state().notice, isNull);
  });

  test('waits for the connection to offer a game', () async {
    final lobby = await makeLobby();
    final creation = lobby.create(seek);
    expect(posts, isEmpty);
    await creation;
    expect(posts, hasLength(1));
  });

  test('tells why the server refused a game', () async {
    final lobby = await makeLobby();
    onPost = () => http.Response('{"error":"You are already playing"}', 403);
    await lobby.create(seek);

    expect(state().pending, isNull);
    expect(
      state().notice,
      isA<LobbyOfferFailed>().having((n) => n.reason, 'reason', 'You are already playing'),
    );
  });

  test('cancels the offer', () async {
    final lobby = await makeLobby();
    await lobby.create(seek);
    await receive('{"t":"had","d":$myHook}');
    lobby.cancel();
    await settle();

    expect(state().myHook, isNull);
    expect(sent.last, '{"t":"cancel"}');
    await receive('{"t":"hrm","d":"myhook00"}');
    expect(state().notice, isNull);
  });

  test('an offer cancelled before the connection is not sent', () async {
    final lobby = await makeLobby();
    final creation = lobby.create(seek);
    lobby.cancel();
    await creation;
    expect(state().pending, isNull);
    expect(posts, isEmpty);
  });

  test('an offer cancelled while it is sent is cancelled on the server too', () async {
    final lobby = await makeLobby();
    onPost = () {
      lobby.cancel();
      return http.Response('{"ok":true}', 200);
    };
    await lobby.create(seek);
    await settle();
    expect(state().pending, isNull);
    // Before the server has the offer, then once it does.
    expect(sent.skip(1), ['{"t":"cancel"}', '{"t":"cancel"}']);
  });

  test('leaving cancels the offer, which is told when coming back', () async {
    final lobby = await makeLobby();
    await lobby.create(seek);
    await receive('{"t":"had","d":$myHook}');
    lobby.leave();
    await settle();

    expect(sent.last, '{"t":"cancel"}');
    expect(state().hooks, isNull);
    expect(state().notice, isNull);

    lobby.enter();
    expect(state().notice, isA<LobbyOfferDropped>());
  });

  test('an offer left while it is sent is cancelled once the server has it', () async {
    final lobby = await makeLobby();
    final response = Completer<http.Response>();
    onPost = () => response.future;
    final creation = lobby.create(seek);
    await settle();
    expect(posts, hasLength(1));

    lobby.leave();
    // Longer than an idle socket is kept.
    await Future<void>.delayed(const Duration(seconds: 3));
    sent.clear();
    response.complete(http.Response('{"ok":true,"hook":{"id":"myhook00"}}', 200));
    await creation;
    await settle();
    expect(sent, ['{"t":"cancel"}']);

    lobby.enter();
    expect(state().notice, isA<LobbyOfferDropped>());
  });

  test('leaving does not cancel a correspondence seek that is being sent', () async {
    final lobby = await makeLobby();
    final response = Completer<http.Response>();
    onPost = () => response.future;
    final creation = lobby.create(const GameSeek(days: 3, rated: false));
    await settle();

    lobby.leave();
    lobby.enter();
    expect(state().notice, isNull);
    final revision = state().seeksRevision;

    response.complete(http.Response('{"ok":true}', 200));
    await creation;
    await settle();
    expect(state().pending, isNull);
    expect(state().notice, isNull);
    expect(state().seeksRevision, greaterThan(revision));
    expect(sent, isNot(contains('{"t":"cancel"}')));
  });

  test('tells when the offer was lost with the connection', () async {
    final lobby = await makeLobby();
    await lobby.create(seek);
    await receive('{"t":"had","d":$myHook}');

    channels.last.closeFromServer();
    await Future<void>.delayed(const Duration(seconds: 4));
    expect(sent.last, '{"t":"hookIn"}');
    await receive('{"t":"hooks","d":[$otherHook]}');

    expect(state().notice, isA<LobbyOfferDropped>());
  });

  test('joins the game of another player', () async {
    final lobby = await makeLobby();
    lobby.enter();
    await settle();
    await receive('{"t":"hooks","d":[$otherHook]}');
    lobby.join(state().hooks!.single);
    await settle();
    expect(sent.last, '{"t":"join","d":"other000"}');
  });
}
