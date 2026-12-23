import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';

/// The position of [level] after [moves].
///
/// The stars are pawns of the opponent, so that a piece stops on them, unless [withObstacles] is
/// false.
Position learnPosition(LearnLevel level, IList<LearnMove> moves, {bool withObstacles = true}) {
  var position = positionFromSfen(level.sfen);
  if (withObstacles) {
    final star = Piece(side: level.side.opposite, role: Role.pawn);
    position = position.copyWith(
      board: level.obstacles.fold<Board>(
        position.board,
        (board, square) => board.setPieceAt(square, star),
      ),
    );
  }
  return moves.fold(
    position,
    (pos, played) => pos.copyWith(turn: played.side).playUnchecked(played.move),
  );
}

/// The captures of the side to move, without promotions.
Iterable<NormalMove> findCaptures(Position position) sync* {
  final targets = position.board.bySide(position.turn.opposite);
  for (final MapEntry(key: from, value: dests) in position.allMoveDests().entries) {
    for (final to in dests.intersect(targets).squares) {
      yield NormalMove(from: from, to: to);
    }
  }
}

/// A capture of the side to move after which the other side cannot take back.
NormalMove? findUnprotectedCapture(Position position) {
  for (final capture in findCaptures(position)) {
    final after = position.playUnchecked(capture);
    if (!after.allMoveDests().values.any((dests) => dests.has(capture.to))) return capture;
  }
  return null;
}

/// A random move of the side to move, that is not a drop.
NormalMove? findRandomMove(Position position, Random random) {
  final moves = [
    for (final MapEntry(key: from, value: dests) in position.allMoveDests().entries)
      if (dests.isNotEmpty) (from, dests.squares.toList()),
  ];
  if (moves.isEmpty) return null;
  final (from, dests) = moves[random.nextInt(moves.length)];
  return NormalMove(from: from, to: dests[random.nextInt(dests.length)]);
}

/// The empty squares on which [piece] would have a move left, whatever the other rules on drops.
SquareSet unrestrictedDropDests(Position position, Piece piece) =>
    fullSquareSet(position.rule)
        .diff(position.board.occupied)
        .squares
        .where((square) => !pieceForcePromote(position.rule, piece, square))
        .fold(SquareSet.empty, (set, square) => set.withSquare(square));
