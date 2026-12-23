import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_position.dart';

/// The conditions of the levels, as `ui/learn/src/assert.ts` of lishogi.

bool always(LearnLevel level, IList<LearnMove> moves) => true;

LearnAssert not(LearnAssert assertion) =>
    (level, moves) => !assertion(level, moves);

LearnAssert every(List<LearnAssert> assertions) =>
    (level, moves) => assertions.every((a) => a(level, moves));

LearnAssert any(List<LearnAssert> assertions) =>
    (level, moves) => assertions.any((a) => a(level, moves));

/// Every star was collected.
bool obstaclesCaptured(LearnLevel level, IList<LearnMove> moves) =>
    level.obstacles.every((square) => moves.any((played) => played.move.to == square));

/// Every move of the scenario was played.
bool scenarioSuccess(LearnLevel level, IList<LearnMove> moves) =>
    playedThrough(level.scenario)(level, moves);

/// Something else than the scenario was played.
bool scenarioFailure(LearnLevel level, IList<LearnMove> moves) =>
    deviatedFrom(level.scenario)(level, moves);

/// Every move of [scenario] was played.
LearnAssert playedThrough(IList<LearnMove> scenario) =>
    (_, moves) =>
        moves.length >= scenario.length &&
        scenario.indexed.every((entry) => moves[entry.$1] == entry.$2);

/// Something else than [scenario] was played.
LearnAssert deviatedFrom(IList<LearnMove> scenario) =>
    (_, moves) =>
        moves.length <= scenario.length &&
        moves.indexed.any((entry) => scenario[entry.$1] != entry.$2);

/// [side] has no piece left on the board.
LearnAssert extinct(Side side) =>
    (level, moves) => learnPosition(level, moves).board.bySide(side).isEmpty;

/// [side] is in check.
LearnAssert check(Side side) =>
    (level, moves) => learnPosition(level, moves).isCheck(side);

/// The opponent is checkmated, or has no move left.
bool checkmate(LearnLevel level, IList<LearnMove> moves) => !learnPosition(level, moves).hasDests();

/// The opponent can take a piece that is not protected.
bool unprotectedCapture(LearnLevel level, IList<LearnMove> moves) =>
    findUnprotectedCapture(opponentPosition(level, moves)) != null;

/// The opponent can take a piece.
bool anyCapture(LearnLevel level, IList<LearnMove> moves) =>
    findCaptures(opponentPosition(level, moves)).isNotEmpty;

/// The position with the opponent to move.
Position opponentPosition(LearnLevel level, IList<LearnMove> moves) =>
    learnPosition(level, moves).copyWith(turn: level.side.opposite);

/// The player has a [role] on [square].
LearnAssert playerPieceOn(Role role, String square) =>
    (level, moves) =>
        learnPosition(level, moves).board.pieceAt(Square.parse(square)!) ==
        Piece(side: level.side, role: role);

/// A piece of [side] is on [square].
LearnAssert sideOn(Side side, String square) =>
    (level, moves) =>
        learnPosition(level, moves).board.pieceAt(Square.parse(square)!)?.side == side;
