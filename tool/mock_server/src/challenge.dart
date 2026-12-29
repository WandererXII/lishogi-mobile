import 'package:dartshogi/dartshogi.dart' show Rule;

import 'clock.dart';
import 'game.dart';
import 'http.dart';
import 'sockets.dart';
import 'users.dart';

/// An invitation to play, whose id is that of the game to come.
class Challenge({
  required final String id,
  var User? challenger,
  final User? destUser,

  /// Whoever comes first can join, and becomes the challenger.
  final bool isOpen = false,
  final ClockConfig? clock,
  final int? daysPerTurn,
  final bool rated = false,

  /// The side of the challenger: `sente`, `gote` or `random`.
  var String color = 'random',
  final Rule rule = Rule.shogi,
  final String? initialSfen,

  /// The game of a tournament that it is for, as `tourInfo` gives it.
  final ({String tournamentId, String arrangementId})? arrangement,
}) {
  bool _hasChallenger = false;

  /// `created`, `offline`, `canceled`, `declined` or `accepted`.
  String status = 'created';
  String? declineReason;

  /// The full id of the challenger, once accepted.
  String? fullId;

  final room = Room();

  bool get isActive => status == 'created' || status == 'offline';

  /// The first to come to an open challenge waits there for another.
  bool get needsChallenger => isOpen && !_hasChallenger;

  void join(User? user, String? color) {
    challenger = user;
    _hasChallenger = true;
    if (color != null) this.color = color;
  }

  /// `out` for the challenger, `in` for the one who can accept.
  Json json({String? direction, User? viewer}) {
    final perf = perfOf(rule, hasClock: daysPerTurn == null && clock != null);
    Json? user(User? user) => user == null
        ? null
        : compact({...user.light, 'rating': user.ratingIn(perf), 'online': user.isOnline});
    return {
      'id': id,
      'url': 'http://localhost/$id',
      'status': status,
      'challenger': user(challenger),
      'destUser': user(destUser),
      'variant': variantJson(rule),
      'rated': rated,
      'timeControl': switch (clock) {
        final clock? => {
          'type': 'clock',
          'limit': clock.limit,
          'increment': clock.increment,
          'byoyomi': clock.byoyomi,
          'periods': clock.periodsTotal,
          'show': clock.show,
        },
        null when daysPerTurn != null => {'type': 'correspondence', 'daysPerTurn': daysPerTurn},
        null => {'type': 'unlimited'},
      },
      'color': color,
      'perf': {'icon': '', 'name': perf == 'correspondence' ? 'Correspondence' : 'Real time'},
      'direction': ?direction,
      'initialSfen': ?initialSfen,
      if (arrangement case (:final tournamentId, :final arrangementId)?)
        'tourInfo': {'tourId': tournamentId, 'arrId': arrangementId},
      if (viewer == challenger) 'fullId': ?fullId,
      'declineReason': ?_declineReasons[declineReason],
      if (declineReason != null) 'declineReasonKey': declineReason,
      if (isOpen) ...{'urlSente': '/$id?color=sente', 'urlGote': '/$id?color=gote'},
    };
  }

  Game accept(Ids ids, {required User? by}) {
    final perf = perfOf(rule, hasClock: daysPerTurn == null && clock != null);
    final isChallengerSente = switch (color) {
      'sente' => true,
      'gote' => false,
      _ => id.codeUnitAt(0).isEven,
    };
    final first = Player(ids.next(4), user: challenger, perf: perf);
    final second = Player(ids.next(4), user: by, perf: perf);
    status = 'accepted';
    final game = Game(
      id: id,
      sente: isChallengerSente ? first : second,
      gote: isChallengerSente ? second : first,
      rated: rated && initialSfen == null,
      source: arrangement == null ? 'friend' : 'tournament',
      tournamentId: arrangement?.tournamentId,
      rule: rule,
      initialSfen: initialSfen,
      clock: clock,
      daysPerTurn: daysPerTurn,
    );
    fullId = '$id${first.id}';
    return game;
  }
}

const _declineReasons = {
  'generic': "I'm not accepting challenges at the moment.",
  'later': 'This is not the right time for me, please ask again later.',
  'tooFast': 'This time control is too fast for me, please challenge again with a slower game.',
  'tooSlow': 'This time control is too slow for me, please challenge again with a faster game.',
  'timeControl': "I'm not accepting challenges with this time control.",
  'rated': 'Please send me a rated challenge instead.',
  'casual': 'Please send me a casual challenge instead.',
  'standard': "I'm not accepting variant challenges right now.",
  'variant': "I'm not willing to play this variant right now.",
  'noBot': "I'm not accepting challenges from bots.",
  'onlyBot': "I'm only accepting challenges from bots.",
};
