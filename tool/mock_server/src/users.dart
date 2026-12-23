import 'dart:math';

import 'http.dart';

/// A made-up user.
class User(
  final String name, {
  required var int rating,
  final String? title,
  final String? countryCode,
  final bool isPatron = false,
  var bool isOnline = true,
  final String? bio,
}) {
  final String id = name.toLowerCase();
  int correspondenceRating = rating + 40;
  int puzzleRating = rating + 100;
  final following = <String>{};
  final blocking = <String>{};
  final bookmarks = <String>{};
  final Json preferences = _defaultPreferences();
  Json profile = {};

  int ratingIn(String perf) => perf == 'correspondence' ? correspondenceRating : rating;

  void addRating(String perf, int diff) {
    if (perf == 'correspondence') {
      correspondenceRating += diff;
    } else {
      rating += diff;
    }
  }

  /// How other payloads name the user.
  Json get light => compact({
    'name': name,
    'title': title,
    'patron': isPatron,
    'countryCode': countryCode,
    'id': id,
  });

  Json perfsJson(int Function(String perf) nbGames) {
    Json perf(int rating, int games, {bool prov = false}) => compact({
      'games': games,
      'rating': rating,
      'rd': prov ? 180 : 62,
      'prog': games == 0 ? 0 : 12,
      'prov': prov,
    });
    final realTime = nbGames('realTime');
    final correspondence = nbGames('correspondence');
    return {
      'realTime': perf(rating, realTime, prov: realTime < 5),
      'correspondence': perf(correspondenceRating, correspondence, prov: correspondence < 5),
      'minishogi': perf(1500, 0, prov: true),
      'chushogi': perf(1500, 0, prov: true),
      'puzzle': perf(puzzleRating, 230),
      'storm': {'runs': 4, 'score': 17},
    };
  }

  static Json _defaultPreferences() => {
    'background': 'dark',
    'theme': 'wood',
    'pieceSet': 'hitomoji',
    'chuPieceSet': 'Chu_Ryoko_1Kanji',
    'kyoPieceSet': 'Kyo_Ryoko_1Kanji',
    'dobutsuPieceSet': 'Dobutsu',
    'soundSet': 'shogi',
    'clockSoundSet': 'system',
    'notation': 0,
    'takeback': 3,
    'moretime': 3,
    'clockAudible': 0,
    'clockTenths': 1,
    'clockSound': true,
    'premove': true,
    'boardLayout': 0,
    'animation': 2,
    'clearHands': false,
    'handsBackground': false,
    'follow': true,
    'highlightLastDests': true,
    'highlightCheck': true,
    'squareOverlay': true,
    'destination': true,
    'dropDestination': true,
    'coords': 2,
    'replay': 2,
    'colorName': 0,
    'challenge': 4,
    'tourChallenge': 4,
    'message': 3,
    'studyInvite': 3,
    'submitMove': 4,
    'confirmResign': 1,
    'insightsShare': false,
    'thickGrid': 0,
    'keyboardMove': 0,
    'zen': 0,
    'resizeHandle': 1,
    'noFlags': 0,
    'noRanks': 0,
    'moveEvent': 2,
  };
}

/// The users there are at the start. The app signs in as the first one.
List<User> seedUsers() => [
  User('Kaede', rating: 1620, countryCode: 'JP', bio: 'Made up for the tests.')
    ..following.addAll(['hayato', 'sora', 'botan']),
  User('Hayato', rating: 1685, countryCode: 'JP', isPatron: true, bio: 'Static rook player.'),
  User('Sora', rating: 1540, countryCode: 'FR'),
  User('Minori', rating: 2310, title: 'PRO', countryCode: 'JP'),
  User('Botan', rating: 1812, countryCode: 'BR', isOnline: false),
  User('Tsubaki', rating: 2105, countryCode: 'DE'),
  User('RyuBot', rating: 1950, title: 'BOT'),
  // They only play in tournaments.
  for (final (i, name) in _crowd.indexed)
    User(name, rating: 1380 + i * 53, countryCode: i.isEven ? 'JP' : null, isOnline: i % 3 != 0),
];

const _crowd = [
  'Akane', 'Daichi', 'Emi', 'Fuyuki', 'Genta', 'Hinata', 'Itsuki', 'Jun', 'Kotori', 'Makoto',
  'Nagisa', 'Riku', 'Shiori', 'Takumi', 'Yuzuki', 'Wakana', //
];

/// Ids that are the same from one run to the next.
class Ids() {
  final _random = Random(81);

  static const _chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  String next(int length) =>
      [for (var i = 0; i < length; i++) _chars[_random.nextInt(_chars.length)]].join();
}
