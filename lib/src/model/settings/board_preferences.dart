import 'package:dartshogi/dartshogi.dart' show Square;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

part 'board_preferences.freezed.dart';
part 'board_preferences.g.dart';

const kBoardDefaultBrightnessFilter = 1.0;
const kBoardDefaultContrastFilter = 1.0;
const kBoardDefaultHueFilter = 0.0;

/// The brightness filter of the boards when they are dimmed in dark mode.
const kBoardDimmedBrightnessFilter = 0.85;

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

  Future<void> toggleMoveOnRelease() async {
    await save(state.copyWith(moveOnRelease: !state.moveOnRelease));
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

  Future<void> toggleDimInDarkMode() {
    return save(state.copyWith(dimInDarkMode: !state.dimInDarkMode));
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

  Future<void> toggleEnableShapeDrawings() {
    return save(state.copyWith(enableShapeDrawings: !state.enableShapeDrawings));
  }

  Future<void> setShapeColor(ShapeColor shapeColor) {
    return save(state.copyWith(shapeColor: shapeColor));
  }

  Future<void> adjustColors({double? brightness, double? contrast, double? hue}) {
    return save(
      state.copyWith(
        brightness: brightness ?? state.brightness,
        contrast: contrast ?? state.contrast,
        hue: hue ?? state.hue,
      ),
    );
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const BoardPrefs._() with _$BoardPrefs implements Serializable {
  @Assert(
    'brightness >= 0.2 && brightness <= 1.4, contrast >= 0.4 && contrast <= 2.0 && hue >= 0.0 && hue <= 360.0',
  )
  const factory({
    @JsonKey(
      defaultValue: StandardPieceSet.ryoko1Kanji,
      unknownEnumValue: StandardPieceSet.ryoko1Kanji,
    )
    required StandardPieceSet pieceSet,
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
    @JsonKey(defaultValue: false) required bool moveOnRelease,
    @JsonKey(defaultValue: true) required bool moveListDisplay,
    @JsonKey(defaultValue: true) required bool premoves,
    @JsonKey(defaultValue: true) required bool confirmResign,

    /// Whether to enable shape drawings on the board for games and puzzles.
    @JsonKey(defaultValue: true) required bool enableShapeDrawings,
    @JsonKey(defaultValue: true) required bool magnifyDraggedPiece,
    @JsonKey(defaultValue: DragTargetKind.circle, unknownEnumValue: DragTargetKind.circle)
    required DragTargetKind dragTargetKind,
    @JsonKey(defaultValue: ShapeColor.green, unknownEnumValue: ShapeColor.green)
    required ShapeColor shapeColor,
    @JsonKey(defaultValue: false) required bool showBorder,

    /// Whether to dim the boards in dark mode, overriding the [brightness] filter.
    ///
    /// On for new installs ([defaults]), off for stored preferences that predate the setting.
    @JsonKey(defaultValue: false) required bool dimInDarkMode,
    @JsonKey(defaultValue: kBoardDefaultBrightnessFilter) required double brightness,
    @JsonKey(defaultValue: kBoardDefaultContrastFilter) required double contrast,
    @JsonKey(defaultValue: kBoardDefaultHueFilter) required double hue,
  }) = _BoardPrefs;

  static const defaults = BoardPrefs(
    pieceSet: StandardPieceSet.ryoko1Kanji,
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
    moveOnRelease: false,
    enableShapeDrawings: true,
    magnifyDraggedPiece: true,
    dragTargetKind: DragTargetKind.circle,
    shapeColor: ShapeColor.green,
    showBorder: false,
    dimInDarkMode: true,
    brightness: kBoardDefaultBrightnessFilter,
    contrast: kBoardDefaultContrastFilter,
    hue: kBoardDefaultHueFilter,
  );

  bool get hasColorAdjustments =>
      brightness != kBoardDefaultBrightnessFilter ||
      contrast != kBoardDefaultContrastFilter ||
      hue != kBoardDefaultHueFilter;

  /// The width of the border around the boards, with the coordinates.
  double get borderWidth => showBorder ? 16.0 : 0.0;

  /// Whether the boards are dimmed when the app has the [appBrightness], overriding the
  /// [brightness] filter.
  bool isDimmed(Brightness appBrightness) => dimInDarkMode && appBrightness == .dark;

  /// The brightness filter to apply to the boards when the app has the [appBrightness].
  double effectiveBrightness(Brightness appBrightness) =>
      isDimmed(appBrightness) ? kBoardDimmedBrightnessFilter : brightness;

  /// The settings of the boards, with the coordinates used by the [notation] of the moves.
  ShogiboardSettings toBoardSettings({
    required Brightness appBrightness,
    MoveNotation notation = .western,
  }) {
    return ShogiboardSettings(
      pieceAssets: pieceSet.assets,
      colorScheme: boardTheme.colors,
      brightness: effectiveBrightness(appBrightness),
      contrast: contrast,
      hue: hue,
      border: showBorder
          ? BoardBorder(color: darken(boardTheme.colors.board, 0.2), width: borderWidth)
          : null,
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
      moveOnRelease: moveOnRelease,
      drawShape: DrawShapeOptions(enable: enableShapeDrawings, newShapeColor: shapeColor.color),
    );
  }

  factory fromJson(Map<String, dynamic> json) {
    return _$BoardPrefsFromJson(json);
  }

  Duration get pieceAnimationDuration =>
      pieceAnimation ? const Duration(milliseconds: 150) : Duration.zero;
}

/// The brushes of the shapes, with the colors they have on the website.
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
