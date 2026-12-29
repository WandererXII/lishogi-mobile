import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/service/game_share_service.dart';

import '../test_container.dart';
import '../test_helpers.dart';

void main() {
  test('asks the server for the KIF or the CSA of a game', () async {
    final requests = <Uri>[];
    final container = await lichessClientContainer(
      MockClient((request) {
        requests.add(request.url);
        return mockResponse('notation', 200);
      }),
    );
    final service = container.read(gameShareServiceProvider);
    const id = GameId('abcdefgh');

    expect(await service.kif(id), 'notation');
    expect(requests.last.path, '/game/export/abcdefgh.kif');
    expect(requests.last.queryParameters['csa'], isNull);

    expect(await service.csa(id), 'notation');
    expect(requests.last.path, '/game/export/abcdefgh.kif');
    expect(requests.last.queryParameters['csa'], '1');
  });
}
