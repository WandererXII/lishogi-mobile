import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_position.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';

LearnMove _played(String usi, Side side) => (move: MoveOrDrop.parse(usi)!, side: side);

void main() {
  group('learnPosition', () {
    // A rook in hand, and stars on 7g and 3g.
    final level = learnStageByKey('rook')!.levels[1];

    test('the stars are pawns of the opponent', () {
      final position = learnPosition(level, const IListConst([]));
      expect(position.board.pieceAt(Square.parse('7g')!), const Piece(side: .gote, role: .pawn));
      expect(position.board.pieceAt(Square.parse('3g')!), const Piece(side: .gote, role: .pawn));

      final withoutStars = learnPosition(level, const IListConst([]), withObstacles: false);
      expect(withoutStars.board.occupied.isEmpty, isTrue);
    });

    test('the player moves again and again', () {
      final moves = IList([_played('R*7i', Side.sente), _played('7i7g', Side.sente)]);
      final position = learnPosition(level, moves);
      expect(position.board.pieceAt(Square.parse('7g')!), const Piece(side: .sente, role: .rook));
      expect(position.board.bySide(Side.gote).size, 1);
    });
  });

  group('findUnprotectedCapture', () {
    test('ignores a piece that can be taken back', () {
      // The gote rook sees two silvers: a pawn protects the one on 5g.
      final position = positionFromSfen('9/9/9/9/2S1r4/9/4S4/4P4/9 w - 1');
      expect(findCaptures(position).map((move) => move.usi), unorderedEquals(['5e5g', '5e7e']));
      expect(findUnprotectedCapture(position)?.usi, '5e7e');
    });

    test('finds nothing without a capture', () {
      final position = positionFromSfen('9/9/9/9/4r4/9/9/9/8S w - 1');
      expect(findCaptures(position), isEmpty);
      expect(findUnprotectedCapture(position), isNull);
    });
  });

  test('findRandomMove plays a legal move that is not a drop', () {
    final position = positionFromSfen('4k4/9/9/9/9/9/9/9/4K4 b G 1');
    for (var seed = 0; seed < 10; seed++) {
      final move = findRandomMove(position, Random(seed));
      expect(move?.from, Square.parse('5i'));
      expect(position.isLegal(move!), isTrue);
    }
  });

  test('unrestrictedDropDests allows a double pawn, but no piece without a move', () {
    final position = positionFromSfen('4k4/9/9/9/9/9/4P4/9/4K4 b PN 1');
    final pawn = unrestrictedDropDests(position, const Piece(side: .sente, role: .pawn));
    expect(pawn.has(Square.parse('5e')!), isTrue);
    expect(
      position.dropDests(const Piece(side: .sente, role: .pawn)).has(Square.parse('5e')!),
      isFalse,
    );
    expect(pawn.has(Square.parse('1a')!), isFalse);
    expect(pawn.has(Square.parse('1b')!), isTrue);

    final knight = unrestrictedDropDests(position, const Piece(side: .sente, role: .knight));
    expect(knight.has(Square.parse('1b')!), isFalse);
    expect(knight.has(Square.parse('1c')!), isTrue);
  });
}
