/// Tournaments that are not arenas, as `JsonView.scala` gives them.
library;

const _players = ['Akira', 'Botan', 'Chika', 'Daigo'];

int _ms(DateTime date) => date.millisecondsSinceEpoch;

Map<String, dynamic> _player(int order, {int score = 0, bool isKicked = false}) => {
  'id': _players[order].toLowerCase(),
  'name': _players[order],
  'patron': false,
  'order': order + 1,
  'rating': 1500 + 37 * order,
  'score': score,
  'magicScore': isKicked ? 0 : score * 10000 + 1000 - (order + 1),
  if (isKicked) 'kicked': true,
};

/// A round-robin of Akira, Botan, Chika and Daigo, which began a day ago and lasts 10 days.
///
/// Akira beat Botan, plays Daigo, and nothing happened yet with Chika. Botan and Chika agreed on a
/// time.
Map<String, dynamic> makeRobinJson({
  DateTime? now,
  Map<String, dynamic> extra = const {},
  List<Map<String, dynamic>> moreArrangements = const [],
  bool isAkiraPlaying = true,
}) {
  final today = now ?? DateTime.now();
  final startsAt = today.subtract(const Duration(days: 1));
  return {
    ..._frame(startsAt),
    'id': 'robin001',
    'system': 'robin',
    'fullName': 'Autumn Round-robin',
    'standing': {
      'players': [_player(0, score: 3), _player(1, score: 1), _player(2), _player(3)],
      'arrangements': [
        {
          'id': 'robin001/akira;botan',
          'user1': {'id': 'akira'},
          'user2': {'id': 'botan'},
          'color': 'gote',
          'gameId': 'game0001',
          'startedAt': _ms(today.subtract(const Duration(hours: 5))),
          'status': 31,
          'winner': 'akira',
          'plies': 90,
        },
        {
          'id': 'robin001/botan;chika',
          'user1': {'id': 'botan', 'scheduledAt': _ms(today.add(const Duration(days: 2)))},
          'user2': {'id': 'chika', 'scheduledAt': _ms(today.add(const Duration(days: 2)))},
          'scheduledAt': _ms(today.add(const Duration(days: 2))),
        },
        if (isAkiraPlaying)
          {
            'id': 'robin001/akira;daigo',
            'user1': {'id': 'akira'},
            'user2': {'id': 'daigo'},
            'color': 'sente',
            'gameId': 'game0002',
            'startedAt': _ms(today),
            'status': 20,
          },
        ...moreArrangements,
      ],
    },
    ...extra,
  };
}

/// An organized tournament of the same players, by correspondence.
Map<String, dynamic> makeOrganizedJson({
  DateTime? now,
  Map<String, dynamic> extra = const {},
  bool isCorrespondence = true,
}) {
  final today = now ?? DateTime.now();
  final startsAt = today.subtract(const Duration(days: 1));
  return {
    ..._frame(startsAt),
    'id': 'orga0001',
    'system': 'organized',
    'fullName': 'City Cup',
    if (isCorrespondence) ...{
      'clock': {'days': 2},
      'perf': {'icon': '', 'key': 'correspondence', 'name': 'Correspondence'},
    },
    'maxGames': 350,
    'candidatesOnly': true,
    'standing': {
      'players': [_player(0), _player(1), _player(2, score: 5), _player(3, isKicked: true)],
      'arrangements': [
        {
          'id': 'arr00001',
          'user1': {'id': 'akira'},
          'user2': {'id': 'botan'},
          'name': 'Semi-final 1',
          'color': 'sente',
          'points': {'w': 5, 'd': 2, 'l': 0},
        },
        {
          'id': 'arr00002',
          'user1': {'id': 'daigo'},
          'user2': {'id': 'chika'},
          'name': 'Semi-final 2',
          'color': 'gote',
          'points': {'w': 5, 'd': 2, 'l': 0},
          'gameId': 'game0003',
          'prevGameIds': ['game0000'],
          'startedAt': _ms(today.subtract(const Duration(hours: 5))),
          'status': 31,
          'winner': 'chika',
          'plies': 61,
        },
        {
          'id': 'arr00003',
          'user1': {'id': 'chika'},
          'name': 'Final',
          'scheduledAt': _ms(today.add(const Duration(days: 4))),
          'locked': true,
        },
      ],
    },
    ...extra,
  };
}

Map<String, dynamic> _frame(DateTime startsAt) => {
  'nbPlayers': 4,
  'duels': <Object>[],
  'isStarted': true,
  'secondsToStart': 0,
  'secondsToFinish': 9 * 86400,
  'socketVersion': 0,
  'createdBy': 'daigo',
  'startsAt': startsAt.toUtc().toIso8601String(),
  'minutes': 10 * 1440,
  'perf': {'icon': '', 'key': 'realTime', 'name': 'Real time'},
  'clock': {'limit': 600, 'increment': 0, 'byoyomi': 30, 'periods': 1},
  'variant': 'standard',
  'rated': true,
  'verdicts': {'list': <Object>[], 'accepted': true},
  'proverb': {'japanese': '歩のない将棋は負け将棋', 'english': 'A shogi without pawns is lost shogi'},
};

/// The challenge of [from] to [to] for an arrangement, as `GET /challenge/:id` gives it.
Map<String, dynamic> makeArrangementChallengeJson({
  required String from,
  required String to,
  required String tournamentId,
  required String arrangementId,
  required String direction,
  bool isCorrespondence = false,
  String status = 'created',
}) => {
  'id': 'chal0001',
  'url': 'https://lishogi.org/chal0001',
  'status': status,
  'challenger': {'id': from.toLowerCase(), 'name': from, 'rating': 1500},
  'destUser': {'id': to.toLowerCase(), 'name': to, 'rating': 1500},
  'variant': {'key': 'standard', 'name': 'Standard'},
  'rated': true,
  'timeControl': isCorrespondence
      ? {'type': 'correspondence', 'daysPerTurn': 2}
      : {'type': 'clock', 'limit': 600, 'increment': 0, 'byoyomi': 30, 'periods': 1},
  'color': 'random',
  'perf': {'icon': '', 'name': 'Real time'},
  'direction': direction,
  'tourInfo': {'tourId': tournamentId, 'arrId': arrangementId},
};
