import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// A board thumbnail widget
class BoardThumbnail extends ConsumerStatefulWidget {
  const new({
    required this.width,
    required this.orientation,
    required this.sfen,
    this.showHands = true,
    this.showEvaluationGauge = false,
    this.senteWinningChances,
    this.header,
    this.footer,
    this.lastMove,
    this.onTap,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  const new loading({
    required this.width,
    this.header,
    this.footer,
    this.showHands = true,
    this.showEvaluationGauge = false,
  }) : senteWinningChances = null,
       orientation = Side.sente,
       sfen = kEmptySfen,
       lastMove = null,
       animationDuration = const Duration(milliseconds: 200),
       onTap = null;

  /// Width of the board.
  final double width;

  /// Side by which the board is oriented.
  final Side orientation;

  /// SFEN string describing the position of the board.
  final String sfen;

  /// Whether the pieces in hand are shown above and below the board.
  final bool showHands;

  /// Whether the evaluation gauge should be shown.
  final bool showEvaluationGauge;

  /// Winning chances from the sente pov for the given sfen.
  final double? senteWinningChances;

  /// Last move played, used to highlight corresponding squares.
  final MoveOrDrop? lastMove;

  /// Show a header above the board. Typically a [Text] widget.
  final Widget? header;

  /// Show a footer above the board. Typically a [Text] widget.
  final Widget? footer;

  final GestureTapCallback? onTap;

  /// Animate changes to the board by the specified duration.
  final Duration animationDuration;

  /// The height of the thumbnail of a board of standard shogi, without header and footer.
  static double heightFor(double width, {bool showHands = true}) =>
      width / kSquareAspectRatio + (showHands ? 2 * _handHeight(width) : 0);

  /// The height of a line of pieces in hand, slightly bigger than on the board to stay readable.
  static double _handHeight(double width) =>
      (width / dimensions(Rule.shogi).files / kSquareAspectRatio * 1.15).clamp(12.0, 30.0) +
      2 * _kHandMargin;

  @override
  _BoardThumbnailState createState() => _BoardThumbnailState();
}

const _kHandMargin = 1.0;

class _BoardThumbnailState() extends ConsumerState<BoardThumbnail> {
  double scale = 1.0;

  void _onTapDown() {
    if (widget.onTap == null) return;
    setState(() => scale = 0.98);
  }

  void _onTapCancel() {
    if (widget.onTap == null) return;
    setState(() => scale = 1.00);
  }

  @override
  Widget build(BuildContext context) {
    final boardPrefs = ref.watch(boardPreferencesProvider);

    final borderRadius = widget.showEvaluationGauge
        ? Styles.boardBorderRadius.copyWith(topRight: Radius.zero, bottomRight: Radius.zero)
        : Styles.boardBorderRadius;

    final boardHeight = BoardThumbnail.heightFor(widget.width, showHands: false);

    final board = StaticShogiboard(
      width: widget.width,
      sfen: widget.sfen,
      orientation: widget.orientation,
      lastMove: widget.lastMove,
      settings: StaticShogiboardSettings(
        enableCoordinates: false,
        borderRadius: borderRadius,
        boxShadow: (widget.showEvaluationGauge) ? [] : boardShadows,
        pieceAssets: boardPrefs.pieceSet.assets,
        colorScheme: boardPrefs.boardTheme.colors,
        animationDuration: widget.animationDuration,
        hue: boardPrefs.hue,
        contrast: boardPrefs.contrast,
        brightness: boardPrefs.effectiveBrightness(Theme.of(context).brightness),
      ),
    );

    final boardWithMaybeEvalBar = widget.showEvaluationGauge
        ? DecoratedBox(
            decoration: BoxDecoration(boxShadow: boardShadows),
            child: Row(
              children: [
                board,
                Expanded(
                  child: (widget.senteWinningChances != null)
                      ? _BoardThumbnailEvalGauge(
                          height: boardHeight,
                          senteWinningChances: widget.senteWinningChances!,
                          orientation: widget.orientation,
                        )
                      : Container(
                          height: boardHeight,
                          decoration: BoxDecoration(
                            borderRadius: Styles.boardBorderRadius.copyWith(
                              topLeft: Radius.zero,
                              bottomLeft: Radius.zero,
                            ),
                            color: ColorScheme.of(context).outlineVariant.withValues(alpha: 0.7),
                          ),
                        ),
                ),
              ],
            ),
          )
        : board;

    final boardWithHands = widget.showHands
        ? SizedBox(
            // The hands are as wide as the board, even where the width is not bounded. The
            // evaluation gauge takes the space left by the board in the parent.
            width: widget.showEvaluationGauge ? null : widget.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                ThumbnailHand(
                  sfen: widget.sfen,
                  side: widget.orientation.opposite,
                  orientation: widget.orientation,
                  height: BoardThumbnail._handHeight(widget.width),
                ),
                boardWithMaybeEvalBar,
                ThumbnailHand(
                  sfen: widget.sfen,
                  side: widget.orientation,
                  orientation: widget.orientation,
                  height: BoardThumbnail._handHeight(widget.width),
                ),
              ],
            ),
          )
        : boardWithMaybeEvalBar;

    final maybeTappableBoard = widget.onTap != null
        ? GestureDetector(
            onTap: widget.onTap,
            onTapDown: (_) => _onTapDown(),
            onTapCancel: _onTapCancel,
            onTapUp: (_) => _onTapCancel(),
            child: AnimatedScale(
              scale: scale,
              duration: const Duration(milliseconds: 100),
              child: boardWithHands,
            ),
          )
        : boardWithHands;

    return widget.header != null || widget.footer != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.header != null) widget.header!,
              maybeTappableBoard,
              if (widget.footer != null) widget.footer!,
            ],
          )
        : maybeTappableBoard;
  }
}

/// A line with the pieces that one side has in hand, next to a small static board.
class const ThumbnailHand({
  required final String sfen,
  required final Side side,
  required final Side orientation,
  required final double height,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(vertical: _kHandMargin),
      // As on the big boards: the hand of the opponent on the left, that of the player on the right.
      alignment: side == orientation ? Alignment.centerRight : Alignment.centerLeft,
      child: StaticShogiHand(
        sfen: sfen,
        side: side,
        orientation: orientation,
        squareWidth: (height - 2 * _kHandMargin) * kSquareAspectRatio,
        compact: true,
        pieceAssets: ref.watch(boardPreferencesProvider.select((p) => p.pieceSet)).assets,
      ),
    );
  }
}

class const _BoardThumbnailEvalGauge({
  required final double height,
  required final double senteWinningChances,
  required final Side orientation,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final senteBarHeight = height * (senteWinningChances + 1) / 2;

    final children = [
      Container(height: height - senteBarHeight, color: EngineGauge.goteColor(context)),
      Container(height: senteBarHeight, color: EngineGauge.senteColor(context)),
    ];
    return Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(
          borderRadius: Styles.boardBorderRadius.copyWith(
            topLeft: Radius.zero,
            bottomLeft: Radius.zero,
          ),
          child: Column(
            children: orientation == Side.sente ? children : children.reversed.toList(),
          ),
        ),
        Container(height: height / 100, color: darken(Colors.red)),
      ],
    );
  }
}
