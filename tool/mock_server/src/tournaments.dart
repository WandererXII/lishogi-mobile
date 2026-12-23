import 'dart:async';

import 'clock.dart';
import 'game.dart';
import 'http.dart';
import 'puzzle_data.dart';
import 'sockets.dart';
import 'tournament.dart';
import 'users.dart';
import 'world.dart';

/// Runs the tournaments: begins and ends them, pairs the players, keeps the chats.
class Tournaments(final World world) {
  this {
    _seedArenas();
    _seedOthers();
  }

  final all = <String, Tournament>{};
  Timer? _timer;
  int _ticks = 0;

  static const _maxLiveGames = 2;

  /// The replayed games that make up the results, by turns.
  int _nextReplay = 0;

  void start() => _timer ??= Timer.periodic(const Duration(seconds: 3), (_) => _tick());

  Tournament of(String id) => all[id] ?? (throw const Reply.error(404, 'No such tournament'));

  List<Tournament> withStatus(TournamentStatus status) =>
      all.values.where((tournament) => tournament.status == status).toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  /// What the home tab and the list of the website put first.
  Json get featuredJson => {
    'featured': [
      for (final status in <TournamentStatus>[.started, .created])
        for (final tournament in withStatus(status))
          if (tournament.freq != null) tournament.baseJson,
    ],
  };

  Tournament? ofGame(Game game) => all[game.tournamentId];

  // The course of the tournaments

  void _tick() {
    _ticks++;
    final now = DateTime.now();
    for (final tournament in all.values) {
      if (tournament.status == .created && now.isAfter(tournament.startsAt)) begin(tournament);
      if (tournament.isStarted && now.isAfter(tournament.finishesAt)) finish(tournament);
      if (!tournament.isStarted || !tournament.isArena || world.bots.isIdle) continue;
      // No new game that could not end in time.
      if (tournament.finishesAt.difference(now) < const Duration(seconds: 30)) continue;
      _pairWaiting(tournament);
      if (_ticks % 6 == 0) _replayOne(tournament);
    }
  }

  void begin(Tournament tournament) {
    if (tournament.status != .created) return;
    tournament
      ..startsAt = DateTime.now()
      ..status = .started;
    tournament.room.emit('reload', null);
  }

  void finish(Tournament tournament) {
    if (tournament.isFinished) return;
    tournament
      ..status = .finished
      ..featured = null;
    tournament.room.emit('reload', null);
  }

  List<Competitor> _waiting(Tournament tournament) => [
    for (final one in tournament.ranking)
      if (!one.isWithdrawn && one.currentGame == null) one,
  ];

  /// Gives an opponent to the user of the app, and keeps a game or two to watch.
  void _pairWaiting(Tournament tournament) {
    final waiting = _waiting(tournament);
    final owner = waiting.where((one) => one.user == world.owner).firstOrNull;
    waiting.remove(owner);
    // The user is only paired while on the page of the tournament.
    final isThere = tournament.room.members.any((member) => member.client.user == world.owner);
    if (owner != null && isThere && waiting.isNotEmpty) {
      waiting.shuffle(world.bots.random);
      pair(tournament, owner, waiting.removeLast());
    }
    final live = {
      for (final one in tournament.competitors.values)
        if (one.user != world.owner) ?one.currentGame,
    }.where((game) => !world.isWithOwner(game));
    if (live.length < _maxLiveGames && waiting.length > 1) {
      pair(tournament, waiting[0], waiting[1]);
    }
  }

  Game pair(Tournament tournament, Competitor one, Competitor other) {
    final isSente = world.bots.random.nextBool();
    final sente = isSente ? one : other;
    final gote = isSente ? other : one;
    final game = Game(
      id: world.ids.next(8),
      sente: Player(world.ids.next(4), user: sente.user),
      gote: Player(world.ids.next(4), user: gote.user),
      rated: tournament.rated,
      source: 'tournament',
      clock: tournament.clock,
      daysPerTurn: tournament.days,
      tournamentId: tournament.id,
    );
    one.games.add(game);
    other.games.add(game);
    world.start(game);
    if (tournament.featured?.isPlayable != true) tournament.featured = game;
    for (final side in [game.sente, game.gote]) {
      for (final (:client, side: _) in tournament.room.members) {
        if (client.user == side.user) client.send('redirect', '${game.id}${side.id}');
      }
    }
    tournament.room.emit('reload', null);
    return game;
  }

  /// The players of [arrangement] agreed to play it now.
  Game startArrangement(Tournament tournament, Arrangement arrangement) {
    final Arrangement(:user1!, :user2!) = arrangement;
    final game = pair(
      tournament,
      tournament.competitors[user1.id]!,
      tournament.competitors[user2.id]!,
    );
    arrangement.game = game;
    tournament.room.emit('arrangement', arrangement.json);
    return game;
  }

  /// A result out of nowhere, so that the standing moves.
  void _replayOne(Tournament tournament) {
    final waiting = _waiting(tournament)..removeWhere((one) => one.user == world.owner);
    if (waiting.length < 2) return;
    waiting.shuffle(world.bots.random);
    _replay(tournament, waiting[0], waiting[1], DateTime.now());
    tournament.room.emit('reload', null);
  }

  Game _replay(Tournament tournament, Competitor one, Competitor other, DateTime at) {
    final moves = sourceGames[_nextReplay++ % sourceGames.length].trim().split(RegExp(r'\s+'));
    final game = world.finishedGame(
      moves,
      sente: one.user,
      gote: other.user,
      createdAt: at,
      clock: tournament.clock!,
      tournamentId: tournament.id,
    );
    if (game.isPlayable) game.finish(.resign, game.turn.opposite);
    if (_nextReplay % 5 == 0) game.sente.berserk = true;
    one.games.add(game);
    other.games.add(game);
    return game;
  }

  void onFinish(Game game) {
    final tournament = ofGame(game);
    if (tournament == null) return;
    // Who did not begin a game in time is out until they join again.
    if (game.status == .noStart) {
      if (tournament.competitors[game.player(game.turn).user?.id] case final absent?) {
        absent.isWithdrawn = true;
      }
    }
    for (final arrangement in tournament.arrangements) {
      if (arrangement.game == game) {
        _givePoints(tournament, game);
        tournament.room.emit('arrangement', arrangement.json);
      }
    }
    if (tournament.featured == game) {
      tournament.featured = tournament.competitors.values
          .map((one) => one.currentGame)
          .nonNulls
          .firstOrNull;
    }
    tournament.room.emit('reload', null);
  }

  void _givePoints(Tournament tournament, Game game) {
    for (final side in [game.sente, game.gote]) {
      final competitor = tournament.competitors[side.user?.id];
      if (competitor == null) continue;
      competitor.arrangementPoints += game.winner == null
          ? 1
          : (game.player(game.winner!) == side ? 2 : 0);
    }
  }

  // The players

  /// Returns false if [user] may not join.
  bool join(Tournament tournament, User user, {String? password, String? team}) {
    final known = tournament.competitors[user.id];
    if (tournament.isFinished || tournament.refusalOf(user) != null) return false;
    if (known == null && tournament.password != null && tournament.password != password) {
      return false;
    }
    if (known == null && tournament.teamBattle?.teams.containsKey(team) == false) return false;
    if (tournament.pausedUntil[user.id]?.isAfter(DateTime.now()) ?? false) return false;
    if (tournament.candidates.contains(user) || tournament.denied.contains(user)) return false;
    if (known == null && tournament.candidatesOnly) {
      tournament.candidates.add(user);
    } else if (known == null) {
      tournament.competitors[user.id] = Competitor(
        user,
        team: team,
        order: tournament.competitors.length,
      );
    } else {
      known.isWithdrawn = false;
    }
    tournament.room.emit('reload', null);
    return true;
  }

  /// The organizer answers the players who asked to join.
  void answerCandidates(Tournament tournament, {required bool accept}) {
    for (final user in tournament.candidates.toList()) {
      if (accept) {
        tournament.competitors[user.id] = Competitor(user, order: tournament.competitors.length);
      } else {
        tournament.denied.add(user);
      }
    }
    tournament.candidates.clear();
    tournament.room.emit('reload', null);
  }

  void withdraw(Tournament tournament, User user) {
    if (tournament.isFinished) return;
    if (tournament.candidates.remove(user)) {
      // Not a player yet.
    } else if (tournament.status == .created) {
      tournament.competitors.remove(user.id);
    } else if (tournament.competitors[user.id] case final competitor?) {
      if (!tournament.isArena) return;
      competitor.isWithdrawn = true;
      final pauses = tournament.pauses.update(user.id, (nb) => nb + 1, ifAbsent: () => 1);
      final seconds = ((tournament.clock?.estimatedTotal ?? 0) ~/ 15 * (pauses - 1)).clamp(10, 120);
      tournament.pausedUntil[user.id] = DateTime.now().add(Duration(seconds: seconds));
    }
    tournament.room.emit('reload', null);
  }

  // Socket

  void onMessage(Tournament tournament, Client client, String type, Object? data) {
    if (type != 'talk' || client.user == null) return;
    talk(tournament, client.user!, '$data');
    Timer(world.bots.delay * 2, () => talk(tournament, world.users['sora']!, 'Good luck!'));
  }

  void talk(Tournament tournament, User user, String text) {
    final line = compact({'u': user.name, 't': text, 'title': user.title});
    tournament.chat.add(line);
    tournament.room.emit('message', line);
  }

  // Seeds

  Tournament _add(Tournament tournament, Iterable<User> users) {
    for (final (i, user) in users.indexed) {
      final teams = tournament.teamBattle?.teams.keys.toList();
      tournament.competitors[user.id] = Competitor(user, order: i, team: teams?[i % teams.length]);
    }
    return all[tournament.id] = tournament;
  }

  void _seedResults(Tournament tournament, int nb) {
    final competitors = tournament.competitors.values.toList();
    for (var i = 0; i < nb; i++) {
      competitors.shuffle(world.bots.random);
      final at = tournament.startsAt.add(Duration(seconds: 50 * i));
      _replay(tournament, competitors[0], competitors[1], at);
    }
  }

  void _seedArenas() {
    final now = DateTime.now();
    final others = world.users.values.where((user) => user != world.owner).toList();
    final people = others.where((user) => user.title != 'BOT').toList();
    final running = _add(
      Tournament(
        id: 'mockTou1',
        name: 'Hourly Arena',
        freq: 'hourly',
        startsAt: now.subtract(const Duration(minutes: 20)),
        minutes: 57,
      ),
      people,
    )..status = .started;
    _seedResults(running, 24);
    running.chat.addAll([
      {'u': 'Hayato', 't': 'Hello everyone'},
      {'u': 'Minori', 't': 'Good luck!', 'title': 'PRO'},
    ]);
    _add(
      Tournament(
        id: 'mockTou2',
        name: 'Daily Arena',
        freq: 'daily',
        startsAt: now.add(const Duration(minutes: 40)),
        minutes: 90,
        clock: const ClockConfig(limit: 600, byoyomi: 30),
      ),
      people.take(5),
    );
    final finished = _add(
      Tournament(
        id: 'mockTou3',
        name: 'Weekly Arena',
        freq: 'weekly',
        startsAt: now.subtract(const Duration(hours: 5)),
        minutes: 120,
      ),
      [...people, world.owner],
    )..status = .finished;
    _seedResults(finished, 40);
    _add(
      Tournament(
        id: 'mockTou4',
        name: 'Beginners Arena',
        freq: 'hourly',
        startsAt: now.add(const Duration(minutes: 10)),
        minutes: 57,
        maxRating: 1500,
      ),
      people.where((user) => user.rating < 1500),
    );
    _add(
      Tournament(
        id: 'mockTou5',
        name: 'Club night Arena',
        createdBy: 'hayato',
        startsAt: now.add(const Duration(minutes: 25)),
        minutes: 60,
        password: 'shogi',
        rated: false,
        clock: const ClockConfig(limit: 300, increment: 3),
        description: 'For the members of our club. The password is on the board of the club.',
      ),
      [world.users['hayato']!],
    );
    final battle = _add(
      Tournament(
        id: 'mockTou6',
        name: 'Friendly Team Battle',
        createdBy: 'minori',
        startsAt: now.subtract(const Duration(minutes: 10)),
        minutes: 100,
        teamBattle: (
          teams: {
            'static-rook': 'Static Rook',
            'ranging-rook': 'Ranging Rook',
            'double-ranging': 'Double Ranging Rook',
          },
          nbLeaders: 3,
        ),
      ),
      people,
    )..status = .started;
    _seedResults(battle, 15);
  }

  void _seedOthers() {
    final now = DateTime.now();
    final users = world.users;
    final four = [
      for (final id in ['kaede', 'hayato', 'sora', 'tsubaki']) users[id]!,
    ];
    final robin = _add(
      Tournament(
        id: 'mockTou7',
        name: 'Autumn Round robin',
        format: .robin,
        createdBy: 'tsubaki',
        startsAt: now.subtract(const Duration(days: 2)),
        minutes: 60 * 24 * 10,
        clock: const ClockConfig(limit: 600, byoyomi: 30),
        description: 'Everyone plays everyone once.',
      ),
      four,
    )..status = .started;
    final pairs = [
      for (final (i, one) in four.indexed)
        for (final other in four.skip(i + 1)) (one, other),
    ];
    for (final (i, (one, other)) in pairs.indexed) {
      final arrangement = Arrangement(
        'arrMock$i',
        user1: one,
        user2: other,
        scheduledAt: i == 4 ? now.add(const Duration(days: 1, hours: 3)) : null,
      );
      robin.arrangements.add(arrangement);
      final [first, second] = [
        for (final user in [one, other]) robin.competitors[user.id]!,
      ];
      if (i == 1 || i == 3) {
        final game = _replay(robin, first, second, now.subtract(Duration(hours: 30 - i)));
        arrangement.game = game;
        _givePoints(robin, game);
      } else if (i == 5) {
        startArrangement(robin, arrangement);
      }
    }
    _add(
      Tournament(
        id: 'mockTou8',
        name: 'City Cup',
        format: .organized,
        createdBy: 'minori',
        startsAt: now.add(const Duration(days: 3)),
        minutes: 60 * 24 * 14,
        clock: null,
        days: 2,
        candidatesOnly: true,
      ),
      four.skip(1),
    ).arrangements.addAll([
      Arrangement(
        'arrCity1',
        user1: four[1],
        user2: four[2],
        name: 'Semi-final',
        color: 'sente',
        scheduledAt: now.add(const Duration(days: 4)),
      ),
      Arrangement('arrCity2', user1: four[3], user2: null, name: 'Final'),
    ]);
  }
}
