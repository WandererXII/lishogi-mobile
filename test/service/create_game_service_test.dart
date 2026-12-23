import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/create_game_service.dart';

import '../model/auth/fake_auth_storage.dart';
import '../network/fake_http_client_factory.dart';
import '../network/fake_websocket_channel.dart';
import '../test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final lobbySocketUri = Uri(path: '/lobby/socket/v5');
  const seek = GameSeek(clock: ClockConfig(300, byoyomi: 30), rated: false);

  late List<http.Request> requests;
  late List<Object?> sentMessages;

  Future<CreateGameService> makeService() async {
    requests = [];
    sentMessages = [];
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) async {
              requests.add(request);
              return switch (request.url.path) {
                '/challenge/H9fIRZUk' => http.Response(_acceptedChallenge, 200),
                '/H9fIRZUk' => http.Response(
                  '{"game": {"id": "H9fIRZUk"}, "player": {"id": "abcd"}}',
                  200,
                ),
                _ => http.Response('', 200),
              };
            }),
          );
        }),
        webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith((ref) {
          return FakeWebSocketChannelFactory((uri) {
            final channel = FakeWebSocketChannel(uri);
            channel.sentMessagesExceptPing.listen(sentMessages.add);
            return channel;
          });
        }),
      },
    );
    container.listen(createGameServiceProvider, (_, _) {});
    return await container.read(createGameServiceProvider);
  }

  group('newLobbyGame', () {
    test('posts the seek, then waits for the game', () async {
      final service = await makeService();

      final response = service.newLobbyGame(seek);
      await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);

      final request = requests.singleWhere((r) => r.method == 'POST');
      expect(request.url.path, '/setup/hook/test-sri');
      expect(request.bodyFields, containsPair('time', '5.0'));
      expect(request.bodyFields, containsPair('byoyomi', '30'));

      sendServerSocketMessages(lobbySocketUri, [
        '{"t":"redirect","d":{"id":"qVChCOTcHSeW","url":"/qVChCOTcHSeW"}}',
      ]);

      expect(await response, const GameSeekCreated(fullId: GameFullId('qVChCOTcHSeW')));
    });
  });

  group('waitForChallengeResponse', () {
    test('finds the game of an accepted challenge', () async {
      final service = await makeService();

      final response = service.waitForChallengeResponse(
        const Challenge(
          id: ChallengeId('H9fIRZUk'),
          status: .created,
          variant: .standard,
          rated: false,
          timeControl: .clock,
          clock: ClockConfig(600, byoyomi: 30),
          sideChoice: .random,
          socketVersion: 0,
        ),
      );
      await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);
      sendServerSocketMessages(Uri(path: '/challenge/H9fIRZUk/socket/v5'), [
        '{"t":"reload","v":1,"d":null}',
      ]);

      expect(
        await response,
        const ChallengeResponseAccepted(gameFullId: GameFullId('H9fIRZUkabcd')),
      );
    });
  });

  group('cancelSeek', () {
    test('is a no-op when there is no active lobby seek', () async {
      final service = await makeService();

      await service.cancelSeek();

      expect(requests, isEmpty);
      expect(sentMessages, isEmpty);
    });

    test('cancels the active seek when one is in progress', () async {
      final service = await makeService();

      final response = service.newLobbyGame(seek);
      await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);
      expect(sentMessages, isEmpty);

      await service.cancelSeek();

      expect(await response, const GameSeekCancelled());
      expect(sentMessages, ['{"t":"cancel"}']);
    });

    test('does not post the seek when it is cancelled before the socket is ready', () async {
      final service = await makeService();

      final response = service.newLobbyGame(seek);
      await service.cancelSeek();

      expect(await response, const GameSeekCancelled());
      await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);
      expect(requests.where((r) => r.method == 'POST'), isEmpty);
    });
  });
}

const _acceptedChallenge = '''
{"challenge": {"id": "H9fIRZUk", "url": "https://lishogi.org/H9fIRZUk", "status": "accepted", "challenger": {"id": "bot1", "name": "Bot1", "rating": 1500}, "destUser": {"id": "bobby", "name": "Bobby", "rating": 1635}, "variant": {"key": "standard", "name": "Standard"}, "rated": false, "timeControl": {"type": "clock", "limit": 600, "increment": 0, "byoyomi": 30, "periods": 1, "show": "10+0|30"}, "color": "random", "perf": {"icon": "C", "name": "Real time"}}, "socketVersion": 1}
''';
