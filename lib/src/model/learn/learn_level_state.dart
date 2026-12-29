import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_position.dart';
import 'package:lichess_mobile/src/model/learn/learn_score.dart';

part 'learn_level_state.freezed.dart';

enum LearnLevelStatus() {
  playing,
  completed,
  failed,
}

/// The state of a learn level being played.
///
/// Transitions are pure. What the opponent has to play next is told by [isScriptedReplyDue] and
/// [failureReply], and it is up to the controller to schedule it.
@freezed
sealed class const LearnLevelState._() with _$LearnLevelState {
  const factory({
    required LearnLevel level,

    /// Everything played so far, by both sides.
    @Default(IListConst<LearnMove>([])) IList<LearnMove> moves,
    @Default(LearnLevelStatus.playing) LearnLevelStatus status,

    /// The stars won, from 1 to 3, once the level is completed.
    int? score,
  }) = _LearnLevelState;

  factory initial(LearnLevel level) => LearnLevelState(level: level);

  bool get isPlaying => status == .playing;
  bool get isFailed => status == .failed;
  bool get isCompleted => status == .completed;

  /// The position with the stars as pieces of the opponent.
  Position get position => learnPosition(level, moves);

  /// The position to display, without the stars, neither on the board nor in hand.
  Position get displayPosition => learnPosition(level, moves, withObstacles: false);

  /// The stars still to collect.
  ISet<Square> get obstacles => level.obstacles.removeAll(moves.map((played) => played.move.to));

  /// What the player has to do now.
  LearnText get goal => level.goalAfter(moves);

  MoveOrDrop? get lastMove => moves.lastOrNull?.move;

  List<LearnShape> get shapes => level.shapes?.call(level, moves) ?? const [];

  List<Square> get highlights => level.highlights?.call(level, moves) ?? const [];

  /// The kings in check.
  Set<Square> get checks =>
      level.obstacles.isNotEmpty ? const {} : position.checks().squares.toSet();

  /// Whether the player can move.
  bool get isPlayerTurn => isPlaying && !isScriptedReplyDue;

  /// Whether the next move is a scripted one of the opponent.
  bool get isScriptedReplyDue {
    final scenario = level.scenario;
    return isPlaying &&
        moves.length < scenario.length &&
        scenario[moves.length].side != level.side &&
        moves.indexed.every((entry) => scenario[entry.$1] == entry.$2);
  }

  /// The position with the player to move.
  Position get _playerPosition => position.copyWith(turn: level.side);

  bool get _offersIllegalMoves => level.offerIllegalMoves || level.obstacles.isNotEmpty;

  /// The destinations of the pieces of the player.
  Map<Square, Set<Square>> get playerMoveDests {
    if (!isPlayerTurn) return const {};
    if (level.isGuided) {
      return switch (level.scenario[moves.length].move) {
        NormalMove(:final from, :final to) => {
          from: {to},
        },
        DropMove() => const {},
      };
    }
    final position = _playerPosition;
    return {
      for (final from in position.board.bySide(level.side).squares)
        if (_offersIllegalMoves ? position.illegalMoveDests(from) : position.moveDests(from)
            case final dests when dests.isNotEmpty)
          from: dests.squares.toSet(),
    };
  }

  /// The destinations of the pieces in the hand of the player.
  Map<Role, Set<Square>> get playerDropDests {
    if (!isPlayerTurn) return const {};
    if (level.isGuided) {
      return switch (level.scenario[moves.length].move) {
        DropMove(:final role, :final to) => {
          role: {to},
        },
        NormalMove() => const {},
      };
    }
    final position = _playerPosition;
    return {
      for (final role in displayPosition.hands.side(level.side).roles)
        if (Piece(side: level.side, role: role) case final piece)
          if (_offersIllegalMoves
                  ? unrestrictedDropDests(position, piece)
                  : position.dropDests(piece)
              case final dests when dests.isNotEmpty)
            role: dests.squares.toSet(),
    };
  }

  /// Whether the player has to be asked if [move] promotes.
  bool canChoosePromotion(NormalMove move) => _playerPosition.canChoosePromotion(move);

  /// Whether [move] of the player takes a star.
  bool isStarAt(MoveOrDrop move) => obstacles.contains(move.to);

  /// Whether [move] of the player takes a piece, or a star.
  bool isCapture(MoveOrDrop move) => position.board.pieceAt(move.to) != null;

  /// Plays a [move] of the player.
  LearnLevelState playerMove(MoveOrDrop move) {
    final next = copyWith(moves: moves.add((move: move, side: level.side)));
    // The outcome depends on the reply when it is scripted.
    return next.isScriptedReplyDue ? next : next._evaluate();
  }

  /// Plays the next scripted move of the opponent.
  LearnLevelState scriptedReply() {
    if (!isScriptedReplyDue) return this;
    final next = copyWith(moves: moves.add(level.scenario[moves.length]));
    return moves.isEmpty ? next : next._evaluate();
  }

  LearnLevelState _evaluate() {
    if (level.success(level, moves)) {
      return copyWith(status: .completed, score: learnLevelScore(level, moves));
    }
    if (level.failure?.call(level, moves) ?? false) return copyWith(status: .failed);
    return this;
  }

  /// Plays the move by which the opponent shows why the level failed.
  LearnLevelState failureReply() {
    final move = level.failureReply?.call(level, moves);
    if (move == null || position.board.pieceAt(move.to)?.role == Role.king) return this;
    return copyWith(moves: moves.add((move: move, side: level.side.opposite)));
  }
}
