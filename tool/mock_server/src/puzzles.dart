import 'dart:math';

import 'package:dartshogi/dartshogi.dart';

import 'game.dart';
import 'http.dart';
import 'puzzle_data.dart';
import 'users.dart';

/// A puzzle as lishogi stores it: one that comes from a game begins with the move that leads to it.
class Puzzle({
  required final String id,

  /// The position before the first move of [line].
  required final String sfen,
  required final List<String> line,
  required final int rating,
  required final int plays,
  final Game? game,

  /// The moves of [game] up to the position to solve.
  final int movesOfGame = 0,
  final String? author,
  final String? description,
}) {
  late final Position start = positionOf(sfen)!;

  /// The position to solve.
  late final Position position = game == null
      ? start
      : start.playUnchecked(MoveOrDrop.parse(line.first)!);
  late final List<String> solution = game == null ? line : line.sublist(1);
  late final bool isMate = _endPosition.outcome()?.result == GameResult.checkmate;

  Position get _endPosition =>
      solution.fold(position, (position, usi) => position.playUnchecked(MoveOrDrop.parse(usi)!));

  late final Set<String> themes = {
    if (isMate) ...{'mate', 'mateIn${solution.length}'},
    if (!isMate) 'crushing',
    switch (solution.length) {
      1 => 'oneMove',
      3 => 'short',
      5 => 'long',
      _ => 'veryLong',
    },
    if (game == null) ...{'tsume', 'otherSources'},
    if (game != null) ...{'lishogiGames', if (movesOfGame < 70) 'middlegame' else 'endgame'},
    if (_isSacrifice) 'sacrifice',
  };

  /// Whether the first piece, better than a pawn, is taken at once.
  bool get _isSacrifice {
    if (solution.length < 3) return false;
    final first = MoveOrDrop.parse(solution[0])!;
    final piece = position.playUnchecked(first).board.pieceAt(first.to)!;
    return MoveOrDrop.parse(solution[1])!.to == first.to && piece.role != Role.pawn;
  }

  Json get _json => {
    'id': id,
    'rating': rating,
    'plays': plays,
    'initialSfen': sfen,
    'initialPly': start.ply,
    'solution': solution,
    'themes': themes.where((theme) => theme != 'mate').toList(),
    if (game != null) 'initialUsi': line.first,
  };

  Json get mobileJson => {..._json, 'gameId': game?.id, 'author': author};

  /// The puzzle with the details of where it comes from.
  Json dailyJson() => {
    'game': switch (game) {
      final game? => {
        'id': game.id,
        'perf': {'icon': '', 'name': 'Correspondence'},
        'rated': game.rated,
        'players': [
          for (final side in Side.values)
            compact({
              'color': side.name,
              'userId': game.player(side).user?.id,
              'name': game.player(side).user?.name,
              'title': game.player(side).user?.title,
              'rating': game.player(side).rating,
              'countryCode': game.player(side).user?.countryCode,
            }),
        ],
        'moves': game.moves.take(movesOfGame).map((move) => move.usi).join(' '),
      },
      null => compact({'sfen': sfen, 'author': author, 'description': description}),
    },
    'puzzle': _json,
    'theme': {'key': 'mix', 'name': 'Healthy mix', 'desc': 'A bit of everything.'},
  };

  Json get stormJson => {
    'id': id,
    'sfen': makeSfen(position),
    'line': solution.join(' '),
    'rating': rating,
    if (game != null) 'lastUsi': line.first,
  };
}

/// The result of a puzzle solved by the user.
class PuzzleRound({
  required final Puzzle puzzle,

  /// The first try, the only one that counts.
  required final bool isWin,
  required final DateTime date,
}) {
  /// Solved later, after a failure.
  bool isFixed = false;
  bool? vote;
}

/// The end of a run of storm.
typedef StormRun = ({
  DateTime date,
  int score,
  int moves,
  int errors,
  int combo,
  int time,
  int highest,
});

/// The puzzles, and what the user did with them.
class PuzzleBook(final List<Game> games) {
  this {
    final random = Random(12);
    int around(int rating) => rating + random.nextInt(240) - 120;
    for (final (i, (id, sfen, solution)) in composedPuzzles.indexed) {
      final line = solution.split(' ');
      _add(
        Puzzle(
          id: id,
          sfen: sfen,
          line: line,
          rating: around(850 + 200 * line.length),
          plays: 40 + random.nextInt(9000),
          author: switch (i % 3) {
            0 => 'Mock composer',
            1 => 'http://localhost/composer',
            _ => null,
          },
          description: i.isEven ? 'Composed at random, for the tests.' : null,
        ),
      );
    }
    for (final (id, gameIndex, movesPlayed, solution) in gamePuzzles) {
      final game = games[gameIndex];
      final rest = solution.split(' ');
      _add(
        Puzzle(
          id: id,
          sfen: makeSfen(game.positions[movesPlayed - 1]),
          line: [game.moves[movesPlayed - 1].usi, ...rest],
          rating: around(1100 + 180 * rest.length),
          plays: 40 + random.nextInt(9000),
          game: game,
          movesOfGame: movesPlayed,
        ),
      );
    }
  }

  final puzzles = <String, Puzzle>{};

  void _add(Puzzle puzzle) => puzzles[puzzle.id] = puzzle;

  Puzzle get daily => puzzles[gamePuzzles.first.$1]!;

  /// The puzzles of [theme], all for the key `mix`.
  List<Puzzle> ofTheme(String theme) => [
    for (final puzzle in puzzles.values)
      if (theme == 'mix' || puzzle.themes.contains(theme)) puzzle,
  ];

  // The results of the user, oldest first

  final rounds = <PuzzleRound>[];

  PuzzleRound? roundOf(Puzzle puzzle) =>
      rounds.where((round) => round.puzzle == puzzle).firstOrNull;

  /// Puzzles that the user did not solve yet, or if there are none left those from long ago.
  List<Puzzle> next(String theme, {required int nb, String difficulty = 'normal'}) {
    final wanted = switch (difficulty) {
      'easiest' => 700,
      'easier' => 1100,
      'harder' => 1700,
      'hardest' => 2100,
      _ => 1400,
    };
    int order(Puzzle puzzle) {
      final index = rounds.indexWhere((round) => round.puzzle == puzzle);
      return (index + 1) * 10000 + (puzzle.rating - wanted).abs();
    }

    return (ofTheme(theme)..sort((a, b) => order(a).compareTo(order(b)))).take(nb).toList();
  }

  /// Notes a result, returns the change of the rating of [user].
  int solve(User user, Puzzle puzzle, {required bool isWin, bool isRated = true}) {
    if (roundOf(puzzle) case final round?) {
      if (isWin) round.isFixed = true;
      return 0;
    }
    rounds.add(PuzzleRound(puzzle: puzzle, isWin: isWin, date: DateTime.now()));
    if (!isRated) return 0;
    final expected = 1 / (1 + pow(10, (puzzle.rating - user.puzzleRating) / 400));
    final diff = (24 * ((isWin ? 1 : 0) - expected)).round();
    user.puzzleRating += diff;
    return diff;
  }

  /// The results of the last days, before this one.
  void seedRounds() {
    final past = puzzles.values.indexed.where((entry) => entry.$1 % 3 == 0).toList();
    for (final (i, (_, puzzle)) in past.indexed) {
      final round = PuzzleRound(
        puzzle: puzzle,
        isWin: i % 4 != 1,
        date: DateTime.now().subtract(Duration(days: (past.length - i) ~/ 2, hours: 1 + i % 2)),
      );
      rounds.add(round);
    }
  }

  List<PuzzleRound> _since(int days) {
    final from = DateTime.now().subtract(Duration(days: days));
    return rounds.where((round) => round.date.isAfter(from)).toList();
  }

  static Json _results(List<PuzzleRound> rounds) {
    final average =
        rounds.map((round) => round.puzzle.rating).reduce((a, b) => a + b) ~/ rounds.length;
    final wins = rounds.where((round) => round.isWin).length;
    return {
      'nb': rounds.length,
      'firstWins': wins,
      'replayWins': rounds.where((round) => round.isFixed).length,
      'puzzleRatingAvg': average,
      'performance': (average - 500 + 1000 * wins / rounds.length).round(),
    };
  }

  /// Null when nothing was solved during the last [days].
  Json? dashboardJson(int days) {
    final rounds = _since(days);
    if (rounds.isEmpty) return null;
    final byTheme = <String, List<PuzzleRound>>{};
    for (final round in rounds) {
      for (final theme in round.puzzle.themes) {
        if (!const {'oneMove', 'short', 'long', 'mate'}.contains(theme)) {
          (byTheme[theme] ??= []).add(round);
        }
      }
    }
    return {
      'days': days,
      'global': _results(rounds),
      'themes': {
        for (final MapEntry(key: theme, value: rounds) in byTheme.entries)
          theme: {'theme': themeNames[theme]!.$1, 'results': _results(rounds)},
      },
    };
  }

  /// The puzzles failed during the last [days], and not solved since.
  List<Puzzle> failed(int days, String theme) => [
    for (final round in _since(days))
      if (!round.isWin && !round.isFixed && ofTheme(theme).contains(round.puzzle)) round.puzzle,
  ];

  // Storm

  final stormRuns = <StormRun>[
    for (final (i, score) in [17, 9, 22, 14, 11].indexed)
      (
        date: DateTime.now().subtract(Duration(days: i * 4 + 2)),
        score: score,
        moves: score * 2,
        errors: i,
        combo: score + 3,
        time: 180 + score,
        highest: 1200 + score * 20,
      ),
  ];

  /// What the next run has to be signed for.
  String stormKey = 'mockStormKey';

  static String signatureOf(String key) =>
      'signed${key.codeUnits.fold(7, (hash, unit) => (hash * 31 + unit) & 0x3fffffff)}';

  static const _stormPeriods = {'day': 1, 'week': 7, 'month': 30, 'allTime': 36500};

  int _best(int days) {
    final from = DateTime.now().subtract(Duration(days: days));
    return stormRuns
        .where((run) => run.date.isAfter(from))
        .fold(0, (best, run) => max(best, run.score));
  }

  Json get stormHigh => _stormPeriods.map((key, days) => MapEntry(key, _best(days)));

  Json stormRecord(StormRun run) {
    // The longest period that the run is the best of.
    final beaten = _stormPeriods.entries
        .where((period) => run.score > _best(period.value))
        .lastOrNull;
    final previous = beaten == null ? 0 : _best(beaten.value);
    stormRuns.insert(0, run);
    return {
      'saved': true,
      if (beaten != null) 'newHigh': {'key': beaten.key, 'prev': previous},
    };
  }

  Json get stormDashboardJson {
    final days = <String, List<StormRun>>{};
    for (final run in stormRuns) {
      final day = '${run.date.year}/${run.date.month}/${run.date.day}';
      (days[day] ??= []).add(run);
    }
    return {
      'high': stormHigh,
      'days': [
        for (final MapEntry(key: day, value: runs) in days.entries)
          if (runs.reduce((a, b) => a.score >= b.score ? a : b) case final best)
            {
              '_id': day,
              'score': best.score,
              'moves': best.moves,
              'errors': best.errors,
              'combo': best.combo,
              'time': best.time,
              'highest': best.highest,
              'runs': runs.length,
            },
      ],
    };
  }

  List<Puzzle> get stormPuzzles {
    final sorted = puzzles.values.toList()..sort((a, b) => a.rating.compareTo(b.rating));
    // There are not many: the same come back, so that a run does not end too soon.
    return [...sorted, ...sorted, ...sorted];
  }
}

/// The themes by category, as on the website.
const themeCategories = {
  'Recommended': ['mix'],
  'Phases': ['opening', 'middlegame', 'endgame'],
  'Motifs': ['tsume', 'fork', 'pin', 'sacrifice', 'strikingPawn', 'joiningPawn', 'edgeAttack'],
  'Mates': ['mate', 'mateIn1', 'mateIn3', 'mateIn5', 'mateIn7', 'mateIn9'],
  'Goals': ['equality', 'advantage', 'crushing', 'mate'],
  'Lengths': ['oneMove', 'short', 'long', 'veryLong'],
  'Origin': ['lishogiGames', 'otherSources'],
};

const themeNames = {
  'mix': ('Healthy mix', 'A bit of everything.'),
  'opening': ('Opening', 'A tactic during the first phase of the game.'),
  'middlegame': ('Middlegame', 'A tactic during the second phase of the game.'),
  'endgame': ('Endgame', 'A tactic during the last phase of the game.'),
  'tsume': ('Tsume', 'Your goal is to checkmate your opponent. Every move has to be a check.'),
  'fork': ('Fork', 'A move where the moved piece attacks two opponent pieces at once.'),
  'pin': ('Pin', 'A tactic involving pins.'),
  'sacrifice': ('Sacrifice', 'A tactic involving giving up material in the short-term.'),
  'strikingPawn': ('Striking pawn', "Dropping a pawn in front of the opponent's piece."),
  'joiningPawn': ('Joining pawn', 'A pawn is dropped to be taken.'),
  'edgeAttack': ('Edge attack', "Attacking the opponent's first or ninth file."),
  'mate': ('Mate', 'Win the game with style.'),
  'mateIn1': ('Mate in 1', 'Deliver checkmate in one move.'),
  'mateIn3': ('Mate in 3', 'Deliver checkmate in three moves.'),
  'mateIn5': ('Mate in 5', 'Deliver checkmate in five moves.'),
  'mateIn7': ('Mate in 7', 'Deliver checkmate in seven moves.'),
  'mateIn9': ('Mate in 9 or more', 'Figure out a long mating sequence.'),
  'equality': ('Equality', 'Come back from a losing position.'),
  'advantage': ('Advantage', 'Seize your chance to get a decisive advantage.'),
  'crushing': ('Crushing', 'Spot the opponent blunder to obtain a crushing advantage.'),
  'oneMove': ('One-move puzzle', 'A puzzle that is only one move long.'),
  'short': ('Short puzzle', 'Three moves to win.'),
  'long': ('Long puzzle', 'Five moves to win.'),
  'veryLong': ('Very long puzzle', 'Seven moves or more to win.'),
  'lishogiGames': ('From Lishogi games', 'Puzzles generated from games played on Lishogi.'),
  'otherSources': ('From other sources', 'Puzzles that others composed.'),
};
