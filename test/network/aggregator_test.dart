import 'package:deep_pick/deep_pick.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/ongoing_game.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tv/tv_repository.dart';
import 'package:lichess_mobile/src/model/user/streamer.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../test_container.dart';
import '../test_helpers.dart';
import 'fake_http_client_factory.dart';
import 'http_test.dart';

void main() {
  setUp(() {
    FakeClient.reset();
  });

  Future<Aggregator> fakeClientAggregator() async {
    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(() => FakeClient());
        }),
      },
    );
    return await container.read(aggregatorProvider);
  }

  Future<Aggregator> mockClientAggregator(MockClient client) async {
    final container = await lichessClientContainer(client);
    return await container.read(aggregatorProvider);
  }

  final String aggrInterval = '${kAggregationInterval.inMilliseconds}ms';

  group('Aggregator', () {
    test(
      'if only one request is made within $aggrInterval, it will make an atomic request',
      () async {
        final aggregator = await fakeClientAggregator();
        final uri = Uri(path: '/api/test');

        final response = await aggregator.readJson(uri, atomicMapper: (data) => data);

        final requests = FakeClient.verifyRequests();
        expect(requests.length, 1);
        expect(requests.first.url.path, uri.path);
        expect(response, isNotNull);
      },
    );

    test(
      'non supported uris will not aggregate and make atomic request after $aggrInterval',
      () async {
        final aggregator = await fakeClientAggregator();

        final uri1 = Uri(path: '/api/test1');
        final uri2 = Uri(path: '/api/test2');

        fakeAsync((async) {
          aggregator.readJson(uri1, atomicMapper: (data) => data);
          aggregator.readJson(uri2, atomicMapper: (data) => data);

          async.elapse(kAggregationInterval);

          // Check that the requests were made separately
          final requests = FakeClient.verifyRequests();
          expect(requests.length, 2);
        });
      },
    );

    test('supported uris will still aggregate if the group is not complete but has more than half of the target group', () async {
      int requestsCount = 0;

      final mockClient = MockClient((request) {
        requestsCount++;
        if (request.url.path == '/api/mobile/home') {
          return mockResponse(homeEndpointResponse, 200);
        }
        return mockResponse('', 404);
      });

      final aggregator = await mockClientAggregator(mockClient);

      final [account, recentGames, challenges, inbox] = await Future.wait([
        aggregator.readJson(
          Uri(path: '/api/account', queryParameters: {'playban': '1'}),
          atomicMapper: User.fromServerJson,
        ),
        aggregator.readNdJsonList(
          Uri(path: '/api/games/user/testuser'),
          mapper: LightExportedGame.fromServerJson,
        ),
        aggregator.readJson(
          Uri(path: '/challenge'),
          atomicMapper: (json) {
            final listPick = pick(json).required();
            final inward = listPick('in').asListOrEmpty(Challenge.fromPick);
            final outward = listPick('out').asListOrEmpty(Challenge.fromPick);

            return (inward: inward.lock, outward: outward.lock);
          },
        ),
        aggregator.readInt(Uri(path: '/inbox/unread-count')),
      ]);

      expect(requestsCount, 1);
      expect(account, isA<User>());
      expect(recentGames, isA<IList<LightExportedGame>>());
      expect(challenges, isA<ChallengesList>());
      expect(inbox, 5);
    });

    test('supported uris will not aggregate if group has less than half of target group', () async {
      int requestsCount = 0;

      final mockClient = MockClient((request) {
        requestsCount++;
        if (request.url.path == '/api/account') {
          return mockResponse(accountResponse, 200);
        }
        if (request.url.path == '/api/account/playing') {
          return mockResponse(ongoingGameResponse, 200);
        }
        return mockResponse('', 404);
      });

      final aggregator = await mockClientAggregator(mockClient);

      final accountUri = Uri(path: '/api/account', queryParameters: {'playban': '1'});
      final ongoingGamesUri = Uri(path: '/api/account/playing');

      final [account, ongoingGames] = await Future.wait([
        aggregator.readJson(
          accountUri,
          atomicMapper: User.fromServerJson,
          aggregatedMapper: (json) => User.fromServerJson(json as Map<String, dynamic>),
        ),
        aggregator.readJson(
          ongoingGamesUri,
          atomicMapper: ongoingGamesFromServerJson,
          aggregatedMapper: (json) {
            if (json is! List<dynamic>) {
              throw Exception('Could not read json object as {nowPlaying: []}');
            }
            return json
                .map((e) => OngoingGame.fromServerJson(e as Map<String, dynamic>))
                .where((e) => e.variant.isPlaySupported)
                .toIList();
          },
        ),
      ]);

      expect(requestsCount, 2);
      expect(account, isA<User>());
      expect(ongoingGames, isA<IList<OngoingGame>>());
    });

    test('asks again after a failure', () async {
      var isDown = true;
      var count = 2;
      final mockClient = MockClient(
        (request) => request.url.path != '/api/mobile/home'
            ? mockResponse('', 404)
            : isDown
            ? mockResponse('', 502)
            : mockResponse(
                '{"account": {}, "ongoingGames": {}, "challenges": {}, "tournaments": {}, '
                '"inbox": $count}',
                200,
              ),
      );
      final aggregator = await mockClientAggregator(mockClient);
      Future<int> refresh({bool withTournaments = false}) async {
        final [inbox as int, ...] = await Future.wait<Object>([
          aggregator.readInt(Uri(path: '/inbox/unread-count')),
          aggregator.readJson(Uri(path: '/challenge'), atomicMapper: (json) => json),
          aggregator.readJson(Uri(path: '/api/account/playing'), atomicMapper: (json) => json),
          aggregator.readJson(Uri(path: '/api/account'), atomicMapper: (json) => json),
          if (withTournaments)
            aggregator.readJson(Uri(path: '/tournament/featured'), atomicMapper: (json) => json),
        ]);
        return inbox;
      }

      // Neither the same requests nor others wait for the ones that failed.
      await expectLater(refresh(), throwsA(isA<ServerException>()));
      await expectLater(refresh(withTournaments: true), throwsA(isA<ServerException>()));
      isDown = false;
      expect(await refresh(), 2);
      count = 3;
      // Requests grouped otherwise bring newer data.
      expect(await refresh(withTournaments: true), 3);
    });

    test('aggregates watch endpoint', () async {
      int requestsCount = 0;

      final mockClient = MockClient((request) {
        requestsCount++;
        if (request.url.path == '/api/mobile/watch') {
          return mockResponse(watchEndpointResponse, 200);
        }
        return mockResponse('', 404);
      });

      final aggregator = await mockClientAggregator(mockClient);

      final tvUri = Uri(path: '/api/tv/channels');
      final streamerUri = Uri(path: '/streamer/live');

      final [channels, streamers] = await Future.wait([
        aggregator.readJson(tvUri, atomicMapper: tvChannelsFromServerJson),
        aggregator.readJsonList(streamerUri, mapper: Streamer.fromServerJson),
      ]);

      expect(requestsCount, 1);
      expect(channels, isA<TvChannels>());
      expect(streamers, isA<IList<Streamer>>());
    });

    test('aggregates home endpoint', () async {
      int requestsCount = 0;

      final mockClient = MockClient((request) {
        requestsCount++;
        if (request.url.path == '/api/mobile/home') {
          return mockResponse(homeEndpointResponse, 200);
        }
        return mockResponse('', 404);
      });

      final aggregator = await mockClientAggregator(mockClient);

      final accountUri = Uri(path: '/api/account', queryParameters: {'playban': '1'});
      final ongoingGamesUri = Uri(path: '/api/account/playing');
      final recentGamesUri = Uri(path: '/api/games/user/testuser');
      final challengesUri = Uri(path: '/challenge');
      final tournamentsUri = Uri(path: '/tournament/featured');
      final inboxUri = Uri(path: '/inbox/unread-count');

      final [
        account,
        ongoingGames,
        recentGames,
        challenges,
        tournaments,
        inbox,
      ] = await Future.wait([
        aggregator.readJson(
          accountUri,
          atomicMapper: User.fromServerJson,
          aggregatedMapper: (json) => User.fromServerJson(json as Map<String, dynamic>),
        ),
        aggregator.readJson(
          ongoingGamesUri,
          atomicMapper: ongoingGamesFromServerJson,
          aggregatedMapper: (json) {
            if (json is! List<dynamic>) {
              throw Exception('Could not read json object as {nowPlaying: []}');
            }
            return json
                .map((e) => OngoingGame.fromServerJson(e as Map<String, dynamic>))
                .where((e) => e.variant.isPlaySupported)
                .toIList();
          },
        ),
        aggregator.readNdJsonList(recentGamesUri, mapper: LightExportedGame.fromServerJson),
        aggregator.readJson(
          challengesUri,
          atomicMapper: (json) {
            final listPick = pick(json).required();
            final inward = listPick('in').asListOrEmpty(Challenge.fromPick);
            final outward = listPick('out').asListOrEmpty(Challenge.fromPick);

            return (inward: inward.lock, outward: outward.lock);
          },
        ),
        aggregator.readJson(
          tournamentsUri,
          atomicMapper: (Map<String, dynamic> json) =>
              pick(json, 'featured').asTournamentListOrThrow(),
        ),
        aggregator.readInt(inboxUri),
      ]);

      expect(requestsCount, 1);
      expect(account, isA<User>());
      expect(ongoingGames, isA<IList<OngoingGame>>());
      expect(recentGames, isA<IList<LightExportedGame>>());
      expect(challenges, isA<ChallengesList>());
      expect(tournaments, isA<IList<LightTournament>>());
      expect(inbox, 5);
    });
  });
}

const watchEndpointResponse = '''
{
  "tv": {
    "standard": {
        "color": "sente",
        "gameId": "H4DPx15L",
        "rating": 2454,
        "user": {"id": "shogiisfair", "name": "Shogiisfair", "title": "PRO"}
    },
    "computer": {
        "color": "sente",
        "gameId": "v3pIFdTz",
        "rating": 2115,
        "user": {"id": "gemivuk", "name": "gemivuk"}
    }
  },
  "streamers": [
    {
        "id": "lishogi",
        "name": "Lishogi",
        "patron": true,
        "stream": {
            "lang": "ja",
            "service": "twitch",
            "status": "Shogi with viewers"
        },
        "streamer": {
            "headline": "The home of official Lishogi content",
            "image": "https://lishogi1.org/image/streamer.webp",
            "name": "Lishogi",
            "twitch": "https://www.twitch.tv/lishogi"
        }
    }
  ]
}
''';

const homeEndpointResponse = '''
{
  "account": {
    "id": "testUser",
    "username": "testUser",
    "createdAt": 1290415680000,
    "seenAt": 1290415680000,
    "title": "GM",
    "patron": true,
    "perfs": {
      "realTime": {
        "games": 2340,
        "rating": 1681,
        "rd": 30,
        "prog": 10
      },
      "minishogi": {
        "games": 2340,
        "rating": 1677,
        "rd": 30,
        "prog": 10
      },
      "chushogi": {
        "games": 2340,
        "rating": 1618,
        "rd": 30,
        "prog": 10
      }
    },
    "profile": {
      "country": "FR",
      "location": "Lille",
      "bio": "test bio",
      "firstName": "John",
      "lastName": "Doe",
      "links": "http://test.com"
    }
  },
  "ongoingGames": [
    {
      "gameId": "rCRw1AuO",
      "fullId": "rCRw1AuOvonq",
      "color": "gote",
      "sfen": "3gk2n1/7sl/1s1rppbgp/lp1p2pp1/p1p2P2P/1P2+n1PPL/P1P3N2/SB1G1S2G/LN1RK4 b 2p 75",
      "hasMoved": true,
      "isMyTurn": false,
      "lastMove": "6b6c",
      "opponent": {
        "id": "philippe",
        "rating": 1790,
        "username": "Philippe"
      },
      "perf": "correspondence",
      "rated": false,
      "secondsLeft": 1209600,
      "source": "friend",
      "variant": {
        "key": "standard",
        "name": "Standard"
      }
    }
  ],
  "recentGames": [
    {"id":"Huk88k3D","rated":false,"variant":"standard","perf":"realTime","createdAt":1673716450321,"lastMoveAt":1673716450321,"status":"noStart","players":{"sente":{"user":{"name":"MightyNanook","id":"mightynanook"},"rating":1116,"provisional":true},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1772}},"initialSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1","winner":"gote","tournament":"ZZQ9tunK","clock":{"initial":300,"increment":0,"byoyomi":0,"periods":1,"totalTime":300},"lastSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1"},
    {"id":"g2bzFol8","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553626465,"lastMoveAt":1673553936657,"status":"resign","players":{"sente":{"user":{"name":"SchallUndRausch","id":"schallundrausch"},"rating":1751,"ratingDiff":-5},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1767,"ratingDiff":5}},"winner":"gote","clock":{"initial":180,"increment":2,"byoyomi":0,"periods":1,"totalTime":260},"lastSfen":"r2gk2n1/7sl/2+R1pp1gp/lp4pp1/p1p1bP2P/1P1+n2PPL/P1P3N2/1BS1GS3/LN2K3G b SP2p 89"},
    {"id":"9WLmxmiB","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553299064,"lastMoveAt":1673553615438,"status":"resign","players":{"sente":{"user":{"name":"Dr-Alaakour","id":"dr-alaakour"},"rating":1806,"ratingDiff":5},"gote":{"user":{"name":"Thibault","patron":true,"id":"thibault"},"rating":1772,"ratingDiff":-5}},"winner":"sente","clock":{"initial":180,"increment":0,"byoyomi":0,"periods":1,"totalTime":180},"lastSfen":"l2gk1sn1/2s3g1l/1r2ppb1p/1ppp2pp1/p4P3/1P2P1PPP/PSPP+n1G2/RB5S1/LN1GK2NL w - 40"}
  ],
  "challenges": {"in": [ { "socketVersion": 0, "id": "H9fIRZUk", "url": "https://lishogi.org/game/H9fIRZUk", "status": "created", "challenger": { "id": "bot1", "name": "Bot1", "rating": 1500, "title": "BOT", "provisional": true, "online": true, "lag": 4 }, "destUser": { "id": "bobby", "name": "Bobby", "rating": 1635, "title": "GM", "provisional": true, "online": true, "lag": 4 }, "variant": { "key": "standard", "name": "Standard" }, "rated": true, "timeControl": { "type": "clock", "limit": 600, "increment": 0, "byoyomi": 30, "periods": 1, "show": "10|30" }, "color": "random", "finalColor": "gote", "perf": { "icon": "", "name": "realTime" }, "direction": "out" } ], "out": [ { "socketVersion": 0, "id": "H9fIRZUk", "url": "https://lishogi.org/game/H9fIRZUk", "status": "created", "challenger": { "id": "bot1", "name": "Bot1", "rating": 1500, "title": "BOT", "provisional": true, "online": true, "lag": 4 }, "destUser": { "id": "bobby", "name": "Bobby", "rating": 1635, "title": "GM", "provisional": true, "online": true, "lag": 4 }, "variant": { "key": "standard", "name": "Standard" }, "rated": true, "timeControl": { "type": "clock", "limit": 600, "increment": 0, "byoyomi": 30, "periods": 1, "show": "10|30" }, "color": "random", "finalColor": "gote", "perf": { "icon": "", "name": "realTime" }, "direction": "out" } ] },
  "tournaments": {"featured": []},
  "inbox": 5
}
''';

const accountResponse = '''
{
  "id": "testUser",
    "username": "testUser",
    "createdAt": 1290415680000,
    "seenAt": 1290415680000,
    "title": "GM",
    "patron": true,
    "perfs": {
      "realTime": {
        "games": 2340,
        "rating": 1681,
        "rd": 30,
        "prog": 10
      },
      "correspondence": {
        "games": 2340,
        "rating": 1677,
        "rd": 30,
        "prog": 10
      },
      "minishogi": {
        "games": 2340,
        "rating": 1618,
        "rd": 30,
        "prog": 10
      }
    },
    "profile": {
      "country": "FR",
      "location": "Lille",
      "bio": "test bio",
      "firstName": "John",
      "lastName": "Doe",
      "links": "http://test.com"
    }
}
''';

const ongoingGameResponse = '''
{
  "nowPlaying": [
    {
      "gameId": "rCRw1AuO",
      "fullId": "rCRw1AuOvonq",
      "color": "gote",
      "sfen": "l1g1k2n1/1s4gsl/3rppb1p/1ppp2pp1/p4P2P/1P2+n1PP1/PSP3NGL/2RG3S1/LNB1K4 b 2p 57",
      "hasMoved": true,
      "isMyTurn": false,
      "lastMove": "7c6c",
      "opponent": {
        "id": "philippe",
        "rating": 1790,
        "username": "Philippe"
      },
      "perf": "correspondence",
      "rated": false,
      "secondsLeft": 1209600,
      "source": "friend",
      "variant": {
        "key": "standard",
        "name": "Standard"
      }
    }
  ]
}
''';
