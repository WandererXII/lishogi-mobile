import 'dart:convert';

import '../http.dart';
import '../puzzles.dart';
import '../users.dart';
import '../world.dart';

/// Puzzles, their history and statistics, and storm.
void addPuzzleRoutes(Router router, World world) {
  final book = world.puzzles;
  Json? userJson(User? user) => user == null ? null : {'id': user.id, 'rating': user.puzzleRating};
  int days(MockRequest request) => int.tryParse(request.param('days')) ?? 30;

  router
    ..get('/api/puzzle/daily', (request) {
      return Reply.json({...book.daily.dailyJson(), 'user': ?userJson(request.user)});
    })
    ..get('/training/themes', (request) {
      return Reply.json({
        'themes': {
          for (final MapEntry(key: category, value: themes) in themeCategories.entries)
            category: [
              for (final theme in themes)
                if (book.ofTheme(theme).length case final count when count > 0)
                  {
                    'key': theme,
                    'name': themeNames[theme]!.$1,
                    'desc': themeNames[theme]!.$2,
                    'count': count,
                  },
            ],
        },
      });
    })
    ..get('/training/mobile/:themeOrId', (request) {
      final themeOrId = request.param('themeOrId');
      final puzzle = book.puzzles[themeOrId];
      if (puzzle == null && !themeNames.containsKey(themeOrId)) return Reply.notFound;
      final puzzles = puzzle != null
          ? [puzzle]
          : book.next(
              themeOrId,
              nb: (request.queryInt('nb') ?? 16).clamp(0, 50),
              difficulty: request.query['difficulty'] ?? 'normal',
            );
      return Reply.json({
        'puzzles': [for (final puzzle in puzzles) puzzle.mobileJson],
        'theme': puzzle != null ? 'mix' : themeOrId,
        'user': ?userJson(request.user),
      });
    })
    ..post('/training/mobile-solve', (request) {
      final solutions = (jsonDecode(request.body) as Json)['solutions']! as List<Object?>;
      if (solutions.length > 30) return const Reply.error(400, 'Too many solutions');
      final user = request.user;
      if (user == null) return Reply.json(<Object?>[]);
      return Reply.json([
        for (final solution in solutions.cast<Json>())
          if (book.puzzles[solution['id']] case final puzzle?)
            {
              'id': puzzle.id,
              'win': solution['win'],
              'ratingDiff': book.solve(
                user,
                puzzle,
                isWin: solution['win']! as bool,
                isRated: solution['rated'] != false,
              ),
            },
      ]);
    })
    ..post('/training/:id/vote', (request) {
      request.me;
      final puzzle = book.puzzles[request.param('id')];
      final round = puzzle == null ? null : book.roundOf(puzzle);
      if (round == null) return const Reply.error(404, 'No round to vote on');
      round.vote = request.form['vote'] == 'true';
      return Reply.ok;
    })
    ..get('/api/puzzle/activity', (request) {
      request.me;
      final before = request.queryInt('before');
      return Reply.ndjson([
        for (final PuzzleRound(:puzzle, :date, :isWin)
            in book.rounds.reversed
                .where((round) => before == null || round.date.millisecondsSinceEpoch < before)
                .take(request.queryInt('max') ?? 50))
          {
            'id': puzzle.id,
            'date': date.millisecondsSinceEpoch,
            'win': isWin,
            'puzzleRating': puzzle.rating,
            'sfen': puzzle.stormJson['sfen'],
            'lastUsi': ?puzzle.stormJson['lastUsi'],
          },
      ]);
    })
    ..get('/api/puzzle/dashboard/:days', (request) {
      request.me;
      final dashboard = book.dashboardJson(days(request));
      return dashboard == null ? Reply.notFound : Reply.json(dashboard);
    })
    ..get('/api/puzzle/replay/:days/:theme', (request) {
      request.me;
      final theme = request.param('theme');
      final name = themeNames[theme];
      if (name == null) return Reply.notFound;
      final failed = book.failed(days(request), theme);
      return Reply.json({
        'replay': {
          'days': days(request),
          'theme': theme,
          'nb': failed.length,
          'remaining': [for (final puzzle in failed) puzzle.id],
        },
        'angle': {'key': theme, 'name': name.$1, 'desc': name.$2},
      });
    })
    ..get('/api/storm', (request) {
      return Reply.json({
        'puzzles': [for (final puzzle in book.stormPuzzles) puzzle.stormJson],
        if (request.user != null) ...{'high': book.stormHigh, 'key': book.stormKey},
      });
    })
    ..post('/storm', (request) {
      request.me;
      int? field(String name, int min, int max) => switch (request.formInt(name)) {
        final value? when value >= min && value <= max => value,
        _ => null,
      };
      if ((
            field('puzzles', 1, 200),
            field('score', 1, 200),
            field('moves', 1, 900),
            field('errors', 0, 50),
            field('combo', 1, 900),
            field('time', 1, 900),
            field('highest', 600, 4000),
          )
          case (
            _?,
            final score?,
            final moves?,
            final errors?,
            final combo?,
            final time?,
            final highest?,
          )) {
        final signature = request.form['signed'];
        if (signature != PuzzleBook.signatureOf(book.stormKey)) return Reply.json({'saved': false});
        book.stormKey = signature!;
        return Reply.json(
          book.stormRecord((
            date: DateTime.now(),
            score: score,
            moves: moves,
            errors: errors,
            combo: combo,
            time: time,
            highest: highest,
          )),
        );
      }
      return const Reply.error(400, 'Invalid run');
    })
    ..get('/api/storm/dashboard/:name', (request) => Reply.json(book.stormDashboardJson));
}
