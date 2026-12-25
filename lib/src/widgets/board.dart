import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/widgets/android_gesture_exclusion.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// A widget that displays an interactive shogiboard and the hands, driven by a
/// [ShogiboardController].
///
/// For a non-interactive board, use [StaticBoardWidget] instead. To disable user
/// interaction on this board (e.g. at the end of a game), drive the [controller]
/// with game data whose `playerSide` is [PlayerSide.none].
class const BoardWidget({
  /// The sizes of the board and of the hands.
  required final BoardLayout layout,
  required final Side orientation,
  required final ShogiboardSettings settings,

  /// Controller that drives the board position and game state.
  required final ShogiboardController controller,

  /// Called when the user completes a move on the board.
  final void Function(MoveOrDrop, {bool? viaDragAndDrop})? onMove,

  /// Called when a square is touched, even if the board is not interactive.
  final void Function(Square)? onTouchedSquare,

  /// External shapes to draw on the board (engine arrows, analysis annotations, etc.).
  final Set<Shape> shapes = const {},

  /// Move annotations to display on the board.
  final Map<Square, Annotation> annotations = const {},

  /// The pieces to circle in the hands, e.g. to hint at a drop.
  final Map<Piece, Color> handHighlights = const {},
  final Widget? boardOverlay,
  final String? error,
  final GlobalKey? boardKey,
  super.key,
}) extends StatefulWidget {
  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

/// The width of the strip along the leading edge of the screen where the iOS back swipe starts
/// (the private `_kBackGestureWidth` of the Cupertino page route), not counting the view padding.
const _kBackGestureWidth = 20.0;

class _BoardWidgetState() extends State<BoardWidget> {
  /// Claims the pointers that touch down beside the board, see [_claimSideMarginPointer].
  final _sideMarginRecognizer = EagerGestureRecognizer();

  bool _isIOS = false;
  ModalRoute<Object?>? _route;
  bool _isTickerEnabled = true;
  TextDirection _textDirection = TextDirection.ltr;

  /// The first step of a piece that can move twice in a turn, while the user chooses the second one.
  ///
  /// The board does not know about it, see the documentation of [Shogiboard].
  NormalMove? _firstStep;

  /// The game data of the controller before the [_firstStep], and the one shown after it.
  GameData? _beforeFirstStep;
  GameData? _afterFirstStep;
  Size _screenSize = Size.zero;
  EdgeInsets _screenPadding = EdgeInsets.zero;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_claimSideMarginPointer);
    // Added before the listener of the board, which then sees the first step if it is kept.
    widget.controller.addListener(_onPositionChange);
  }

  @override
  void didUpdateWidget(BoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onPositionChange);
      _clearFirstStep();
      widget.controller.addListener(_onPositionChange);
    }
  }

  void _clearFirstStep() {
    _firstStep = null;
    _beforeFirstStep = null;
    _afterFirstStep = null;
  }

  /// Keeps the first step if the controller is updated with the same position, which happens when the
  /// screen is rebuilt, and cancels it otherwise.
  void _onPositionChange() {
    final before = _beforeFirstStep;
    final game = widget.controller.game;
    if (before == null || identical(game, _afterFirstStep)) return;
    if (game.rule == before.rule &&
        game.sfen == before.sfen &&
        game.lastMove == before.lastMove &&
        game.playerSide == before.playerSide) {
      _beforeFirstStep = game;
      widget.controller.updatePosition(_afterFirstStep!, animate: false);
    } else {
      _clearFirstStep();
    }
  }

  /// Calls [BoardWidget.onMove] with the complete moves only: a lion, or a piece with some of its
  /// power, can move twice in a turn.
  void _onMove(MoveOrDrop move, {bool? viaDragAndDrop}) {
    final controller = widget.controller;
    if (controller.rule != Rule.chushogi || move is! NormalMove) {
      widget.onMove?.call(move, viaDragAndDrop: viaDragAndDrop);
      return;
    }

    final first = _firstStep;
    if (first != null) {
      final before = _beforeFirstStep!;
      final shown = _afterFirstStep!;
      _clearFirstStep();
      widget.onMove?.call(
        move.to == first.to ? first : NormalMove(from: first.from, midStep: first.to, to: move.to),
        viaDragAndDrop: viaDragAndDrop,
      );
      // The move was not played, for example it has to be confirmed: show the position again.
      WidgetsBinding.instance
        ..addPostFrameCallback((_) {
          if (mounted && widget.controller == controller && identical(controller.game, shown)) {
            controller.updatePosition(before);
          }
        })
        ..ensureVisualUpdate();
      return;
    }

    final game = controller.game;
    // The SFEN has the last captured lion, which is all that is needed of the history.
    final position = parseSfen(Rule.chushogi, game.sfen).getOrNull();
    final dests = position is Chushogi
        ? position.secondLionStepDests(move.from, move.to).squares.toSet()
        : const <Square>{};
    if (dests.isEmpty) {
      widget.onMove?.call(move, viaDragAndDrop: viaDragAndDrop);
      return;
    }

    final pieces = readBoardSfen(Rule.chushogi, game.sfen);
    pieces[move.to] = pieces.remove(move.from)!;
    final after = GameData(
      rule: Rule.chushogi,
      sfen: writeBoardSfen(Rule.chushogi, pieces),
      playerSide: game.playerSide,
      sideToMove: game.sideToMove,
      // A move to the square where the piece is ends the turn after one step.
      validMoves: {
        move.to: {...dests, move.to},
      },
      lastMove: move,
    );
    _firstStep = move;
    _beforeFirstStep = game;
    _afterFirstStep = after;
    controller.updatePosition(after);
    controller.selectSquare(move.to);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    _route = ModalRoute.of(context);
    _isTickerEnabled = TickerMode.valuesOf(context).enabled;
    _textDirection = Directionality.of(context);
    _screenSize = MediaQuery.sizeOf(context);
    _screenPadding = MediaQuery.paddingOf(context);
  }

  @override
  void dispose() {
    // The controller can already be disposed, which removing a listener allows.
    widget.controller.removeListener(_onPositionChange);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_claimSideMarginPointer);
    _sideMarginRecognizer.dispose();
    super.dispose();
  }

  /// Claims a pointer that touches down between the board and the leading edge of the screen, in
  /// the strip where the iOS back swipe starts, like a touch on the board itself (see
  /// [_BoardPointerClaimRecognizer]).
  ///
  /// The board is usually inset from the screen edges by a small margin, where an edge swipe meant
  /// for the board would otherwise pop the screen. These touches miss the board, so they are
  /// caught by a global pointer route, which is called before the gesture arena of the pointer
  /// closes.
  void _claimSideMarginPointer(PointerEvent event) {
    if (event is! PointerDownEvent ||
        !_isIOS ||
        !_isTickerEnabled ||
        !(_route?.isCurrent ?? true) ||
        !widget.controller.interactive ||
        widget.controller.pendingPromotion != null) {
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;

    final boardRect = box.localToGlobal(Offset.zero) & box.size;
    final position = event.position;
    if (position.dy < boardRect.top || position.dy > boardRect.bottom) return;

    final isInSideMargin = switch (_textDirection) {
      TextDirection.ltr =>
        position.dx < boardRect.left && position.dx < _screenPadding.left + _kBackGestureWidth,
      TextDirection.rtl =>
        position.dx > boardRect.right &&
            position.dx > _screenSize.width - _screenPadding.right - _kBackGestureWidth,
    };
    if (isInSideMargin) {
      _sideMarginRecognizer.addPointer(event);
    }
  }

  @override
  Widget build(BuildContext context) {
    final BoardWidget(:controller, :layout, :orientation, :boardOverlay, :error) = widget;
    final BoardLayout(:boardRect) = layout;

    final overlay = boardOverlay ?? (error != null ? _ErrorWidget(errorMessage: error) : null);

    final handSettings = _handSettings(widget.settings);

    final board = SizedBox.fromSize(
      size: layout.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (layout.placement != .none)
            for (final side in Side.values)
              Positioned.fromRect(
                rect: side == orientation ? layout.playerHandRect : layout.opponentHandRect,
                child: _BoardPointerClaim(
                  controller: controller,
                  child: ShogiHand(
                    controller: controller,
                    side: side,
                    orientation: orientation,
                    squareWidth: layout.handSquareWidth,
                    axis: layout.handAxis,
                    settings: handSettings,
                  ),
                ),
              ),
          if (layout.placement != .none)
            for (final MapEntry(key: piece, value: color) in widget.handHighlights.entries)
              Positioned.fromRect(
                rect: layout.handPieceRect(piece.role, isPlayer: piece.side == orientation),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: handHighlightColor(color), width: 3.0),
                      borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                    ),
                  ),
                ),
              ),
          // Drawn over the hands, like the piece that is dragged and the promotion choice.
          //
          // The key keeps the state of the board when a highlight of the hands comes or goes. Without
          // it, the element of the board is taken for that of the highlight, and a second board
          // attaches itself to the controller before the first one is gone.
          Positioned(
            key: const ValueKey('board'),
            left: boardRect.left,
            top: boardRect.top,
            child: _BoardPointerClaim(
              controller: controller,
              child: Shogiboard(
                key: widget.boardKey,
                controller: controller,
                width: layout.boardWidth,
                orientation: orientation,
                onMove: widget.onMove == null ? null : _onMove,
                onTouchedSquare: widget.onTouchedSquare,
                shapes: widget.shapes,
                annotations: widget.annotations,
                settings: widget.settings,
              ),
            ),
          ),
          if (overlay != null)
            Positioned.fromRect(
              rect: boardRect.deflate(16.0),
              child: Center(
                child: OverflowBox(maxHeight: double.infinity, child: overlay),
              ),
            ),
        ],
      ),
    );

    return Theme.of(context).platform == TargetPlatform.android
        ? AndroidBoardGesturesExclusion(
            controller: controller,
            orientation: orientation,
            layout: layout,
            child: board,
          )
        : board;
  }
}

/// A board with its hands that cannot be played on, which shows the [sfen].
class const StaticBoardWidget({
  required final BoardLayout layout,
  required final Side orientation,
  required final String sfen,
  required final ShogiboardSettings settings,
  final MoveOrDrop? lastMove,
  final Set<Shape> shapes = const {},
  final Widget? boardOverlay,
  final void Function(Square)? onTouchedSquare,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: layout.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (layout.placement != .none)
            for (final side in Side.values)
              Positioned.fromRect(
                rect: side == orientation ? layout.playerHandRect : layout.opponentHandRect,
                child: StaticShogiHand(
                  rule: layout.rule,
                  sfen: sfen,
                  side: side,
                  orientation: orientation,
                  squareWidth: layout.handSquareWidth,
                  axis: layout.handAxis,
                  pieceAssets: settings.pieceAssets,
                ),
              ),
          Positioned(
            left: layout.boardRect.left,
            top: layout.boardRect.top,
            child: StaticShogiboard(
              width: layout.boardWidth,
              rule: layout.rule,
              orientation: orientation,
              sfen: sfen,
              lastMove: lastMove,
              shapes: shapes,
              onTouchedSquare: onTouchedSquare,
              settings: StaticShogiboardSettings.fromBoardSettings(settings),
            ),
          ),
          if (boardOverlay != null)
            Positioned.fromRect(
              rect: layout.boardRect.deflate(16.0),
              child: Center(child: boardOverlay),
            ),
        ],
      ),
    );
  }
}

/// Claims the pointers of the board and the hands.
///
/// Shogiground handles raw pointer events and doesn't enter the gesture arena. They are claimed
/// with a [RawGestureDetector], so that they don't trigger a swipe gesture to pop the screen on iOS.
class const _BoardPointerClaim({
  required final ShogiboardController controller,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      gestures: {
        _BoardPointerClaimRecognizer:
            GestureRecognizerFactoryWithHandlers<_BoardPointerClaimRecognizer>(
              _BoardPointerClaimRecognizer.new,
              (recognizer) => recognizer.controller = controller,
            ),
      },
      child: child,
    );
  }
}

/// Claims the pointers that touch an interactive board down, unless the promotion selector is
/// shown: it is drawn inside the board and handles taps with gesture detectors, which must win.
///
/// A board that can't be played on doesn't claim its pointers, so that an edge swipe on it pops
/// the screen.
class _BoardPointerClaimRecognizer() extends EagerGestureRecognizer {
  ShogiboardController? controller;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      controller?.interactive == true &&
      controller?.pendingPromotion == null &&
      super.isPointerAllowed(event);
}

class const _ErrorWidget({required final String errorMessage}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(10.0)),
      ),
      padding: const EdgeInsets.all(10.0),
      child: Text(errorMessage),
    );
  }
}

/// Plays the premove of [ctrl] if it is legal in [position], calling [onMove] via
/// [scheduleMicrotask] to avoid modifying Riverpod providers inside widget lifecycle callbacks.
/// Clears the premove if it is illegal.
void tryExecutePremove(
  ShogiboardController ctrl,
  Position position,
  void Function(MoveOrDrop) onMove,
) {
  final premove = ctrl.premove;
  if (premove == null) return;
  // Whether to promote was chosen when the premove was made.
  ctrl.premove = null;
  if (position.isLegal(premove)) {
    scheduleMicrotask(() => onMove(premove));
  }
}

/// Builds a [GameData] object for the given position, including legal moves and check status.
GameData buildGameData({
  required Position position,
  required PlayerSide playerSide,
  required bool boardHighlights,
  MoveOrDrop? lastMove,
}) {
  final canMove = playerSide != PlayerSide.none;
  return GameData(
    rule: position.rule,
    sfen: position.sfen,
    playerSide: playerSide,
    sideToMove: position.turn,
    validMoves: {
      if (canMove)
        for (final MapEntry(key: from, value: dests) in position.allMoveDests().entries)
          from: dests.squares.toSet(),
    },
    validDrops: {
      if (canMove)
        for (final MapEntry(key: piece, value: dests) in position.allDropDests().entries)
          piece.role: dests.squares.toSet(),
    },
    lastMove: lastMove,
    // Like on lishogi, checks are not highlighted in chushogi and dobutsu.
    checks: boardHighlights && position.rule != Rule.chushogi && position.rule != Rule.dobutsu
        ? position.checks().squares.toSet()
        : const {},
  );
}

/// Lets the user play the side to move of [position], unless the game is over.
PlayerSide playerSideToMove(Position position) => position.isEnd()
    ? PlayerSide.none
    : position.turn == Side.sente
    ? PlayerSide.sente
    : PlayerSide.gote;

extension BoardSettingsRef on WidgetRef {
  /// The settings of the boards of [rule], from the preferences of the user and the theme of the
  /// [context].
  ShogiboardSettings watchBoardSettings(BuildContext context, {Rule rule = Rule.shogi}) =>
      watch(boardPreferencesProvider)
          .toBoardSettings(notation: watch(moveNotationProvider), rule: rule);
}

extension BoardSettingsForPlay on ShogiboardSettings {
  /// On a tablet the board does not touch the sides of the screen, so it stands out from it.
  ShogiboardSettings forPlay(BuildContext context) {
    final isTablet = isTabletOrLarger(context);
    return copyWith(
      borderRadius: isTablet ? Styles.boardBorderRadius : BorderRadius.zero,
      boxShadow: isTablet ? boardShadows : const <BoxShadow>[],
    );
  }
}

/// [settings] with highlights that can be seen on the background of the screen.
///
/// The colors of the board theme are dark and made for the board. They would all but disappear
/// behind the hands on a dark screen.
ShogiboardSettings _handSettings(ShogiboardSettings settings) {
  final colorScheme = settings.colorScheme;
  final selected = colorScheme.selected;
  return settings.copyWith(
    colorScheme: colorScheme.copyWith(
      selected: HighlightDetails(
        solidColor: selected.solidColor == null ? null : handHighlightColor(selected.solidColor!),
        image: selected.image,
      ),
      validPremoves: handHighlightColor(colorScheme.validPremoves),
    ),
  );
}

/// [color], made for the board, as it is shown around or behind a piece in hand.
Color handHighlightColor(Color color) =>
    HSLColor.fromColor(color).withLightness(0.45).withAlpha(0.7).toColor();
