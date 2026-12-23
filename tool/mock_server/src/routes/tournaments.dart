import 'dart:convert';

import '../http.dart';
import '../tournament.dart';
import '../world.dart';

/// The lists of tournaments, a tournament and its players.
void addTournamentRoutes(Router router, World world) {
  final tournaments = world.tournaments;

  router
    ..get('/tournament/featured', (_) => Reply.json(tournaments.featuredJson))
    ..get(
      '/api/tournament',
      (_) => Reply.json({
        'featured': [
          for (final status in <TournamentStatus>[.created, .started, .finished])
            for (final tournament in tournaments.withStatus(status)) tournament.baseJson,
        ],
      }),
    )
    ..get('/tournament/:id', (request) {
      final tournament = tournaments.of(request.param('id'));
      final me = request.user;
      return Reply.json({
        ...tournament.json(
          me: me,
          isPartial: request.query['partial'] == 'true',
          page: request.queryInt('page'),
          withVersion: request.query['socketVersion'] == '1',
        ),
        if (request.query['chat'] == '1' &&
            (tournament.password == null || tournament.competitors.containsKey(me?.id)))
          'chat': {'lines': tournament.chat, 'writeable': me != null},
      });
    })
    ..get('/tournament/:id/standing/:page', (request) {
      final tournament = tournaments.of(request.param('id'));
      if (!tournament.isArena) return Reply.notFound;
      return Reply.json(tournament.standing(int.parse(request.param('page'))));
    })
    ..get('/tournament/:id/player/:userId', (request) {
      final tournament = tournaments.of(request.param('id'));
      final competitor = tournament.competitors[request.param('userId')];
      return competitor == null ? Reply.notFound : Reply.json(tournament.playerJson(competitor));
    })
    ..get('/tournament/:id/team/:teamId', (request) {
      final tournament = tournaments.of(request.param('id'));
      if (tournament.teamBattle == null) return Reply.notFound;
      return Reply.json(tournament.teamJson(request.param('teamId')));
    })
    ..get('/api/tournament/:id/teams', (request) {
      final tournament = tournaments.of(request.param('id'));
      return Reply.json({'id': tournament.id, 'teams': tournament.teamStanding});
    })
    ..get('/api/tournament/:id/games', (request) {
      final tournament = tournaments.of(request.param('id'));
      final player = request.query['player'];
      return Reply.ndjson([
        for (final game in {
          for (final one in tournament.competitors.values)
            if (player == null || one.user.id == player) ...one.games,
        })
          if (!game.isPlayable) game.exportJson(),
      ]);
    })
    ..post('/tournament/:id/join', (request) {
      final tournament = tournaments.of(request.param('id'));
      final body = jsonDecode(request.body) as Json;
      final isIn = tournaments.join(
        tournament,
        request.me,
        password: body['p'] as String?,
        team: body['team'] as String?,
      );
      return isIn ? Reply.ok : Reply.json({'joined': false}, status: 400);
    })
    ..post('/tournament/:id/withdraw', (request) {
      tournaments.withdraw(tournaments.of(request.param('id')), request.me);
      return Reply.ok;
    });
}
