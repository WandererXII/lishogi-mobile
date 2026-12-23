import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

/// Builds a tree from its moves in USI, with the variations in parentheses.
///
/// A variation is written after the move it replaces, as in `7g7f 3c3d ( 8c8d 2g2f ) 2g2f`, where
/// `8c8d` is the alternative to `3c3d`.
///
/// What is written of a position comes after the move that leads to it, or first for the initial
/// position: comments as `{A comment}`, glyphs as `!!`, and the time on the clock of the player who
/// moved as `clock=590` in seconds. For an interactive lesson, `hint{A hint}` helps to find the next
/// move and `deviation{A comment}` is shown when another move is played instead.
Root treeFromText(String text, {String? sfen}) {
  final root = Root(
    position: sfen != null ? positionFromSfen(sfen) : Variant.standard.initialPosition,
  );
  // The node before the last move of each open line, and the node of that move.
  final stack = <(Node, Node)>[(root, root)];
  for (final match in RegExp(r'\w*\{[^}]*\}|\S+').allMatches(text)) {
    final word = match[0]!;
    switch (word) {
      case '(':
        final (before, _) = stack.last;
        stack.add((before, before));
      case ')':
        stack.removeLast();
      case final comment when comment.startsWith('{'):
        final (_, node) = stack.last;
        final text = comment.substring(1, comment.length - 1).trim();
        node.annotations = node.annotations.copyWith(
          comments: node.annotations.comments.add(NodeComment(text: text)),
        );
      case final gamebook when gamebook.endsWith('}'):
        final (_, node) = stack.last;
        final [kind, text] = gamebook.substring(0, gamebook.length - 1).split('{');
        final previous = node.annotations.gamebook ?? const Gamebook();
        node.annotations = node.annotations.copyWith(
          gamebook: switch (kind) {
            'hint' => previous.copyWith(hint: text),
            'deviation' => previous.copyWith(deviation: text),
            _ => throw ArgumentError.value(gamebook),
          },
        );
      case final clock when clock.startsWith('clock='):
        final (_, node) = stack.last;
        node.clock = Duration(seconds: int.parse(clock.substring('clock='.length)));
      case final symbol when Glyph.values.any((glyph) => glyph.symbol == symbol):
        final (_, node) = stack.last;
        node.annotations = node.annotations.copyWith(
          glyphs: node.annotations.glyphs.add(
            Glyph.values.firstWhere((glyph) => glyph.symbol == symbol),
          ),
        );
      default:
        final (_, node) = stack.last;
        final move = MoveOrDrop.parse(word)!;
        assert(node.position.isLegal(move), '$word is illegal in ${node.position.sfen}');
        final (position, playedMove) = node.position.playMove(move);
        final branch = Branch(position: position, playedMove: playedMove);
        node.addChild(branch);
        stack.last = (node, branch);
    }
  }
  return root;
}

/// Writes a tree as [treeFromText] reads it.
String treeToText(Node node) {
  final words = <String>[];
  void writeLine(Node from) {
    if (from.children.isEmpty) return;
    final [main, ...variations] = from.children;
    words.add(main.playedMove.usi);
    for (final variation in variations) {
      words.addAll(['(', variation.playedMove.usi]);
      writeLine(variation);
      words.add(')');
    }
    writeLine(main);
  }

  writeLine(node);
  return words.join(' ');
}
