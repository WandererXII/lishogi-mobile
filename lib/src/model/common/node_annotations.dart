import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

part 'node_annotations.freezed.dart';

/// The author of a comment in a game tree.
@freezed
sealed class CommentAuthor with _$CommentAuthor {
  /// The comment was made by the computer analysis.
  const factory computer() = ComputerAuthor;

  const factory user({required String id, required String name}) = UserAuthor;

  /// The comment was imported with its author's name.
  const factory external(String name) = ExternalAuthor;

  const factory unknown() = UnknownAuthor;

  factory fromPick(Pick pick) => switch (pick.value) {
    'lishogi' => const CommentAuthor.computer(),
    final String name => CommentAuthor.external(name),
    {'id': final String id, 'name': final String name} => CommentAuthor.user(id: id, name: name),
    _ => const CommentAuthor.unknown(),
  };
}

/// A comment on a position of a game tree.
@freezed
sealed class const NodeComment._() with _$NodeComment {
  const factory({
    /// Can contain moves, as `[usi:7g7f]`: see `replaceUsiInText` in `notation.dart`.
    required String text,
    @Default(CommentAuthor.unknown()) CommentAuthor by,
    String? id,
  }) = _NodeComment;

  factory fromPick(RequiredPick pick) => NodeComment(
    id: pick('id').asStringOrNull(),
    text: pick('text').asStringOrThrow(),
    by: CommentAuthor.fromPick(pick('by')),
  );

  bool get isComputer => by is ComputerAuthor;
}

/// A symbol that judges a move or a position.
enum Glyph(final int id, final String symbol, final String label) {
  good(1, '!', 'Good move'),
  mistake(2, '?', 'Mistake'),
  brilliant(3, '!!', 'Brilliant move'),
  blunder(4, '??', 'Blunder'),
  interesting(5, '!?', 'Interesting move'),
  dubious(6, '?!', 'Dubious move'),
  only(7, '□', 'Only move'),
  zugzwang(22, '⨀', 'Zugzwang'),

  equal(10, '=', 'Equal position'),
  unclear(13, '∞', 'Unclear position'),
  senteSlightlyBetter(14, '⩲', 'Sente is slightly better'),
  goteSlightlyBetter(15, '⩱', 'Gote is slightly better'),
  senteBetter(16, '±', 'Sente is better'),
  goteBetter(17, '∓', 'Gote is better'),
  senteWinning(18, '+−', 'Sente is winning'),
  goteWinning(19, '-+', 'Gote is winning'),

  novelty(146, 'N', 'Novelty'),
  development(32, '↑↑', 'Development'),
  initiative(36, '↑', 'Initiative'),
  attack(40, '→', 'Attack'),
  counterplay(132, '⇆', 'Counterplay'),
  timeTrouble(138, '⊕', 'Time trouble'),
  compensation(44, '=∞', 'With compensation'),
  withIdea(140, '∆', 'With the idea');

  static final _byId = {for (final glyph in values) glyph.id: glyph};

  /// The glyph with that id, or null if the app does not know it.
  static Glyph? fromId(int id) => _byId[id];

  /// The glyph the server gives to a judgment of the computer analysis.
  static Glyph? fromJudgment(String name) => switch (name.toLowerCase()) {
    'inaccuracy' => dubious,
    'mistake' => mistake,
    'blunder' => blunder,
    _ => null,
  };
}

/// One end of a [NodeShape]: a square, or a piece in hand.
@freezed
sealed class ShapeTarget with _$ShapeTarget {
  const factory square(Square square) = SquareTarget;
  const factory hand(Piece piece) = HandTarget;

  static ShapeTarget? fromPick(Pick pick) {
    final square = pick.value is String ? pick.asSquareOrNull() : null;
    if (square != null) return ShapeTarget.square(square);
    final piece = _pieceFromPick(pick);
    return piece != null ? ShapeTarget.hand(piece) : null;
  }
}

/// A circle, or an arrow if [dest] is not [orig], drawn on a position of a game tree.
@freezed
sealed class const NodeShape._() with _$NodeShape {
  const factory({
    /// The name of the color: `green`, `red`, `blue` or `yellow`, for example.
    required String brush,
    required ShapeTarget orig,
    required ShapeTarget dest,

    /// The piece that is drawn on the square, with a circle.
    Piece? piece,
  }) = _NodeShape;

  static NodeShape? fromPick(Pick pick) {
    final brush = pick('brush').asStringOrNull();
    final orig = ShapeTarget.fromPick(pick('orig'));
    if (brush == null || orig == null) return null;
    return NodeShape(
      brush: brush,
      orig: orig,
      dest: ShapeTarget.fromPick(pick('dest')) ?? orig,
      piece: _pieceFromPick(pick('piece')),
    );
  }
}

Piece? _pieceFromPick(Pick pick) {
  if (pick.value is! Map) return null;
  final role = Role.values.asNameMap()[pick('role').asStringOrNull()];
  final side = pick('color').asSideOrNull();
  return role != null && side != null ? Piece(side: side, role: role) : null;
}

/// What an interactive lesson tells about a position.
@freezed
sealed class Gamebook with _$Gamebook {
  const factory({
    /// Shown when the move is played but is not the expected one.
    String? deviation,
    String? hint,
  }) = _Gamebook;
}

/// Everything that is written on a position of a game tree.
@freezed
sealed class const NodeAnnotations._() with _$NodeAnnotations {
  const factory({
    @Default(IListConst([])) IList<NodeComment> comments,
    @Default(IListConst([])) IList<Glyph> glyphs,
    @Default(IListConst([])) IList<NodeShape> shapes,
    Gamebook? gamebook,
  }) = _NodeAnnotations;

  static const empty = NodeAnnotations();

  factory fromPick(Pick pick) => NodeAnnotations(
    comments: IList(pick('comments').asListOrEmpty(NodeComment.fromPick)),
    glyphs: glyphsFromPick(pick('glyphs')),
    shapes: shapesFromPick(pick('shapes')),
    gamebook: pick('gamebook').letOrNull(
      (gamebook) => Gamebook(
        deviation: gamebook('deviation').asStringOrNull(),
        hint: gamebook('hint').asStringOrNull(),
      ),
    ),
  );

  static IList<Glyph> glyphsFromPick(Pick pick) =>
      IList(pick.asListOrEmpty((glyph) => Glyph.fromId(glyph('id').asIntOrThrow())).nonNulls);

  static IList<NodeShape> shapesFromPick(Pick pick) =>
      IList(pick.asListOrEmpty(NodeShape.fromPick).nonNulls);

  /// Adds what [other] has and this has not.
  ///
  /// The comments of the computer analysis replace the previous ones.
  NodeAnnotations merge(NodeAnnotations other) {
    final hasNewAnalysis = other.comments.any((c) => c.isComputer);
    final kept = hasNewAnalysis ? comments.removeWhere((c) => c.isComputer) : comments;
    return NodeAnnotations(
      comments: kept.addAll(
        other.comments.where((c) => !kept.any((e) => e.text == c.text && e.by == c.by)),
      ),
      glyphs: other.glyphs.isEmpty ? glyphs : other.glyphs,
      shapes: shapes.addAll(other.shapes.where((s) => !shapes.contains(s))),
      gamebook: other.gamebook ?? gamebook,
    );
  }
}
