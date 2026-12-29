import 'package:dartshogi/dartshogi.dart' show Rule, Square;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

part 'board_preferences.freezed.dart';
part 'board_preferences.g.dart';

final boardPreferencesProvider = NotifierProvider<BoardPreferences, BoardPrefs>(
  BoardPreferences.new,
  name: 'BoardPreferencesProvider',
);

class BoardPreferences() extends Notifier<BoardPrefs> with PreferencesStorage<BoardPrefs> {
  @override
  @protected
  PrefCategory get prefCategory => PrefCategory.board;

  @override
  @protected
  BoardPrefs get defaults => BoardPrefs.defaults;

  @override
  BoardPrefs fromJson(Map<String, dynamic> json) => BoardPrefs.fromJson(json);

  @override
  BoardPrefs build() {
    return fetch();
  }

  Future<void> setPieceSet(StandardPieceSet pieceSet) {
    return save(state.copyWith(pieceSet: pieceSet));
  }

  Future<void> setChushogiPieceSet(ChushogiPieceSet pieceSet) {
    return save(state.copyWith(chushogiPieceSet: pieceSet));
  }

  Future<void> setKyotoshogiPieceSet(KyotoshogiPieceSet pieceSet) {
    return save(state.copyWith(kyotoshogiPieceSet: pieceSet));
  }

  Future<void> setBoardTheme(BoardTheme boardTheme) async {
    await save(state.copyWith(boardTheme: boardTheme));
  }

  Future<void> togglePremoves() async {
    await save(state.copyWith(premoves: !state.premoves));
  }

  Future<void> toggleConfirmResign() async {
    await save(state.copyWith(confirmResign: !state.confirmResign));
  }

  Future<void> setPieceShiftMethod(PieceShiftMethod pieceShiftMethod) async {
    await save(state.copyWith(pieceShiftMethod: pieceShiftMethod));
  }

  Future<void> setTwoFingerZoom(TwoFingerZoom twoFingerZoom) {
    return save(state.copyWith(twoFingerZoom: twoFingerZoom));
  }

  Future<void> toggleHapticFeedback() {
    return save(state.copyWith(hapticFeedback: !state.hapticFeedback));
  }

  Future<void> toggleImmersiveModeWhilePlaying() {
    return save(
      state.copyWith(immersiveModeWhilePlaying: !(state.immersiveModeWhilePlaying ?? false)),
    );
  }

  Future<void> toggleShowLegalMoves() {
    return save(state.copyWith(showLegalMoves: !state.showLegalMoves));
  }

  Future<void> toggleBoardHighlights() {
    return save(state.copyWith(boardHighlights: !state.boardHighlights));
  }

  Future<void> toggleCoordinates() {
    return save(state.copyWith(coordinates: !state.coordinates));
  }

  Future<void> toggleBorder() {
    return save(state.copyWith(showBorder: !state.showBorder));
  }

  Future<void> togglePieceAnimation() {
    return save(state.copyWith(pieceAnimation: !state.pieceAnimation));
  }

  Future<void> toggleMagnifyDraggedPiece() {
    return save(state.copyWith(magnifyDraggedPiece: !state.magnifyDraggedPiece));
  }

  Future<void> setDragTargetKind(DragTargetKind dragTargetKind) {
    return save(state.copyWith(dragTargetKind: dragTargetKind));
  }

  Future<void> setClockPosition(ClockPosition clockPosition) {
    return save(state.copyWith(clockPosition: clockPosition));
  }

  Future<void> setLandscapeBoardPosition(LandscapeBoardPosition landscapeBoardPosition) {
    return save(state.copyWith(landscapeBoardPosition: landscapeBoardPosition));
  }

  Future<void> toggleMoveListDisplay() {
    return save(state.copyWith(moveListDisplay: !state.moveListDisplay));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const BoardPrefs._() with _$BoardPrefs implements Serializable {
  const factory({
    @JsonKey(
      defaultValue: StandardPieceSet.ryoko1Kanji,
      unknownEnumValue: StandardPieceSet.ryoko1Kanji,
    )
    required StandardPieceSet pieceSet,
    @JsonKey(
      defaultValue: ChushogiPieceSet.ryoko1Kanji,
      unknownEnumValue: ChushogiPieceSet.ryoko1Kanji,
    )
    required ChushogiPieceSet chushogiPieceSet,
    @JsonKey(
      defaultValue: KyotoshogiPieceSet.ryoko1Kanji,
      unknownEnumValue: KyotoshogiPieceSet.ryoko1Kanji,
    )
    required KyotoshogiPieceSet kyotoshogiPieceSet,
    @JsonKey(defaultValue: BoardTheme.wood, unknownEnumValue: BoardTheme.wood)
    required BoardTheme boardTheme,
    bool? immersiveModeWhilePlaying,
    required bool hapticFeedback,
    required bool showLegalMoves,
    required bool boardHighlights,
    required bool coordinates,
    required bool pieceAnimation,
    @JsonKey(defaultValue: ClockPosition.right, unknownEnumValue: ClockPosition.right)
    required ClockPosition clockPosition,
    @JsonKey(
      defaultValue: LandscapeBoardPosition.left,
      unknownEnumValue: LandscapeBoardPosition.left,
    )
    required LandscapeBoardPosition landscapeBoardPosition,
    @JsonKey(defaultValue: PieceShiftMethod.either, unknownEnumValue: PieceShiftMethod.either)
    required PieceShiftMethod pieceShiftMethod,
    @JsonKey(defaultValue: TwoFingerZoom.chushogi, unknownEnumValue: TwoFingerZoom.chushogi)
    required TwoFingerZoom twoFingerZoom,
    @JsonKey(defaultValue: true) required bool moveListDisplay,
    @JsonKey(defaultValue: true) required bool premoves,
    @JsonKey(defaultValue: true) required bool confirmResign,
    @JsonKey(defaultValue: true) required bool magnifyDraggedPiece,
    @JsonKey(defaultValue: DragTargetKind.circle, unknownEnumValue: DragTargetKind.circle)
    required DragTargetKind dragTargetKind,
    @JsonKey(defaultValue: true) required bool showBorder,
  }) = _BoardPrefs;

  static const defaults = BoardPrefs(
    pieceSet: StandardPieceSet.ryoko1Kanji,
    chushogiPieceSet: ChushogiPieceSet.ryoko1Kanji,
    kyotoshogiPieceSet: KyotoshogiPieceSet.ryoko1Kanji,
    boardTheme: BoardTheme.wood,
    immersiveModeWhilePlaying: false,
    hapticFeedback: true,
    showLegalMoves: true,
    boardHighlights: true,
    coordinates: true,
    pieceAnimation: true,
    clockPosition: ClockPosition.right,
    landscapeBoardPosition: LandscapeBoardPosition.left,
    moveListDisplay: true,
    premoves: true,
    confirmResign: true,
    pieceShiftMethod: PieceShiftMethod.either,
    twoFingerZoom: TwoFingerZoom.chushogi,
    magnifyDraggedPiece: true,
    dragTargetKind: DragTargetKind.circle,
    showBorder: true,
  );

  /// The piece set chosen for the boards of [rule]. Dobutsu has only one.
  PieceSet pieceSetFor(Rule rule) => switch (rule) {
    Rule.chushogi => chushogiPieceSet,
    Rule.kyotoshogi => kyotoshogiPieceSet,
    Rule.dobutsu => DobutsuPieceSet.dobutsu,
    Rule.shogi || Rule.minishogi || Rule.annanshogi || Rule.checkshogi => pieceSet,
  };

  /// The colors of the boards of [rule]. Like on lishogi, dobutsu always has its own board.
  ShogiboardColorScheme boardColorsFor(Rule rule) =>
      rule == Rule.dobutsu ? ShogiboardColorScheme.dobutsuVariant : boardTheme.colors;

  /// The settings of the boards of [rule], with the coordinates used by the [notation] of the moves.
  ShogiboardSettings toBoardSettings({MoveNotation notation = .western, Rule rule = Rule.shogi}) {
    return ShogiboardSettings(
      pieceAssets: pieceSetFor(rule).assets,
      colorScheme: boardColorsFor(rule),
      enableBorder: showBorder,
      showValidMoves: showLegalMoves,
      showLastMove: boardHighlights,
      enableCoordinates: coordinates,
      fileNotation: notation.fileCoordinates,
      rankNotation: notation.rankCoordinates,
      animationDuration: pieceAnimationDuration,
      dragFeedbackScale: magnifyDraggedPiece ? 2.0 : 1.0,
      dragFeedbackOffset: Offset(0.0, magnifyDraggedPiece ? -1.0 : 0.0),
      dragTargetKind: dragTargetKind,
      pieceShiftMethod: pieceShiftMethod,
      // This also makes the board wait for the finger to be lifted before it plays a tapped move,
      // since a second finger can still follow.
      enableZoom: twoFingerZoom.isEnabledFor(rule),
    );
  }

  factory fromJson(Map<String, dynamic> json) {
    if (json.containsKey('twoFingerZoom')) return _$BoardPrefsFromJson(json);
    // Saved before the zoom existed. Moves on release are what the zoom does, and the border was
    // hidden by default.
    return _$BoardPrefsFromJson(
      {...json, if (json['moveOnRelease'] == true) 'twoFingerZoom': TwoFingerZoom.all.name}
        ..remove('showBorder'),
    );
  }

  Duration get pieceAnimationDuration =>
      pieceAnimation ? const Duration(milliseconds: 150) : Duration.zero;
}

/// The brushes of the shapes shown by the app and in studies, with the colors of the website.
enum ShapeColor() {
  green,
  red,
  blue,
  yellow;

  Color get color => Color(switch (this) {
    ShapeColor.green => 0x15781B,
    ShapeColor.red => 0x882020,
    ShapeColor.blue => 0x003088,
    ShapeColor.yellow => 0xe68f00,
  }).withAlpha(0xAA);
}

/// The coordinates that go with each notation.
extension MoveNotationCoordinates on MoveNotation {
  CoordinateNotation get fileCoordinates => switch (this) {
    .western => .hex,
    .yorozuya => .dizhi,
    .kawasaki || .japanese || .westernEngine => .numeric,
  };

  CoordinateNotation get rankCoordinates => switch (this) {
    .japanese || .yorozuya => .japanese,
    .westernEngine => .engine,
    .western || .kawasaki => .hex,
  };

  /// The coordinates of [square], in the way of the labels around the board.
  String squareLabel(Square square) =>
      '${fileCoordinates.label(square.file)}${rankCoordinates.label(square.rank)}';
}

/// The shogiboard theme.
enum BoardTheme(final ShogiboardTheme? _theme) {
  /// Made from the colors of the system, where they are known.
  system(null),
  orange(.orange),
  natural(.natural),
  wood(.wood),
  wood1(.wood1),
  kaya1(.kaya1),
  kaya2(.kaya2),
  oak(.oak),
  blue(.blue),
  gray(.gray),
  painting1(.painting1),
  painting2(.painting2),
  kinkaku(.kinkaku),
  space(.space),
  dobutsu(.dobutsu);

  String get label => _theme?.label ?? 'System';

  ShogiboardColorScheme get colors =>
      _theme?.colorScheme ?? getBoardColorScheme() ?? ShogiboardColorScheme.wood;
}

/// The boards that can be zoomed with two fingers.
enum TwoFingerZoom() {
  all,

  /// Only the large board, where the squares are smaller than a finger.
  chushogi,
  disabled;

  bool isEnabledFor(Rule rule) => switch (this) {
    TwoFingerZoom.all => true,
    TwoFingerZoom.chushogi => rule == Rule.chushogi,
    TwoFingerZoom.disabled => false,
  };

  String label(AppLocalizations l10n) => switch (this) {
    TwoFingerZoom.all => 'All boards',
    TwoFingerZoom.chushogi => l10n.chushogi,
    TwoFingerZoom.disabled => 'Disabled',
  };
}

enum ClockPosition() {
  left,
  right;

  String label(AppLocalizations l10n) => switch (this) {
    ClockPosition.left => l10n.mobilePositionLeft,
    ClockPosition.right => l10n.mobilePositionRight,
  };
}

enum LandscapeBoardPosition(final TextDirection textDirection) {
  left(TextDirection.ltr),
  right(TextDirection.rtl);

  String label(AppLocalizations l10n) => switch (this) {
    LandscapeBoardPosition.left => l10n.mobilePositionLeft,
    LandscapeBoardPosition.right => l10n.mobilePositionRight,
  };
}

String dragTargetKindLabel(AppLocalizations l10n, DragTargetKind kind) => switch (kind) {
  DragTargetKind.circle => l10n.mobileSettingsDraggedTargetCircle,
  DragTargetKind.square => l10n.mobileSettingsDraggedTargetSquare,
  DragTargetKind.none => l10n.none,
};
