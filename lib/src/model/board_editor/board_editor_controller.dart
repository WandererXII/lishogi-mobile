import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:shogiground/shogiground.dart';

part 'board_editor_controller.freezed.dart';

typedef BoardEditorControllerParams = ({
  Variant initialVariant,
  String? initialSfen,
  Side? initialOrientation,
});

/// A provider for [BoardEditorController].
final boardEditorControllerProvider = NotifierProvider.autoDispose
    .family<BoardEditorController, BoardEditorState, BoardEditorControllerParams?>(
      BoardEditorController.new,
      name: 'BoardEditorControllerProvider',
    );

class BoardEditorController(final BoardEditorControllerParams? params)
    extends Notifier<BoardEditorState> {
  @override
  BoardEditorState build() {
    final variant = params?.initialVariant ?? Variant.standard;
    final sfen = params?.initialSfen ?? initialSfen(variant.rule);
    final (:pieces, :hands, :turn, :moveNumber) = _readSfen(variant.rule, sfen);

    return BoardEditorState(
      orientation: params?.initialOrientation ?? Side.sente,
      sideToPlay: turn ?? Side.sente,
      variant: variant,
      pieces: pieces,
      hands: hands ?? Hands.empty,
      editorPointerMode: EditorPointerMode.drag,
      moveNumber: moveNumber ?? 1,
      pieceToAddOnEdit: null,
    );
  }

  /// Starts again from the initial position of [variant].
  void setVariant(Variant variant) {
    if (variant == state.variant) return;
    state = state.copyWith(variant: variant, pieceToAddOnEdit: null, editorPointerMode: .drag);
    loadSfen(variant.initialSfen);
  }

  void updateMode(EditorPointerMode mode, [Piece? pieceToAddOnEdit]) {
    state = state.copyWith(editorPointerMode: mode, pieceToAddOnEdit: pieceToAddOnEdit);
  }

  void discardPiece(Square square) {
    state = state.copyWith(pieces: state.pieces.remove(square));
  }

  void movePiece(Square? origin, Square destination, Piece piece) {
    if (origin != destination) {
      state = state.copyWith(
        pieces: state.pieces.remove(origin ?? destination).add(destination, piece),
      );
    }
  }

  void editSquare(Square square) {
    final piece = state.pieceToAddOnEdit;
    if (piece != null && state.pieces[square] != piece) {
      state = state.copyWith(pieces: state.pieces.add(square, piece));
    } else {
      discardPiece(square);
    }
  }

  /// Puts [piece] in the hand of its side.
  ///
  /// Promoted pieces lose their promotion. The ones that cannot be held are ignored.
  void addToHand(Piece piece) {
    final role = unpromoteForHand(state.variant.rule, piece.role);
    if (role == null) return;
    state = state.copyWith(
      hands: state.hands.store(Piece(side: piece.side, role: role)),
    );
  }

  void removeFromHand(Piece piece) {
    if (state.hands.side(piece.side).countOf(piece.role) == 0) return;
    state = state.copyWith(hands: state.hands.remove(piece));
  }

  /// Puts every piece of the initial position that is not used in the hand of gote, as in tsume.
  ///
  /// The king of sente is not one of them.
  void fillGoteHand() {
    final rule = state.variant.rule;
    final held = {for (final role in handRoles(rule)) role: state.hands.sente.countOf(role)};
    for (final piece in state.pieces.values) {
      final role = unpromoteForHand(rule, piece.role);
      if (role != null) held[role] = (held[role] ?? 0) + 1;
    }

    final total = <Role, int>{};
    for (final (_, piece) in state.variant.initialPosition.board.pieces) {
      final role = unpromoteForHand(rule, piece.role);
      if (role != null) total[role] = (total[role] ?? 0) + 1;
    }

    Hand hand = Hand.empty;
    for (final MapEntry(key: role, value: count) in total.entries) {
      final missing = count - (held[role] ?? 0);
      if (missing > 0) hand = hand.store(role, cnt: missing);
    }
    state = state.copyWith(
      hands: Hands(sente: state.hands.sente, gote: hand),
    );
  }

  void setOrientation(Side orientation) {
    state = state.copyWith(orientation: orientation);
  }

  void flipBoard() {
    setOrientation(state.orientation.opposite);
  }

  void setSideToPlay(Side side) {
    state = state.copyWith(sideToPlay: side);
  }

  /// Loads a position.
  ///
  /// The parts that [sfen] does not have, when it is only a board for example, are not changed.
  ///
  /// Throws an exception if [sfen] is not valid.
  void loadSfen(String sfen) {
    final (:pieces, :hands, :turn, :moveNumber) = _readSfen(state.variant.rule, sfen);
    state = state.copyWith(
      pieces: pieces,
      hands: hands ?? state.hands,
      sideToPlay: turn ?? state.sideToPlay,
      moveNumber: moveNumber ?? state.moveNumber,
    );
  }

  void clearBoard() {
    state = state.copyWith(pieces: const IMapConst({}), hands: Hands.empty, moveNumber: 1);
  }
}

/// Reads the parts of [sfen], without checking that they make a legal position: the user builds it
/// piece by piece.
({IMap<Square, Piece> pieces, Hands? hands, Side? turn, int? moveNumber}) _readSfen(
  Rule rule,
  String sfen,
) {
  final parts = sfen.trim().split(RegExp(r'[\s_]+'));
  final board = parseBoardSfen(rule, parts[0]).getOrThrow();
  return (
    pieces: IMap({for (final (square, piece) in board.pieces) square: piece}),
    hands: parts.length > 2 ? parseHandsSfen(rule, parts[2]).getOrThrow() : null,
    turn: parts.length > 1 ? (parts[1] == 'w' ? Side.gote : Side.sente) : null,
    moveNumber: parts.length > 3 ? int.tryParse(parts[3]) : null,
  );
}

@freezed
sealed class const BoardEditorState._() with _$BoardEditorState {
  const factory({
    required Side orientation,
    required Side sideToPlay,
    required Variant variant,
    required IMap<Square, Piece> pieces,
    required Hands hands,
    required EditorPointerMode editorPointerMode,
    required int moveNumber,

    /// When null, clears squares when in edit mode. Has no effect in drag mode.
    required Piece? pieceToAddOnEdit,
  }) = _BoardEditorState;

  Piece? get activePieceOnEdit =>
      editorPointerMode == EditorPointerMode.edit ? pieceToAddOnEdit : null;

  bool get deletePiecesActive =>
      editorPointerMode == EditorPointerMode.edit && pieceToAddOnEdit == null;

  String get sfen {
    final handsSfen = writeHandsSfen(variant.rule, hands);
    return [
      writeBoardSfen(variant.rule, pieces.unlock),
      sideToPlay.letter,
      if (handsSfen.isEmpty) '-' else handsSfen,
      moveNumber,
    ].join(' ');
  }

  /// The position, or null if it is not one that can be played or analysed.
  Position? get position => parseSfen(variant.rule, sfen, strict: true).getOrNull();
}
