import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// A small board with the pieces in hand, to preview a position.
///
/// A shogi board is big and hard to read when it is small: use it where the position is what matters,
/// not for each item of a list.
class const BoardThumbnail({
  /// The width of the board and of what is on its sides.
  required final double width,

  /// Side by which the board is oriented.
  required final Side orientation,

  /// SFEN string describing the position of the board.
  required final String sfen,

  /// The variant of the position.
  final Rule rule = Rule.shogi,

  /// Where the pieces in hand are, seen from the [orientation]: those of the opponent are above the
  /// board or at its top left, those of the player below it or at its bottom right.
  final HandsPlacement handsPlacement = .aboveAndBelow,

  /// Last move played, used to highlight corresponding squares.
  final MoveOrDrop? lastMove,

  /// Show a header above the board. Typically a [Text] widget.
  final Widget? header,

  /// Show a footer below the board. Typically a [Text] widget.
  final Widget? footer,
  final GestureTapCallback? onTap,

  /// Animate changes to the board by the specified duration.
  final Duration animationDuration = const Duration(milliseconds: 200),

  /// The colors of the board, by default those chosen by the user.
  final ShogiboardColorScheme? colorScheme,
  super.key,
}) extends ConsumerStatefulWidget {
  /// The sizes of a thumbnail, without header and footer.
  static BoardLayout layoutFor(
    double width, {
    HandsPlacement handsPlacement = .aboveAndBelow,
    Rule rule = Rule.shogi,
  }) => BoardLayout.fit(
    rule: rule,
    maxWidth: width,
    maxHeight: double.infinity,
    placement: handsPlacement,
  );

  @override
  ConsumerState<BoardThumbnail> createState() => _BoardThumbnailState();
}

class _BoardThumbnailState() extends ConsumerState<BoardThumbnail> {
  double scale = 1.0;

  void _onTapDown() {
    setState(() => scale = 0.98);
  }

  void _onTapCancel() {
    setState(() => scale = 1.00);
  }

  @override
  Widget build(BuildContext context) {
    final boardPrefs = ref.watch(boardPreferencesProvider);
    final BoardThumbnail(:sfen, :rule, :orientation, :onTap, :header, :footer) = widget;
    final layout = BoardThumbnail.layoutFor(
      widget.width,
      handsPlacement: widget.handsPlacement,
      rule: rule,
    );
    final pieceAssets = boardPrefs.pieceSetFor(rule).assets;
    final BoardLayout(:size, :boardRect) = layout;

    final board = SizedBox.fromSize(
      size: size,
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: boardRect,
            child: StaticShogiboard(
              width: layout.boardWidth,
              rule: rule,
              sfen: sfen,
              orientation: orientation,
              lastMove: widget.lastMove,
              settings: StaticShogiboardSettings(
                enableCoordinates: false,
                borderRadius: Styles.boardBorderRadius,
                boxShadow: boardShadows,
                pieceAssets: pieceAssets,
                colorScheme: widget.colorScheme ?? boardPrefs.boardTheme.colors,
                animationDuration: widget.animationDuration,
              ),
            ),
          ),
          if (layout.placement != .none)
            for (final side in Side.values)
              // The counts are next to the pieces, so a hand can take the whole side of the board. It
              // is only scaled down if this is not enough.
              Positioned.fromRect(
                rect: switch ((layout.placement, side == orientation)) {
                  (.beside, false) => Rect.fromLTRB(0, 0, layout.handSize.width, size.height),
                  (.beside, true) => Rect.fromLTRB(
                    size.width - layout.handSize.width,
                    0,
                    size.width,
                    size.height,
                  ),
                  (_, false) => Rect.fromLTRB(0, 0, size.width, layout.handSize.height),
                  (_, true) => Rect.fromLTRB(
                    0,
                    size.height - layout.handSize.height,
                    size.width,
                    size.height,
                  ),
                },
                child: Align(
                  alignment: side == orientation ? .bottomRight : .topLeft,
                  child: StaticShogiHand(
                    rule: rule,
                    sfen: sfen,
                    side: side,
                    orientation: orientation,
                    squareWidth: layout.handSquareWidth,
                    axis: layout.handAxis,
                    compact: true,
                    pieceAssets: pieceAssets,
                  ),
                ),
              ),
        ],
      ),
    );

    final maybeTappableBoard = onTap != null
        ? Theme.of(context).platform != TargetPlatform.iOS
              ? TapRipple(
                  foreground: true,
                  borderRadius: Styles.boardBorderRadius,
                  onTap: onTap,
                  child: board,
                )
              : GestureDetector(
                  onTap: onTap,
                  onTapDown: (_) => _onTapDown(),
                  onTapCancel: _onTapCancel,
                  onTapUp: (_) => _onTapCancel(),
                  child: AnimatedScale(
                    scale: scale,
                    duration: const Duration(milliseconds: 100),
                    child: board,
                  ),
                )
        : board;

    return header != null || footer != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [?header, maybeTappableBoard, ?footer],
          )
        : maybeTappableBoard;
  }
}
