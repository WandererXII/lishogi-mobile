import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';

part 'shogi.freezed.dart';
part 'shogi.g.dart';

/// A move or a drop in USI notation, as `7g7f`, `2b3c+` or `P*5e`.
typedef UsiMove = String;

/// A move or a drop that was played, with what can only be known from the positions around it.
///
/// The text of a move depends on the notation the user prefers: see `notation.dart`.
@Freezed(fromJson: true, toJson: true)
sealed class const PlayedMove._() with _$PlayedMove {
  const factory(
    @MoveConverter() MoveOrDrop move, {

    /// Whether it took a piece.
    @Default(false) bool isCapture,

    /// Whether it gave check.
    @Default(false) bool isCheck,
  }) = _PlayedMove;

  factory fromJson(Map<String, dynamic> json) => _$PlayedMoveFromJson(json);

  UsiMove get usi => move.usi;
}

class const MoveConverter() implements JsonConverter<MoveOrDrop, String> {
  @override
  MoveOrDrop fromJson(String json) => MoveOrDrop.parse(json)!;

  @override
  String toJson(MoveOrDrop object) => object.usi;
}

/// The variants of lishogi.
enum Variant(final Rule rule) {
  standard(Rule.shogi),
  minishogi(Rule.minishogi),
  chushogi(Rule.chushogi),
  annanshogi(Rule.annanshogi),
  kyotoshogi(Rule.kyotoshogi),
  checkshogi(Rule.checkshogi),
  dobutsu(Rule.dobutsu);

  String label(AppLocalizations l10n) => switch (this) {
    .standard => l10n.standard,
    .minishogi => l10n.minishogi,
    .chushogi => l10n.chushogi,
    .annanshogi => l10n.annanshogi,
    .kyotoshogi => l10n.kyotoshogi,
    .checkshogi => l10n.checkshogi,
    .dobutsu => l10n.dobutsu,
  };

  /// Whether an engine of the app knows the variant.
  bool get hasEngine => this != .chushogi && this != .annanshogi;

  /// The id by which some forms of the server name the variant.
  int get id => switch (this) {
    .standard => 1,
    .minishogi => 2,
    .chushogi => 3,
    .annanshogi => 4,
    .kyotoshogi => 5,
    .checkshogi => 6,
    .dobutsu => 7,
  };

  static final IMap<String, Variant> nameMap = IMap(values.asNameMap());

  String get initialSfen => initialSfenOf(rule);

  Position get initialPosition => positionFromSfen(initialSfen, rule: rule);
}

/// The SFEN of the initial position of [rule].
String initialSfenOf(Rule rule) => initialSfen(rule);

/// The SFEN of the initial position of standard shogi.
final kInitialSfen = initialSfen(Rule.shogi);

/// The SFEN of a board of standard shogi without pieces.
const kEmptySfen = '9/9/9/9/9/9/9/9/9 b - 1';

/// The SFEN of a board of [rule] without pieces.
String emptySfen(Rule rule) {
  final Dimensions(:files, :ranks) = dimensions(rule);
  return '${List.filled(ranks, files).join('/')} b - 1';
}

/// Reads a position the app can rely on, for example from the server.
///
/// The SFEN is recorded as the start of the game, on which the entering king rule of handicap games
/// depends.
///
/// Throws if the SFEN is invalid. Use [tryPositionFromSfen] for input of the user.
Position positionFromSfen(String sfen, {Rule rule = Rule.shogi}) {
  final position = parseSfen(rule, sfen).getOrThrow();
  return position.copyWith(history: position.history.copyWith(initialSfen: sfen));
}

/// Same as [positionFromSfen], but returns null if the SFEN is invalid.
///
/// With [strict], positions that cannot be played, for example without a king, are invalid.
Position? tryPositionFromSfen(String sfen, {Rule rule = Rule.shogi, bool strict = false}) {
  final position = parseSfen(rule, sfen, strict: strict).getOrNull();
  return position?.copyWith(history: position.history.copyWith(initialSfen: sfen));
}

/// The SFEN without its move number, which identifies a position.
String sfenWithoutMoveNumber(String sfen) => sfen.split(' ').take(3).join(' ');

/// The name of a handicap, or null if [sfen] is not one.
String? handicapName(String sfen, {Rule rule = Rule.shogi}) =>
    Handicap.find(rule: rule, sfen: sfen)?.englishName;

extension PositionExtension on Position {
  String get sfen => makeSfen(this);

  /// The ply as lishogi counts it: even when sente is to move, whatever the move number is.
  ///
  /// The start of a handicap game, where gote moves first, is ply 1.
  int get ply => moveNumber - ((moveNumber.isOdd == (turn == Side.sente)) ? 1 : 0);

  bool get isCheckmate => isCheck() && !hasDests();

  /// Every legal move, with and without promotion when there is the choice, but only the first step of
  /// the pieces that can move twice in chushogi.
  Iterable<MoveOrDrop> get legalMoves sync* {
    for (final MapEntry(key: from, value: dests) in allMoveDests().entries) {
      for (final to in dests.squares) {
        final move = NormalMove(from: from, to: to);
        if (isLegal(move)) yield move;
        final promotion = move.withPromotion(true);
        if (isLegal(promotion)) yield promotion;
      }
    }
    for (final MapEntry(key: piece, value: dests) in allDropDests().entries) {
      for (final to in dests.squares) {
        yield DropMove(role: piece.role, to: to);
        // In kyotoshogi a piece can be dropped on either side.
        if (promotableOnDrop(rule, piece)) {
          yield DropMove(role: promote(rule, piece.role)!, to: to);
        }
      }
    }
  }

  /// Plays a move that is known to be legal, and tells what it did.
  (Position, PlayedMove) playMove(MoveOrDrop move) {
    final after = playUnchecked(move);
    return (
      after,
      PlayedMove(
        move,
        isCapture: move is NormalMove && isCaptureAt(move),
        isCheck: after.isCheck(),
      ),
    );
  }

  bool isCaptureAt(NormalMove move) {
    final midStep = move.midStep;
    return board.pieceAt(move.to)?.side == turn.opposite ||
        (midStep != null && board.pieceAt(midStep)?.side == turn.opposite);
  }

  /// Whether [move] could be promoted, but is not and does not have to be.
  bool canChoosePromotion(NormalMove move) {
    final piece = board.pieceAt(move.from);
    return piece != null &&
        !move.promotion &&
        pieceCanPromote(rule, piece, move.from, move.to, board.pieceAt(move.to)) &&
        !pieceForcePromote(rule, piece, move.to);
  }
}

extension ShogiPickExtension on Pick {
  MoveOrDrop asUsiMoveOrThrow() {
    final value = this.required().value;
    if (value is MoveOrDrop) {
      return value;
    }
    if (value is String) {
      final move = MoveOrDrop.parse(value);
      if (move != null) {
        return move;
      } else {
        throw PickException.fromPick(
          this,
          "can't be casted to MoveOrDrop",
          detail: 'invalid USI string',
        );
      }
    }
    throw PickException.fromPick(this, "can't be casted to MoveOrDrop");
  }

  MoveOrDrop? asUsiMoveOrNull() {
    if (value == null) return null;
    try {
      return asUsiMoveOrThrow();
    } catch (_) {
      return null;
    }
  }

  Side asSideOrThrow() {
    final value = this.required().value;
    if (value is Side) {
      return value;
    }
    if (value is String) {
      return value == 'sente'
          ? Side.sente
          : value == 'gote'
          ? Side.gote
          : throw PickException.fromPick(this, "can't be casted to Side", detail: 'invalid string');
    }
    throw PickException.fromPick(this, "can't be casted to Side");
  }

  Side? asSideOrNull() {
    if (value == null) return null;
    try {
      return asSideOrThrow();
    } catch (_) {
      return null;
    }
  }

  Square asSquareOrThrow() {
    return Square.parse(this.required().value as String)!;
  }

  Square? asSquareOrNull() {
    if (value == null) return null;
    try {
      return asSquareOrThrow();
    } catch (_) {
      return null;
    }
  }

  Variant asVariantOrThrow() {
    final value = this.required().value;
    if (value is Variant) {
      return value;
    }
    if (value is String) {
      final variant = Variant.nameMap[value];
      if (variant != null) {
        return variant;
      }
    } else if (value is Map<String, dynamic>) {
      final variant = Variant.nameMap[value['key'] as String];
      if (variant != null) {
        return variant;
      }
    }
    throw PickException.fromPick(this, "can't be casted to Variant");
  }

  Variant? asVariantOrNull() {
    if (value == null) return null;
    try {
      return asVariantOrThrow();
    } catch (_) {
      return null;
    }
  }
}
