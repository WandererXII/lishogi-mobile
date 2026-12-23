import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('GameRepository.getGame', () {
    // For any other type lishogi exports the game as KIF.
    test('asks for JSON', () async {
      String? accept;
      final mockClient = MockClient((request) {
        accept = request.headers['Accept'];
        return mockResponse(
          '{"id":"g2bzFol8","rated":true,"variant":"standard","perf":"realTime",'
          '"createdAt":1673553626465,"lastMoveAt":1673553936657,"status":"resign",'
          '"players":{"sente":{"rating":1751},"gote":{"rating":1767}},"winner":"gote",'
          '"moves":"7g7f 3c3d"}',
          200,
        );
      });

      final container = await lichessClientContainer(mockClient);
      final game = await container.read(gameRepositoryProvider).getGame(const GameId('g2bzFol8'));

      expect(accept, 'application/json');
      expect(game.steps.length, 3);
    });
  });

  group('GameRepository.getFullId', () {
    test('finds the id of the player', () async {
      final mockClient = MockClient((request) {
        return request.url.path == '/g2bzFol8'
            ? mockResponse('{"game":{"id":"g2bzFol8"},"player":{"id":"wxyz"}}', 200)
            : mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final fullId = await container
          .read(gameRepositoryProvider)
          .getFullId(const GameId('g2bzFol8'));

      expect(fullId, const GameFullId('g2bzFol8wxyz'));
    });
  });

  group('GameRepository.getUserGames', () {
    test('json read, full example', () async {
      const response = '''
{"id":"Huk88k3D","rated":false,"variant":"standard","perf":"realTime","createdAt":1673716450321,"lastMoveAt":1673716450321,"status":"noStart","players":{"sente":{"user":{"name":"MightyNanook","id":"mightynanook"},"rating":1116,"provisional":true},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1772}},"winner":"gote","clock":{"initial":300,"increment":0,"byoyomi":10,"periods":1,"totalTime":550},"lastSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1","tournament":"ZZQ9tunK"}
{"id":"g2bzFol8","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553626465,"lastMoveAt":1673553936657,"status":"resign","players":{"sente":{"user":{"name":"SchallUndRausch","id":"schallundrausch"},"rating":1751,"ratingDiff":-5},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1767,"ratingDiff":5}},"winner":"gote","clock":{"initial":180,"increment":2,"byoyomi":0,"periods":1,"totalTime":300},"lastSfen":"l2gk1sn1/2s3g1l/1r2ppb1p/1ppp2pp1/p4P3/1P2P1PPP/PSP+n2G2/R6S1/LNBGK2NL w p 42","lastMove":"8h7i"}
{"id":"9WLmxmiB","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553299064,"lastMoveAt":1673553615438,"status":"resign","players":{"sente":{"user":{"name":"Dr-Alaakour","id":"dr-alaakour"},"rating":1806,"ratingDiff":5},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1772,"ratingDiff":-5}},"winner":"sente","clock":{"initial":180,"increment":0,"byoyomi":10,"periods":1,"totalTime":430},"lastSfen":"l1g1k2n1/1s4rsl/4ppbgp/1ppp2pp1/p4P2P/1P2+n1PP1/P1P3NGL/SBRG5/LN2K1S2 b 2p 63","lastMove":"6b3b"}
''';

      final mockClient = MockClient((request) {
        if (request.url.path == '/api/games/user/testUser') {
          return mockResponse(response, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(gameRepositoryProvider);

      final result = await repo.getUserGames(const UserId('testUser'));
      expect(result, isA<IList<LightExportedGameWithPov>>());
      expect(result.length, 3);
      expect(result[0].game.id, const GameId('Huk88k3D'));
      expect(result[0].game.tournamentId, const TournamentId('ZZQ9tunK'));
      expect(result[1].game.tournamentId, isNull);
      expect(result[0].game.clock, const ClockConfig(300, byoyomi: 10));
      expect(result[1].game.clock, const ClockConfig(180, increment: 2));
      expect(result[1].game.lastMove?.usi, '8h7i');
      expect(result[1].pov, Side.gote);
    });
  });

  group('GameRepository.getGamesByIds', () {
    test('json read, full example', () async {
      const response = '''
{"id":"Huk88k3D","rated":false,"variant":"standard","perf":"realTime","createdAt":1673716450321,"lastMoveAt":1673716450321,"status":"noStart","players":{"sente":{"user":{"name":"MightyNanook","id":"mightynanook"},"rating":1116,"provisional":true},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1772}},"winner":"gote","clock":{"initial":300,"increment":0,"byoyomi":10,"periods":1,"totalTime":550},"lastSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1","tournament":"ZZQ9tunK"}
{"id":"g2bzFol8","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553626465,"lastMoveAt":1673553936657,"status":"resign","players":{"sente":{"user":{"name":"SchallUndRausch","id":"schallundrausch"},"rating":1751,"ratingDiff":-5},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1767,"ratingDiff":5}},"winner":"gote","clock":{"initial":180,"increment":2,"byoyomi":0,"periods":1,"totalTime":300},"lastSfen":"l2gk1sn1/2s3g1l/1r2ppb1p/1ppp2pp1/p4P3/1P2P1PPP/PSP+n2G2/R6S1/LNBGK2NL w p 42","lastMove":"8h7i"}
{"id":"9WLmxmiB","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553299064,"lastMoveAt":1673553615438,"status":"resign","players":{"sente":{"user":{"name":"Dr-Alaakour","id":"dr-alaakour"},"rating":1806,"ratingDiff":5},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1772,"ratingDiff":-5}},"winner":"sente","clock":{"initial":180,"increment":0,"byoyomi":10,"periods":1,"totalTime":430},"lastSfen":"l1g1k2n1/1s4rsl/4ppbgp/1ppp2pp1/p4P2P/1P2+n1PP1/P1P3NGL/SBRG5/LN2K1S2 b 2p 63","lastMove":"6b3b"}
''';

      final ids = ISet(const {GameId('Huk88k3D'), GameId('g2bzFol8'), GameId('9WLmxmiB')});

      final mockClient = MockClient((request) {
        if (request.url.path == '/games/export/_ids') {
          return mockResponse(response, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(gameRepositoryProvider);
      final result = await repo.getGamesByIds(ids);

      expect(result, isA<IList<LightExportedGame>>());
      expect(result.length, 3);
      expect(result[0].id, const GameId('Huk88k3D'));
    });
  });

  group('GameRepository.getGame', () {
    test('game with clocks', () async {
      const testResponse = '''
{"id":"qVChCOTc","rated":false,"source":"lobby","variant":"standard","perf":"realTime","createdAt":1673443822389,"lastMoveAt":1673444036416,"status":"mate","players":{"sente":{"user":{"name":"veloce","patron":true,"id":"veloce"},"rating":1435,"provisional":true},"gote":{"aiLevel":1}},"winner":"sente","moves":"7i7h 3a4b 8g8f 7a7b 7h8g 6c6d 2h6h 7c7d 8h7i 4a3b 6h9h 8a7c 8g7f 3c3d 1g1f 2b3c 7i8h 8c8d 3i2h 8b8c 4i3h 4b3a 5g5f 9c9d 4g4f 7b6c 2h1g 2c2d 3g3f 1a1b 2g2f 9d9e 4f4e 6c7b 7f8g 7c6e 1g2h 6e5g+ 3h3g 5g6g 8h7i 3a2b 1i1g 7b8a 1f1e 8c7c 3g2g 6g6f 9h7h 6f5f 6i5h 6a7a 5h6h 8a8b 2i3g 7c6c 7i8h 6c6b 8g9h 3b2c 2h3i 6b3b 7h7i 8b8c 2g2h 9a9d 7i6i 7a6a 2h1h 3b6b 3i4h 7d7e 1g1f 6b6c 1h1i 6c6b 9h8g 8c7d 6h5h 5f5e 8g7h 6b9b 6i6d 9b9a 6d7d 5e6f 7d7c+ 3c5e 7c5c P*5b S*4b","clock":{"initial":300,"increment":0,"byoyomi":0,"periods":1,"totalTime":300},"clocks":[30000,30000,29726,29689,29378,29304,28956,29104,28719,28830,28408,28482,28023,28060,27823,27823,27549,27512,27201,27127,26779,26927,26542,26653,26231,26305,25846,25883,25646,25646,25372,25335,25024,24950,24602,24750,24365,24476,24054,24128,23669,23706,23469,23469,23195,23158,22847,22773,22425,22573,22188,22299,21877,21951,21492,21529,21292,21292,21018,20981,20670,20596,20248,20396,20011,20122,19700,19774,19315,19352,19115,19115,18841,18804,18493,18419,18071,18219,17834,17945,17523,17597,17138,17175,16938,16938,16664,16627,16316,16242,15894]}
''';

      final mockClient = MockClient((request) {
        if (request.url.path == '/game/export/qVChCOTc') {
          return mockResponse(testResponse, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(gameRepositoryProvider);
      final game = await repo.getGame(const GameId('qVChCOTc'));

      expect(game, isA<ExportedGame>());

      expect(game.data.id, const GameId('qVChCOTc'));
      expect(game.status, GameStatus.mate);
      expect(game.steps, hasLength(92));
      expect(game.clocks, hasLength(91));
      expect(game.lastPosition.isCheckmate, isTrue);
    });

    test('imported game', () async {
      const testResponse = '''
{"id":"aBcDeFgH","rated":false,"source":"import","variant":"standard","perf":"realTime","createdAt":1673443822389,"lastMoveAt":1673444036416,"status":"resign","players":{"sente":{"name":"Habu Yoshiharu"},"gote":{"name":"Fujii Sota"}},"winner":"sente","moves":"7g7f 3c3d 2g2f"}
''';

      final mockClient = MockClient((request) {
        if (request.url.path == '/game/export/aBcDeFgH') {
          return mockResponse(testResponse, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(gameRepositoryProvider);
      final game = await repo.getGame(const GameId('aBcDeFgH'));

      expect(game.source, GameSource.import);
      expect(game.data.isImported, true);
      expect(game.sente.name, 'Habu Yoshiharu');
      expect(game.clocks, isNull);
    });
  });
}
