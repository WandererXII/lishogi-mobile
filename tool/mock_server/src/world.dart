import 'dart:async';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';

import 'analysis.dart';
import 'articles.dart';
import 'challenge.dart';
import 'clock.dart';
import 'forum.dart';
import 'game.dart';
import 'http.dart';
import 'inbox.dart';
import 'puzzle_data.dart';
import 'puzzles.dart';
import 'round.dart';
import 'sockets.dart';
import 'studies.dart';
import 'tournaments.dart';
import 'users.dart';

/// A game by correspondence that waits for an opponent.
class const Seek({
  required final String id,
  required final User user,
  required final int? days,
  required final bool rated,
  final String? color,
  final String? ratingRange,
}) {
  Json get json => compact({
    'id': id,
    'username': user.name,
    'rating': user.correspondenceRating,
    'perf': 'correspondence',
    'color': color,
    'days': days,
    'rr': ratingRange,
    'cc': user.countryCode,
  })..['mode'] = rated ? 1 : 0;
}

/// A real time game that waits for an opponent in the lobby.
class const Hook({
  required final String id,

  /// The socket of the player who offers it, null for a user of the mock.
  final String? sri,
  required final User? user,
  required final ClockConfig clock,
  required final bool rated,
  final Rule rule = Rule.shogi,
  final String color = 'random',
  final String? ratingRange,

  /// Pairs it with a user of the mock.
  final Timer? answer,
}) {
  /// What [viewer] gets: only the owner is told the socket.
  Json jsonFor(Client viewer) {
    final perf = perfOf(rule, hasClock: true);
    final minutes = clock.limit % 60 == 0
        ? '${clock.limit ~/ 60}'
        : (clock.limit / 60).toStringAsFixed(1);
    return compact({
      'id': id,
      'sri': viewer.sri == sri ? sri : null,
      'u': user?.name,
      'cc': user?.countryCode,
      'rating': user?.ratingIn(perf),
      'clock': clock.increment > 0 && clock.byoyomi == 0
          ? '$minutes+${clock.increment}'
          : '$minutes|${clock.byoyomi}',
      't': clock.estimatedTotal,
      'i': clock.increment,
      'b': clock.byoyomi,
      'p': clock.periods,
      'perf': perf,
      'variant': rule == Rule.shogi ? null : rule.name,
      'ra': rated ? 1 : null,
      'c': color == 'random' ? null : color,
      'rr': ratingRange,
    });
  }
}

/// Everything the server knows. It is made again at each start, always the same.
class World() {
  this {
    _seedPast();
    _seedPresent();
    puzzles.seedRounds();
  }

  final ids = Ids();
  final bots = Bots();
  final users = {for (final user in seedUsers()) user.id: user};

  /// The access tokens that were given back. The others stay good when the mock starts again, so
  /// that the app stays signed in.
  final revokedTokens = <String>{};

  /// The user who signed in with [token].
  User? userOfToken(String token) =>
      token.startsWith('mock_token_') && !revokedTokens.contains(token) ? owner : null;

  /// Whether the sign in page sends back to the app by itself, without a tap on its button.
  bool authorizesAlone = false;

  /// The puzzles and the results of [owner].
  late final puzzles = PuzzleBook(_seedPuzzleGames());

  late final studies = Studies(users, ids, puzzles.games);

  late final tournaments = Tournaments(this);

  late final inbox = Inbox(this);

  late final articles = Articles(users);

  late final forum = Forum(this);

  /// The learn scores of [owner] by stage: up to 3 stars for each level.
  final learnScores = <String, List<int>>{
    'king': [3, 3, 2],
  };
  final coordinateScores = <({User user, String color, int score})>[];

  /// Finished games and those being played.
  final rounds = <String, Round>{};
  final challenges = <String, Challenge>{};
  final seeks = <Seek>[];

  /// The real time games that wait for an opponent, by id.
  final hooks = <String, Hook>{};
  final clients = <Client>{};

  /// The games on TV, by channel.
  final tv = <String, String>{};

  /// All the games that have been on TV.
  final _pastTv = <String>{};

  /// The user who signs in with the app. The mock plays all the others.
  User get owner => users['kaede']!;

  Iterable<Game> get games => rounds.values.map((round) => round.game);

  bool isWithOwner(Game game) => game.sideOf(owner) != null;

  /// The finished games of [user], newest first.
  List<Game> finishedGamesOf(User user) =>
      games.where((game) => !game.isPlayable && game.sideOf(user) != null).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Game> currentGamesOf(User user) =>
      games.where((game) => game.isPlayable && game.sideOf(user) != null).toList();

  // Users

  Json userStatus(User user) => compact({
    ...user.light,
    'online': user.isOnline,
    'playing': currentGamesOf(user).any((game) => game.clock != null),
  });

  Json userJson(User user, {User? viewer, bool withChallenge = false}) {
    final played = finishedGamesOf(user).where((game) => game.status != .aborted).toList();
    int count(bool Function(Game game) test) => played.where(test).length;
    final wins = count((game) => game.winner != null && game.winner == game.sideOf(user));
    final losses = count((game) => game.winner != null && game.winner != game.sideOf(user));
    final draws = played.length - wins - losses;
    final current = currentGamesOf(user);
    final live = current.where((game) => game.clock != null).firstOrNull;
    return {
      ...compact({
        'id': user.id,
        'username': user.name,
        'online': user.isOnline,
        'title': user.title,
        'patron': user.isPatron,
        'countryCode': user.countryCode,
      }),
      'perfs': user.perfsJson((perf) => count((game) => game.perf == perf && game.rated)),
      'createdAt': DateTime.utc(2021, 4, 2).millisecondsSinceEpoch,
      'profile': compact({'country': user.countryCode, 'bio': user.bio, ...user.profile}),
      'seenAt': DateTime.now()
          .subtract(user.isOnline ? Duration.zero : const Duration(hours: 9))
          .millisecondsSinceEpoch,
      'playTime': {'total': 360000, 'tv': 5400},
      'language': 'en-US',
      'url': 'http://localhost/@/${user.name}',
      if (live != null) 'playing': '/${live.id}/${live.sideOf(user)!.name}',
      'nbFollowing': user.following.length,
      'nbFollowers': users.values.where((other) => other.following.contains(user.id)).length,
      'completionRate': 97,
      'count': {
        'all': played.length,
        'rated': count((game) => game.rated),
        'ai': count((game) => game.sente.isAi || game.gote.isAi),
        'draw': draws,
        'drawH': draws,
        'loss': losses,
        'lossH': losses,
        'win': wins,
        'winH': wins,
        'bookmark': user.bookmarks.length,
        'playing': current.length,
        'paused': 0,
        'import': 0,
        'me': viewer == null || viewer == user ? 0 : count((game) => game.sideOf(viewer) != null),
      },
      if (viewer != null) ...{
        'followable': true,
        'following': viewer.following.contains(user.id),
        'blocking': viewer.blocking.contains(user.id),
        'followsYou': user.following.contains(viewer.id),
        if (withChallenge) 'canChallenge': !user.blocking.contains(viewer.id),
      },
    };
  }

  Json? crosstable(User a, User b) {
    final between = finishedGamesOf(a)
        .where((game) => game.sideOf(b) != null && game.status != .aborted && game.bothMoved)
        .toList();
    if (between.isEmpty) return null;
    num score(User user) => between.fold<num>(
      0,
      (sum, game) => sum + (game.winner == null ? 0.5 : (game.winner == game.sideOf(user) ? 1 : 0)),
    );
    return {
      'users': {a.id: score(a), b.id: score(b)},
      'nbGames': between.length,
    };
  }

  // Games

  Round start(Game game) {
    final round = Round(this, game);
    rounds[game.id] = round;
    return round;
  }

  /// The side that [user] has in [game] and the round, as the routes with `:gameId` see it.
  Round roundOf(String gameId) => rounds[gameId] ?? (throw Reply.notFound);

  /// Sends the position to those who follow the game in a thumbnail.
  void onMove(Game game) {
    for (final client in clients) {
      if (client.watchedGames.contains(game.id)) sendPosition(client, game);
    }
  }

  void sendPosition(Client client, Game game) => client.send('sfen', {
    'id': game.id,
    'lm': game.moves.lastOrNull?.usi ?? '',
    'sfen': game.shortSfen,
  });

  void onFinish(Round round) {
    tournaments.onFinish(round.game);
    for (final channel in tv.keys.toList()) {
      if (tv[channel] == round.game.id) {
        Timer(const Duration(seconds: 6), () {
          if (!isWithOwner(round.game)) rounds.remove(round.game.id);
          putOnTv(channel);
        });
      }
    }
  }

  // Lobby

  /// Pairs the player at the socket [sri] with a user of the mock.
  void pair(
    String sri, {
    required User? user,
    required ClockConfig? clock,
    int? days,
    required bool rated,
    String color = 'random',
    User? opponent,
    Rule rule = Rule.shogi,
  }) {
    final perf = perfOf(rule, hasClock: clock != null);
    final me = Player(ids.next(4), user: user, perf: perf);
    final other = Player(ids.next(4), user: opponent ?? users['hayato'], perf: perf);
    final isSente = switch (color) {
      'sente' => true,
      'gote' => false,
      _ => bots.random.nextBool(),
    };
    final game = Game(
      id: ids.next(8),
      sente: isSente ? me : other,
      gote: isSente ? other : me,
      rated: rated && user != null,
      rule: rule,
      clock: clock,
      daysPerTurn: days,
    );
    start(game);
    final fullId = game.fullId(isSente ? .sente : .gote);
    for (final client in clients) {
      if (client.sri == sri && client.path.startsWith('/lobby')) {
        client.send('redirect', {'id': fullId, 'url': '/$fullId'});
      }
    }
  }

  void addHook(Hook hook) {
    removeHooksOf(hook.sri!);
    hooks[hook.id] = hook;
    for (final client in clients) {
      if (client.path.startsWith('/lobby')) client.send('had', hook.jsonFor(client));
    }
  }

  void removeHook(String id) {
    final hook = hooks.remove(id);
    if (hook == null) return;
    hook.answer?.cancel();
    tellLobby('hrm', id);
  }

  /// The hooks of the player at the socket [sri], who cancels them or leaves.
  void removeHooksOf(String sri) {
    for (final hook in hooks.values.where((hook) => hook.sri == sri).toList()) {
      removeHook(hook.id);
    }
  }

  void addSeek(Seek seek) {
    seeks.add(seek);
    tellLobby('reload_seeks');
  }

  void removeSeek(String id) {
    seeks.removeWhere((seek) => seek.id == id);
    tellLobby('reload_seeks');
  }

  void tellLobby(String type, [Object? data]) {
    for (final client in clients) {
      if (client.path.startsWith('/lobby')) client.send(type, data);
    }
  }

  // Challenges

  Json challengesOf(User? user) => {
    'in': [
      for (final challenge in challenges.values)
        if (user != null && challenge.isActive && challenge.destUser == user)
          challenge.json(direction: 'in', viewer: user),
    ],
    'out': [
      for (final challenge in challenges.values)
        if (user != null && challenge.isActive && challenge.challenger == user)
          challenge.json(direction: 'out', viewer: user),
    ],
  };

  /// Tells the players of [challenge] and the page of the challenge that it changed.
  void onChallenge(Challenge challenge) {
    for (final client in clients) {
      final user = client.user;
      if (user != null && (user == challenge.challenger || user == challenge.destUser)) {
        client.send('challenges', challengesOf(user));
      }
    }
    challenge.room.emit('reload', null);
  }

  void addChallenge(Challenge challenge) {
    challenges[challenge.id] = challenge;
    onChallenge(challenge);
    if (challenge.challenger == owner && challenge.destUser != null) {
      _botAnswers(challenge, challenge.destUser!);
    }
  }

  /// The first to join an open challenge waits for another, who comes after a while.
  void joinOpenChallenge(Challenge challenge, User? user, String? color) {
    challenge.join(user, color);
    onChallenge(challenge);
    _botAnswers(challenge, users['sora']!);
  }

  void _botAnswers(Challenge challenge, User bot) {
    Timer(const Duration(seconds: 3), () {
      if (!challenge.isActive || bots.isIdle) return;
      if (bots.declines) {
        challenge
          ..status = 'declined'
          ..declineReason = 'later';
        onChallenge(challenge);
      } else {
        acceptChallenge(challenge, bot);
      }
    });
  }

  Round acceptChallenge(Challenge challenge, User? user) {
    final game = challenge.accept(ids, by: user);
    final round = start(game);
    if (challenge.arrangement case (:final tournamentId, :final arrangementId)?) {
      tournaments.onArrangementGame(tournamentId, arrangementId, game);
    }
    onChallenge(challenge);
    return round;
  }

  // TV

  void startTv() {
    putOnTv('standard');
    putOnTv('computer');
  }

  /// Starts a new game on a channel and tells those who watch it.
  void putOnTv(String channel) {
    final clock = channel == 'computer'
        ? const ClockConfig(limit: 300, byoyomi: 10)
        : const ClockConfig(limit: 600, byoyomi: 30, periods: 3);
    final (sente, gote) = channel == 'computer'
        ? (Player('tvS1', user: users['ryubot']), Player('tvG1', aiLevel: 8))
        : (Player('tvS2', user: users['minori']), Player('tvG2', user: users['tsubaki']));
    final game = Game(id: ids.next(8), sente: sente, gote: gote, rated: true, clock: clock);
    tv[channel] = game.id;
    _pastTv.add(game.id);
    start(game);
    final player = game.sente;
    final data = {
      'channel': channel,
      'id': game.id,
      'color': 'sente',
      'player': {'name': player.user!.name, 'title': player.user!.title, 'rating': player.rating},
    };
    for (final client in clients) {
      if (client.watchesTv) client.send('tvSelect', data);
    }
    for (final id in _pastTv) {
      rounds[id]?.room.tell('tvSelect', data);
    }
  }

  // Seeds

  void _seedPast() {
    final random = Random(3);
    const minutes10 = ClockConfig(limit: 600, byoyomi: 30, periods: 1);
    const minutes5 = ClockConfig(limit: 300, increment: 3);
    final past = [
      ('hayato', 1, minutes10, Status.resign, true),
      ('sora', 1, minutes5, Status.outoftime, true),
      ('hayato', 2, minutes10, Status.mate, true),
      ('minori', 3, minutes5, Status.resign, false),
      ('botan', 4, minutes10, Status.mate, true),
      ('sora', 6, null, Status.resign, true),
      ('hayato', 8, minutes5, Status.repetition, true),
      ('tsubaki', 9, minutes10, Status.timeout, true),
      ('botan', 15, minutes5, Status.mate, true),
      ('sora', 20, minutes10, Status.resign, true),
    ];
    for (final (i, (opponentId, daysAgo, clock, status, rated)) in past.indexed) {
      final perf = clock == null ? 'correspondence' : 'realTime';
      final me = Player(ids.next(4), user: owner, perf: perf);
      final other = Player(ids.next(4), user: users[opponentId], perf: perf);
      final createdAt = DateTime.now().subtract(Duration(days: daysAgo, hours: i));
      final game = Game(
        id: ids.next(8),
        sente: i.isEven ? me : other,
        gote: i.isEven ? other : me,
        rated: rated,
        clock: clock,
        daysPerTurn: clock == null ? 3 : null,
        createdAt: createdAt,
      );
      // Up to the mate if there is to be one, else for a while.
      final length = status == .mate ? 400 : 45 + random.nextInt(50);
      final left = {for (final side in Side.values) side: (clock?.limit ?? 0) * 100};
      while (game.isPlayable && game.playedPlies < length) {
        final side = game.turn;
        final move = botMove(game.position, random);
        final position = game.position.playUnchecked(move);
        game.positions.add(position);
        game.moves.add(move);
        if (clock != null) {
          left[side] = max(left[side]! - 200 - random.nextInt(900), clock.byoyomi * 100 + 100);
          game.timesLeft.add((time: left[side]!, periods: 0));
        }
        if (position.outcome() case final outcome?) {
          game
            ..status = Status.of(outcome.result)
            ..winner = outcome.winner;
        }
      }
      if (game.isPlayable) {
        game
          ..status = status == .mate ? .resign : status
          ..winner = status == .repetition ? null : (i % 3 == 0 ? .gote : .sente);
      }
      if (rated) {
        for (final side in Side.values) {
          game.player(side).ratingDiff = game.winner == null ? 1 : (game.winner == side ? 8 : -7);
        }
      }
      game.movedAt = createdAt.add(const Duration(minutes: 16));
      if (i == 2) game.analysis = Analysis(game);
      rounds[game.id] = Round(this, game)..dispose();
    }
    owner.bookmarks.add(finishedGamesOf(owner).first.id);
  }

  /// The games that the puzzles come from, between users of the mock.
  List<Game> _seedPuzzleGames() {
    final players = [
      for (final id in ['minori', 'tsubaki', 'hayato', 'sora']) users[id]!,
    ];
    return [
      for (final (i, moves) in sourceGames.indexed)
        finishedGame(
          moves.trim().split(RegExp(r'\s+')),
          sente: players[i % 4],
          gote: players[(i + 1) % 4],
          createdAt: DateTime.now().subtract(Duration(days: 40 + i)),
        ),
    ];
  }

  /// Adds a game whose moves are already played.
  Game finishedGame(
    List<String> moves, {
    required User sente,
    required User gote,
    required DateTime createdAt,
    ClockConfig clock = const ClockConfig(limit: 600, byoyomi: 30),
    String? tournamentId,
  }) {
    final game = Game(
      id: ids.next(8),
      sente: Player(ids.next(4), user: sente),
      gote: Player(ids.next(4), user: gote),
      createdAt: createdAt,
      clock: clock,
      source: tournamentId == null ? 'lobby' : 'tournament',
      tournamentId: tournamentId,
    );
    moves.forEach(game.play);
    game.movedAt = createdAt.add(const Duration(minutes: 20));
    rounds[game.id] = Round(this, game)..dispose();
    return game;
  }

  void _seedPresent() {
    for (final (opponentId, isSente, moves, days) in [
      ('hayato', true, ['7g7f', '3c3d', '2g2f', '8c8d'], 3),
      ('sora', false, ['7g7f', '3c3d', '6g6f'], 7),
      ('botan', false, ['2g2f', '3c3d', '7g7f', '4c4d', '3i4h'], 1),
    ]) {
      final me = Player(ids.next(4), user: owner, perf: 'correspondence');
      final other = Player(ids.next(4), user: users[opponentId], perf: 'correspondence');
      final game = Game(
        id: ids.next(8),
        sente: isSente ? me : other,
        gote: isSente ? other : me,
        rated: true,
        daysPerTurn: days,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      );
      moves.forEach(game.play);
      game.movedAt = DateTime.now().subtract(const Duration(hours: 5));
      start(game);
    }
    for (final hook in [
      Hook(
        id: ids.next(8),
        user: users['hayato'],
        clock: const ClockConfig(limit: 600, byoyomi: 30),
        rated: true,
      ),
      Hook(
        id: ids.next(8),
        user: users['sora'],
        clock: const ClockConfig(limit: 180, increment: 2),
        rated: false,
        color: 'gote',
      ),
      Hook(
        id: ids.next(8),
        user: users['tsubaki'],
        clock: const ClockConfig(limit: 300),
        rated: true,
        ratingRange: '2400-2900',
      ),
      Hook(
        id: ids.next(8),
        user: users['minori'],
        clock: const ClockConfig(limit: 300, byoyomi: 10),
        rated: true,
        rule: Rule.minishogi,
      ),
      Hook(
        id: ids.next(8),
        user: null,
        clock: const ClockConfig(limit: 0, byoyomi: 10),
        rated: false,
      ),
    ]) {
      hooks[hook.id] = hook;
    }
    seeks.addAll([
      Seek(id: ids.next(8), user: users['sora']!, days: 3, rated: true),
      Seek(id: ids.next(8), user: users['tsubaki']!, days: 7, rated: false, color: 'gote'),
      Seek(id: ids.next(8), user: users['hayato']!, days: 1, rated: true, ratingRange: '1300-2000'),
    ]);
  }
}
