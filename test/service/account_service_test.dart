import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_bookmarks.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/account_service.dart';

import '../mock_server_responses.dart';
import '../model/auth/fake_auth_storage.dart';
import '../network/fake_http_client_factory.dart';
import '../test_container.dart';
import '../test_helpers.dart';

String _gameJson(String id) =>
    '{"id":"$id","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553626465,'
    '"lastMoveAt":1673553936657,"status":"resign","players":{'
    '"sente":{"user":{"name":"testUser","id":"testuser"},"rating":1751},'
    '"gote":{"user":{"name":"Thibault","id":"thibault"},"rating":1767}},"winner":"gote",'
    '"clock":{"initial":180,"increment":2,"byoyomi":0,"periods":1,"totalTime":300},'
    '"lastSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1"}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('refreshes the account bookmark count only after successful changes', () async {
    var nbBookmarks = 0;
    var nbAccountRequests = 0;
    var failBookmark = false;
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/account') {
        nbAccountRequests++;
        return mockResponse(
          mockApiAccountResponse('testUser').replaceFirst(
            '"perfs": {',
            '"count": {"all": 20, "win": 10, "draw": 2, "loss": 8, '
                '"bookmark": $nbBookmarks}, "perfs": {',
          ),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path == '/bookmark/abcdefgh') {
        if (failBookmark) return mockResponse('', 400);
        nbBookmarks = request.url.queryParameters['v'] == '1' ? 1 : 0;
        return mockResponse('', 200);
      }
      return mockResponse('', 404);
    });
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
      },
    );
    container.listen(accountProvider, (_, _) {});
    final service = container.read(accountServiceProvider);

    expect((await container.read(accountProvider.future))?.count?.bookmark, 0);

    await service.setGameBookmark(const GameId('abcdefgh'), bookmark: true);
    expect((await container.read(accountProvider.future))?.count?.bookmark, 1);

    await service.setGameBookmark(const GameId('abcdefgh'), bookmark: false);
    expect((await container.read(accountProvider.future))?.count?.bookmark, 0);
    expect(nbAccountRequests, 3);

    failBookmark = true;
    await expectLater(
      service.setGameBookmark(const GameId('abcdefgh'), bookmark: true),
      throwsA(isA<ServerException>()),
    );
    expect((await container.read(accountProvider.future))?.count?.bookmark, 0);
    expect(nbAccountRequests, 3);
  });

  test('keeps the list of bookmarks up to date', () async {
    final bookmarks = <String>['aaaaaaaa'];
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/games/export/bookmarks') {
        return mockResponse([for (final id in bookmarks) _gameJson(id)].join('\n'), 200);
      }
      if (request.method == 'POST') {
        final id = request.url.pathSegments.last;
        request.url.queryParameters['v'] == '1' ? bookmarks.insert(0, id) : bookmarks.remove(id);
        return mockResponse('', 204);
      }
      return mockResponse('', 404);
    });
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
      },
    );
    container.listen(gameBookmarksPaginatorProvider, (_, _) {});
    Future<List<String>> loadedIds() async {
      // The changes are given by a stream.
      await pumpEventQueue();
      final state = await container.read(gameBookmarksPaginatorProvider.future);
      return [for (final item in state.gameList) item.game.id.value];
    }

    final service = container.read(accountServiceProvider);
    expect(await loadedIds(), ['aaaaaaaa']);

    await service.setGameBookmark(const GameId('abcdefgh'), bookmark: true);
    expect(await loadedIds(), ['abcdefgh', 'aaaaaaaa']);

    await service.setGameBookmark(const GameId('aaaaaaaa'), bookmark: false);
    expect(await loadedIds(), ['abcdefgh']);
  });
}
