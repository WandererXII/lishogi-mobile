import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/create_game_service.dart';

import '../model/auth/fake_auth_storage.dart';
import '../network/fake_http_client_factory.dart';
import '../network/fake_websocket_channel.dart';
import '../test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<CreateGameService> makeService({int cancelStatus = 200}) async {
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) async {
              return switch (request.url.path) {
                '/challenge/H9fIRZUk' => http.Response(_acceptedChallenge, 200),
                '/H9fIRZUk' => http.Response(
                  '{"game": {"id": "H9fIRZUk"}, "player": {"id": "abcd"}}',
                  200,
                ),
                '/challenge/H9fIRZUk/cancel' => http.Response('', cancelStatus),
                _ => http.Response('', 200),
              };
            }),
          );
        }),
        webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith((ref) {
          return const FakeWebSocketChannelFactory(FakeWebSocketChannel.new);
        }),
      },
    );
    container.listen(createGameServiceProvider, (_, _) {});
    return await container.read(createGameServiceProvider);
  }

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
          clock: ClockConfig.defaultSetup,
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

    test(
      'a cancel that fails still ends the wait, so that another challenge can be made',
      () async {
        const challenge = Challenge(
          id: ChallengeId('H9fIRZUk'),
          status: .created,
          variant: .standard,
          rated: false,
          timeControl: .clock,
          clock: ClockConfig.defaultSetup,
          sideChoice: .random,
          socketVersion: 0,
        );
        final service = await makeService(cancelStatus: 404);
        final response = service.waitForChallengeResponse(challenge);
        await Future<void>.delayed(kFakeWebSocketConnectionLag * 4);

        await expectLater(service.cancelChallenge(), throwsA(anything));
        expect(await response, const ChallengeResponseCancelled());

        final next = service.waitForChallengeResponse(challenge);
        await expectLater(service.cancelChallenge(), throwsA(anything));
        expect(await next, const ChallengeResponseCancelled());
      },
    );
  });
}

const _acceptedChallenge = '''
{"challenge": {"id": "H9fIRZUk", "url": "https://lishogi.org/H9fIRZUk", "status": "accepted", "challenger": {"id": "bot1", "name": "Bot1", "rating": 1500}, "destUser": {"id": "bobby", "name": "Bobby", "rating": 1635}, "variant": {"key": "standard", "name": "Standard"}, "rated": false, "timeControl": {"type": "clock", "limit": 600, "increment": 0, "byoyomi": 30, "periods": 1, "show": "10+0|30"}, "color": "random", "perf": {"icon": "C", "name": "Real time"}}, "socketVersion": 1}
''';
