import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';

import '../game.dart';
import '../http.dart';
import '../round.dart';
import '../world.dart';

/// Rounds, exports and lists of games.
void addGameRoutes(Router router, World world) {
  Json export(Game game, MockRequest request, {bool isList = false}) => game.exportJson(
    viewer: request.user,
    withMoves: request.query['moves'] != 'false',
    withEvals: request.query['evals'] == 'true' || (!isList && request.query['evals'] != 'false'),
    withClocks: request.query['clocks'] == '1' || request.query['clocks'] == 'true',
    withLastSfen: request.query['lastSfen'] == '1' || request.query['lastSfen'] == 'true',
    withBookmarked:
        request.query['withBookmarked'] == '1' || request.query['withBookmarked'] == 'true',
  );

  /// The page of games that ended before `until`.
  Iterable<Game> page(Iterable<Game> games, MockRequest request) {
    final until = request.queryInt('until');
    return games
        .where((game) => until == null || game.createdAt.millisecondsSinceEpoch <= until)
        .take(request.queryInt('max') ?? 30);
  }

  router
    ..get('/game/export/:file', (request) {
      final file = request.param('file');
      final game = world.roundOf(file.length < 8 ? file : file.substring(0, 8)).game;
      if (file.endsWith('.kif') || !request.acceptsJson) {
        return Reply.text('# KIF is not mocked\n${game.moves.map((move) => move.usi).join(' ')}\n');
      }
      return Reply.json(export(game, request));
    })
    ..post('/games/export/_ids', (request) {
      final ids = request.body.split(',').map((id) => id.trim());
      return Reply.ndjson([
        for (final id in ids)
          if (world.rounds[id] case final round?) export(round.game, request, isList: true),
      ]);
    })
    ..get('/api/games/export/bookmarks', (request) {
      final me = request.me;
      final games = world.finishedGamesOf(me).where((game) => me.bookmarks.contains(game.id));
      return Reply.ndjson(page(games, request).map((game) => export(game, request, isList: true)));
    })
    ..get('/api/games/user/:name', (request) {
      final user = world.users[request.param('name').toLowerCase()];
      if (user == null) return Reply.notFound;
      final color = request.query['color'];
      final perfs = request.query['perfType']?.split(',');
      final vs = world.users[request.query['vs']?.toLowerCase()];
      final games = world
          .finishedGamesOf(user)
          .where(
            (game) =>
                (color == null || game.sideOf(user)!.name == color) &&
                (perfs == null || perfs.contains(game.perf)) &&
                (vs == null || game.sideOf(vs) != null),
          );
      return Reply.ndjson(page(games, request).map((game) => export(game, request, isList: true)));
    })
    ..get('/api/mobile/my-games', (request) {
      final me = request.me;
      return Reply.json([
        for (final id in (request.query['ids'] ?? '').split(','))
          if (world.rounds[id] case final round?)
            if (round.game.sideOf(me) case final side?) round.jsonFor(side, viewer: me),
      ]);
    })
    ..post('/bookmark/:gameId', (request) {
      final id = world.roundOf(request.param('gameId')).game.id;
      final bookmarks = request.me.bookmarks;
      final isWanted = request.query['v'] == null
          ? !bookmarks.contains(id)
          : request.query['v'] == '1';
      isWanted ? bookmarks.add(id) : bookmarks.remove(id);
      return const Reply.empty();
    })
    ..post('/:gameId/request-analysis', (request) {
      request.me;
      final status = world.roundOf(request.param('gameId')).requestAnalysis();
      return status == 204 ? const Reply.empty() : Reply.error(status, 'No analysis');
    })
    ..post('/:gameId/forecasts', (request) => _saveForecasts(world, request))
    ..post('/:gameId/forecasts/:usi', (request) {
      final (round, side) = _roundOfUser(world, request);
      if (round.game.turn != side || !round.play(request.param('usi'))) {
        return const Reply.error(400, 'Not a legal move');
      }
      return _saveForecasts(world, request);
    })
    ..get('/:gameId/:color', (request) {
      final color = request.param('color');
      if (color != 'sente' && color != 'gote') return Reply.notFound;
      final round = world.roundOf(request.param('gameId'));
      return Reply.json(
        round.jsonFor(null, orientation: color == 'gote' ? .gote : .sente, viewer: request.user),
      );
    })
    // Has to come after all the routes of one segment.
    ..get('/:gameId', (request) {
      final id = request.param('gameId');
      final me = request.user;
      if (id.length == 12) {
        final (round, side) = _playerOf(world, id);
        // The full id of a user is only good for that user.
        final user = round.game.player(side).user;
        if (user != null && user != me) return Reply.notFound;
        return Reply.json(round.jsonFor(side, viewer: me));
      }
      final round = world.roundOf(id);
      return Reply.json(round.jsonFor(round.game.sideOf(me), viewer: me));
    });
}

(Round, Side) _playerOf(World world, String fullId) {
  if (fullId.length != 12) throw Reply.notFound;
  final round = world.roundOf(fullId.substring(0, 8));
  final side = round.game.sideOfPlayerId(fullId.substring(8));
  return side == null ? throw Reply.notFound : (round, side);
}

(Round, Side) _roundOfUser(World world, MockRequest request) {
  final round = world.roundOf(request.param('gameId'));
  final side = round.game.sideOf(request.me);
  return side == null ? throw Reply.notFound : (round, side);
}

Reply _saveForecasts(World world, MockRequest request) {
  final (round, side) = _roundOfUser(world, request);
  final steps = (jsonDecode(request.body) as List<Object?>).cast<List<Object?>>();
  if (steps.isEmpty) {
    round.game.forecasts.remove(side);
    return Reply.json({'none': true});
  }
  round.game.forecasts[side] = steps;
  return Reply.json({'steps': steps});
}
