import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/message/message_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/message_service.dart';

import '../model/auth/fake_auth_storage.dart';
import '../network/fake_http_client_factory.dart';
import '../network/fake_websocket_channel.dart';
import '../network/socket_test.dart';
import '../test_container.dart';
import '../test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a message received by socket changes the unread count', () async {
    var unread = 0;
    final client = MockClient(
      (request) => request.url.path == '/inbox/unread-count'
          ? mockResponse('$unread', 200)
          : mockResponse('', 404),
    );
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => client),
        ),
      },
    );
    final socketClient = makeTestSocketClient();
    await socketClient.connect();
    await socketClient.firstConnection;
    addTearDown(socketClient.close);

    container.read(messageServiceProvider).start();
    container.listen(unreadMessagesProvider, (_, _) {});
    expect(await container.read(unreadMessagesProvider.future), 0);

    unread = 1;
    sendServerSocketMessages(Uri(path: kDefaultSocketRoute), [
      '{"t":"msgNew","d":{"user":"sora","text":"hello","date":1621533013388}}',
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(await container.read(unreadMessagesProvider.future), 1);
  });
}
