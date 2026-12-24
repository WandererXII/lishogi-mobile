import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// Says what to do in a puzzle and how the last move was, in the middle of its space.
///
/// The text shrinks rather than overflow.
class const PuzzleFeedbackWidget({
  required final Puzzle puzzle,
  required final PuzzleState state,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.lichessColors;
    final (:icon, :title, :subtitle) = switch (state) {
      PuzzleState(mode: .view, :final result, :final isQueueEmpty) => (
        icon: result == .win ? (Icons.check, colors.green) : null,
        title: result == .win ? l10n.puzzlePuzzleSuccess : l10n.puzzlePuzzleComplete,
        subtitle: isQueueEmpty
            ? l10n.mobileGoOnlineForPuzzles
            : '${l10n.puzzleRatingX(puzzle.puzzle.rating.toString())}. '
                  '${l10n.puzzlePlayedXTimes(puzzle.puzzle.plays).localizeNumbers()}.',
      ),
      PuzzleState(feedback: .bad) => (
        icon: (Icons.close, colors.red),
        title: l10n.puzzleNotTheMove,
        subtitle: l10n.puzzleTrySomethingElse,
      ),
      PuzzleState(feedback: .good) => (
        icon: (Icons.check, colors.green),
        title: l10n.puzzleBestMove,
        subtitle: l10n.puzzleKeepGoing,
      ),
      _ => (
        icon: null,
        title: l10n.yourTurn,
        subtitle: l10n.puzzleFindTheBestMoveForX(l10n.sideName(state.pov)),
      ),
    };
    final textTheme = TextTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: .scaleDown,
        child: SizedBox(
          width: constraints.maxWidth,
          child: Column(
            mainAxisSize: .min,
            children: [
              Row(
                mainAxisAlignment: .center,
                spacing: 6.0,
                children: [
                  if (icon case (final data, final color)) Icon(data, size: 24.0, color: color),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: textTheme.titleMedium?.copyWith(fontWeight: .bold),
                    ),
                  ),
                ],
              ),
              Text(
                subtitle,
                textAlign: .center,
                maxLines: 2,
                overflow: .ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: textShade(context, Styles.subtitleOpacity),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The king of the [side] that plays, on a square of the board.
class const SideToPlayPiece({required final Side side}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boardPrefs = ref.watch(boardPreferencesProvider);
    // Gote's pieces are drawn upside down, but here the king is that of the user.
    final asset = boardPrefs.pieceSet.assets.assetFor(
      Piece(side: side, role: Role.king),
      facingUp: true,
    );
    const height = 48.0;

    return Container(
      width: height * kSquareAspectRatio,
      height: height,
      padding: const EdgeInsets.all(2.0),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(4.0)),
        color: boardPrefs.boardTheme.colors.board,
      ),
      child: Image.asset(asset.assetName, bundle: asset.bundle, package: asset.package),
    );
  }
}

class const FeedbackTile({
  final Widget? leading,
  required final Widget title,
  final Widget? subtitle,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final defaultFontSize = DefaultTextStyle.of(context).style.fontSize;

    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 16.0)],
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: defaultFontSize != null ? defaultFontSize * 1.2 : null,
                  fontWeight: FontWeight.bold,
                ),
                child: title,
              ),
              ?subtitle,
            ],
          ),
        ),
      ],
    );
  }
}
