import 'dart:async';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';

import 'analysis.dart';
import 'game.dart';
import 'http.dart';
import 'sockets.dart';
import 'users.dart';
import 'world.dart';

/// A game being played: its sockets, and the opponents that the mock plays.
class Round(final World world, final Game game) {
  this {
    if (game.clock != null) _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    scheduleBot();
  }

  final room = Room();

  /// The players that the mock says have left the game.
  final _absentSince = <Side, DateTime>{};

  Timer? _ticker;
  Timer? _botTimer;

  static const _goneAfter = Duration(seconds: 15);

  bool isBot(Side side) {
    final player = game.player(side);
    return player.isAi || (player.user != null && player.user != world.owner);
  }

  bool isOnGame(Side side) =>
      room.hasPlayer(side) || (isBot(side) && !_absentSince.containsKey(side));

  bool isGone(Side side) {
    final since = _absentSince[side];
    return since != null && DateTime.now().difference(since) > _goneAfter;
  }

  Json jsonFor(Side? side, {Side? orientation, User? viewer}) => game.roundJson(
    side: side,
    orientation: orientation,
    version: room.version,
    isOnGame: isOnGame,
    isGone: isGone,
    withBookmark: viewer != null,
    viewer: viewer,
    tournament: world.tournaments.ofGame(game)?.gameJson(game),
  );

  // Sockets

  void join(Client client, Side? side, {int? since}) {
    room.join((client: client, side: side), since: since);
    _tellCrowd();
  }

  void leave(Client client) {
    room.leave(client);
    _tellCrowd();
  }

  void _tellCrowd() {
    final watchers = room.members.where((member) => member.side == null).toList();
    final names = {for (final watcher in watchers) ?watcher.client.user?.name};
    room.tell('crowd', {
      'sente': isOnGame(.sente),
      'gote': isOnGame(.gote),
      if (watchers.isNotEmpty)
        'watchers': {
          'nb': watchers.length,
          'users': names.toList(),
          'anons': watchers.where((watcher) => watcher.client.user == null).length,
        },
    });
  }

  void onMessage(Client client, String type, Object? data) {
    final side = room.members.where((member) => member.client == client).firstOrNull?.side;
    if (type == 'talk') {
      _talk(client, side, data! as String);
      return;
    }
    if (side == null) return;
    switch (type) {
      case 'usi':
        _onUsi(client, side, data! as Json);
      case 'resign' when game.isPlayable && !game.isAbortable:
        finish(.resign, side.opposite);
      case 'abort' when game.isAbortable:
        say('gameAborted');
        finish(.aborted, null);
      case 'flag':
        final flagged = data == 'sente' ? Side.sente : Side.gote;
        // Half a second of grace for the lag, unless the player admits it.
        if (game.clock?.isOutOfTime(flagged, graceCentis: flagged == side ? 0 : 50) ?? false) {
          finish(.outoftime, flagged.opposite);
        }
      case 'resign-force' when game.isPlayable && isGone(side.opposite):
        finish(.timeout, side);
      case 'draw-force' when game.isPlayable && isGone(side.opposite):
        finish(.timeout, null);
      case 'berserk':
        _goBerserk(side);
      case 'moretime' when game.isPlayable:
        addTime(side.opposite);
      case 'takeback-yes':
        _acceptTakeback(side);
      case 'takeback-no':
        _declineTakeback(side);
      case 'rematch-yes':
        _acceptRematch(side);
      case 'rematch-no':
        _declineRematch(side);
    }
  }

  void _onUsi(Client client, Side side, Json data) {
    if (data['a'] case final ack?) client.send('ack', ack);
    // The player says how long the move took, the rest is the lag of the network.
    final reported = int.tryParse('${data['s'] ?? ''}', radix: 36);
    final elapsed = DateTime.now().difference(game.movedAt).inMilliseconds ~/ 10;
    final lag = reported == null ? 0 : (elapsed - reported).clamp(0, 100);
    if (game.turn != side || data['p'] != game.ply || !play('${data['u']}', lagCentis: lag)) {
      client.send('resync');
    }
  }

  // The course of the game

  /// Plays a move of the player to move, returns false if it cannot be played.
  bool play(String usi, {int lagCentis = 0}) {
    final side = game.turn;
    final plies = game.playedPlies;
    if (!game.play(usi, lagCentis: lagCentis)) return false;
    if (game.playedPlies == plies) {
      // The flag fell first.
      _onFinished();
      return true;
    }
    if (game.player(side.opposite).offersTakeback) _declineTakeback(side);
    room.emit('usi', game.moveEvent);
    world.onMove(game);
    if (game.nextForecast(usi) case final next? when game.isPlayable) return play(next);
    if (game.isPlayable) {
      scheduleBot();
    } else {
      _onFinished();
    }
    return true;
  }

  void finish(Status status, Side? winner) {
    if (!game.isPlayable) return;
    game.finish(status, winner);
    _onFinished();
  }

  void _onFinished() {
    _ticker?.cancel();
    _botTimer?.cancel();
    room.emit('endData', game.endEvent);
    world.onFinish(this);
  }

  void _tick() {
    final clock = game.clock!;
    if (!game.isPlayable) return;
    // The app says when a flag falls. This is for the games it does not look at.
    if (clock.isOutOfTime(game.turn, graceCentis: 300)) {
      finish(.outoftime, game.turn.opposite);
      return;
    }
    final firstMoveIn = game.timeForFirstMove;
    if (firstMoveIn != null && DateTime.now().difference(game.movedAt) > firstMoveIn) {
      if (game.tournamentId != null) {
        finish(.noStart, game.turn.opposite);
        return;
      }
      say('gameAborted');
      finish(.aborted, null);
      return;
    }
    for (final MapEntry(key: side, value: since) in _absentSince.entries) {
      final left = _goneAfter - DateTime.now().difference(since);
      if (left > Duration.zero) {
        // In steps of 5 seconds.
        if (left.inSeconds % 5 == 0) {
          room.tell('goneIn', (left.inSeconds / 5).ceil() * 5, only: side.opposite);
        }
      } else {
        room.tell('gone', true, only: side.opposite);
      }
    }
  }

  void _goBerserk(Side side) {
    final clock = game.clock;
    final tournament = world.tournaments.ofGame(game);
    if (clock == null || tournament?.isBerserkable != true) return;
    if (game.player(side).berserk || !game.isPlayable || game.bothMoved) return;
    game.player(side).berserk = true;
    final penalty = clock.goBerserk(side);
    room
      ..emit('clockInc', {
        'color': side.name,
        'time': -penalty,
        'periods': clock.left(side).periods,
      })
      ..emit('berserk', side.name);
  }

  void addTime(Side side, {int seconds = 15}) {
    if (game.clock case final clock?) {
      clock.addTime(side, seconds * 100);
      room.emit('clockInc', {
        'color': side.name,
        'time': seconds * 100,
        'periods': clock.left(side).periods,
      });
      say('xGetsNbMoreSeconds', side: side, extra: seconds);
    } else if (game.daysPerTurn != null) {
      game.movedAt = DateTime.now();
      final event = game.moveEvent['clock'];
      room.emit('cclock', event);
      say('xGetsMoreTime', side: side);
    }
  }

  void setAbsent(Side side, {required bool isAbsent}) {
    if (isAbsent) {
      _absentSince[side] = DateTime.now();
      _botTimer?.cancel();
    } else if (_absentSince.remove(side) != null) {
      room.tell('gone', false, only: side.opposite);
      scheduleBot();
    }
    _tellCrowd();
  }

  // Takeback

  void _tellTakebackOffers() => room.emit(
    'takebackOffers',
    compact({'sente': game.sente.offersTakeback, 'gote': game.gote.offersTakeback}),
    playersOnly: true,
  );

  void _acceptTakeback(Side side) {
    if (!game.isPlayable || !game.bothMoved) return;
    if (game.player(side.opposite).offersTakeback) {
      _takeBack(by: side.opposite);
    } else if (game.player(side.opposite).isAi) {
      _takeBack(by: side);
    } else if (!game.player(side).offersTakeback) {
      offerTakeback(side);
      _botReplies(side.opposite, () {
        if (game.player(side).offersTakeback) {
          world.bots.declines ? _declineTakeback(side.opposite) : _takeBack(by: side);
        }
      });
    }
  }

  void offerTakeback(Side side) {
    game.player(side).offersTakeback = true;
    say('takebackPropositionSent');
    _tellTakebackOffers();
  }

  /// Goes back to before the last move of [by].
  void _takeBack({required Side by}) {
    if (game.turn == by) game.rewind();
    game.rewind();
    say('takebackPropositionAccepted');
    _tellTakebackOffers();
    room.emit('reload', null);
    world.onMove(game);
    scheduleBot();
  }

  void _declineTakeback(Side side) {
    if (game.player(side).offersTakeback) {
      say('takebackPropositionCanceled');
    } else if (game.player(side.opposite).offersTakeback) {
      say('takebackPropositionDeclined');
    } else {
      return;
    }
    game.sente.offersTakeback = game.gote.offersTakeback = false;
    _tellTakebackOffers();
  }

  // Rematch

  void _acceptRematch(Side side) {
    if (game.isPlayable || game.rematchId != null) return;
    final opponent = game.player(side.opposite);
    if (opponent.offersRematch || opponent.isAi) {
      _rematch();
    } else {
      offerRematch(side);
      _botReplies(side.opposite, () {
        if (game.player(side).offersRematch) {
          world.bots.declines ? _declineRematch(side.opposite) : _rematch();
        }
      });
    }
  }

  void offerRematch(Side side) {
    game.player(side).offersRematch = true;
    say('rematchOfferSent');
    room.emit('rematchOffer', side.name);
  }

  void _declineRematch(Side side) {
    if (game.player(side).offersRematch) {
      say('rematchOfferCanceled');
    } else if (game.player(side.opposite).offersRematch) {
      say('rematchOfferDeclined');
    }
    game.sente.offersRematch = game.gote.offersRematch = false;
    room.emit('rematchOffer', null);
  }

  void _rematch() {
    Player again(Player player) =>
        Player(world.ids.next(4), user: player.user, aiLevel: player.aiLevel, perf: game.perf);
    // The players change sides, except that in a handicap game they keep them.
    final next = Game(
      id: world.ids.next(8),
      sente: again(game.isHandicap ? game.sente : game.gote),
      gote: again(game.isHandicap ? game.gote : game.sente),
      rated: game.rated,
      source: game.source,
      rule: game.rule,
      initialSfen: game.initialSfen,
      clock: game.clock?.config,
      daysPerTurn: game.daysPerTurn,
    );
    world.start(next);
    game.rematchId = next.id;
    say('rematchOfferAccepted');
    // Only the id of the game: the server knows who plays from the user, or from the cookie that
    // it gives to an anonymous player.
    for (final side in Side.values) {
      final nextSide = game.isHandicap ? side : side.opposite;
      final player = next.player(nextSide);
      room.emit('redirect', {
        'id': next.id,
        'url': '/${next.id}',
        if (player.user == null && !player.isAi)
          'cookie': {'name': 'rk2', 'value': player.id, 'maxAge': 604800},
      }, only: side);
    }
    room.emit('rematchTaken', next.id);
  }

  // Chat

  void _talk(Client client, Side? side, String text) {
    final user = client.user;
    if (user == null && side == null) return;
    _addLine(user != null ? {'u': user.name, 't': text} : {'c': side!.name, 't': text});
    if (side != null) {
      _botReplies(side.opposite, () => talk(side.opposite, 'You said: $text'));
    }
  }

  void talk(Side side, String text) {
    if (game.player(side).user case final user?) {
      _addLine(compact({'u': user.name, 't': text, 'title': user.title}));
    }
  }

  /// A message of the server, that the clients translate.
  void say(String key, {Side? side, Object? extra}) => _addLine({
    'u': 'lishogi',
    't': 'key:$key:${side?.name ?? ''}:${game.isHandicap}${extra == null ? '' : ':$extra'}',
  });

  void _addLine(Json line) {
    game.chat.add(line);
    room.emit('message', line);
  }

  // Computer analysis

  /// Returns the status of the answer.
  int requestAnalysis() {
    if (game.analysis != null || game.isAnalysing) return 409;
    if (!game.isAnalysable) return 400;
    game.isAnalysing = true;
    final analysis = Analysis(game);
    var part = 0;
    Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      part++;
      if (part == 4) {
        timer.cancel();
        game.analysis = analysis;
        game.isAnalysing = false;
      }
      room.tell(
        'analysisProgress',
        analysis.progressJson(game, upTo: game.moves.length * part ~/ 4),
      );
    });
    return 204;
  }

  // Bots

  void _botReplies(Side side, void Function() reply) {
    if (isBot(side) && !game.player(side).isAi && !_absentSince.containsKey(side)) {
      Timer(world.bots.delay * 2, reply);
    }
  }

  void scheduleBot() {
    _botTimer?.cancel();
    final side = game.turn;
    if (!game.isPlayable || !isBot(side) || world.bots.isIdle || _absentSince.containsKey(side)) {
      return;
    }
    // In a game by correspondence between bots nobody waits for the next move.
    if (game.clock == null && !game.player(side).isAi && !world.isWithOwner(game)) return;
    _botTimer = Timer(world.bots.delay, () {
      if (game.isPlayable && game.turn == side) play(botMove(game.position, world.bots.random).usi);
    });
  }

  void setClock(Side side, {required int centis, int? periods}) {
    game.clock?.setLeft(side, centis: centis, periods: periods);
    room.emit('reload', null);
  }

  void dispose() {
    _ticker?.cancel();
    _botTimer?.cancel();
  }
}

/// How the opponents behave.
class Bots() {
  Duration delay = const Duration(milliseconds: 900);

  /// They do not move, so that their time runs out.
  bool isIdle = false;

  /// They refuse takebacks, rematches and challenges.
  bool declines = false;

  final random = Random(7);
}

const _values = {
  Role.pawn: 1,
  Role.lance: 3,
  Role.knight: 4,
  Role.silver: 5,
  Role.gold: 6,
  Role.bishop: 8,
  Role.rook: 10,
};

int _value(Position position, Square square) {
  final role = position.board.pieceAt(square)?.role;
  return role == null ? 0 : _values[role] ?? 9;
}

/// A legal move that is not too silly: mates, takes what is worth it, saves its pieces.
MoveOrDrop botMove(Position position, Random random) {
  MoveOrDrop? best;
  var bestScore = double.negativeInfinity;
  for (final move in legalMoves(position)) {
    final next = position.playUnchecked(move);
    final outcome = next.outcome();
    if (outcome?.winner == position.turn) return move;
    var score = random.nextDouble() * 2;
    if (outcome != null) score -= 50;
    if (move is NormalMove) {
      score += 2 * _value(position, move.to) + (move.promotion ? 3 : 0);
    } else {
      score -= 1;
    }
    // What the opponent can take next, the best of it.
    var threat = 0;
    for (final dests in next.allMoveDests().values) {
      for (final to in dests.squares) {
        threat = max(threat, _value(next, to));
      }
    }
    score -= 1.5 * threat;
    if (score > bestScore) {
      best = move;
      bestScore = score;
    }
  }
  return best!;
}
