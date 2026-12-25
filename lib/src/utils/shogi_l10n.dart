import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/l10n/l10n.dart';

extension ShogiLocalizations on AppLocalizations {
  /// The name of a side: sente and gote, or shitate and uwate in a game with a handicap.
  String sideName(Side side, {bool isHandicap = false}) => switch (side) {
    Side.sente => isHandicap ? shitate : sente,
    Side.gote => isHandicap ? uwate : gote,
  };

  /// The name of a piece of standard shogi.
  String roleName(Role role) => switch (role) {
    .pawn => piecesPawn,
    .lance => piecesLance,
    .knight => piecesKnight,
    .silver => piecesSilver,
    .gold => piecesGold,
    .bishop => piecesBishop,
    .rook => piecesRook,
    .king => piecesKing,
    .tokin => piecesTokin,
    .promotedlance => piecesPromotedlance,
    .promotedknight => piecesPromotedknight,
    .promotedsilver => piecesPromotedsilver,
    .horse => piecesHorse,
    .dragon => piecesDragon,
    _ => role.name,
  };

  /// The name of a player of the server that is an engine, for example "Fairy-Stockfish level 3".
  String engineName(String name, int level) => '$name ${levelX(level.toString()).toLowerCase()}';
}

/// Whether the players of a game that starts from [initialSfen] are called shitate and uwate.
bool isHandicapSfen(String? initialSfen, {Rule rule = Rule.shogi}) =>
    initialSfen != null && Handicap.isHandicap(rule: rule, sfen: initialSfen);
