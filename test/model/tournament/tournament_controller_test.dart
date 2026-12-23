import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_container.dart';

const _tournamentId = TournamentId('tourn001');
const _gameId = 'featured';
const _nextGameId = 'feature2';
const _sfenBefore = 'ls1gk2n1/6gsl/1r2ppb1p/1ppp2pp1/p4P3/1P2P1PPP/PSP+n2G1L/R6S1/LNBGK2N1 b p 45';
const _sfenAfter =
    'l1g1k2n1/1s1r2gsl/4ppb1p/1ppp2pp1/p4P2P/1P2+n1PP1/PSP3NGL/1BRG3S1/LN2K4 b 2p 59';

/// Exposes the socket handler so the race can be driven deterministically.
class _TestTournamentController(super.id) extends TournamentController {
  void dispatch(SocketEvent event) => handleSocketEvent(event);
}

final _controllerProvider = AsyncNotifierProvider.autoDispose
    .family<_TestTournamentController, TournamentState, TournamentId>(
      _TestTournamentController.new,
      name: 'TestTournamentControllerProvider',
    );

String _featuredGameJson(String sfen, {String gameId = _gameId}) =>
    '''
  "featured": {
    "id": "$gameId",
    "sfen": "$sfen",
    "color": "sente",
    "lastMove": "7b8a",
    "sente": { "name": "Sente", "id": "sente", "rank": 1, "rating": 1812 },
    "gote": { "name": "Gote", "id": "gote", "rank": 2, "rating": 1790 }
  }''';

String _tournamentJson(String sfen) =>
    '''
{
  "id": "$_tournamentId",
  "socketVersion": 0,
  "nbPlayers": 10,
  "fullName": "Test Arena",
  "createdBy": "lishogi",
  "startsAt": "2024-04-20T10:00:00.000Z",
  "system": "arena",
  "clock": { "limit": 60, "increment": 0, "byoyomi": 10 },
  "minutes": 60,
  "rated": true,
  "isStarted": true,
  "perf": { "icon": "C", "name": "Shogi" },
  "variant": "standard",
  ${_featuredGameJson(sfen)},
  "verdicts": { "list": [], "accepted": true },
  "standing": { "page": 1, "players": [] }
}
''';

String _reloadJson(String sfen, {String gameId = _gameId}) =>
    '''
{
  "nbPlayers": 10,
  "standing": { "page": 1, "players": [] },
  ${_featuredGameJson(sfen, gameId: gameId)}
}
''';

void _keepAlive(ProviderContainer container) {
  final subscription = container.listen(_controllerProvider(_tournamentId), (_, _) {});
  addTearDown(subscription.close);
}

void main() {
  test('a SFEN received during an in-flight reload is not clobbered by the stale '
      'snapshot the reload captured', () async {
    final reloadResponse = Completer<http.Response>();

    final client = MockClient((request) {
      if (request.url.queryParameters['partial'] == 'true') {
        return reloadResponse.future;
      }
      if (request.url.path == '/tournament/$_tournamentId') {
        return Future.value(http.Response(_tournamentJson(_sfenBefore), 200));
      }
      return Future.value(http.Response('', 404));
    });

    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(() => client);
        }),
      },
    );

    _keepAlive(container);
    final notifier = container.read(_controllerProvider(_tournamentId).notifier);
    await container.read(_controllerProvider(_tournamentId).future);
    expect(notifier.state.requireValue.featuredGame!.sfen, _sfenBefore);

    // A reload event makes the controller capture the current snapshot and start
    // the HTTP request, which we hold open with a completer.
    notifier.dispatch(const SocketEvent(topic: 'reload'));
    await Future<void>.delayed(Duration.zero);

    // A newer move arrives over the socket while the reload request is in flight.
    notifier.dispatch(
      const SocketEvent(topic: 'sfen', data: {'id': _gameId, 'sfen': _sfenAfter, 'lm': '6c6b'}),
    );
    expect(notifier.state.requireValue.featuredGame!.sfen, _sfenAfter);

    // The reload response arrives, carrying the previous move's SFEN.
    reloadResponse.complete(http.Response(_reloadJson(_sfenBefore), 200));
    await Future<void>.delayed(Duration.zero);

    // The fresher websocket SFEN must win over the stale reload snapshot.
    expect(notifier.state.requireValue.featuredGame!.sfen, _sfenAfter);
  });

  test('an older overlapping reload cannot revert a newer featured game', () async {
    final first = Completer<http.Response>();
    final second = Completer<http.Response>();
    final responses = [first, second];

    final client = MockClient((request) {
      if (request.url.queryParameters['partial'] == 'true') {
        return responses.removeAt(0).future;
      }
      if (request.url.path == '/tournament/$_tournamentId') {
        return Future.value(http.Response(_tournamentJson(_sfenBefore), 200));
      }
      return Future.value(http.Response('', 404));
    });

    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(() => client);
        }),
      },
    );

    _keepAlive(container);
    final notifier = container.read(_controllerProvider(_tournamentId).notifier);
    await container.read(_controllerProvider(_tournamentId).future);

    // Two reload events fire before either request completes.
    notifier.dispatch(const SocketEvent(topic: 'reload'));
    await Future<void>.delayed(Duration.zero);
    notifier.dispatch(const SocketEvent(topic: 'reload'));
    await Future<void>.delayed(Duration.zero);

    // The newer response (second request) introduces a new featured game.
    second.complete(http.Response(_reloadJson(_sfenAfter, gameId: _nextGameId), 200));
    await Future<void>.delayed(Duration.zero);
    expect(notifier.state.requireValue.featuredGame!.id.value, _nextGameId);

    // The older response (first request) arrives late, carrying the old game.
    first.complete(http.Response(_reloadJson(_sfenBefore, gameId: _gameId), 200));
    await Future<void>.delayed(Duration.zero);

    // It must be ignored, so the socket keeps watching the current game.
    expect(notifier.state.requireValue.featuredGame!.id.value, _nextGameId);
  });

  test('finds the game to play from a redirect, or from its short id', () async {
    const first = GameFullId('game0001abcd');
    const second = GameFullId('game0002efgh');
    var currentGameId = 'null';
    final rounds = <String>[];
    final client = MockClient((request) async {
      final path = request.url.path;
      if (request.url.queryParameters['partial'] == 'true') {
        return http.Response('{"nbPlayers": 10, "me": {"rank": 3, "gameId": $currentGameId}}', 200);
      }
      if (path == '/tournament/$_tournamentId') {
        return http.Response(_tournamentJson(_sfenBefore), 200);
      }
      if (path == '/${second.gameId}') {
        rounds.add(path);
        return http.Response('{"game": {"id": "${second.gameId}"}, "player": {"id": "efgh"}}', 200);
      }
      return http.Response('', 404);
    });
    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => client),
        ),
      },
    );
    _keepAlive(container);
    final notifier = container.read(_controllerProvider(_tournamentId).notifier);
    GameFullId? currentGame() => notifier.state.requireValue.currentGame;
    Future<void> reload() async {
      notifier.dispatch(const SocketEvent(topic: 'reload'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    await container.read(_controllerProvider(_tournamentId).future);
    expect(currentGame(), isNull);

    notifier.dispatch(SocketEvent(topic: 'redirect', data: first.value));
    expect(currentGame(), first);

    // A reload from before the pairing, then one with the same game: nothing new.
    await reload();
    currentGameId = '"${first.gameId}"';
    await reload();
    expect(currentGame(), first);
    expect(rounds, isEmpty);

    // The redirect of the next game was missed.
    currentGameId = '"${second.gameId}"';
    await reload();
    expect(currentGame(), second);
    expect(rounds, hasLength(1));
  });
}
