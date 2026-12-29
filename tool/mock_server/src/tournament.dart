import 'dart:math';

import 'clock.dart';
import 'game.dart';
import 'http.dart';
import 'sockets.dart';
import 'users.dart';

enum TournamentFormat() {
  arena,
  robin,
  organized,
}

enum TournamentStatus(final int id) {
  created(10),
  started(20),
  finished(30),
}

/// A result in the sheet of an arena, with the ids of the flags of `ArenaSheet.scala`.
typedef Score = ({int value, int flag, bool? isWin, bool isBerserk});

/// A user in a tournament.
class Competitor(final User user, {final String? team, final int order = 0}) {
  final int rating = user.rating;
  bool isWithdrawn = false;
  bool isKicked = false;
  int arrangementPoints = 0;
  final games = <Game>[];

  Iterable<Game> get _finished => games.where((game) => !game.isPlayable);

  Game? get currentGame => games.where((game) => game.isPlayable).firstOrNull;

  /// The scores of an arena, oldest first.
  List<Score> get scores {
    final scores = <Score>[];
    final finished = _finished.toList();
    bool isWin(Game game) => game.winner != null && game.winner == game.sideOf(user);
    for (final (i, game) in finished.indexed) {
      final isOnFire =
          scores.length > 1 && scores.last.isWin == true && scores[scores.length - 2].isWin == true;
      final isBerserk = game.player(game.sideOf(user)!).berserk;
      if (isWin(game)) {
        final startsStreak =
            (scores.lastOrNull?.flag ?? 0) == 2 ||
            i == finished.length - 1 ||
            isWin(finished[i + 1]);
        final flag = isOnFire ? 3 : (startsStreak ? 2 : 1);
        final bonus = isBerserk && game.playedPlies >= 14 ? 1 : 0;
        scores.add((
          value: (isOnFire ? 4 : 2) + bonus,
          flag: flag,
          isWin: true,
          isBerserk: isBerserk,
        ));
      } else if (game.winner == null) {
        scores.add((
          value: isOnFire ? 2 : 1,
          flag: isOnFire ? 3 : 1,
          isWin: null,
          isBerserk: isBerserk,
        ));
      } else {
        scores.add((value: 0, flag: 1, isWin: false, isBerserk: isBerserk));
      }
    }
    return scores;
  }

  int get arenaScore => scores.fold(0, (sum, score) => sum + score.value);

  bool get isOnFire {
    final scores = this.scores;
    return scores.length > 1 && scores.reversed.take(2).every((score) => score.isWin == true);
  }

  int? get performance {
    final finished = _finished.toList();
    if (finished.length < 3) return null;
    final sum = finished.fold<int>(0, (sum, game) {
      final side = game.sideOf(user)!;
      final bonus = game.winner == null ? 0 : (game.winner == side ? 500 : -500);
      return sum + (game.player(side.opposite).rating ?? 1500) + bonus;
    });
    return sum ~/ finished.length;
  }
}

/// A game to play in a tournament that is not an arena.
class Arrangement(
  final String id, {
  required final User? user1,
  required final User? user2,
  final String? name,
  final String? color,

  /// When the players agreed to play, or the organizer decided it.
  var DateTime? scheduledAt,
  final bool isTimeLocked = false,

  /// The points of a win, a draw and a loss, if they are not the usual ones.
  final ({int w, int d, int l})? points,
}) {
  Game? game;

  /// The games whose results were annulled.
  final annulled = <Game>[];

  /// The times that the players suggest, by the id of the user.
  final suggestions = <String, DateTime>{};

  bool isPlayer(User user) => user == user1 || user == user2;

  int pointsOf(User user) {
    final (:w, :d, :l) = points ?? (w: 3, d: 2, l: 1);
    final winner = game?.winner;
    return winner == null ? d : (game!.player(winner).user == user ? w : l);
  }

  Json get json {
    Json? player(User? user) => user == null
        ? null
        : {'id': user.id, 'scheduledAt': ?suggestions[user.id]?.millisecondsSinceEpoch};
    final game = this.game;
    return compact({
      'id': id,
      'user1': player(user1),
      'user2': player(user2),
      'name': name,
      'color': game == null ? color : (game.sente.user == user1 ? 'sente' : 'gote'),
      'points': switch (points) {
        (:final w, :final d, :final l) => {'w': w, 'd': d, 'l': l},
        null => null,
      },
      'gameId': game?.id,
      'prevGameIds': annulled.isEmpty ? null : [for (final game in annulled) game.id],
      'startedAt': game?.createdAt.millisecondsSinceEpoch,
      'status': game?.status.id,
      'winner': game?.winner == null ? null : game!.player(game.winner!).user?.id,
      'plies': game == null || game.isPlayable ? null : game.playedPlies,
      'scheduledAt': scheduledAt?.millisecondsSinceEpoch,
      'locked': isTimeLocked,
    });
  }
}

typedef TeamBattle = ({Map<String, String> teams, int nbLeaders});

/// The state of a tournament and its payloads, as `JsonView.scala` and `ApiJsonView.scala`.
class Tournament({
  required final String id,
  required final String name,
  required var DateTime startsAt,
  required final int minutes,
  final TournamentFormat format = .arena,
  final ClockConfig? clock = const ClockConfig(limit: 300, byoyomi: 10),
  final int? days,
  final bool rated = true,
  final String createdBy = 'lishogi',
  final String? freq,
  final String? password,
  final int? maxRating,
  final TeamBattle? teamBattle,
  final String? description,
  final bool candidatesOnly = false,
}) {
  final competitors = <String, Competitor>{};

  /// Who asked to join, and who was refused.
  final candidates = <User>{};
  final denied = <User>{};
  final arrangements = <Arrangement>[];
  final chat = <Json>[];
  final room = Room();
  TournamentStatus status = .created;
  Game? featured;

  /// Whether the organizer keeps new players out.
  bool isClosed = false;

  /// When the users who left may join again.
  final pausedUntil = <String, DateTime>{};
  final pauses = <String, int>{};

  static const _pageSize = 10;

  DateTime get finishesAt => startsAt.add(Duration(minutes: minutes));
  bool get isArena => format == .arena;
  bool get isStarted => status == .started;
  bool get isFinished => status == .finished;
  bool get isBerserkable =>
      isArena &&
      clock != null &&
      ((clock!.increment == 0 && clock!.byoyomi == 0) || clock!.limit > 0);

  int scoreOf(Competitor competitor) =>
      isArena ? competitor.arenaScore : competitor.arrangementPoints;

  List<Competitor> get ranking {
    final scores = {for (final one in competitors.values) one: scoreOf(one)};
    return competitors.values.toList()..sort((a, b) {
      final byScore = scores[b]!.compareTo(scores[a]!);
      if (byScore != 0) return byScore;
      // Elsewhere, who joined first is ranked higher.
      return isArena ? b.rating.compareTo(a.rating) : a.order.compareTo(b.order);
    });
  }

  int rankOf(User user) => ranking.indexWhere((one) => one.user == user) + 1;

  /// Why [user] cannot join, null if there is no reason.
  String? refusalOf(User user) => switch (maxRating) {
    final max? when user.rating > max => 'Top monthly rating (${user.rating}) is too high',
    _ => null,
  };

  Json? _clockJson() => switch (clock) {
    final clock? => {
      'limit': clock.limit,
      'byoyomi': clock.byoyomi,
      'increment': clock.increment,
      'periods': clock.periodsTotal,
    },
    null => {'days': days},
  };

  /// The tournament in the lists.
  Json get baseJson => {
    'id': id,
    'createdBy': createdBy,
    'system': format.name,
    'minutes': minutes,
    'clock': _clockJson(),
    'rated': rated,
    'fullName': name,
    'nbPlayers': competitors.length,
    'variant': {'key': 'standard', 'name': 'Standard'},
    'startsAt': startsAt.millisecondsSinceEpoch,
    'finishesAt': finishesAt.millisecondsSinceEpoch,
    'status': status.id,
    'perf': _perfJson,
    ...compact({
      'secondsToStart': status == .created ? _secondsTo(startsAt) : null,
      'hasMaxRating': maxRating != null,
      'private': password != null,
      'schedule': freq == null ? null : {'freq': freq, 'speed': 'rapid'},
      'teamBattle': teamBattle == null
          ? null
          : {'teams': teamBattle!.teams.keys.toList(), 'nbLeaders': teamBattle!.nbLeaders},
      'winner': !isFinished || competitors.isEmpty
          ? null
          : {
              'id': ranking.first.user.id,
              'name': ranking.first.user.name,
              'title': ranking.first.user.title,
            },
    }),
  };

  Json get _perfJson => clock == null
      ? {'icon': '', 'key': 'correspondence', 'name': 'Correspondence'}
      : {'icon': '', 'key': 'realTime', 'name': 'Real time'};

  static int _secondsTo(DateTime date) => max(date.difference(DateTime.now()).inSeconds, 0);

  Json json({required User? me, required bool isPartial, int? page, bool withVersion = false}) {
    final mine = me == null ? null : competitors[me.id];
    final myRank = mine == null ? null : rankOf(me!);
    final pause = me == null ? null : pausedUntil[me.id];
    final refusal = me == null || mine != null ? null : refusalOf(me);
    final wait = pause == null ? 0 : pause.difference(DateTime.now()).inSeconds;
    return {
      'nbPlayers': competitors.length,
      'duels': _duels,
      'standing': isArena
          ? standing(page ?? (myRank == null ? 1 : (myRank - 1) ~/ _pageSize + 1))
          : _arrangementStanding,
      ...compact({
        'isStarted': isStarted,
        'isFinished': isFinished,
        'isRecentlyFinished':
            isFinished && DateTime.now().difference(finishesAt) < const Duration(minutes: 30),
        'candidatesOnly': candidatesOnly,
        'isCandidate': candidates.contains(me),
        'isDenied': denied.contains(me),
        'isClosed': isClosed,
        if (me != null && me.id == createdBy) ...{
          'candidates': [for (final user in candidates) user.light],
          'denied': [for (final user in denied) user.light],
        },
        'nbActivePlayers': isArena && isStarted && mine != null && competitors.length < 30
            ? competitors.values.where((one) => !one.isWithdrawn).length
            : null,
        'secondsToFinish': isFinished ? null : _secondsTo(finishesAt),
        'secondsToStart': isFinished ? null : _secondsTo(startsAt),
        'me': mine == null
            ? null
            : {
                'rank': myRank,
                'withdraw': mine.isWithdrawn,
                'gameId': isArena ? mine.currentGame?.id : null,
                'username': me!.name,
                if (wait > 1) 'pauseDelay': wait,
              },
        'featured': isStarted ? _featuredJson : null,
        'podium': isArena && isFinished
            ? [
                for (final (i, one) in ranking.take(3).indexed)
                  {
                    ..._playerJson(one, i + 1),
                    'nb': _countsJson(one),
                    'performance': ?one.performance,
                  },
              ]
            : null,
        'pairingsClosed': isStarted && isArena && _secondsTo(finishesAt) < 30,
        'stats': isFinished ? _stats : null,
        'socketVersion': withVersion ? room.version : null,
        'teamStanding': _teamStanding,
      }),
      if (!isPartial) ...{
        'id': id,
        'createdBy': createdBy,
        'startsAt': startsAt.toUtc().toIso8601String(),
        'system': format.name,
        'fullName': name,
        'minutes': minutes,
        'perf': {'icon': _perfJson['icon'], 'name': _perfJson['name']},
        'clock': _clockJson(),
        'variant': 'standard',
        'rated': rated,
        'verdicts': {
          'list': [
            if (maxRating != null)
              {'condition': 'Rated ≤ $maxRating in Real time', 'verdict': refusal ?? 'ok'},
          ],
          'accepted': refusal == null,
        },
        ...compact({
          'maxGames': format == .organized ? 200 : null,
          'berserkable': isBerserkable,
          'schedule': freq == null ? null : {'freq': freq, 'speed': 'rapid'},
          'private': password != null,
          'proverb': isFinished
              ? null
              : {'japanese': '歩のない将棋は負け将棋', 'english': 'A shogi without pawns is lost shogi'},
          'description': description,
          'teamBattle': teamBattle == null
              ? null
              : {
                  'teams': teamBattle!.teams,
                  'nbLeaders': teamBattle!.nbLeaders,
                  // The user of the app is in all the teams but the last.
                  if (me != null)
                    'joinWith': teamBattle!.teams.keys.take(teamBattle!.teams.length - 1).toList(),
                },
        }),
      },
    };
  }

  Json standing(int page) => {
    'page': page,
    'players': [
      for (final (i, one) in ranking.indexed.skip((page - 1) * _pageSize).take(_pageSize))
        _playerJson(one, i + 1),
    ],
  };

  Json _playerJson(Competitor one, int rank) => {
    'id': one.user.id,
    'name': one.user.name,
    'rank': rank,
    'rating': one.rating,
    'score': one.arenaScore,
    'sheet': {
      'scores': one.scores.reversed.map(_scoreJson).toList(),
      'total': one.arenaScore,
      if (one.isOnFire) 'fire': true,
    },
    ...compact({'title': one.user.title, 'withdraw': one.isWithdrawn, 'team': one.team}),
  };

  static Object _scoreJson(Score score) =>
      score.flag == 1 ? score.value : [score.value, score.flag];

  static Json _countsJson(Competitor one) => {
    'game': one.scores.length,
    'berserk': one.scores.where((score) => score.isBerserk).length,
    'win': one.scores.where((score) => score.isWin == true).length,
  };

  Json get _arrangementStanding => {
    'players': [
      for (final one in competitors.values)
        {
          'id': one.user.id,
          'name': one.user.name,
          'patron': one.user.isPatron,
          'order': one.order,
          'rating': one.rating,
          'score': one.arrangementPoints,
          'magicScore': one.isKicked ? 0 : one.arrangementPoints * 10000 + 1000 - one.order,
          ...compact({
            'title': one.user.title,
            'countryCode': one.user.countryCode,
            'withdraw': one.isWithdrawn,
            'kicked': one.isKicked,
          }),
        },
    ],
    'arrangements': [for (final arrangement in arrangements) arrangement.json],
  };

  List<Json> get _duels => [
    if (isArena && isStarted)
      for (final game in {for (final one in competitors.values) ?one.currentGame}.take(6))
        {
          'id': game.id,
          'p': [
            for (final user in [game.sente.user!, game.gote.user!])
              compact({'n': user.name, 'r': user.rating, 'k': rankOf(user), 't': user.title}),
          ],
        },
  ];

  Json? get _featuredJson {
    final game = featured;
    if (game == null) return null;
    Json player(Player player) => compact({
      'rank': rankOf(player.user!),
      'name': player.user!.name,
      'rating': player.rating,
      'title': player.user!.title,
      'berserk': player.berserk,
    });
    return {
      'id': game.id,
      'sfen': game.shortSfen,
      'color': 'sente',
      'lastMove': game.moves.lastOrNull?.usi ?? '',
      'variant': 'standard',
      'sente': player(game.sente),
      'gote': player(game.gote),
    };
  }

  Json get _stats {
    final games = {for (final one in competitors.values) ...one.games};
    int count(bool Function(Game game) test) => games.where(test).length;
    return {
      'games': games.length,
      'moves': games.fold<int>(0, (sum, game) => sum + game.playedPlies),
      'senteWins': count((game) => game.winner == .sente),
      'goteWins': count((game) => game.winner == .gote),
      'draws': count((game) => game.winner == null),
      'berserks': count((game) => game.sente.berserk) + count((game) => game.gote.berserk),
      'averageRating': competitors.isEmpty
          ? 0
          : competitors.values.fold<int>(0, (sum, one) => sum + one.rating) ~/ competitors.length,
    };
  }

  /// The players of [team], the best first.
  List<Competitor> membersOf(String team) => ranking.where((one) => one.team == team).toList();

  List<Json>? get _teamStanding {
    final battle = teamBattle;
    if (battle == null) return null;
    final teams = [
      for (final id in battle.teams.keys)
        (id: id, leaders: membersOf(id).take(battle.nbLeaders).toList()),
    ];
    int score(List<Competitor> leaders) =>
        leaders.fold(0, (sum, leader) => sum + leader.arenaScore);
    teams.sort((a, b) => score(b.leaders).compareTo(score(a.leaders)));
    return [
      for (final (i, team) in teams.indexed)
        {
          'rank': i + 1,
          'id': team.id,
          'score': score(team.leaders),
          'players': [
            for (final leader in team.leaders)
              {'user': leader.user.light, 'score': leader.arenaScore},
          ],
        },
    ];
  }

  List<Json> get teamStanding => _teamStanding ?? const [];

  Json teamJson(String team) {
    final members = membersOf(team);
    int average(int Function(Competitor one) value) => members.isEmpty
        ? 0
        : members.fold<int>(0, (sum, one) => sum + value(one)) ~/ members.length;
    return {
      'id': team,
      'nbPlayers': members.length,
      'rating': average((one) => one.rating),
      'perf': average((one) => one.performance ?? one.rating),
      'score': average((one) => one.arenaScore),
      'topPlayers': [
        for (final one in members.take(20))
          compact({
            'name': one.user.name,
            'rating': one.rating,
            'fire': one.isOnFire,
            'title': one.user.title,
          })..['score'] = one.arenaScore,
      ],
    };
  }

  /// The games of a player, newest first.
  Json playerJson(Competitor one) {
    final games = one.games.reversed.toList();
    final scores = [if (games.firstOrNull?.isPlayable ?? false) null, ...one.scores.reversed];
    return {
      'player': {
        'id': one.user.id,
        'name': one.user.name,
        'rating': one.rating,
        'score': scoreOf(one),
        'fire': isArena && one.isOnFire,
        'nb': isArena
            ? _countsJson(one)
            : {
                'game': one.games.length,
                'win': one.scores.where((score) => score.isWin == true).length,
              },
        ...compact({
          'title': one.user.title,
          'performance': one.performance,
          'rank': rankOf(one.user),
          'withdraw': one.isWithdrawn,
          'team': one.team,
        }),
      },
      isArena ? 'pairings' : 'arrangements': [
        for (final (i, game) in games.indexed)
          if (game.sideOf(one.user)! case final side)
            {
              'id': game.id,
              'color': side.name,
              'op': {
                'rating': game.player(side.opposite).rating,
                'name': ?game.player(side.opposite).user?.name,
                'title': ?game.player(side.opposite).user?.title,
              },
              'win': game.winner == null ? null : game.winner == side,
              'status': game.status.id,
              if (isArena) ...{
                'score': scores[i] == null ? null : _scoreJson(scores[i]!),
                if (game.player(side).berserk) 'berserk': true,
              },
            },
      ],
    };
  }

  /// The tournament as given with one of its games.
  Json gameJson(Game game) => {
    'id': id,
    'name': name,
    'format': format.name,
    'running': isStarted,
    ...compact({
      'secondsToFinish': isStarted ? _secondsTo(finishesAt) : null,
      'berserkable': isStarted && isBerserkable,
      'nbSecondsForFirstMove': isStarted ? game.timeForFirstMove?.inSeconds : null,
      'ranks': isStarted
          ? {'sente': rankOf(game.sente.user!), 'gote': rankOf(game.gote.user!)}
          : null,
      'top': [
        for (final one in ranking.take(20))
          compact({
            'n': one.user.name,
            't': one.user.title,
            'f': one.isOnFire,
            'w': one.isWithdrawn,
          })..['s'] = scoreOf(one),
      ],
    }),
  };
}
