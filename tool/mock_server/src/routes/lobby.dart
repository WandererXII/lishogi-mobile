import 'dart:async';

import 'package:dartshogi/dartshogi.dart' show initialSfen;

import '../challenge.dart';
import '../clock.dart';
import '../game.dart';
import '../http.dart';
import '../users.dart';
import '../world.dart';

/// How long before someone answers a seek.
const _pairAfter = Duration(seconds: 6);

/// Seeks, challenges and games against the computer.
void addLobbyRoutes(Router router, World world) {
  Challenge challengeOf(MockRequest request) =>
      world.challenges[request.param('id')] ?? (throw Reply.notFound);

  router
    ..post('/setup/hook/:sri', (request) {
      final form = request.form;
      final sri = request.param('sri');
      final isRealTime = form['timeMode'] == '1';
      final rule = ruleOfVariantId(request.formInt('variant'));
      final color = form['color'] ?? 'random';
      final rated = form['mode'] == '1' && color == 'random';
      final me = request.user;
      if (isRealTime) {
        final clock = _clockOfSetup(form);
        if (clock == null) return const Reply.error(400, 'Invalid clock');
        final id = world.ids.next(8);
        world.addHook(
          Hook(
            id: id,
            sri: sri,
            user: me,
            clock: clock,
            rated: rated,
            rule: rule,
            color: color,
            ratingRange: form['ratingRange'],
            answer: Timer(_pairAfter, () {
              world
                ..removeHook(id)
                ..pair(sri, user: me, clock: clock, rated: rated, color: color, rule: rule);
            }),
          ),
        );
        return Reply.json({
          'ok': true,
          'hook': {'id': id, 'seek': false},
        });
      }
      if (me == null) return const Reply.error(400, 'Sign in to play by correspondence');
      final days = request.formInt('days');
      final seek = Seek(id: world.ids.next(8), user: me, days: days, rated: rated);
      world.addSeek(seek);
      Timer(const Duration(seconds: 8), () {
        if (!world.seeks.contains(seek)) return;
        world
          ..removeSeek(seek.id)
          ..pair(sri, user: me, clock: null, days: days, rated: rated, color: color);
      });
      return Reply.json({
        'ok': true,
        'hook': {'id': seek.id, 'seek': true},
      });
    })
    ..get('/lobby/seeks', (request) {
      return Reply.json(
        world.seeks.map((seek) => seek.json).toList(),
        headers: const {'Cache-Control': 'max-age=10'},
      );
    })
    ..post('/setup/ai', (request) {
      final form = request.form;
      final me = request.user;
      final level = request.formInt('level') ?? 1;
      final clock = form['timeMode'] == '1' ? _clockOfSetup(form) : null;
      final perf = clock == null ? 'correspondence' : 'realTime';
      final player = Player(world.ids.next(4), user: me, perf: perf);
      final ai = Player(world.ids.next(4), aiLevel: level);
      final isSente = switch (form['color']) {
        'sente' => true,
        'gote' => false,
        _ => world.bots.random.nextBool(),
      };
      final sfen = form['sfen'] ?? '';
      final round = world.start(
        Game(
          id: world.ids.next(8),
          sente: isSente ? player : ai,
          gote: isSente ? ai : player,
          source: 'ai',
          initialSfen: sfen.isEmpty ? null : sfen,
          clock: clock,
        ),
      );
      return Reply.json(round.jsonFor(isSente ? .sente : .gote, viewer: me), status: 201);
    })
    ..get('/challenge', (request) {
      if (!request.isXhr && !request.acceptsJson) return Reply.notFound;
      return Reply.json(world.challengesOf(request.me));
    })
    ..get('/challenge/:id', (request) {
      final challenge = challengeOf(request);
      return Reply.json({
        'challenge': challenge.json(
          direction: switch (request.user) {
            null => null,
            final user when user == challenge.challenger => 'out',
            final user when user == challenge.destUser => 'in',
            _ => null,
          },
          viewer: request.user,
        ),
        'socketVersion': challenge.room.version,
      });
    })
    ..post('/api/challenge/:user', (request) {
      final form = request.form;
      final isOpen = request.param('user') == 'open';
      final destUser = world.users[request.param('user').toLowerCase()];
      if (!isOpen && destUser == null) return Reply.notFound;
      final sfen = form['sfen'] ?? '';
      final rule = ruleOfVariant(form['variant']);
      if (sfen.isNotEmpty && positionOf(sfen, rule: rule) == null) {
        return const Reply.error(400, 'Invalid SFEN');
      }
      final limit = request.formInt('clock.limit');
      final challenge = Challenge(
        id: world.ids.next(8),
        challenger: isOpen ? null : request.me,
        destUser: destUser,
        isOpen: isOpen,
        clock: limit == null
            ? null
            : ClockConfig(
                limit: limit,
                increment: request.formInt('clock.increment') ?? 0,
                byoyomi: request.formInt('clock.byoyomi') ?? 0,
                periods: request.formInt('clock.periods') ?? 1,
              ),
        daysPerTurn: request.formInt('days'),
        rated: form['rated'] == 'true',
        color: isOpen ? 'random' : form['color'] ?? 'random',
        rule: rule,
        initialSfen: sfen.isEmpty ? null : sfen,
      );
      world.addChallenge(challenge);
      return Reply.json({
        ...challenge.json(direction: isOpen ? null : 'out', viewer: request.user),
        'socketVersion': challenge.room.version,
      });
    })
    ..post('/challenge/tournament/:tourId/:arrangement', (request) {
      final challenge = world.tournaments.challenge(
        world.tournaments.of(request.param('tourId')),
        Uri.decodeComponent(request.param('arrangement')),
        request.me,
      );
      return Reply.json({'redirect': '/challenge/${challenge.id}'});
    })
    ..post('/challenge/:id/accept', (request) {
      final challenge = challengeOf(request);
      if (!challenge.isActive || request.user == challenge.challenger) {
        return const Reply.error(404, 'The challenge is no longer available');
      }
      if (challenge.needsChallenger) {
        world.joinOpenChallenge(challenge, request.user, request.query['color']);
        return Reply.ok;
      }
      final round = world.acceptChallenge(challenge, request.user);
      final side = round.game.sideOf(request.user);
      return Reply.json(round.jsonFor(side, viewer: request.user));
    })
    ..post('/challenge/:id/decline', (request) {
      final challenge = challengeOf(request)
        ..status = 'declined'
        ..declineReason = request.form['reason'] ?? 'generic';
      world.onChallenge(challenge);
      return Reply.ok;
    })
    ..post('/challenge/:id/cancel', (request) {
      final challenge = challengeOf(request)..status = 'canceled';
      world.onChallenge(challenge);
      return Reply.ok;
    })
    ..post('/challenge/rematch-of/:gameId', (request) {
      final me = request.me;
      final game = world.roundOf(request.param('gameId')).game;
      final side = game.sideOf(me);
      final User? opponent = side == null ? null : game.player(side.opposite).user;
      if (side == null || opponent == null) return const Reply.error(400, 'Cannot rematch');
      world.addChallenge(
        Challenge(
          id: world.ids.next(8),
          challenger: me,
          destUser: opponent,
          clock: game.clock?.config,
          daysPerTurn: game.daysPerTurn,
          rated: game.rated,
          color: side.opposite.name,
          rule: game.rule,
          initialSfen: game.initialSfen == initialSfen(game.rule) ? null : game.initialSfen,
        ),
      );
      return Reply.ok;
    });
}

/// The clock of a setup form: `time` is in minutes and can be a fraction.
ClockConfig? _clockOfSetup(Map<String, String> form) {
  final minutes = double.tryParse(form['time'] ?? '');
  if (minutes == null) return null;
  final clock = ClockConfig(
    limit: (minutes * 60).round(),
    increment: int.tryParse(form['increment'] ?? '') ?? 0,
    byoyomi: int.tryParse(form['byoyomi'] ?? '') ?? 0,
    periods: int.tryParse(form['periods'] ?? '') ?? 1,
  );
  return clock.limit + clock.increment + clock.byoyomi == 0 ? null : clock;
}
