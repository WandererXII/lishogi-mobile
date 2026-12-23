import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

class const PuzzleFeedbackWidget({
  required final Puzzle puzzle,
  required final PuzzleState state,

  /// Called when the user says whether they liked the puzzle, null if they cannot.
  final void Function(bool isUp)? onVote,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (state.mode) {
      case PuzzleMode.view:
        final puzzleRating = context.l10n.puzzleRatingX(puzzle.puzzle.rating.toString());
        final playedXTimes = context.l10n.puzzlePlayedXTimes(puzzle.puzzle.plays).localizeNumbers();
        return FeedbackTile(
          leading: state.result == PuzzleResult.win
              ? Icon(Icons.check, size: 36, color: context.lichessColors.green)
              : null,
          title: Text(
            state.result == PuzzleResult.win
                ? context.l10n.puzzlePuzzleSuccess
                : context.l10n.puzzlePuzzleComplete,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '$puzzleRating. $playedXTimes.',
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          trailing: onVote == null
              ? null
              : Row(
                  mainAxisSize: .min,
                  children: [
                    for (final (isUp, icon, selectedIcon, label) in [
                      (
                        true,
                        Icons.thumb_up_outlined,
                        Icons.thumb_up,
                        context.l10n.mobilePuzzleUpVote,
                      ),
                      (
                        false,
                        Icons.thumb_down_outlined,
                        Icons.thumb_down,
                        context.l10n.mobilePuzzleDownVote,
                      ),
                    ])
                      SemanticIconButton(
                        icon: Icon(state.vote == isUp ? selectedIcon : icon),
                        color: state.vote == isUp ? ColorScheme.of(context).primary : null,
                        semanticsLabel: label,
                        onPressed: () => onVote!(isUp),
                      ),
                  ],
                ),
        );
      case PuzzleMode.load:
      case PuzzleMode.play:
        if (state.feedback == PuzzleFeedback.bad) {
          return FeedbackTile(
            leading: Icon(Icons.close, size: 36, color: context.lichessColors.red),
            title: Text(context.l10n.puzzleNotTheMove, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              context.l10n.puzzleTrySomethingElse,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          );
        } else if (state.feedback == PuzzleFeedback.good) {
          return FeedbackTile(
            leading: Icon(Icons.check, size: 36, color: context.lichessColors.green),
            title: Text(context.l10n.puzzleBestMove),
            subtitle: Text(context.l10n.puzzleKeepGoing),
          );
        } else {
          return FeedbackTile(
            leading: SideToPlayPiece(side: state.pov),
            title: Text(context.l10n.yourTurn, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              context.l10n.puzzleFindTheBestMoveForX(context.l10n.sideName(state.pov)),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          );
        }
    }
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

    return ColorAdjustFilter(
      brightness: boardPrefs.effectiveBrightness(Theme.of(context).brightness),
      hue: boardPrefs.hue,
      child: Container(
        width: height * kSquareAspectRatio,
        height: height,
        padding: const EdgeInsets.all(2.0),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(4.0)),
          color: boardPrefs.boardTheme.colors.board,
        ),
        child: Image.asset(asset.assetName, bundle: asset.bundle, package: asset.package),
      ),
    );
  }
}

class const FeedbackTile({
  final Widget? leading,
  required final Widget title,
  final Widget? subtitle,
  final Widget? trailing,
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
        ?trailing,
      ],
    );
  }
}
