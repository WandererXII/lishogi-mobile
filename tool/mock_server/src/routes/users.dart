import '../http.dart';
import '../users.dart';
import '../world.dart';

/// Profiles, statistics, and the home tab, which is made of parts of them.
void addUserRoutes(Router router, World world) {
  User userOf(MockRequest request, [String param = 'name']) =>
      world.users[request.param(param).toLowerCase()] ?? (throw Reply.notFound);

  List<Json> lastGames(User user, User? viewer, int nb) => [
    for (final game in world.finishedGamesOf(user).take(nb))
      game.exportJson(viewer: viewer, withMoves: false, withLastSfen: true, withBookmarked: true),
  ];

  List<Json> onlineFriends(User user) => [
    for (final id in user.following)
      if (world.users[id] case final friend? when friend.isOnline) world.userStatus(friend),
  ];

  router
    ..get('/api/mobile/home', (request) {
      final me = request.user;
      return Reply.json({
        'tournaments': world.tournaments.featuredJson,
        if (me != null) ...{
          'account': world.userJson(me, viewer: me),
          'recentGames': lastGames(me, me, 10),
          'ongoingGames': [
            for (final game in world.currentGamesOf(me)) game.playingJson(game.sideOf(me)!),
          ],
          'challenges': world.challengesOf(me),
          'inbox': world.inbox.unreadCount(me),
          'friends': onlineFriends(me),
        },
      });
    })
    ..get('/api/mobile/following', (request) {
      return Reply.json(onlineFriends(request.me).take(request.queryInt('nb') ?? 10).toList());
    })
    ..get('/api/mobile/profile/:name', (request) {
      final user = userOf(request);
      final viewer = request.user;
      return Reply.json({
        'profile': world.userJson(user, viewer: viewer, withChallenge: true),
        'activity': _activity(world, user),
        'games': lastGames(user, viewer, 10),
        'status': world.userStatus(user),
        if (viewer != null && viewer != user) 'crosstable': ?world.crosstable(viewer, user),
      });
    })
    ..get('/api/users/status', (request) {
      final ids = (request.query['ids'] ?? '').split(',');
      return Reply.json([
        for (final id in ids)
          if (world.users[id.toLowerCase()] case final user?) world.userStatus(user),
      ]);
    })
    ..get('/api/user/:name', (request) {
      return Reply.json(
        world.userJson(
          userOf(request),
          viewer: request.user,
          withChallenge: request.query['challenge'] == 'true',
        ),
      );
    })
    ..get('/api/user/:name/activity', (request) => Reply.json(_activity(world, userOf(request))))
    ..get('/api/user/:name/rating-history', (request) {
      final user = userOf(request);
      return Reply.json([
        {'name': 'realTime', 'points': _ratingPoints(user.rating)},
        {'name': 'correspondence', 'points': _ratingPoints(user.correspondenceRating)},
        for (final name in ['minishogi', 'chushogi', 'puzzle', 'blitz', 'rapid'])
          {'name': name, 'points': <Object?>[]},
      ]);
    })
    ..get('/api/user/:name/following', (request) {
      final user = userOf(request);
      return Reply.ndjson([
        for (final id in user.following) world.userJson(world.users[id]!, viewer: request.user),
      ]);
    })
    ..get('/api/user/:name/current-game', (request) {
      final user = userOf(request);
      final game =
          world.currentGamesOf(user).firstOrNull ?? world.finishedGamesOf(user).firstOrNull;
      return game == null
          ? Reply.notFound
          : Reply.json(game.exportJson(viewer: request.user, withEvals: true));
    })
    ..get('/@/:name/perf/:perf', (request) {
      return Reply.json(_perfStat(world, userOf(request), request.param('perf')));
    })
    ..get('/api/crosstable/:a/:b', (request) {
      return Reply.json(
        world.crosstable(userOf(request, 'a'), userOf(request, 'b')) ??
            {
              'users': {request.param('a'): 0, request.param('b'): 0},
              'nbGames': 0,
            },
      );
    })
    ..get('/api/player/autocomplete', (request) {
      final term = (request.query['term'] ?? '').toLowerCase();
      final users = world.users.values.where((user) => user.id.startsWith(term));
      final friends = request.query['friend'] == '1'
          ? users.where((user) => request.user?.following.contains(user.id) ?? false)
          : users;
      return Reply.json({
        'result': [
          for (final user in friends.isEmpty ? users : friends)
            compact({...user.light, 'online': user.isOnline}),
        ],
      });
    })
    ..get('/player', (request) {
      List<Json> best(String perf) => [
        for (final user
            in world.users.values.toList()
              ..sort((a, b) => b.ratingIn(perf).compareTo(a.ratingIn(perf))))
          compact({
            'id': user.id,
            'username': user.name,
            'perfs': {
              perf: {'rating': user.ratingIn(perf), 'progress': 12},
            },
            'title': user.title,
            'patron': user.isPatron,
            'countryCode': user.countryCode,
            'online': user.isOnline,
          }),
      ];
      return Reply.json({
        'realTime': best('realTime'),
        'correspondence': best('correspondence'),
        for (final perf in [
          'minishogi',
          'chushogi',
          'annanshogi',
          'kyotoshogi',
          'checkshogi',
          'dobutsu',
        ])
          perf: <Object?>[],
      });
    })
    ..get('/api/bot/online', (request) {
      return Reply.ndjson([
        for (final user in world.users.values)
          if (user.title == 'BOT') world.userJson(user, viewer: request.user),
      ]);
    });
}

List<Object?> _ratingPoints(int rating) {
  final now = DateTime.now();
  return [
    for (var i = 12; i >= 0; i--)
      if (now.subtract(Duration(days: i * 9)) case final date)
        // The months begin at 0.
        [date.year, date.month - 1, date.day, rating - i * 11 + (i.isOdd ? 25 : 0)],
  ];
}

List<Json> _activity(World world, User user) {
  final today = DateTime.now().toUtc().copyWith(
    hour: 0,
    minute: 0,
    second: 0,
    millisecond: 0,
    microsecond: 0,
  );
  Json interval(int daysAgo) => {
    'start': today.subtract(Duration(days: daysAgo)).millisecondsSinceEpoch,
    'end': today.subtract(Duration(days: daysAgo - 1)).millisecondsSinceEpoch,
  };
  final corres = world.currentGamesOf(user).where((game) => game.clock == null).toList();
  return [
    {
      'interval': interval(0),
      'games': {
        'realTime': {
          'win': 2,
          'loss': 1,
          'draw': 0,
          'rp': {'before': user.rating - 9, 'after': user.rating},
        },
      },
      'puzzles': {
        'score': {
          'win': 12,
          'loss': 3,
          'draw': 0,
          'rp': {'before': user.rating + 80, 'after': user.rating + 100},
        },
      },
      if (corres.isNotEmpty)
        'correspondenceMoves': {
          'nb': 4,
          'games': [
            for (final game in corres)
              if (game.player(game.sideOf(user)!.opposite) case final opponent)
                {
                  'id': game.id,
                  'color': game.sideOf(user)!.name,
                  'url': '/${game.id}/${game.sideOf(user)!.name}',
                  'opponent': {'user': opponent.user?.id, 'rating': opponent.rating},
                },
          ],
        },
    },
    {
      'interval': interval(3),
      // Casual games only: no change of rating.
      'games': {
        'realTime': {'win': 1, 'loss': 1, 'draw': 0},
      },
      'storm': {'runs': 2, 'score': 17},
      'follows': {
        'in': {
          'ids': ['sora'],
        },
      },
    },
  ];
}

Json _perfStat(World world, User user, String perf) {
  final games = world.finishedGamesOf(user).where((game) => game.perf == perf).toList();
  Json? opponentOf(User? opponent) =>
      opponent == null ? null : {'id': opponent.id, 'name': opponent.name, 'title': opponent.title};
  Json results(bool Function(bool isWin) test) => {
    'results': [
      for (final game in games)
        if (game.winner != null && test(game.winner == game.sideOf(user)))
          {
            'opInt': game.player(game.sideOf(user)!.opposite).rating,
            'opId': opponentOf(game.player(game.sideOf(user)!.opposite).user),
            'at': game.movedAt.toUtc().toIso8601String(),
            'gameId': game.id,
          },
    ],
  };
  final wins = games.where((game) => game.winner == game.sideOf(user)).length;
  final losses = games.where((game) => game.winner == game.sideOf(user)?.opposite).length;
  Json limit(int rating) => {
    'int': rating,
    'at': DateTime.now().subtract(const Duration(days: 40)).toUtc().toIso8601String(),
    'gameId': ?games.firstOrNull?.id,
  };
  Json streak(int value) => {
    'cur': {'v': 0},
    'max': {
      'v': value,
      if (games.isNotEmpty) ...{
        'from': {'at': games.last.movedAt.toUtc().toIso8601String(), 'gameId': games.last.id},
        'to': {'at': games.first.movedAt.toUtc().toIso8601String(), 'gameId': games.first.id},
      },
    },
  };
  final rating = user.ratingIn(perf);
  return {
    'user': {'name': user.name},
    'perf': {
      'glicko': {'rating': rating + .4, 'deviation': 62.1, 'provisional': false},
      'nb': games.length,
      'progress': 12,
    },
    'rank': 42,
    'percentile': 71.3,
    'stat': {
      '_id': '${user.id}/1',
      'userId': {'id': user.id, 'name': user.name, 'title': user.title},
      'perfType': {'key': perf, 'name': perf},
      if (games.isNotEmpty) ...{'highest': limit(rating + 60), 'lowest': limit(rating - 140)},
      'bestWins': results((isWin) => isWin),
      'worstLosses': results((isWin) => !isWin),
      'count': {
        'all': games.length,
        'rated': games.where((game) => game.rated).length,
        'win': wins,
        'loss': losses,
        'draw': games.length - wins - losses,
        'tour': 0,
        'berserk': 0,
        'opAvg': 1702.5,
        'seconds': 12400,
        'disconnects': 1,
      },
      'resultStreak': {'win': streak(3), 'loss': streak(2)},
      'playStreak': {
        'nb': streak(4),
        'time': streak(3200),
        'lastDate': ?games.firstOrNull?.movedAt.toUtc().toIso8601String(),
      },
    },
  };
}
