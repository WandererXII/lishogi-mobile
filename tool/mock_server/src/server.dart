import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartshogi/dartshogi.dart' show Side;

import 'analysis.dart';
import 'http.dart';
import 'network.dart';
import 'round.dart';
import 'routes/account.dart';
import 'routes/articles.dart';
import 'routes/forum.dart';
import 'routes/games.dart';
import 'routes/inbox.dart';
import 'routes/learn.dart';
import 'routes/lobby.dart';
import 'routes/mock.dart';
import 'routes/puzzles.dart';
import 'routes/studies.dart';
import 'routes/tournaments.dart';
import 'routes/tv.dart';
import 'routes/users.dart';
import 'sockets.dart';
import 'users.dart';
import 'world.dart';

/// Answers the requests and the sockets of the app.
class MockServer({final void Function(String line) log = _noLog}) {
  this {
    addMockRoutes(router, world, network);
    addAccountRoutes(router, world);
    addUserRoutes(router, world);
    addInboxRoutes(router, world);
    addLearnRoutes(router, world);
    addLobbyRoutes(router, world);
    addTvRoutes(router, world);
    addPuzzleRoutes(router, world);
    addStudyRoutes(router, world);
    addTournamentRoutes(router, world);
    addForumRoutes(router, world);
    addArticleRoutes(router, world);
    // Last: `/:gameId` matches any path of one segment.
    addGameRoutes(router, world);
  }

  final world = World();
  final network = Network();
  final router = Router();
  static void _noLog(String line) {}

  /// Listens on this machine only.
  Future<HttpServer> start(int port) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    router.get(
      '/api/mobile/sockets',
      (request) => Reply.json({
        'domains': ['localhost:${server.port}'],
      }),
    );
    // The app looks here whether it is online.
    router.get('/', (request) => const Reply.text('Mock server'));
    world
      ..startTv()
      ..tournaments.start();
    server.listen((request) => unawaited(_handle(request)));
    return server;
  }

  (User?, String?) _authenticate(HttpRequest request) {
    final header = request.headers.value(HttpHeaders.authorizationHeader) ?? '';
    if (!header.startsWith('Bearer ')) return (null, null);
    // The app may add the signature of the token.
    final token = header.substring('Bearer '.length).split(':').first;
    return (world.userOfToken(token), token);
  }

  Future<void> _handle(HttpRequest raw) async {
    final path = raw.uri.path;
    final isMock = path.startsWith('/mock');
    try {
      if (network.isOffline && !isMock) {
        (await raw.response.detachSocket(writeHeaders: false)).destroy();
        return;
      }
      if (WebSocketTransformer.isUpgradeRequest(raw)) {
        await _handleSocket(raw);
        return;
      }
      if (!isMock && network.delay > Duration.zero) await Future<void>.delayed(network.delay);
      final reply = await _reply(raw, isMock: isMock);
      raw.response
        ..statusCode = reply.status
        ..headers.set(HttpHeaders.contentTypeHeader, reply.contentType);
      reply.headers.forEach(raw.response.headers.set);
      if (reply.status != 204) raw.response.add(reply.bytes ?? utf8.encode(reply.body));
      await raw.response.close();
      log('${raw.method} ${raw.uri} ${reply.status}');
    } on SocketException catch (e) {
      log('$path $e');
    } on HttpException catch (e) {
      log('$path $e');
    }
  }

  Future<Reply> _reply(HttpRequest raw, {required bool isMock}) async {
    final body = await utf8.decodeStream(raw);
    if (!isMock) {
      if (network.takeFailure(raw.uri.path) case final status?) {
        return Reply.error(status, 'Asked for by /mock/network');
      }
    }
    final found = router.find(raw.method == 'HEAD' ? 'GET' : raw.method, raw.uri);
    if (found == null) {
      log('NOT MOCKED ${raw.method} ${raw.uri} $body');
      return Reply.notFound;
    }
    final (handler, params) = found;
    final (user, token) = _authenticate(raw);
    final request = MockRequest(raw, body: body, user: user, token: token)..params = params;
    try {
      return await handler(request);
    } on Reply catch (reply) {
      return reply;
    } catch (e, stackTrace) {
      log('ERROR ${raw.method} ${raw.uri} $e\n$stackTrace');
      return const Reply.error(500, 'The mock failed');
    }
  }

  // Sockets

  Future<void> _handleSocket(HttpRequest raw) async {
    final segments = raw.uri.pathSegments;
    final (user, _) = _authenticate(raw);
    final seat = _seat(segments, user);
    if (seat == null) {
      log('WS ${raw.uri} 404');
      raw.response.statusCode = 404;
      await raw.response.close();
      return;
    }
    log('WS ${raw.uri} as ${user?.name ?? 'anonymous'}');
    final client = Client(
      // OkHttp refuses the parameters of the compression that dart:io offers.
      await WebSocketTransformer.upgrade(raw, compression: CompressionOptions.compressionOff),
      path: raw.uri.path,
      sri: raw.uri.queryParameters['sri'] ?? '',
      user: user,
    );
    world.clients.add(client);
    seat.join(client, int.tryParse(raw.uri.queryParameters['v'] ?? ''));
    client.socket.listen(
      (data) => _onMessage(client, data as String, seat),
      onDone: () {
        log('WS closed ${client.path}');
        world.clients.remove(client);
        if (client.path.startsWith('/lobby')) world.removeHooksOf(client.sri);
        seat.leave(client);
      },
    );
  }

  /// What a client does on the channel of the path [segments], null if it may not be there.
  _Seat? _seat(List<String> segments, User? user) {
    switch (segments) {
      case ['play', final fullId, _] when fullId.length == 12:
        final round = world.rounds[fullId.substring(0, 8)];
        final side = round?.game.sideOfPlayerId(fullId.substring(8));
        if (round == null || side == null) return null;
        final player = round.game.player(side).user;
        if (player != null && player != user) return null;
        return _roundSeat(round, side);
      case ['watch', final gameId, _, _]:
        final round = world.rounds[gameId];
        return round == null ? null : _roundSeat(round, null);
      case ['challenge', final id, 'socket', _]:
        final room = world.challenges[id]?.room;
        return room == null
            ? null
            : (
                join: (client, since) => room.join((client: client, side: null), since: since),
                leave: room.leave,
                onMessage: (_, _, _) {},
              );
      case ['study', final id, 'socket', _]:
        final study = world.studies.all[id];
        if (study == null || !study.isVisibleTo(user)) return null;
        return (
          join: (client, since) => study.room.join((client: client, side: null), since: since),
          leave: study.room.leave,
          onMessage: (client, type, data) => world.studies.onMessage(study, client, type, data),
        );
      case ['tournament', final id, 'socket', _]:
        final tournament = world.tournaments.all[id];
        if (tournament == null) return null;
        return (
          join: (client, since) => tournament.room.join((client: client, side: null), since: since),
          leave: tournament.room.leave,
          onMessage: (client, type, data) =>
              world.tournaments.onMessage(tournament, client, type, data),
        );
      case ['play' || 'watch' || 'challenge' || 'study' || 'tournament', ...]:
        return null;
      // The site, the lobby, and the channels that are not mocked: they get the common messages.
      default:
        return (join: (_, _) {}, leave: (_) {}, onMessage: _onLobbyMessage);
    }
  }

  void _onMessage(Client client, String text, _Seat seat) {
    final Json? json;
    try {
      json = jsonDecode(text) as Json?;
    } on FormatException {
      log('WS ${client.path} UNEXPECTED $text');
      return;
    }
    final type = json?['t'];
    if (json == null || type == 'p') {
      if (client.path.startsWith('/lobby')) {
        client.send('n', world.clients.length + 120, {
          'r': world.games.where((game) => game.isPlayable && game.clock != null).length + 14,
        });
      } else {
        client.sendRaw('0');
      }
      return;
    }
    log('WS ${client.path.split('/')[1]} <- $text');
    final data = json['d'];
    switch (type! as String) {
      case 'startWatching':
        for (final id in '$data'.split(' ')) {
          final game = world.rounds[id]?.game;
          if (game == null) continue;
          client.watchedGames.add(id);
          world.sendPosition(client, game);
        }
      case 'startWatchingTvChannels':
        client.watchesTv = true;
      case 'following_onlines':
        final friends = [
          for (final id in client.user?.following ?? const <String>{})
            if (world.users[id] case final friend? when friend.isOnline) friend,
        ];
        client.sendRaw(
          jsonEncode({
            't': 'following_onlines',
            'd': [
              for (final friend in friends) [?friend.title, friend.name].join(' '),
            ],
            'playing': [
              for (final friend in friends)
                if (world.currentGamesOf(friend).any((game) => game.clock != null)) friend.id,
            ],
            'patrons': [
              for (final friend in friends)
                if (friend.isPatron) friend.id,
            ],
          }),
        );
      case 'evalGet':
        if (cloudEval(data! as Json) case final hit?) client.send('evalHit', hit);
      case final type:
        if (!world.inbox.onMessage(client, type, data)) seat.onMessage(client, type, data);
    }
  }

  void _onLobbyMessage(Client client, String type, Object? data) {
    switch (type) {
      case 'joinSeek':
        final seek = world.seeks.where((seek) => seek.id == data).firstOrNull;
        if (seek == null || client.user == null || seek.user == client.user) return;
        world
          ..removeSeek(seek.id)
          ..pair(
            client.sri,
            user: client.user,
            clock: null,
            days: seek.days,
            rated: seek.rated,
            color: switch (seek.color) {
              'sente' => 'gote',
              'gote' => 'sente',
              _ => 'random',
            },
            opponent: seek.user,
          );
      case 'hookIn':
        client.send('hooks', [for (final hook in world.hooks.values) hook.jsonFor(client)]);
      case 'join':
        final hook = world.hooks[data];
        if (hook == null ||
            hook.sri == client.sri ||
            (hook.user == null) != (client.user == null)) {
          return;
        }
        world
          ..removeHooksOf(client.sri)
          ..removeHook(hook.id)
          ..pair(
            client.sri,
            user: client.user,
            clock: hook.clock,
            rated: hook.rated,
            rule: hook.rule,
            color: switch (hook.color) {
              'sente' => 'gote',
              'gote' => 'sente',
              _ => 'random',
            },
            opponent: hook.user,
          );
      case 'cancel':
        world.removeHooksOf(client.sri);
      case 'cancelSeek':
        world.removeSeek('$data');
    }
  }
}

_Seat _roundSeat(Round round, Side? side) => (
  join: (client, since) => round.join(client, side, since: since),
  leave: round.leave,
  onMessage: round.onMessage,
);

typedef _Seat = ({
  void Function(Client client, int? since) join,
  void Function(Client client) leave,
  void Function(Client client, String type, Object? data) onMessage,
});
