import 'package:dartshogi/dartshogi.dart';

import 'http.dart';

/// The captcha of the site: a checkmate in one move, of minishogi.
class Captcha(final String gameId, final String sfen) {
  /// The moves that give mate, without promotions nor drops, as on lishogi.
  late final Set<String> solutions = {
    for (final MapEntry(key: from, value: dests) in _position.allMoveDests().entries)
      for (final to in dests.squares)
        for (final promotion in [false, true])
          if (NormalMove(from: from, to: to, promotion: promotion) case final move
              when _position.isLegal(move) &&
                  _position.playUnchecked(move).outcome()?.result == GameResult.checkmate)
            '${from.name}${to.name}',
  };

  late final Position _position = parseSfen(Rule.minishogi, sfen).getOrThrow();

  Json get json => {'gameId': gameId, 'sfen': sfen, 'hint': solutions.first.substring(0, 2)};
}

/// Gives the captchas one after the other.
class Captchas() {
  final _all = [
    Captcha('mockCap1', '4k/4p/3R1/GG3/KG1R1 b - 1'),
    Captcha('mockCap2', '1r1gk/3gg/1r3/P4/K4 w - 1'),
  ];
  int _next = 0;

  Captcha next() => _all[_next++ % _all.length];

  bool isValid(String? gameId, String? solution) =>
      _all.any((captcha) => captcha.gameId == gameId && captcha.solutions.contains(solution));
}
