import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';

typedef RoundTestClock = ({
  bool running,
  ClockConfig config,
  Duration emerg,
  Duration sente,
  Duration gote,
  int sentePeriods,
  int gotePeriods,
});

typedef RoundTestCorrespondenceClock = ({Duration sente, Duration gote, int daysPerTurn});

/// A clock with [config], on which the players still have [sente] and [gote] left, or all of their
/// time.
RoundTestClock roundTestClock(
  ClockConfig config, {
  bool running = false,
  Duration emerg = const Duration(seconds: 30),
  Duration? sente,
  Duration? gote,
  int sentePeriods = 0,
  int gotePeriods = 0,
}) => (
  running: running,
  config: config,
  emerg: emerg,
  sente: sente ?? config.startTime,
  gote: gote ?? config.startTime,
  sentePeriods: sentePeriods,
  gotePeriods: gotePeriods,
);

const _defaultClock = (
  running: false,
  config: ClockConfig(180, increment: 2),
  emerg: Duration(seconds: 30),
  sente: Duration(minutes: 3),
  gote: Duration(minutes: 3),
  sentePeriods: 0,
  gotePeriods: 0,
);

/// The data of a round, as the server gives it to a player (`GET /:fullId`), or to a spectator
/// (`GET /:id/:side`) if there is no [youAre].
///
/// [moves] are the moves of the game in USI. The entries of [game], [sente], [gote] and [round] are
/// added to those of the game, the players and the round.
String makeRoundJson(
  GameId id,
  String moves, {
  String? initialSfen,
  required String senteUserName,
  required String goteUserName,
  int socketVersion = 0,
  GameStatus status = .started,
  Side? winner,
  Side? youAre,
  Side orientation = .sente,
  String source = 'lobby',
  bool rated = false,
  RoundTestClock? clock = _defaultClock,
  RoundTestCorrespondenceClock? correspondenceClock,
  TournamentMeta? tournament,
  ServerGamePrefs? serverPrefs,
  Map<String, dynamic> game = const {},
  Map<String, dynamic> sente = const {},
  Map<String, dynamic> gote = const {},
  Map<String, dynamic> round = const {},
}) {
  final side = youAre ?? orientation;
  final isPlayer = youAre != null;

  Position position = initialSfen != null
      ? positionFromSfen(initialSfen)
      : Variant.standard.initialPosition;
  final initialPosition = position;
  final steps = [
    {'ply': position.ply, 'usi': null, 'sfen': position.sfen},
  ];
  for (final usi in moves.split(' ').where((usi) => usi.isNotEmpty)) {
    final move = MoveOrDrop.parse(usi)!;
    assert(position.isLegal(move), '$usi is illegal in ${position.sfen}');
    position = position.playUnchecked(move);
    steps.add({'ply': position.ply, 'usi': usi, 'sfen': position.sfen});
  }

  Map<String, dynamic> playerJson(Side playerSide) {
    final name = playerSide == .sente ? senteUserName : goteUserName;
    return {
      'color': playerSide.name,
      'user': {
        'id': name.toLowerCase(),
        'username': name,
        'online': true,
        'patron': true,
        'perfs': <String, dynamic>{},
      },
      if (playerSide == .sente) ...{'rating': 1806, 'provisional': true},
      'onGame': true,
      ...playerSide == .sente ? sente : gote,
    };
  }

  double seconds(Duration duration) => duration.inMilliseconds / 1000;

  return jsonEncode({
    'game': {
      'id': id.value,
      'variant': {'key': 'standard', 'name': 'Standard'},
      'perf': clock != null ? 'realTime' : 'correspondence',
      'rated': rated,
      'initialSfen': ?initialSfen,
      'sfen': position.sfen,
      'player': position.turn.name,
      'plies': position.ply,
      'startedAtStep': 0,
      'startedAtPly': initialPosition.ply,
      'source': source,
      'status': {'id': status.value, 'name': status.name},
      'createdAt': 1685698678928,
      'winner': ?winner?.name,
      if (steps.length > 1) 'lastMove': steps.last['usi'],
      ...game,
    },
    'player': {
      ...playerJson(side),
      'version': socketVersion,
      if (isPlayer) 'id': 'HSeW' else 'spectator': true,
    },
    'opponent': playerJson(side.opposite),
    if (!isPlayer) 'orientation': side.name,
    'pref': {
      'animationDuration': 250,
      'coords': 2,
      'clockTenths': 1,
      if (serverPrefs != null) ...{
        if (serverPrefs.enablePremove) 'enablePremove': true,
        if (serverPrefs.submitMove) 'submitMove': true,
        if (serverPrefs.confirmResign) 'confirmResign': true,
      },
    },
    if (clock != null)
      'clock': {
        'running': clock.running,
        'initial': clock.config.time,
        'increment': clock.config.increment,
        'byoyomi': clock.config.byoyomi,
        'periods': clock.config.periods,
        'sPeriods': clock.sentePeriods,
        'gPeriods': clock.gotePeriods,
        'sente': seconds(clock.sente),
        'gote': seconds(clock.gote),
        'emerg': clock.emerg.inSeconds,
        'moretime': 15,
      },
    if (correspondenceClock != null)
      'correspondence': {
        'daysPerTurn': correspondenceClock.daysPerTurn,
        'increment': correspondenceClock.daysPerTurn * 24 * 3600,
        'sente': seconds(correspondenceClock.sente),
        'gote': seconds(correspondenceClock.gote),
      },
    if (tournament != null)
      'tournament': {
        'id': tournament.id.value,
        'name': tournament.name,
        'format': tournament.format.name,
        'running': tournament.isOngoing,
        'secondsToFinish': ?tournament.clock?.timeLeft.inSeconds,
        if (tournament.berserkable) 'berserkable': true,
        if (tournament.ranks case final ranks?) 'ranks': {'sente': ranks.sente, 'gote': ranks.gote},
      },
    'takebackable': true,
    'moretimeable': true,
    if (status == .started && steps.length < 3 && clock != null)
      'expiration': {'idleMillis': 245, 'millisToMove': 30000},
    'chat': [
      {'u': 'Zidrox', 't': 'Good luck'},
      {'u': 'lishogi', 't': 'Takeback accepted'},
    ],
    'steps': steps,
    ...round,
  });
}
