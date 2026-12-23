import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_player.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/duration.dart';
import 'package:material_ui/material_ui.dart';

/// The widgets of the players named in the [tags] of the chapter of a study.
({TagsPlayerWidget? sente, TagsPlayerWidget? gote}) playerWidgetsFromTags({
  required IMap<String, String> tags,
  required Side sideToMove,
  required Duration? senteClock,
  required Duration? goteClock,
}) {
  final sentePlayer = AnalysisPlayer.fromTags(tags, .sente);
  final gotePlayer = AnalysisPlayer.fromTags(tags, .gote);
  final result = AnalysisGameResult.fromTag(tags.get('Result'));

  return (
    sente: sentePlayer != null
        ? TagsPlayerWidget(
            player: sentePlayer,
            result: result,
            isSideToMove: sideToMove == .sente,
            clock: senteClock,
          )
        : null,
    gote: gotePlayer != null
        ? TagsPlayerWidget(
            player: gotePlayer,
            result: result,
            isSideToMove: sideToMove == .gote,
            clock: goteClock,
          )
        : null,
  );
}

/// The player of a chapter, read from its tags.
class const TagsPlayerWidget({
  required final AnalysisPlayer player,
  required final bool isSideToMove,
  required final AnalysisGameResult? result,
  final Duration? clock,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnalysisPlayerWidget(
      side: player.side,
      result: result,
      clock: clock,
      isSideToMove: isSideToMove,
      playerNameWidget: AnalysisPlayerName(player: player),
    );
  }
}

/// The title, name and rating of a [player] who may not have an account.
class const AnalysisPlayerName({required final AnalysisPlayer player, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (player.title != null) ...[
          Text(
            player.title!,
            style: TextStyle(
              color: (player.title == 'BOT')
                  ? context.lichessColors.fancy
                  : context.lichessColors.brag,
              fontWeight: .bold,
            ),
          ),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Only the name shrinks, with an ellipsis, when the header is too narrow.
              Flexible(
                child: Text(
                  player.name,
                  style: const TextStyle(fontWeight: .bold),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
              ),
              if (player.rating != null) ...[
                const SizedBox(width: 5),
                Text(
                  player.rating.toString(),
                  style: TextStyle(fontWeight: FontWeight.w400, color: textShade(context, 0.8)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The name, result and clock of a player next to the board of an analysis.
///
/// The clock is at the end of the name if there is room, otherwise it is below it.
class const AnalysisPlayerWidget({
  required final Widget playerNameWidget,
  required final AnalysisGameResult? result,
  required final Side side,
  required final bool isSideToMove,
  required final Duration? clock,
}) extends StatelessWidget {
  /// The width from which the clock is next to the name.
  static const _kInlineClockWidth = 260.0;

  @override
  Widget build(BuildContext context) {
    final resultString = result?.resultToString(side);
    final colorScheme = ColorScheme.of(context);
    final name = Row(
      children: [
        if (resultString != null) ...[
          Text(
            resultString,
            style: TextStyle(
              fontWeight: .bold,
              color: switch (resultString) {
                '1' => context.lichessColors.green,
                '0' => context.lichessColors.red,
                _ => null,
              },
            ),
          ),
          const SizedBox(width: 8.0),
        ],
        Flexible(child: playerNameWidget),
      ],
    );
    final clockWidget = clock != null
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            decoration: BoxDecoration(
              color: isSideToMove ? colorScheme.secondaryContainer : null,
              borderRadius: Styles.boardBorderRadius,
            ),
            child: Text(
              clock!.toHoursMinutesSeconds(showTenths: clock! < const Duration(minutes: 1)),
              maxLines: 1,
              style: TextStyle(
                color: isSideToMove ? colorScheme.onSecondaryContainer : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          )
        : null;

    return LayoutBuilder(
      builder: (context, constraints) =>
          clockWidget != null && constraints.maxWidth < _kInlineClockWidth
          ? FittedBox(
              fit: .scaleDown,
              alignment: .centerLeft,
              child: SizedBox(
                width: constraints.maxWidth,
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .start,
                  children: [name, clockWidget],
                ),
              ),
            )
          : Row(
              children: [
                Expanded(child: name),
                ?clockWidget,
              ],
            ),
    );
  }
}
