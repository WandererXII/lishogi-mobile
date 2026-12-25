import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

/// A position and the moves played from it: the text form in which games are shared and imported.
///
/// It is written as the argument of the `position` command of USI: `startpos moves 7g7f 3c3d`, or
/// `sfen <sfen> moves ...`.
@immutable
class const UsiLine({required final Position position, final List<MoveOrDrop> moves = const []}) {
  /// Reads a line known to be valid, as written by [toString].
  ///
  /// Throws a [FormatException] if it is not.
  factory parse(String text, {Rule rule = Rule.shogi}) =>
      tryParse(text, rule: rule) ?? (throw FormatException('Invalid USI line', text));

  /// Reads a line, typically pasted by the user.
  ///
  /// The text can be a SFEN, moves, or both. The words `position`, `startpos`, `sfen` and `moves`
  /// are optional. Returns null if the position cannot be read, or if a move is not legal.
  static UsiLine? tryParse(String text, {Rule rule = Rule.shogi}) {
    final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.firstOrNull == 'position') words.removeAt(0);
    if (words.isEmpty) return null;

    final Position? start;
    if (words.first == 'startpos') {
      words.removeAt(0);
      start = positionFromSfen(initialSfen(rule), rule: rule);
    } else if (words.first == 'sfen' || words.first.contains('/')) {
      if (words.first == 'sfen') words.removeAt(0);
      final sfen = words.takeWhile((w) => w != 'moves').take(4).join(' ');
      words.removeRange(0, sfen.isEmpty ? 0 : sfen.split(' ').length);
      start = sfen.isEmpty ? null : tryPositionFromSfen(sfen, rule: rule);
    } else {
      start = positionFromSfen(initialSfen(rule), rule: rule);
    }
    if (start == null) return null;
    if (words.firstOrNull == 'moves') words.removeAt(0);

    Position position = start;
    final moves = <MoveOrDrop>[];
    for (final word in words) {
      final move = MoveOrDrop.parse(word);
      if (move == null || !position.isLegal(move)) return null;
      position = position.playUnchecked(move);
      moves.add(move);
    }
    return UsiLine(position: start, moves: moves);
  }

  /// Reads a line of any variant: the first one, standard shogi before the others, in which the text
  /// is a valid position and legal moves.
  static (Variant, UsiLine)? tryParseAnyVariant(String text) {
    for (final variant in Variant.values) {
      if (tryParse(text, rule: variant.rule) case final line?) return (variant, line);
    }
    return null;
  }

  @override
  String toString() {
    final sfen = position.sfen;
    final start = sfen == initialSfen(position.rule) ? 'startpos' : 'sfen $sfen';
    return moves.isEmpty ? start : '$start moves ${moves.map((m) => m.usi).join(' ')}';
  }
}
