import 'package:dartshogi/dartshogi.dart';

/// The usual value of the pieces of standard shogi, as many points as pawns.
int pieceValue(Role role) => switch (role) {
  .pawn => 1,
  .lance => 3,
  .knight => 4,
  .silver => 5,
  .gold || .promotedlance || .promotedknight || .promotedsilver => 6,
  .tokin => 7,
  .bishop => 8,
  .rook => 10,
  .horse => 10,
  .dragon => 12,
  _ => 0,
};

/// How many points the pieces of [side] are worth more than those of the opponent, both on the
/// board and in hand.
int materialAdvantage(Position position, Side side) =>
    _material(position, side) - _material(position, side.opposite);

int _material(Position position, Side side) {
  final onBoard = position.board.pieces
      .where((entry) => entry.$2.side == side)
      .fold(0, (sum, entry) => sum + pieceValue(entry.$2.role));
  final inHand = position.hands
      .side(side)
      .handMap
      .entries
      .fold(0, (sum, entry) => sum + pieceValue(entry.key) * entry.value);
  return onBoard + inHand;
}
