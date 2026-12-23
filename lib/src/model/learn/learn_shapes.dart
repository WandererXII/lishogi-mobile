import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/learn/learn_assert.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_position.dart';

/// The hints of the levels and the replies of the opponent, as `ui/learn/src/shapes.ts` and
/// `ui/learn/src/shogi.ts` of lishogi.

typedef LearnShapes = LearnEvaluation<List<LearnShape>>;

LearnShape arrow(String orig, String dest, [LearnBrush brush = .green]) =>
    LearnShape(orig: LearnSquare(Square.parse(orig)!), dest: Square.parse(dest), brush: brush);

LearnShape circle(String square, [LearnBrush brush = .green]) =>
    LearnShape(orig: LearnSquare(Square.parse(square)!), brush: brush);

LearnShape label(String square, String text) =>
    LearnShape(orig: LearnSquare(Square.parse(square)!), label: text);

/// An arrow for a drop.
LearnShape handArrow(Role role, String dest) =>
    LearnShape(orig: LearnHandPiece(role), dest: Square.parse(dest));

/// A circle around a piece in hand.
LearnShape handCircle(Role role, [LearnBrush brush = .green]) =>
    LearnShape(orig: LearnHandPiece(role), brush: brush);

LearnShapes all(List<LearnShapes> shapes) =>
    (level, moves) => [for (final evaluate in shapes) ...evaluate(level, moves)];

/// Hints shown once [ply] moves were played.
LearnEvaluation<List<T>> onPly<T>(int ply, List<T> hints) =>
    (_, moves) => moves.length == ply ? hints : const [];

/// Hints shown until the first move.
LearnEvaluation<List<T>> initial<T>(List<T> hints) => onPly(0, hints);

/// Hints shown when [usi] was just played.
LearnShapes onUsi(String usi, List<LearnShape> shapes) =>
    (_, moves) => moves.lastOrNull?.move.usi == usi ? shapes : const [];

/// Hints shown when a piece was just moved to [square].
LearnShapes onDest(String square, List<LearnShape> shapes) =>
    (_, moves) => moves.lastOrNull?.move.to == Square.parse(square) ? shapes : const [];

/// Hints shown once the level is completed.
LearnShapes onSuccess(List<LearnShape> shapes) => (level, moves) {
  final own = moves.lastOrNull?.side == level.side.opposite ? moves.removeLast() : moves;
  return level.success(level, own) ? shapes : const [];
};

/// Shows the pieces that give check, when the level failed because of it.
List<LearnShape> checkShapes(LearnLevel level, IList<LearnMove> moves) {
  if (moves.isEmpty || level.failure?.call(level, moves) != true) return const [];
  final position = learnPosition(level, moves);
  for (final side in [position.turn, position.turn.opposite]) {
    if (!position.isCheck(side)) continue;
    final king = position.kingsOf(side).singleSquare();
    return [
      for (final capture in findCaptures(position.copyWith(turn: side.opposite)))
        if (capture.to == king)
          LearnShape(orig: LearnSquare(capture.from), dest: capture.to, brush: .red),
    ];
  }
  return const [];
}

/// Shows the reply of the opponent to a failed move.
List<LearnShape> failureReplyShape(LearnLevel level, IList<LearnMove> moves) {
  final last = moves.lastOrNull;
  if (last == null || last.side == level.side || level.failure?.call(level, moves) != true) {
    return const [];
  }
  return [
    LearnShape(
      orig: switch (last.move) {
        NormalMove(:final from) => LearnSquare(from),
        // The hint would point at the hand of the player, so the piece is circled where it landed.
        DropMove(:final to) => LearnSquare(to),
      },
      dest: last.move is NormalMove ? last.move.to : null,
    ),
  ];
}

/// The squares a piece of sente can reach from [square] on an empty board.
List<Square> pieceMoves(Role role, String square) => attacks(
  Piece(side: Side.sente, role: role),
  Square.parse(square)!,
  SquareSet.empty,
).squares.toList();

/// The promotion zone of the player.
List<Square> promotionZoneSquares(LearnLevel level, IList<LearnMove> moves) =>
    promotionZone(Rule.shogi, level.side).squares.toList();

final _random = Random();

MoveOrDrop? captureReply(LearnLevel level, IList<LearnMove> moves) =>
    findCaptures(opponentPosition(level, moves)).firstOrNull;

MoveOrDrop? unprotectedCaptureReply(LearnLevel level, IList<LearnMove> moves) =>
    findUnprotectedCapture(opponentPosition(level, moves));

MoveOrDrop? randomReply(LearnLevel level, IList<LearnMove> moves) =>
    findRandomMove(opponentPosition(level, moves), _random);
