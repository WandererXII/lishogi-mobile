import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

part 'eval.freezed.dart';
part 'eval.g.dart';

/// Base class for evals.
sealed class const Eval() {
  /// The centipawn score.
  int? get cp;

  /// The mate score.
  int? get mate;

  /// The string to display the eval
  String get evalString => _evalString(cp, mate);

  /// The winning chances for the given [Side].
  ///
  /// 1  = infinitely winning
  /// -1 = infinitely losing
  double winningChances(Side side) => _toPov(side, _toSenteWinningChances(cp, mate));

  /// The difference, in winning chances, between two [Eval]s.
  ///
  /// 1  = e1 is infinitely better than e2
  /// -1 = e1 is infinitely worse  than e2
  static double winningChancesPovDiff(Side side, Eval e1, Eval e2) =>
      (e1.winningChances(side) - e2.winningChances(side)) / 2;
}

/// The eval from the client side, either from the cloud or the local engine.
sealed class const ClientEval({
  /// The position for which the eval was computed.
  required final Position position,

  /// The depth of the search.
  required final int depth,

  /// The number of nodes searched.
  required final int nodes,

  /// The principal variations.
  required final IList<PvData> pvs,
}) extends Eval {
  /// The best move.
  MoveOrDrop? get bestMove {
    final usi = pvs.firstOrNull?.moves.firstOrNull;
    if (usi == null) return null;
    return MoveOrDrop.parse(usi);
  }

  /// The best moves with their winning chances.
  IList<MoveWithWinningChances> get bestMoves => pvs
      .where((e) => e.moves.isNotEmpty)
      .map((e) => e._firstMoveWithWinningChances(position.turn))
      .nonNulls
      .sorted((a, b) => b.winningChances.compareTo(a.winningChances))
      .toIList();
}

/// The eval coming from other clients, served from the network.
@freezed
// ignore: freezed_missing_private_empty_constructor
sealed class const CloudEval._({
  required super.position,
  required super.depth,
  required super.nodes,
  required super.pvs,
}) extends ClientEval with _$CloudEval {
  const factory({
    required Position position,
    required int depth,
    required int nodes,
    required IList<PvData> pvs,
  }) = _CloudEval;

  @override
  int? get cp => pvs[0].cp;

  @override
  int? get mate => pvs[0].mate;
}

/// The eval from the local engine.
@freezed
// ignore: freezed_missing_private_empty_constructor
sealed class const LocalEval._({
  required super.position,
  required super.depth,
  required super.nodes,
  required super.pvs,
}) extends ClientEval with _$LocalEval {
  const factory({
    required Position position,
    required int depth,
    required int nodes,
    required IList<PvData> pvs,
    required int millis,
    required Duration searchTime,
    required bool threatMode,
    int? cp,
    int? mate,
  }) = _LocalEval;

  double get knps => nodes / millis;

  bool isBetter(LocalEval other) =>
      depth > other.depth || (depth == other.depth && nodes > other.nodes);
}

/// The eval from the computer analysis of the server.
@Freezed(fromJson: true, toJson: true)
sealed class const ExternalEval._() extends Eval with _$ExternalEval {
  const factory({
    required int? cp,
    required int? mate,
    int? depth,
    UsiMove? bestMove,
    String? variation,
    ({String name, String comment})? judgment,
  }) = _ExternalEval;

  /// Whether this eval has a valid cp or mate value.
  ///
  /// While the server analysis is still pending, the eval may be null.
  bool get hasEval => cp != null || mate != null;

  /// Reads the eval of a tree node of the server.
  factory fromServerPick(RequiredPick pick) => ExternalEval(
    cp: pick('cp').asIntOrNull(),
    mate: pick('mate').asIntOrNull(),
    bestMove: pick('best').asStringOrNull(),
  );

  factory fromJson(Map<String, dynamic> json) => _$ExternalEvalFromJson(json);
}

@freezed
sealed class const PvData._() with _$PvData {
  const factory({required IList<UsiMove> moves, int? mate, int? cp}) = _PvData;

  String get evalString => _evalString(cp, mate);

  double winningChances(Side side) => _toPov(side, _toSenteWinningChances(cp, mate));

  Side? get winningSide {
    if (mate != null) {
      return mate! > 0 ? Side.sente : Side.gote;
    } else if (cp != null) {
      return cp! > 0 ? Side.sente : Side.gote;
    } else {
      return null;
    }
  }

  /// The moves to show, starting from [fromPosition], written in [notation].
  List<String> movesText(MoveNotation notation, Position fromPosition) {
    // The engine can emit moves that are illegal in the resulting position, because of hash
    // collisions in its transposition table: the line is then cut there.
    final parsed = moves.take(_maxDisplayedMoves).map(MoveOrDrop.parse);
    return lineText(notation, fromPosition, parsed.takeWhile((move) => move != null).nonNulls);
  }

  MoveWithWinningChances? _firstMoveWithWinningChances(Side sideToMove) {
    final usiMove = (moves.isNotEmpty) ? MoveOrDrop.parse(moves.first) : null;
    return (usiMove != null)
        ? (move: usiMove, winningChances: _toPov(sideToMove, _toSenteWinningChances(cp, mate)))
        : null;
  }
}

/// The piece that [move] makes by promoting one, or null if it does not promote.
Piece? promotedPieceOf(Position position, MoveOrDrop move) {
  if (move is! NormalMove || !move.promotion) return null;
  final piece = position.board.pieceAt(move.from);
  final role = piece != null ? promote(position.rule, piece.role) : null;
  return role != null ? Piece(side: piece!.side, role: role) : null;
}

const _maxDisplayedMoves = 12;

typedef MoveWithWinningChances = ({MoveOrDrop move, double winningChances});

/// The shapes that show a move, from or to a hand included.
///
/// [promotedPiece] is what the piece becomes, if the move promotes it.
ISet<Shape> moveShapes({
  required MoveOrDrop move,
  required Color color,
  required Side sideToMove,
  required PieceAssets pieceAssets,
  Piece? promotedPiece,
  double scale = 1.0,
}) => switch (move) {
  NormalMove(:final from, :final to) => ISet({
    Arrow(color: color, orig: from, dest: to, scale: scale),
    if (promotedPiece != null)
      PieceShape(orig: to, pieceAssets: pieceAssets, piece: promotedPiece, opacity: 0.75),
  }),
  DropMove(:final role) => ISet({
    Circle(color: color, orig: move.to, scale: scale),
    PieceShape(
      orig: move.to,
      pieceAssets: pieceAssets,
      opacity: 0.75,
      piece: Piece(side: sideToMove, role: role),
    ),
  }),
};

ISet<Shape> computeBestMoveShapes(
  IList<MoveWithWinningChances> moves,
  Position position,
  PieceAssets pieceAssets, {

  /// Color for the best move arrow (index 0)
  required Color bestMoveColor,

  /// Color for the next best moves arrows (when the engine gives several lines)
  required Color nextBestMovesColor,
}) {
  // Scale down all moves with index > 0 based on how much worse their winning chances are compared to the best move
  // (assume moves are ordered by their winning chances, so index==0 is the best move)
  double scaleArrowAgainstBestMove(int index) {
    const minScale = 0.15;
    const maxScale = 1.0;
    const winningDiffScaleFactor = 2.5;

    final bestMove = moves[0];
    final winningDiffComparedToBestMove = bestMove.winningChances - moves[index].winningChances;
    // Force minimum scale if the best move is significantly better than this move
    if (winningDiffComparedToBestMove > 0.3) {
      return minScale;
    }
    return clampDouble(
      math.max(minScale, maxScale - winningDiffScaleFactor * winningDiffComparedToBestMove),
      0,
      1,
    );
  }

  return ISet(
    moves
        .mapIndexed((i, m) {
          final move = m.move;
          // Same colors as in the Web UI with a slightly different opacity
          // The best move has a different color than the other moves
          final color = (i == 0) ? bestMoveColor : nextBestMovesColor;

          return moveShapes(
            move: move,
            color: color,
            scale: scaleArrowAgainstBestMove(i),
            sideToMove: position.turn,
            promotedPiece: promotedPieceOf(position, move),
            pieceAssets: pieceAssets,
          );
        })
        .expand((e) => e),
  );
}

double cpToPawns(int cp) => cp / 100;

double _cpWinningChances(int cp) => _rawWinningChances(math.min(math.max(-5500, cp), 5500));

double _mateWinningChances(int mate) {
  final cp = (80 - math.min(20, mate.abs())) * 100;
  final signed = cp * (mate > 0 ? 1 : -1);
  return _rawWinningChances(signed);
}

double _toPov(Side side, double diff) => side == Side.sente ? diff : -diff;

double _rawWinningChances(num cp) {
  // Same as `ui/ceval/src/winning-chances.ts` in lishogi. An advantage of a pawn is worth much less
  // in shogi than the unit suggests.
  const multiplier = -0.0007;
  return 2 / (1 + math.exp(multiplier * cp)) - 1;
}

/// Maximum absolute centipawn value displayed in evaluations.
///
/// Values above this magnitude are clamped
/// to +/-99 pawns when rendered, since such large advantages have little
/// practical value for human consumption. Mate scores are unaffected.
const int _maxDisplayedCp = 9900;

String _evalString(int? cp, int? mate) {
  if (cp != null) {
    final clamped = cp.clamp(-_maxDisplayedCp, _maxDisplayedCp);
    final e = cpToPawns(clamped);
    final s = e.toStringAsFixed(1);
    if (s == '0.0' || s == '-0.0') {
      return '0.0';
    }
    return e > 0 ? '+$s' : s;
  } else if (mate != null) {
    return '#$mate';
  } else {
    return '-';
  }
}

double _toSenteWinningChances(int? cp, int? mate) {
  if (mate != null) {
    return _mateWinningChances(mate);
  } else if (cp != null) {
    return _cpWinningChances(cp);
  } else {
    return 0;
  }
}
