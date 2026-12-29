import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:meta/meta.dart';

/// The first id of the levels that only the app has.
///
/// The server takes ids up to 32 (`maxLevel` in `modules/learn/src/main/StageProgress.scala`), which
/// are the numbers of the levels of the website: the scores of the others are never sent to it.
const kFirstLocalLearnLevelId = 1001;

/// A translated string, resolved when displayed.
typedef LearnText = String Function(AppLocalizations l10n);

/// A move or drop in a level, with the side that made it.
///
/// Sides do not always alternate: the player moves alone in most levels.
typedef LearnMove = ({MoveOrDrop move, Side side});

/// Something that depends on what was played in a level so far.
typedef LearnEvaluation<T> = T Function(LearnLevel level, IList<LearnMove> moves);

/// The success or failure condition of a level.
typedef LearnAssert = LearnEvaluation<bool>;

/// The color of a [LearnShape].
enum LearnBrush() {
  green,
  red,
}

/// What a [LearnShape] points at.
sealed class const LearnTarget();

/// A square of the board.
@immutable
final class const LearnSquare(final Square square) extends LearnTarget {
  @override
  bool operator ==(Object other) => other is LearnSquare && other.square == square;

  @override
  int get hashCode => square.hashCode;
}

/// A piece in the hand of the player.
@immutable
final class const LearnHandPiece(final Role role) extends LearnTarget {
  @override
  bool operator ==(Object other) => other is LearnHandPiece && other.role == role;

  @override
  int get hashCode => role.hashCode;
}

/// An arrow, a circle or a short text drawn over the board as a hint.
@immutable
class const LearnShape({
  required final LearnTarget orig,

  /// The end of the arrow. Without it this is a circle, or the [label].
  final Square? dest,
  final LearnBrush brush = .green,

  /// A digit shown on the square instead of a circle.
  final String? label,
}) {
  @override
  bool operator ==(Object other) =>
      other is LearnShape &&
      other.orig == orig &&
      other.dest == dest &&
      other.brush == brush &&
      other.label == label;

  @override
  int get hashCode => Object.hash(orig, dest, brush, label);
}

/// A single exercise of a [LearnStage].
///
/// It has the shape of the stage definitions of lishogi. The stars to collect are given as a
/// space-separated list of squares.
class LearnLevel({
  required final LearnText goal,

  /// The next instructions, one for each move of the player after the first one.
  final IList<LearnText> nextGoals = const IListConst([]),

  /// The starting position, without the obstacles.
  required final String sfen,

  /// The number of moves it takes to get the perfect score.
  required final int nbMoves,
  required final LearnAssert success,
  final LearnAssert? failure,
  String obstacles = '',

  /// The scripted moves of both sides.
  ///
  /// The ones of the opponent are played by the app as long as the player follows the script.
  final IList<LearnMove> scenario = const IListConst([]),
  final LearnEvaluation<List<LearnShape>>? shapes,

  /// The squares to emphasize.
  final LearnEvaluation<List<Square>>? highlights,

  /// The move by which the opponent shows why the player failed.
  final LearnEvaluation<MoveOrDrop?>? failureReply,

  /// Whether the player can make moves that leave the king in check, or drop a pawn where it is not
  /// allowed.
  final bool offerIllegalMoves = false,

  /// Whether the player can only make the moves of the [scenario].
  final bool isGuided = false,

  /// Whether the player chooses the look of the pieces and of the board, instead of playing.
  final bool isPieceChoice = false,

  /// The number of the level in the stage of the website, from 1, or an id from
  /// [kFirstLocalLearnLevelId] for a level that only the app has.
  ///
  /// By default it is where the level comes in the stage.
  final int? id,
}) {
  /// Whether the website does not have the level, so that its score stays on the device.
  bool get isLocal => id != null && id! >= kFirstLocalLearnLevelId;

  /// The instructions once [moves] were played.
  LearnText goalAfter(IList<LearnMove> moves) {
    final played = moves.where((played) => played.side == side).length;
    // The opponent has still to reply to the last one.
    final step = moves.lastOrNull?.side == side ? played - 1 : played;
    return step <= 0 || nextGoals.isEmpty ? goal : nextGoals[math.min(step, nextGoals.length) - 1];
  }

  /// All the instructions of the level.
  Iterable<LearnText> get goals => [goal, ...nextGoals];

  /// The side of the player.
  final Side side = sfen.contains(' b') ? Side.sente : Side.gote;

  /// Whether there can be pieces in hand: some at the start, or pieces of both sides to capture.
  final bool hasHands = switch (sfen.split(' ')) {
    [final board, _, final hands, ...] =>
      hands != '-' || (board.contains(RegExp('[a-z]')) && board.contains(RegExp('[A-Z]'))),
    _ => false,
  };

  /// The squares holding stars to collect.
  final ISet<Square> obstacles = obstacles.isEmpty
      ? const ISetConst({})
      : parseSquares(obstacles).toISet();
}

/// A lesson of the learn feature, made of several levels.
@immutable
class const LearnStage({
  /// The key under which progress is stored, also by the server.
  required final String key,
  required final LearnText title,
  required final LearnText subtitle,
  required final LearnText intro,
  required final LearnText complete,
  required final IList<LearnLevel> levels,
}) {
  /// The id under which the progress of the level at [index] is stored, also by the server.
  ///
  /// It is the number of the level on the website, from 1, whatever its place in the app.
  int levelId(int index) => levels[index].id ?? index + 1;
}

/// A group of stages.
@immutable
class const LearnCategory({
  required final String key,
  required final LearnText name,
  required final IList<LearnStage> stages,
});

/// The squares of a space-separated list of square names.
Iterable<Square> parseSquares(String squares) =>
    squares.split(' ').map((name) => Square.parse(name)!);

/// A script of alternating moves, beginning with a move of [first].
IList<LearnMove> scenario(List<String> usis, {required Side first}) => [
  for (final (i, usi) in usis.indexed)
    (move: MoveOrDrop.parse(usi)!, side: i.isEven ? first : first.opposite),
].lock;
