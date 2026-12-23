import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';

part 'puzzle.freezed.dart';
part 'puzzle.g.dart';

@Freezed(fromJson: true, toJson: true)
sealed class const Puzzle._() with _$Puzzle {
  const factory({
    required PuzzleData puzzle,

    /// The game of the puzzle, if it comes from one and the server gave its details.
    PuzzleGame? game,
    bool? isDailyPuzzle,
  }) = _Puzzle;

  factory fromJson(Map<String, dynamic> json) => _$PuzzleFromJson(json);

  /// Whether [moves], played from [start], are those of the solution so far.
  ///
  /// Any checkmate is a win.
  bool testSolution(Position start, Iterable<Branch> moves) {
    Position position = start;
    for (final (i, branch) in moves.indexed) {
      if (isPuzzleWin(branch.position)) return true;

      final expected = puzzle.solution.getOrNull(i);
      if (expected == null ||
          !isSamePuzzleMove(position, branch.playedMove.move, MoveOrDrop.parse(expected)!)) {
        return false;
      }
      position = branch.position;
    }
    return true;
  }
}

/// Whether [position] is won by the side that just moved, whatever the solution is.
bool isPuzzleWin(Position position) => switch (position.outcome()?.result) {
  .checkmate || .stalemate => true,
  _ => false,
};

/// Whether the two moves of [position] are the same.
///
/// The solution does not always say that a piece promotes, when it has to.
bool isSamePuzzleMove(Position position, MoveOrDrop a, MoveOrDrop b) {
  if (a is! NormalMove || b is! NormalMove) return a == b;
  if (a.from != b.from || a.to != b.to) return false;
  if (a.promotion == b.promotion) return true;
  final piece = position.board.pieceAt(a.from);
  return piece != null && pieceForcePromote(position.rule, piece, a.to);
}

@Freezed(fromJson: true, toJson: true)
sealed class const PuzzleData._() with _$PuzzleData {
  const factory({
    required PuzzleId id,
    required int rating,
    required int plays,

    /// The position before [initialMove], or the one to solve if there is none.
    required String initialSfen,

    /// The move of the opponent that leads to the position to solve, in a puzzle made from a game.
    @MoveConverter() MoveOrDrop? initialMove,
    required IList<UsiMove> solution,
    required ISet<String> themes,

    /// The game the puzzle comes from.
    GameId? gameId,

    /// Who composed the puzzle, if it does not come from a game.
    String? author,
    String? description,
  }) = _PuzzleData;

  factory fromJson(Map<String, dynamic> json) => _$PuzzleDataFromJson(json);
}

@Freezed(fromJson: true, toJson: true)
sealed class PuzzleUserRating with _$PuzzleUserRating {
  const factory({required int rating, @Default(false) bool provisional}) = _PuzzleUserRating;

  factory fromJson(Map<String, dynamic> json) => _$PuzzleUserRatingFromJson(json);
}

@freezed
sealed class PuzzleRound with _$PuzzleRound {
  const factory({required PuzzleId id, required int ratingDiff, required bool win}) = _PuzzleRound;
}

@Freezed(fromJson: true, toJson: true)
sealed class PuzzleGame with _$PuzzleGame {
  const factory({
    required GameId id,
    required bool rated,
    required PuzzleGamePlayer sente,
    required PuzzleGamePlayer gote,

    /// The moves up to the initial one of the puzzle, included.
    required String moves,
  }) = _PuzzleGame;

  factory fromJson(Map<String, dynamic> json) => _$PuzzleGameFromJson(json);
}

@Freezed(fromJson: true, toJson: true)
sealed class PuzzleGamePlayer with _$PuzzleGamePlayer {
  const factory({
    required Side side,

    /// Null for an anonymous player.
    String? name,
    String? title,
    int? rating,
    int? aiLevel,
  }) = _PuzzleGamePlayer;

  factory fromJson(Map<String, dynamic> json) => _$PuzzleGamePlayerFromJson(json);
}

/// The outcome of a puzzle played by the user, to send to the server.
@Freezed(fromJson: true, toJson: true)
sealed class PuzzleSolution with _$PuzzleSolution {
  const factory({required PuzzleId id, required bool win, required bool rated}) = _PuzzleSolution;

  factory fromJson(Map<String, dynamic> json) => _$PuzzleSolutionFromJson(json);
}

@freezed
sealed class PuzzlePreview with _$PuzzlePreview {
  const factory({required Side orientation, required String initialSfen, MoveOrDrop? initialMove}) =
      _PuzzlePreview;

  factory fromPuzzle(Puzzle puzzle) {
    final PuzzleData(:initialSfen, :initialMove) = puzzle.puzzle;
    final before = positionFromSfen(initialSfen);
    final position = initialMove != null ? before.playUnchecked(initialMove) : before;
    return PuzzlePreview(
      orientation: position.turn,
      initialSfen: position.sfen,
      initialMove: initialMove,
    );
  }
}

@Freezed(fromJson: true)
sealed class const LitePuzzle._() with _$LitePuzzle {
  const factory({
    required PuzzleId id,

    /// The position to solve.
    required String sfen,
    required IList<UsiMove> solution,
    required int rating,

    /// The move that led to the position, in a puzzle made from a game.
    @MoveConverter() MoveOrDrop? lastMove,
  }) = _LitePuzzle;

  factory fromJson(Map<String, dynamic> json) => _$LitePuzzleFromJson(json);

  Position get position => positionFromSfen(sfen);
}

@freezed
sealed class PuzzleDashboard with _$PuzzleDashboard {
  const factory({required PuzzleDashboardData global, required IList<PuzzleDashboardData> themes}) =
      _PuzzleDashboard;
}

@freezed
sealed class PuzzleDashboardData with _$PuzzleDashboardData {
  const factory({
    required int nb,
    required int firstWins,
    required int replayWins,
    required int performance,
    required PuzzleThemeKey theme,
  }) = _PuzzleDashboardData;
}

@freezed
sealed class const PuzzleHistoryEntry._() with _$PuzzleHistoryEntry {
  const factory({
    required bool win,
    required DateTime date,
    required PuzzleId id,
    required int rating,
    required String sfen,
    MoveOrDrop? lastMove,
    Duration? solvingTime,
  }) = _PuzzleHistoryEntry;

  factory fromLitePuzzle(LitePuzzle puzzle, bool win, Duration duration) {
    return PuzzleHistoryEntry(
      date: DateTime.now(),
      win: win,
      id: puzzle.id,
      rating: puzzle.rating,
      sfen: puzzle.sfen,
      lastMove: puzzle.lastMove,
      solvingTime: duration,
    );
  }

  (String, Side, MoveOrDrop?) get preview => (sfen, positionFromSfen(sfen).turn, lastMove);
}
