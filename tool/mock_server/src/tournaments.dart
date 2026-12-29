import 'dart:async';

import 'challenge.dart';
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

  /// The arrangement of [tournament] with this [id], created for a round-robin if it is not there.
  Arrangement? arrangementOf(Tournament tournament, String id) {
    final found = tournament.arrangements.where((one) => one.id == id).firstOrNull;
    if (found != null || tournament.format != .robin) return found;
    final users = [for (final user in id.split('/').last.split(';')) world.users[user]];
    if (users.length != 2 || users.any((user) => !tournament.competitors.containsKey(user?.id))) {
      return null;
    }
    final arrangement = Arrangement(id, user1: users.first, user2: users.last);
    tournament.arrangements.add(arrangement);
    return arrangement;
  }

  /// The game to play between two players.
  Arrangement? arrangementBetween(Tournament tournament, User one, User other) =>
      tournament.format == .robin
      ? arrangementOf(tournament, robinId(tournament.id, one, other))
      : tournament.arrangements
            .where((arrangement) => arrangement.isPlayer(one) && arrangement.isPlayer(other))
            .where((arrangement) => arrangement.game == null)
            .firstOrNull;

  static String robinId(String tournamentId, User one, User other) =>
      '$tournamentId/${([one.id, other.id]..sort()).join(';')}';

  /// Two players agree on a time when they suggest the same one, within a minute.
  void suggestTime(Tournament tournament, Arrangement arrangement, User user, DateTime? time) {
    if (!arrangement.isPlayer(user) || arrangement.game != null || arrangement.isTimeLocked) return;
    if (time != null) {
      arrangement.suggestions[user.id] = time;
    } else {
      arrangement.suggestions.remove(user.id);
    }
    final opponent = user == arrangement.user1 ? arrangement.user2 : arrangement.user1;
    final theirs = arrangement.suggestions[opponent?.id];
    arrangement.scheduledAt =
        time != null && theirs != null && theirs.difference(time).inSeconds.abs() < 60
        ? theirs
        : null;
    tournament.room.emit('arrangement', arrangement.json);
  }

  /// The challenge of [user] to play an arrangement: that of the opponent, if there is one.
  Challenge challenge(Tournament tournament, String id, User user) {
    final arrangement = arrangementOf(
      tournament,
      tournament.format == .robin ? '${tournament.id}/$id' : id,
    );
    if (arrangement == null || !arrangement.isPlayer(user)) throw Reply.notFound;
    final opponent = user == arrangement.user1 ? arrangement.user2 : arrangement.user1;
    if (!tournament.isStarted || arrangement.game != null || opponent == null) {
      throw const Reply.error(400, 'This game cannot be played now');
    }
    final active = world.challenges.values.where(
      (challenge) => challenge.isActive && challenge.arrangement?.arrangementId == arrangement.id,
    );
    if (active.firstOrNull case final challenge?) return challenge;
    final challenge = Challenge(
      id: world.ids.next(8),
      challenger: user,
      destUser: opponent,
      clock: tournament.clock,
      daysPerTurn: tournament.days,
      rated: tournament.rated,
      color: switch (arrangement.color) {
        null => 'random',
        final color when user == arrangement.user1 => color,
        final color => color == 'sente' ? 'gote' : 'sente',
      },
      arrangement: (tournamentId: tournament.id, arrangementId: arrangement.id),
    );
    world.addChallenge(challenge);
    return challenge;
  }

  /// A challenge for an arrangement was accepted. As on lishogi, there is no `redirect`.
  void onArrangementGame(String tournamentId, String arrangementId, Game game) {
    final tournament = of(tournamentId);
    final arrangement = arrangementOf(tournament, arrangementId)!;
    arrangement
      ..game = game
      ..suggestions.clear();
    for (final user in [arrangement.user1, arrangement.user2]) {
      tournament.competitors[user?.id]?.games.add(game);
    }
    tournament.room.emit('reload', null);
  }

  void _annul(Tournament tournament, Arrangement arrangement) {
    final game = arrangement.game;
    if (game == null || game.isPlayable) return;
    for (final user in [arrangement.user1!, arrangement.user2!]) {
      tournament.competitors[user.id]?.arrangementPoints -= arrangement.pointsOf(user);
    }
    arrangement
      ..annulled.add(game)
      ..game = null;
    tournament.room.emit('reload', null);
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
        _givePoints(tournament, arrangement);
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

  void _givePoints(Tournament tournament, Arrangement arrangement) {
    for (final user in [arrangement.user1!, arrangement.user2!]) {
      tournament.competitors[user.id]?.arrangementPoints += arrangement.pointsOf(user);
    }
  }

  // The players

  /// Returns false if [user] may not join.
  bool join(Tournament tournament, User user, {String? password, String? team}) {
    final known = tournament.competitors[user.id];
    if (tournament.isFinished || tournament.refusalOf(user) != null) return false;
    if (known == null && tournament.isClosed) return false;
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
      answerCandidate(tournament, user, accept: accept);
    }
  }

  /// Also takes back a player who was refused or removed.
  void answerCandidate(Tournament tournament, User user, {required bool accept}) {
    if (!tournament.candidates.contains(user) && !tournament.denied.contains(user)) return;
    tournament.candidates.remove(user);
    if (accept) {
      tournament.denied.remove(user);
      final order = tournament.competitors.length;
      tournament.competitors.putIfAbsent(user.id, () => Competitor(user, order: order)).isKicked =
          false;
    } else {
      tournament.denied.add(user);
    }
    tournament.room.emit('reload', null);
  }

  void _kick(Tournament tournament, User user) {
    tournament.denied.add(user);
    if (tournament.status == .created) {
      tournament.competitors.remove(user.id);
    } else {
      tournament.competitors[user.id]?.isKicked = true;
    }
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
    final user = client.user;
    if (user == null) return;
    if (type == 'talk') {
      talk(tournament, user, '$data');
      Timer(world.bots.delay * 2, () => talk(tournament, world.users['sora']!, 'Good luck!'));
      return;
    }
    if (tournament.isFinished || data is! Json) return;
    if (type == 'arrangement-time') {
      final arrangement = arrangementOf(tournament, '${data['id']}');
      if (arrangement == null) return;
      final time = switch (data['t']) {
        final int time => DateTime.fromMillisecondsSinceEpoch(time),
        _ => null,
      };
      suggestTime(tournament, arrangement, user, time);
      // The others are easygoing.
      final opponent = user == arrangement.user1 ? arrangement.user2 : arrangement.user1;
      if (time == null || opponent == null || arrangement.scheduledAt != null) return;
      Timer(const Duration(seconds: 3), () {
        if (world.bots.isIdle || arrangement.suggestions[user.id] != time) return;
        suggestTime(
          tournament,
          arrangement,
          opponent,
          world.bots.declines ? time.add(const Duration(hours: 2)) : time,
        );
      });
      return;
    }
    if (tournament.createdBy != user.id) return;
    switch (type) {
      case 'process-candidate':
        if (world.users[data['u']] case final candidate?) {
          answerCandidate(tournament, candidate, accept: data['v'] == true);
        }
      case 'player-kick':
        if (world.users[data['v']] case final player?) _kick(tournament, player);
      case 'close-joining':
        tournament.isClosed = data['v'] == true;
        tournament.room.emit('reload', null);
      case 'arrangement-annul':
        final arrangement = arrangementOf(tournament, '${data['id']}');
        if (arrangement != null && arrangement.game?.id == data['gid']) {
          _annul(tournament, arrangement);
        }
    }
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
      // The first one is not in the JSON until something happens to it, as on lishogi.
      if (i == 0) continue;
      final (user1, user2) = one.id.compareTo(other.id) < 0 ? (one, other) : (other, one);
      final arrangement = Arrangement(
        robinId(robin.id, one, other),
        user1: user1,
        user2: user2,
        scheduledAt: i == 4 ? now.add(const Duration(days: 1, hours: 3)) : null,
      );
      if (i == 2) arrangement.suggestions[other.id] = now.add(const Duration(days: 2));
      robin.arrangements.add(arrangement);
      final [first, second] = [
        for (final user in [one, other]) robin.competitors[user.id]!,
      ];
      if (i == 1 || i == 3) {
        final game = _replay(robin, first, second, now.subtract(Duration(hours: 30 - i)));
        arrangement.game = game;
        _givePoints(robin, arrangement);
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
    final club =
        _add(
            Tournament(
              id: 'mockTou9',
              name: 'Club League',
              format: .organized,
              createdBy: world.owner.id,
              startsAt: now.subtract(const Duration(days: 1)),
              minutes: 60 * 24 * 21,
              clock: const ClockConfig(limit: 300, byoyomi: 10),
              candidatesOnly: true,
              description: 'Ours: others ask to join.',
            ),
            four,
          )
          ..status = .started
          ..candidates.addAll(
            users.values.where((user) => !four.contains(user) && user.title != 'BOT').take(2),
          );
    club.arrangements.addAll([
      Arrangement(
        'arrClub1',
        user1: four[0],
        user2: four[1],
        name: 'Round 1',
        color: 'sente',
        points: (w: 2, d: 1, l: 0),
      ),
      Arrangement('arrClub2', user1: four[2], user2: four[3], name: 'Round 1'),
      Arrangement(
        'arrClub3',
        user1: four[2],
        user2: four[0],
        name: 'Round 2',
        scheduledAt: now.add(const Duration(hours: 5)),
        isTimeLocked: true,
      ),
    ]);
    final [_, first, _] = club.arrangements;
    first.game = _replay(
      club,
      club.competitors[four[2].id]!,
      club.competitors[four[3].id]!,
      now.subtract(const Duration(hours: 3)),
    );
    _givePoints(club, first);
  }
}
