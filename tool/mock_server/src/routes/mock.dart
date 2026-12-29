import 'package:dartshogi/dartshogi.dart';

import '../challenge.dart';
import '../clock.dart';
import '../game.dart';
import '../http.dart';
import '../network.dart';
import '../round.dart';
import '../world.dart';

/// What does not exist on lishogi: makes things happen, to test the app from a shell.
///
/// The README has the list.
void addMockRoutes(Router router, World world, Network network) {
  /// The game of the request, `last` for the one of the user that began last.
  Round roundOf(MockRequest request) {
    final id = request.param('id');
    if (id != 'last') return world.roundOf(id);
    final games = world.games.where(world.isWithOwner).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return world.roundOf(games.last.id);
  }

  Reply done(Round round) {
    final game = round.game;
    return Reply.json({
      'id': game.id,
      'fullId': ?switch (game.sideOf(world.owner)) {
        final side? => game.fullId(side),
        null => null,
      },
      'side': game.sideOf(world.owner)?.name,
      'status': game.status.name,
      'turn': game.turn.name,
      'ply': game.ply,
      'sfen': makeSfen(game.position),
      if (game.clock case final clock?) 'clock': '${clock.left(.sente)} ${clock.left(.gote)}',
    });
  }

  void onGame(String action, void Function(Round round, Side opponent, MockRequest request) act) {
    router.any('/mock/games/:id/$action', (request) {
      final round = roundOf(request);
      act(round, (round.game.sideOf(world.owner) ?? .gote).opposite, request);
      return done(round);
    });
  }

  Side sideOf(MockRequest request, Side orElse) => switch (request.query['side']) {
    'sente' => .sente,
    'gote' => .gote,
    _ => orElse,
  };

  router
    ..any('/mock/games/:id', (request) => done(roundOf(request)))
    ..any('/mock/bots', (request) {
      final bots = world.bots;
      if (request.queryInt('delay') case final delay?) bots.delay = Duration(milliseconds: delay);
      if (request.query['idle'] case final idle?) {
        bots.isIdle = idle == 'true';
        for (final round in world.rounds.values) {
          round.scheduleBot();
        }
      }
      if (request.query['declines'] case final declines?) bots.declines = declines == 'true';
      return Reply.json({
        'delay': bots.delay.inMilliseconds,
        'idle': bots.isIdle,
        'declines': bots.declines,
      });
    })
    ..any('/mock/oauth', (request) {
      world.authorizesAlone = request.query['alone'] == 'true';
      return Reply.json({'alone': world.authorizesAlone});
    })
    ..any('/mock/challenge', (request) {
      final from = world.users[request.query['from'] ?? 'hayato'];
      if (from == null) return Reply.notFound;
      final days = request.queryInt('days');
      final challenge = Challenge(
        id: world.ids.next(8),
        challenger: from,
        destUser: world.owner,
        clock: days != null ? null : ClockConfig.parse(request.query['clock'] ?? '300+0|10(1)'),
        daysPerTurn: days,
        rated: request.query['rated'] == 'true',
        color: request.query['color'] ?? 'random',
        rule: ruleOfVariant(request.query['variant']),
        initialSfen: request.query['sfen'],
      );
      world.addChallenge(challenge);
      return Reply.json(challenge.json(direction: 'in'));
    })
    ..any('/mock/challenge/:id/cancel', (request) {
      final challenge = world.challenges[request.param('id')];
      if (challenge == null) return Reply.notFound;
      challenge.status = 'canceled';
      world.onChallenge(challenge);
      return Reply.ok;
    })
    ..any('/mock/network', (request) {
      if (request.queryInt('delay') case final delay?) {
        network.delay = Duration(milliseconds: delay);
      }
      if (request.queryInt('offline') case final seconds?) {
        network.offlineUntil = DateTime.now().add(Duration(seconds: seconds));
        network.closeSockets(world);
      }
      if (request.query['drop'] == 'true') network.closeSockets(world);
      if (request.query['fail'] case final path?) {
        network.failures[path] = (
          status: request.queryInt('status') ?? 500,
          left: request.queryInt('times') ?? 1,
        );
      }
      return Reply.json({
        'delay': network.delay.inMilliseconds,
        'offline': network.isOffline,
        'failures': network.failures.keys.toList(),
        'sockets': [for (final client in world.clients) client.path],
      });
    })
    ..any('/mock/tournament/:id/:action', (request) {
      final tournaments = world.tournaments;
      final tournament = tournaments.of(request.param('id'));
      final owner = tournament.competitors[world.owner.id];
      switch (request.param('action')) {
        case 'start':
          tournaments.begin(tournament);
        case 'finish':
          tournaments.finish(tournament);
        case 'pair' when !tournament.isArena:
          final next = tournament.arrangements.where(
            (one) =>
                one.game == null &&
                one.user2 != null &&
                (one.user1 == world.owner || one.user2 == world.owner),
          );
          if (next.isEmpty) return Reply.notFound;
          tournaments.startArrangement(tournament, next.first);
        case 'challenge' || 'suggest' when !tournament.isArena:
          final opponent = world.users[request.query['from'] ?? 'sora'];
          final arrangement = opponent == null
              ? null
              : tournaments.arrangementBetween(tournament, world.owner, opponent);
          if (arrangement == null || arrangement.game != null) return Reply.notFound;
          if (request.param('action') == 'challenge') {
            tournaments.challenge(tournament, arrangement.id.split('/').last, opponent!);
          } else {
            tournaments.suggestTime(
              tournament,
              arrangement,
              opponent!,
              DateTime.now().add(Duration(hours: request.queryInt('hours') ?? 24)),
            );
          }
        case 'pair' when owner != null && owner.currentGame == null:
          final others = tournament.ranking.where(
            (one) => one != owner && !one.isWithdrawn && one.currentGame == null,
          );
          tournaments.pair(tournament, owner, others.first);
        case 'accept' || 'deny':
          tournaments.answerCandidates(tournament, accept: request.param('action') == 'accept');
        case 'say':
          tournaments.talk(tournament, world.users['hayato']!, request.query['text'] ?? 'Hello');
        default:
          return Reply.notFound;
      }
      return Reply.json({
        'id': tournament.id,
        'status': tournament.status.name,
        'players': tournament.competitors.length,
        'game': owner?.currentGame?.id,
      });
    })
    ..any('/mock/message', (request) {
      final from = world.users[request.query['from'] ?? 'sora'];
      if (from == null) return Reply.notFound;
      if (request.query['typing'] == 'true') {
        world.inbox.type(from, world.owner);
      } else {
        world.inbox.send(from, world.owner, request.query['text'] ?? 'Hello');
      }
      return Reply.json({'unread': world.inbox.unreadCount(world.owner)});
    })
    ..any('/mock/tv/next', (request) {
      world.putOnTv(request.query['channel'] ?? 'standard');
      return Reply.json(world.tv);
    });

  onGame('play', (round, _, request) {
    for (final usi in (request.query['usi'] ?? '').split(',')) {
      if (!round.play(usi)) throw Reply.error(400, '$usi cannot be played');
    }
  });
  onGame('resign', (round, opponent, _) => round.finish(.resign, opponent.opposite));
  onGame('abort', (round, _, _) => round.finish(.aborted, null));
  onGame('finish', (round, _, request) {
    round.finish(
      Status.values.byName(request.query['status'] ?? 'draw'),
      switch (request.query['winner']) {
        'sente' => .sente,
        'gote' => .gote,
        _ => null,
      },
    );
  });
  onGame('takeback', (round, opponent, _) => round.offerTakeback(opponent));
  onGame('rematch', (round, opponent, _) => round.offerRematch(opponent));
  onGame('moretime', (round, opponent, _) => round.addTime(opponent.opposite));
  onGame('leave', (round, opponent, _) => round.setAbsent(opponent, isAbsent: true));
  onGame('return', (round, opponent, _) => round.setAbsent(opponent, isAbsent: false));
  onGame('say', (round, opponent, request) {
    round.talk(opponent, request.query['text'] ?? 'Hello');
  });
  onGame('clock', (round, opponent, request) {
    round.setClock(
      sideOf(request, opponent.opposite),
      centis: ((double.tryParse(request.query['seconds'] ?? '') ?? 5) * 100).round(),
      periods: request.queryInt('periods'),
    );
  });
}
