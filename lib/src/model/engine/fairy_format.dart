/// How Fairy-Stockfish writes positions and moves, where it differs from lishogi.
///
/// It has other letters for the pieces of kyotoshogi and dobutsu. This is the port of `fairy.ts`,
/// `util.ts` and `sanitizeForEngine` of `ui/ceval` in lishogi. It only depends on dartshogi, so that
/// `tool/check_engine.dart` can try it on the engine itself.
library;

import 'package:dartshogi/dartshogi.dart';

/// Fairy-Stockfish has no checkshogi: these commands, one a line, define it before it is chosen.
///
/// Positions come without a number of checks left, which makes the next one win.
const kFairyCheckshogiDefinition = [
  'load <<EOF',
  '[checkshogi:shogi]',
  'checkCounting = true',
  'EOF',
];

/// In kyotoshogi, the engine takes the promoted sides of the pieces for promotions of the others.
const _kyotoshogiBoard = {'g': '+n', 't': '+l', 'b': '+s', 'r': '+p'};
const _kyotoshogiHand = {'g': 'n', 't': 'l'};

/// The chick, giraffe, elephant and lion of dobutsu.
const _dobutsuPieces = {'p': 'c', 'r': 'g', 'b': 'e', 'k': 'l'};

/// Whether Fairy-Stockfish knows the variant of [position], can cope with it, and has something to say
/// about it: the game is not over by a rule of the variant.
///
/// It does not check whether the position is valid otherwise.
bool isFairyPosition(Position position) => switch (position.rule) {
  .chushogi || .annanshogi => false,
  // Whoever is in check has lost.
  .checkshogi => !position.isCheck(),
  .dobutsu => _isDobutsuFairyPosition(position),
  _ => true,
};

/// In dobutsu, a king can be left in check, and even be captured. The engine does not know about it.
bool _isDobutsuFairyPosition(Position position) {
  if (Side.values.any((side) => position.kingsOf(side).size != 1)) return false;
  if (position.outcome()?.result case .tryRule || .draw) return false;
  if (position.isCheck(position.turn.opposite)) return false;
  return _hasSafeMove(position);
}

/// Whether a move does not leave the king of its own side in check. The engine resigns otherwise.
bool _hasSafeMove(Position position) {
  // No piece attacks from a distance, so that drops don't save the king, but don't endanger it either.
  if (!position.isCheck() && position.hands.side(position.turn).count > 0) return true;
  return position
      .allMoveDests()
      .entries
      .expand((entry) => entry.value.squares.map((to) => NormalMove(from: entry.key, to: to)))
      .any((move) => !position.playUnchecked(move).isCheck(position.turn));
}

/// The `position` command for the position that [moves] lead to from [initialPosition].
String fairyPositionCommand(Position initialPosition, Iterable<String> moves) {
  final rule = initialPosition.rule;
  if (rule != .kyotoshogi && rule != .dobutsu) {
    return _positionCommand(makeSfen(initialPosition), moves);
  }

  var position = initialPosition;
  // The engine fails if a king was left in check anywhere in the game, and then only gets the position.
  var isKingLeftInCheck = position.isCheck(position.turn.opposite);
  final fairyMoves = <String>[];
  for (final usi in moves) {
    fairyMoves.add(toFairyMove(position, usi));
    position = position.playUnchecked(MoveOrDrop.parse(usi)!);
    isKingLeftInCheck = isKingLeftInCheck || position.isCheck(position.turn.opposite);
  }
  return isKingLeftInCheck
      ? _positionCommand(toFairySfen(rule, makeSfen(position)), const [])
      : _positionCommand(toFairySfen(rule, makeSfen(initialPosition)), fairyMoves);
}

String _positionCommand(String sfen, Iterable<String> moves) =>
    ['position sfen', sfen, if (moves.isNotEmpty) 'moves', ...moves].join(' ');

/// Writes an SFEN of lishogi as the engine reads it.
String toFairySfen(Rule rule, String sfen) {
  final (board, hands) = switch (rule) {
    .kyotoshogi => (_kyotoshogiBoard, _kyotoshogiHand),
    .dobutsu => (_dobutsuPieces, _dobutsuPieces),
    _ => (null, null),
  };
  if (board == null || hands == null) return sfen;
  final fields = sfen.split(' ');
  return [
    _replaceLetters(fields.first, board),
    ...fields.skip(1).take(1),
    if (fields.length > 2) _replaceLetters(fields[2], hands),
    ...fields.skip(3),
  ].join(' ');
}

String _replaceLetters(String sfen, Map<String, String> letters) =>
    sfen.replaceAllMapped(RegExp('[a-zA-Z]'), (match) {
      final letter = match[0]!;
      final lowerCase = letter.toLowerCase();
      final replacement = letters[lowerCase] ?? lowerCase;
      return letter == lowerCase ? replacement : replacement.toUpperCase();
    });

/// Writes a move of lishogi, played in [position], as the engine reads it.
String toFairyMove(Position position, String usi) {
  final move = MoveOrDrop.parse(usi);
  switch (position.rule) {
    case .kyotoshogi when move is DropMove:
      return _replaceLetters(usi[0], _kyotoshogiBoard) + usi.substring(1);
    // A piece that is promoted for the engine goes back to its other side.
    case .kyotoshogi when move is NormalMove && move.promotion:
      return switch (position.board.pieceAt(move.from)?.role) {
        .gold || .tokin || .bishop || .rook => '${usi.substring(0, usi.length - 1)}-',
        _ => usi,
      };
    case .dobutsu when move is DropMove:
      return _replaceLetters(usi[0], _dobutsuPieces) + usi.substring(1);
    case _:
      return usi;
  }
}

/// Reads a move of the engine as lishogi writes it.
///
/// Words that are not moves, such as `resign`, are returned as they are.
String fromFairyMove(Rule rule, String move) {
  switch (rule) {
    case .kyotoshogi:
      if (move.startsWith('+') && move.length > 1) {
        final fairyPiece = move.substring(0, 2).toLowerCase();
        for (final MapEntry(:key, :value) in _kyotoshogiBoard.entries) {
          if (value == fairyPiece) return key.toUpperCase() + move.substring(2);
        }
      }
      return move.endsWith('-') ? '${move.substring(0, move.length - 1)}+' : move;
    case .dobutsu when move.length > 1 && move[1] == '*':
      for (final MapEntry(:key, :value) in _dobutsuPieces.entries) {
        if (value == move[0].toLowerCase()) return key.toUpperCase() + move.substring(1);
      }
      return move;
    case _:
      return move;
  }
}
