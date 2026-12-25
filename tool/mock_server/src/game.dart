import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:dartshogi/dartshogi.dart' as dartshogi show initialSfen;

import 'analysis.dart';
import 'clock.dart';
import 'http.dart';
import 'users.dart';

/// How a game stands, with the ids of `Status.scala`.
enum Status(final int id) {
  created(10),
  started(20),
  aborted(25),
  mate(30),
  resign(31),
  stalemate(32),
  timeout(33),
  draw(34),
  outoftime(35),
  cheat(36),
  noStart(37),
  tryRule(39),
  perpetualCheck(40),
  impasse27(41),
  royalsLost(42),
  bareKing(43),
  repetition(44),
  check(45);

  Json get json => {'id': id, 'name': name};

  static Status of(GameResult result) => switch (result) {
    .checkmate => .mate,
    .stalemate => .stalemate,
    .draw => .draw,
    .bareKing => .bareKing,
    .kingsLost => .royalsLost,
    .tryRule => .tryRule,
    .impasse27 => .impasse27,
    .check => .check,
    .repetition => .repetition,
    .perpetualCheck => .perpetualCheck,
  };
}

/// Someone who plays a game: a user, the computer, or an anonymous player if there is neither.
class Player(
  /// With the id of the game, makes the full id that lets the player play.
  final String id, {
  final User? user,
  final int? aiLevel,
  String perf = 'realTime',
}) {
  final int? rating = user?.ratingIn(perf);
  int? ratingDiff;
  bool berserk = false;
  bool offersTakeback = false;
  bool offersRematch = false;

  bool get isAi => aiLevel != null;
}

extension PlyExtension on Position {
  /// The ply as lishogi counts it: even when sente is to move. A handicap game begins at ply 1.
  int get ply => moveNumber - ((moveNumber.isOdd == (turn == .sente)) ? 1 : 0);
}

const startSfen = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1';

Position? positionOf(String sfen, {Rule rule = Rule.shogi}) => parseSfen(rule, sfen).getOrNull();

/// The key of the variant played by [rule], as the server names it.
String variantKeyOf(Rule rule) => rule == .shogi ? 'standard' : rule.name;

/// The variant whose key is [key], standard shogi if it is unknown.
Rule ruleOfVariant(String? key) =>
    Rule.values.firstWhere((rule) => variantKeyOf(rule) == key, orElse: () => .shogi);

/// The variants in the order of their ids, the first of which is 1.
const _variantIds = <Rule>[
  .shogi,
  .minishogi,
  .chushogi,
  .annanshogi,
  .kyotoshogi,
  .checkshogi,
  .dobutsu,
];

Rule ruleOfVariantId(int? id) => _variantIds.elementAtOrNull((id ?? 1) - 1) ?? .shogi;

Json variantJson(Rule rule) {
  final key = variantKeyOf(rule);
  return {'key': key, 'name': '${key[0].toUpperCase()}${key.substring(1)}'};
}

/// The name of the rating of a game.
String perfOf(Rule rule, {required bool hasClock}) => rule != .shogi
    ? variantKeyOf(rule)
    : hasClock
    ? 'realTime'
    : 'correspondence';

/// The state and the rules of a game. Knows nothing of sockets.
class Game({
  required final String id,
  required final Player sente,
  required final Player gote,
  final bool rated = false,
  final String source = 'lobby',
  final Rule rule = Rule.shogi,
  String? initialSfen,
  ClockConfig? clock,
  final int? daysPerTurn,
  final String? tournamentId,
  DateTime? createdAt,
}) {
  this {
    positions.add(positionOf(this.initialSfen, rule: rule)!);
    if (clock != null) this.clock = GameClock(clock, position.turn);
  }

  final String initialSfen = initialSfen ?? dartshogi.initialSfen(rule);
  final DateTime createdAt = createdAt ?? DateTime.now();
  DateTime movedAt = createdAt ?? DateTime.now();
  GameClock? clock;

  /// The start and the position after each move.
  final positions = <Position>[];
  final moves = <MoveOrDrop>[];

  /// What the player who moved had left, after each move.
  final timesLeft = <TimeLeft>[];

  Status status = .started;
  Side? winner;
  String? rematchId;
  Analysis? analysis;
  bool isAnalysing = false;
  final chat = <Json>[];

  /// The conditional moves of the players.
  final forecasts = <Side, List<List<Object?>>>{};

  Position get position => positions.last;
  Side get turn => position.turn;
  int get ply => position.ply;
  Side get startSide => positions.first.turn;
  int get playedPlies => moves.length;
  bool get bothMoved => playedPlies > 1;
  String get perf => perfOf(rule, hasClock: daysPerTurn == null && clock != null);
  bool get isHandicap =>
      initialSfen != dartshogi.initialSfen(rule) &&
      Handicap.find(rule: rule, sfen: initialSfen) != null;
  bool get isPlayable => status == .started || status == .created;
  bool get isAbortable => isPlayable && playedPlies < 2;

  /// The answer that the player to move prepared for [usi], which has just been played.
  ///
  /// Only the lines that go on as foreseen are kept.
  String? nextForecast(String usi) {
    final lines = forecasts.remove(turn);
    if (lines == null) return null;
    String usiAt(List<Object?> line, int index) => (line[index]! as Json)['usi']! as String;
    bool goesOn(List<Object?> line) => line.length > 1 && usiAt(line, 0) == usi;
    final next = lines.where(goesOn).firstOrNull;
    if (next == null) return null;
    final answer = usiAt(next, 1);
    final rest = [
      for (final line in lines)
        if (goesOn(line) && usiAt(line, 1) == answer && line.length > 2) line.sublist(2),
    ];
    if (rest.isNotEmpty) forecasts[turn] = rest;
    return answer;
  }

  bool get isAiGame => sente.isAi || gote.isAi;
  bool get isAnalysable => !isPlayable && playedPlies > 4;

  Player player(Side side) => side == .sente ? sente : gote;
  String fullId(Side side) => '$id${player(side).id}';

  Side? sideOf(User? user) => user == null
      ? null
      : sente.user == user
      ? .sente
      : gote.user == user
      ? .gote
      : null;

  Side? sideOfPlayerId(String playerId) => sente.id == playerId
      ? .sente
      : gote.id == playerId
      ? .gote
      : null;

  /// How long the first moves can wait before the game is cancelled, null if they do not have to be
  /// made in time.
  Duration? get timeForFirstMove {
    final config = clock?.config;
    if (config == null || bothMoved || !isPlayable) return null;
    if (source != 'lobby' && source != 'tournament') return null;
    final seconds = switch (config.estimatedTotal) {
      < 60 => 15,
      < 300 => 20,
      < 600 => 25,
      < 1500 => 30,
      _ => 35,
    };
    return Duration(seconds: source == 'tournament' ? seconds - 5 : seconds);
  }

  /// Plays [usi], returns false if it is not a legal move.
  bool play(String usi, {int lagCentis = 0}) {
    final move = MoveOrDrop.parse(usi);
    if (!isPlayable || move == null || !position.isLegal(move)) return false;
    final side = turn;
    final next = position.playUnchecked(move);
    final outcome = next.outcome();
    final clock = this.clock;
    if (clock != null) {
      if (!clock.step(lagCentis: lagCentis, gameActive: outcome == null)) {
        finish(.outoftime, side.opposite);
        return true;
      }
      if (playedPlies == 1 && outcome == null) clock.start();
      timesLeft.add(clock.left(side));
    }
    positions.add(next);
    moves.add(move);
    movedAt = DateTime.now();
    if (outcome != null) finish(Status.of(outcome.result), outcome.winner);
    return true;
  }

  void rewind() {
    moves.removeLast();
    positions.removeLast();
    if (timesLeft.isNotEmpty) timesLeft.removeLast();
    // The time that the player had after their previous move.
    final index = timesLeft.length - 2;
    clock?.rewind(turn, index >= 0 ? timesLeft[index] : null);
    movedAt = DateTime.now();
    sente.offersTakeback = gote.offersTakeback = false;
  }

  void finish(Status status, Side? winner) {
    this.status = status;
    this.winner = winner;
    clock?.stop();
    if (!rated || !bothMoved || status == .aborted) return;
    for (final side in Side.values) {
      final diff = winner == null ? 0 : (winner == side ? 7 : -6);
      player(side)
        ..ratingDiff = diff
        ..user?.addRating(perf, diff);
    }
  }

  // Payloads

  Json? _clockJson(Side? side) {
    final clock = this.clock;
    if (clock == null) return null;
    final config = clock.config;
    final sente = clock.left(.sente);
    final gote = clock.left(.gote);
    return {
      'running': clock.isRunning,
      'initial': config.limit,
      'increment': config.increment,
      'byoyomi': config.byoyomi,
      'periods': config.periodsTotal,
      'sPeriods': sente.periods,
      'gPeriods': gote.periods,
      'sente': sente.time / 100,
      'gote': gote.time / 100,
      'emerg': (config.limit ~/ 8).clamp(10, 90),
      if (side != null) 'moretime': 15,
    };
  }

  double _correspondenceLeft(Side side) {
    final perTurn = Duration(days: daysPerTurn!).inSeconds;
    if (side != turn || !isPlayable) return perTurn.toDouble();
    return max(perTurn - DateTime.now().difference(movedAt).inSeconds, 0).toDouble();
  }

  Json? _correspondenceJson() => daysPerTurn == null
      ? null
      : {
          'daysPerTurn': daysPerTurn,
          'increment': Duration(days: daysPerTurn!).inSeconds,
          'sente': _correspondenceLeft(.sente),
          'gote': _correspondenceLeft(.gote),
        };

  Json _playerJson(Side side) {
    final player = this.player(side);
    final user = player.user;
    return compact({
      'color': side.name,
      'user': user == null
          ? null
          : compact({
              'id': user.id,
              'username': user.name,
              'online': user.isOnline,
              'title': user.title,
              'patron': user.isPatron,
              'countryCode': user.countryCode,
              'perfs': {perf: ?user.perfsJson((_) => 42)[perf]},
            }),
      'ai': player.aiLevel,
      'aiCode': player.isAi ? 'yn' : null,
      'rating': player.rating,
      'ratingDiff': player.ratingDiff,
      'offeringRematch': player.offersRematch,
      'proposingTakeback': player.offersTakeback,
      'berserk': player.berserk,
    });
  }

  /// The game as given with a round, to the player of [side] or to a spectator who looks from
  /// [orientation].
  Json roundJson({
    Side? side,
    Side? orientation,
    required int version,
    required bool Function(Side) isOnGame,
    bool Function(Side)? isGone,
    bool withBookmark = false,
    User? viewer,
    Json? tournament,
  }) {
    final pov = side ?? orientation ?? .sente;
    final other = pov.opposite;
    final firstMoveIn = timeForFirstMove;
    return compact({
      'game': compact({
        'id': id,
        'variant': variantJson(rule),
        'perf': perf,
        'rated': rated,
        'initialSfen': initialSfen,
        'sfen': makeSfen(position),
        'player': turn.name,
        'plies': ply,
        'startedAtStep': positions.first.moveNumber,
        'startedAtPly': positions.first.ply,
        'source': source,
        'status': status.json,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'winner': winner?.name,
        'lastMove': moves.lastOrNull?.usi,
        'check': position.isCheck(),
        'rematch': rematchId,
      })..['rated'] = rated,
      'player': {
        ..._playerJson(pov),
        if (side != null) 'id': player(side).id else 'spectator': true,
        'version': version,
        'onGame': isOnGame(pov),
      },
      'opponent': {
        ..._playerJson(other),
        'onGame': isOnGame(other),
        if (isGone?.call(other) ?? false) 'isGone': true,
      },
      if (side == null) 'orientation': pov.name,
      'pref': _prefJson(viewer),
      'clock': _clockJson(side),
      'correspondence': _correspondenceJson(),
      'takebackable': side != null && isPlayable,
      'moretimeable': side != null && isPlayable && (clock != null || daysPerTurn != null),
      if (firstMoveIn != null)
        'expiration': {
          'idleMillis': DateTime.now().difference(movedAt).inMilliseconds,
          'millisToMove': firstMoveIn.inMilliseconds,
        },
      'steps': [
        for (final (i, position) in positions.indexed)
          {
            'ply': position.ply,
            'usi': i == 0 ? null : moves[i - 1].usi,
            'sfen': makeSfen(position),
            if (position.isCheck()) 'check': true,
          },
      ],
      'chat': chat,
      'tournament': tournament,
      'analysis': analysis?.roundJson(this),
      if (withBookmark) 'bookmarked': viewer?.bookmarks.contains(id),
      if (side != null && daysPerTurn != null && isPlayable)
        'forecast': forecasts[side] == null ? {'none': true} : {'steps': forecasts[side]},
    });
  }

  Json _prefJson(User? user) {
    final preferences = user?.preferences;
    return {
      'animationDuration': 250,
      'coords': 2,
      'resizeHandle': 1,
      'replay': 2,
      'clockAudible': 0,
      'clockTenths': preferences?['clockTenths'] ?? 1,
      'moveEvent': 2,
      if (preferences?['clockSound'] != false) 'clockSound': true,
      if (preferences?['confirmResign'] != 0) 'confirmResign': true,
      'highlightLastDests': true,
      'highlightCheck': true,
      'squareOverlay': true,
      'destination': true,
      'dropDestination': true,
      if (preferences?['premove'] != false) 'enablePremove': true,
      if (switch (preferences?['submitMove']) {
        2 => !isAiGame,
        1 => clock == null && !isAiGame,
        4 => daysPerTurn != null,
        _ => false,
      })
        'submitMove': true,
    };
  }

  /// The game of the API: exports, lists of games.
  Json exportJson({
    User? viewer,
    bool withMoves = true,
    bool withEvals = false,
    bool withClocks = false,
    bool withLastSfen = false,
    bool withBookmarked = false,
  }) {
    final config = clock?.config;
    Json player(Side side) {
      final player = this.player(side);
      return compact({
        'user': player.user?.light,
        'rating': player.rating,
        'ratingDiff': player.ratingDiff,
        'aiLevel': player.aiLevel,
        'analysis': analysis?.summary(this, side),
      });
    }

    return compact({
      'id': id,
      'variant': variantKeyOf(rule),
      'perf': perf,
      'tournament': tournamentId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastMoveAt': movedAt.millisecondsSinceEpoch,
      'status': status.name,
      'source': source,
      'players': {'sente': player(.sente), 'gote': player(.gote)},
      'initialSfen': initialSfen == dartshogi.initialSfen(rule) ? null : initialSfen,
      'winner': winner?.name,
      'moves': withMoves ? moves.map((move) => move.usi).join(' ') : null,
      'clocks': withClocks && timesLeft.isNotEmpty
          ? [for (final left in timesLeft) left.time]
          : null,
      'daysPerTurn': daysPerTurn,
      'analysis': withEvals ? analysis?.exportJson(this) : null,
      'lastSfen': withLastSfen ? makeSfen(position) : null,
      'lastMove': withLastSfen ? moves.lastOrNull?.usi : null,
      'bookmarked': withBookmarked && (viewer?.bookmarks.contains(id) ?? false),
      'clock': config == null
          ? null
          : {
              'initial': config.limit,
              'increment': config.increment,
              'byoyomi': config.byoyomi,
              'periods': config.periodsTotal,
              'totalTime': config.estimatedTotal,
            },
    })..['rated'] = rated;
  }

  /// The game among those that [side] is playing.
  Json playingJson(Side side) {
    final player = this.player(side);
    final opponent = this.player(side.opposite);
    return {
      'fullId': fullId(side),
      'gameId': id,
      'sfen': makeSfen(position),
      'color': side.name,
      'lastMove': moves.lastOrNull?.usi ?? '',
      'source': source,
      'status': status.json,
      'variant': variantJson(rule),
      'perf': perf,
      'rated': rated,
      'hasMoved': playedPlies > (side == startSide ? 0 : 1),
      'opponent': compact({
        'username': opponent.user?.name ?? (opponent.isAi ? 'YaneuraOu' : 'Anonymous'),
        'countryCode': opponent.user?.countryCode,
        'rating': opponent.rating,
        'title': opponent.user?.title,
        'ai': opponent.aiLevel,
        'aiCode': opponent.isAi ? 'yn' : null,
      })..['id'] = opponent.user?.id,
      'isMyTurn': isPlayable && turn == side,
      'secondsLeft': ?switch (clock) {
        final clock? => (clock.left(side).time / 100).round(),
        null => daysPerTurn == null ? null : _correspondenceLeft(side).round(),
      },
      'winner': ?winner?.name,
      if (player.berserk) 'berserk': true,
    };
  }

  /// What the socket tells of the last move.
  Json get moveEvent {
    final clock = this.clock;
    return compact({
      'usi': moves.last.usi,
      'sfen': shortSfen,
      'ply': ply,
      'clock': clock != null
          ? {
              'sente': clock.left(.sente).time / 100,
              'gote': clock.left(.gote).time / 100,
              'sPer': clock.left(.sente).periods,
              'gPer': clock.left(.gote).periods,
            }
          : daysPerTurn != null
          ? {'sente': _correspondenceLeft(.sente), 'gote': _correspondenceLeft(.gote)}
          : null,
      'status': isPlayable ? null : status.json,
      'winner': winner?.name,
      'check': position.isCheck(),
    });
  }

  /// The position without the number of the move.
  String get shortSfen => makeSfen(position).split(' ').take(3).join(' ');

  Json get endEvent {
    final clock = this.clock;
    return compact({
      'winner': winner?.name,
      'status': status.json,
      'clock': clock == null
          ? null
          : {
              'sc': clock.left(.sente).time,
              'gc': clock.left(.gote).time,
              'sp': clock.left(.sente).periods,
              'gp': clock.left(.gote).periods,
            },
      'ratingDiff': sente.ratingDiff == null
          ? null
          : {'sente': sente.ratingDiff, 'gote': gote.ratingDiff},
    });
  }
}
