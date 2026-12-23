import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// A board preview with a description.
class SmallBoardPreview extends ConsumerWidget {
  const new({
    required this.orientation,
    required this.sfen,
    required this.description,
    this.padding,
    this.lastMove,
    this.onTap,
  }) : _showLoadingPlaceholder = false;

  const new loading({this.padding})
    : orientation = Side.sente,
      sfen = kEmptySfen,
      lastMove = null,
      description = const SizedBox.shrink(),
      onTap = null,
      _showLoadingPlaceholder = true;

  /// Side by which the board is oriented.
  final Side orientation;

  /// SFEN string describing the position of the board.
  final String sfen;

  /// Last move played, used to highlight corresponding squares.
  final MoveOrDrop? lastMove;

  final Widget description;

  final GestureTapCallback? onTap;

  final EdgeInsetsGeometry? padding;

  final bool _showLoadingPlaceholder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boardPrefs = ref.watch(boardPreferencesProvider);

    final hasHands = readHandsSfen(Rule.shogi, sfen).nonEmpty;

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final boardWidth =
            constraints.biggest.shortestSide - (constraints.biggest.shortestSide / 1.518);
        final boardHeight = boardWidth / kSquareAspectRatio;
        final handHeight = boardHeight / 8;
        return Padding(
          padding:
              padding ??
              Styles.horizontalBodyPadding.add(const EdgeInsets.symmetric(vertical: 8.0)),
          child: SizedBox(
            height: boardHeight,
            child: Row(
              children: [
                if (_showLoadingPlaceholder)
                  Container(
                    width: boardWidth,
                    height: boardHeight,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      borderRadius: Styles.boardBorderRadius,
                    ),
                  )
                else
                  StaticShogiboard(
                    width: boardWidth,
                    sfen: sfen,
                    orientation: orientation,
                    lastMove: lastMove,
                    settings: StaticShogiboardSettings(
                      pieceAssets: boardPrefs.pieceSet.assets,
                      colorScheme: boardPrefs.boardTheme.colors,
                      brightness: boardPrefs.effectiveBrightness(Theme.of(context).brightness),
                      contrast: boardPrefs.contrast,
                      hue: boardPrefs.hue,
                      enableCoordinates: false,
                      borderRadius: Styles.boardBorderRadius,
                      boxShadow: boardShadows,
                      animationDuration: const Duration(milliseconds: 150),
                    ),
                  ),
                const SizedBox(width: 10.0),
                if (_showLoadingPlaceholder)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 16.0,
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                borderRadius: Styles.boardBorderRadius,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Container(
                              height: 16.0,
                              width: MediaQuery.widthOf(context) / 3,
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                borderRadius: Styles.boardBorderRadius,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: 44.0,
                          width: 44.0,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            borderRadius: Styles.boardBorderRadius,
                          ),
                        ),
                        Container(
                          height: 16.0,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            borderRadius: Styles.boardBorderRadius,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hasHands)
                          ThumbnailHand(
                            sfen: sfen,
                            side: orientation.opposite,
                            orientation: orientation,
                            height: handHeight,
                          ),
                        Expanded(child: description),
                        if (hasHands)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ThumbnailHand(
                              sfen: sfen,
                              side: orientation,
                              orientation: orientation,
                              height: handHeight,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    return onTap != null ? InkWell(onTap: onTap, child: content) : content;
  }
}

/// Reads a SFEN from the clipboard, validates it, and sets it on [controller].
///
/// Shows a snackbar if the clipboard content is not a valid SFEN.
Future<void> pasteSfenFromClipboard(BuildContext context, TextEditingController controller) async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  final text = data?.text?.trim();
  if (text == null) return;
  if (tryPositionFromSfen(text, strict: true) != null) {
    controller.text = text;
  } else if (context.mounted) {
    showSnackBar(context, context.l10n.invalidSfen, type: SnackBarType.error);
  }
}
