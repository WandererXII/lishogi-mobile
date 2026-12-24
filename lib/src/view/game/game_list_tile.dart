import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/game_common_widgets.dart';
import 'package:lichess_mobile/src/view/game/game_export.dart';
import 'package:lichess_mobile/src/view/game/status_l10n.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

DateFormat get _dateFormatter => DateFormat.yMMMd();

/// A list tile for a game in a game list.
class const GameListTile({
  required final LightExportedGameWithPov item,
  final EdgeInsetsGeometry? padding,
  final Future<void> Function(BuildContext context)? onPressedBookmark,

  /// Whether to show only the time of day the game started instead of its date, in a list grouped
  /// by day.
  final bool timeOnly = false,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:game, pov: youAre) = item;
    final me = youAre == Side.sente ? game.sente : game.gote;
    final opponent = youAre == Side.sente ? game.gote : game.sente;

    // An imported game is not tied to a lishogi account: the point of view is arbitrary, so show
    // both players and no result.
    final title = game.isImported
        ? Text(
            context.l10n.xVsY(game.sente.fullName(context.l10n), game.gote.fullName(context.l10n)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        : UserFullNameWidget.player(
            user: opponent.user,
            name: opponent.displayName(context.l10n),
            aiLevel: opponent.aiLevel,
            rating: opponent.rating,
            provisional: opponent.provisional,
          );

    // Like the website, show when the game started.
    final date = timeOnly
        ? formatTimeOfDay(context, game.createdAt)
        : relativeDate(context.l10n, game.createdAt, shortDate: false);

    final ratingDiff = me.ratingDiff;

    final isTournament = game.tournamentId != null;

    final isAborted = game.status == GameStatus.aborted || game.status == GameStatus.noStart;
    final resultColor = isAborted
        ? LichessColors.grey
        : game.winner == null
        ? textShade(context, Styles.subtitleOpacity)
        : game.winner == youAre
        ? context.lichessColors.green
        : context.lichessColors.red;

    // The rating change when there is one, else a symbol of the result.
    final result = ratingDiff != null && !isAborted
        ? ratingDiff > 0
              ? '+$ratingDiff'
              : ratingDiff == 0
              ? '±0'
              : '$ratingDiff'
        : isAborted
        ? '✕'
        : game.winner == null
        ? '½'
        : game.winner == youAre
        ? '▲'
        : '▼';

    return ListTile(
      onTap: () => openGameScreen(
        context,
        game: item.game,
        orientation: item.pov,
        loadingSfen: game.lastSfen,
        loadingLastMove: game.lastMove,
        lastMoveAt: game.lastMoveAt,
      ),
      onLongPress: () {
        showAdaptiveBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          builder: (context) =>
              GameContextMenu(game: game, mySide: youAre, onPressedBookmark: onPressedBookmark),
        );
      },
      leading: Icon(
        game.isImported
            ? Icons.cloud_upload_outlined
            : isTournament
            ? LichessIcons.trophy
            : game.perf.icon,
        color: perfIconColor(context),
      ),
      title: title,
      subtitle: Text.rich(
        TextSpan(
          children: [
            // The leading icon shows the tournament, so show the speed next to the date.
            if (isTournament) ...[
              WidgetSpan(
                alignment: .middle,
                child: Icon(
                  game.perf.icon,
                  size: 14,
                  color: textShade(context, Styles.subtitleOpacity),
                ),
              ),
              const TextSpan(text: ' '),
            ],
            TextSpan(text: date),
          ],
        ),
      ),
      trailing: game.isImported && me.analysis == null
          ? null
          : Row(
              mainAxisSize: .min,
              spacing: 8.0,
              children: [
                if (me.analysis != null)
                  Icon(CupertinoIcons.chart_bar_alt_fill, color: textShade(context, 0.3)),
                if (!game.isImported)
                  Text(
                    result,
                    style: TextStyle(color: resultColor, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
    );
  }
}

class const GameContextMenu({
  required final LightExportedGame game,
  required final Side mySide,
  required final Future<void> Function(BuildContext context)? onPressedBookmark,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orientation = mySide;

    final isLoggedIn = ref.watch(isLoggedInProvider);

    return BottomSheetScrollableContainer(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0)
              .add(const EdgeInsets.only(bottom: 4.0)),
          child: Text(
            context.l10n.xVsY(game.sente.fullName(context.l10n), game.gote.fullName(context.l10n)),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.5),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    if (game.lastSfen != null)
                      BoardThumbnail(
                        width: constraints.maxWidth * 0.46,
                        handsPlacement: .beside,
                        sfen: game.lastSfen!,
                        orientation: mySide,
                        lastMove: game.lastMove,
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${game.clockDisplay(context.l10n)} • ${game.rated ? context.l10n.rated : context.l10n.casual}',
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  '${_dateFormatter.format(game.createdAt)} ${formatTimeOfDay(context, game.createdAt)}',
                                  style: TextStyle(
                                    color: textShade(context, Styles.subtitleOpacity),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            if (game.tournamentId != null)
                              Row(
                                children: [
                                  Icon(
                                    LichessIcons.trophy,
                                    size: 13,
                                    color: textShade(context, Styles.subtitleOpacity),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      context.l10n.tournament,
                                      maxLines: 2,
                                      overflow: .ellipsis,
                                      style: TextStyle(
                                        color: textShade(context, Styles.subtitleOpacity),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            if (game.lastSfen != null)
                              Text(
                                gameStatusL10n(
                                  context,
                                  status: game.status,
                                  lastPosition: positionFromSfen(
                                    game.lastSfen!,
                                    rule: game.variant.rule,
                                  ),
                                  winner: game.winner,
                                ),
                                style: TextStyle(
                                  color: game.winner == null
                                      ? textShade(context, Styles.subtitleOpacity)
                                      : game.winner == mySide
                                      ? context.lichessColors.green
                                      : context.lichessColors.red,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        ListSection(
          children: [
            BottomSheetContextMenuAction(
              icon: Icons.biotech,
              onPressed: game.variant.isReadSupported
                  ? () {
                      Navigator.of(context).push(
                        AnalysisScreen.buildRoute(
                          AnalysisOptions.archivedGame(orientation: orientation, gameId: game.id),
                        ),
                      );
                    }
                  : () {
                      showSnackBar(
                        context,
                        context.l10n.mobileVariantNotSupported,
                        type: SnackBarType.info,
                      );
                    },
              child: Text(context.l10n.analysis),
            ),
            if (game.tournamentId != null)
              BottomSheetContextMenuAction(
                icon: LichessIcons.trophy,
                onPressed: () {
                  Navigator.of(context).push(TournamentScreen.buildRoute(game.tournamentId!));
                },
                child: Text(context.l10n.viewTournament),
              ),
            if (isLoggedIn && onPressedBookmark != null)
              BottomSheetContextMenuAction(
                onPressed: () => onPressedBookmark?.call(context),
                icon: game.isBookmarked
                    ? Icons.bookmark_remove_outlined
                    : Icons.bookmark_add_outlined,
                closeOnPressed: true,
                child: Text(
                  game.isBookmarked
                      ? context.l10n.mobileRemoveBookmark
                      : context.l10n.bookmarkThisGame,
                ),
              ),
            if (!isTabletOrLarger(context)) ...[
              BottomSheetContextMenuAction(
                onPressed: () {
                  launchShareDialog(
                    context,
                    ShareParams(uri: lichessGameUri(game.id, orientation: orientation)),
                  );
                },
                icon: Theme.of(context).platform == TargetPlatform.iOS
                    ? Icons.ios_share
                    : Icons.share,
                child: Text(context.l10n.mobileShareGameURL),
              ),
              BottomSheetContextMenuAction(
                icon: Icons.gif,
                child: Text(context.l10n.mobileGameAsGIF),
                onPressed: () =>
                    shareGameGif(context, ref, gameId: game.id, orientation: orientation),
              ),
              BottomSheetContextMenuAction(
                icon: Icons.text_snippet,
                child: Text('KIF: ${context.l10n.mobileDownloadAnnotated}'),
                onPressed: () => shareGameKif(context, ref, gameId: game.id, annotated: true),
              ),
              BottomSheetContextMenuAction(
                icon: Icons.text_snippet,
                child: Text('KIF: ${context.l10n.mobileDownloadRaw}'),
                onPressed: () => shareGameKif(context, ref, gameId: game.id),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
