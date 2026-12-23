import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/lobby/correspondence_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  final mockClient = MockClient((request) {
    if (request.url.path == '/lobby/seeks') {
      return mockResponse(seeksResponse, 200);
    }
    return mockResponse('', 404);
  });

  group('LobbyRepository.getCorrespondenceSeeks', () {
    test('read json', () async {
      final container = await lichessClientContainer(mockClient);
      final client = container.read(lichessClientProvider);
      final repo = LobbyRepository(client);

      final data = await repo.getCorrespondenceSeeks();

      expect(data, isA<IList<CorrespondenceSeek>>());
      expect(data.length, 2);
      expect(data[0].id, const GameId('OIBZi6bn'));
      expect(data[0].variant, Variant.standard);
      expect(data[0].side, Side.gote);
      expect(data[0].days, isNull);
      expect(data[0].handicapSfen, isNull);
      expect(data[1].side, isNull);
      expect(data[1].days, 5);
      expect(
        data[1].handicapSfen,
        'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
      );
    });
  });
}

const seeksResponse = '''
[
    {
        "color": "gote",
        "id": "OIBZi6bn",
        "mode": 0,
        "perf": "correspondence",
        "provisional": true,
        "rating": 1500,
        "username": "veloce"
    },
    {
        "days": 5,
        "id": "48DixX1Z",
        "mode": 0,
        "perf": "correspondence",
        "provisional": true,
        "rating": 1500,
        "username": "chabrot",
        "handicap": "lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1"
    }
]
''';
