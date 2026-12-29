import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/tv/tv_repository.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('TvRepository.channels', () {
    test('correctly parse JSON', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/tv/channels') {
          return mockResponse(tvChannelsResponse, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(tvRepositoryProvider);

      final result = await repo.channels();

      expect(result, isA<TvChannels>());

      expect(result.keys, [TvChannel.standard, TvChannel.minishogi, TvChannel.computer]);

      expect(result[TvChannel.standard]?.user.name, 'Shogiisfair');
      expect(result[TvChannel.standard]?.side, Side.sente);
      expect(result[TvChannel.computer]?.side, Side.gote);
      expect(result[TvChannel.minishogi]?.user.countryCode, 'CZ');
    });
  });
}

const tvChannelsResponse = '''
{
    "standard": {
        "color": "sente",
        "gameId": "H4DPx15L",
        "rating": 2454,
        "user": {
            "id": "shogiisfair",
            "name": "Shogiisfair",
            "title": "PRO"
        }
    },
    "minishogi": {
        "color": "sente",
        "gameId": "RofQdyBG",
        "rating": 2222,
        "user": {
            "id": "snezhok777",
            "name": "Snezhok777",
            "countryCode": "CZ"
        }
    },
    "computer": {
        "color": "gote",
        "gameId": "6VdUmiKE",
        "rating": 2183,
        "user": {
            "id": "tsukuru",
            "name": "Tsukuru",
            "patron": true
        }
    }
}
''';
