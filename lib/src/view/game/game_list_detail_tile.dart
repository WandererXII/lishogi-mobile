import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/game/game_common_widgets.dart';
import 'package:lichess_mobile/src/view/game/game_list_tile.dart';
import 'package:lichess_mobile/src/view/game/status_l10n.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

/// A list tile that shows more detailed game info than [GameListTile].
class const GameListDetailTile({
  required final LightExportedGameWithPov item,
  final Future<void> Function(BuildContext context)? onPressedBookmark,

  /// Whether to show only the time of day the game started instead of its date, in a list grouped
  /// by day.
  final bool timeOnly = false,
}) extends ConsumerWidget {
  Side get mySide => item.pov;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:game, pov: youAre) = item;
    final me = youAre == Side.sente ? game.sente : game.gote;
    final opponent = youAre == Side.sente ? game.gote : game.sente;
    final isTablet = isTabletOrLarger(context);

    final titleFontSize = isTablet ? 24.0 : 16.0;
    final subtitleFontSize = isTablet ? 18.0 : 12.0;

    final moveList = game.moves?.split(' ');

    final dateStyle = TextStyle(
      color: textShade(context, 0.5),
      fontSize: subtitleFontSize,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1,
    );

    final scaledTitleFontSize = MediaQuery.textScalerOf(context).scale(titleFontSize);

    return InkWell(
      onLongPress: () {
        showAdaptiveBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          builder: (context) =>
              GameContextMenu(game: game, mySide: mySide, onPressedBookmark: onPressedBookmark),
        );
      },
      onTap: () => openGameScreen(
        context,
        game: item.game,
        orientation: item.pov,
        loadingLastMove: game.lastMove,
        lastMoveAt: game.lastMoveAt,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardSize = constraints.maxWidth / 3;
            return Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (game.lastSfen != null)
                  BoardThumbnail(
                    width: boardSize,
                    sfen: game.lastSfen!,
                    orientation: mySide,
                    lastMove: game.lastMove,
                  ),
                Expanded(
                  // As high as the board, or higher if the text needs it (e.g. in a narrow card).
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: boardSize),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Column(
                        // With the min height, spreads the text over the board height.
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    // Like the website, show when the game started.
                                    (timeOnly
                                            ? formatTimeOfDay(context, game.createdAt)
                                            : relativeDate(context.l10n, game.createdAt))
                                        .toUpperCase(),
                                    style: dateStyle,
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (me.analysis != null) ...[
                                        Icon(
                                          CupertinoIcons.chart_bar_alt_fill,
                                          size: subtitleFontSize + 3,
                                          color: textShade(context, 0.4),
                                        ),
                                        const SizedBox(width: 2),
                                      ],
                                      Icon(
                                        game.isImported
                                            ? Icons.cloud_upload_outlined
                                            : game.perf.icon,
                                        size: subtitleFontSize + 3,
                                        color: textShade(context, 0.7),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              // An imported game is not tied to a lishogi account: the point of
                              // view is arbitrary, so show both players.
                              if (game.isImported)
                                Text(
                                  context.l10n.xVsY(
                                    game.sente.fullName(context.l10n),
                                    game.gote.fullName(context.l10n),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: titleFontSize,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              else
                                UserFullNameWidget.player(
                                  user: opponent.user,
                                  name: opponent.displayName(context.l10n),
                                  aiLevel: opponent.aiLevel,
                                  rating: opponent.rating,
                                  provisional: opponent.provisional,
                                  style: TextStyle(
                                    fontSize: titleFontSize,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              if (game.tournamentId != null) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      LichessIcons.trophy,
                                      size: subtitleFontSize + 1,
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
                                          fontSize: subtitleFontSize,
                                          fontWeight: .w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          if (game.lastSfen != null)
                            Text.rich(
                              TextSpan(
                                text: gameStatusL10n(
                                  context,
                                  status: game.status,
                                  lastPosition: positionFromSfen(
                                    game.lastSfen!,
                                    rule: game.variant.rule,
                                  ),
                                  winner: game.winner,
                                ),
                                style: TextStyle(
                                  fontSize: subtitleFontSize,
                                  color: game.winner == null
                                      ? textShade(context, Styles.subtitleOpacity)
                                      : game.winner == mySide
                                      ? context.lichessColors.green
                                      : context.lichessColors.red,
                                ),
                                children: [
                                  if (me.ratingDiff != null)
                                    TextSpan(
                                      text:
                                          ' (${me.ratingDiff == 0
                                              ? '±'
                                              : me.ratingDiff! > 0
                                              ? '+'
                                              : ''}${me.ratingDiff})',
                                    ),
                                ],
                              ),
                            ),
                          if (isTablet || scaledTitleFontSize <= 26)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (moveList != null && moveList.length > 1)
                                  Text.rich(
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: textShade(context, Styles.subtitleOpacity),
                                      fontSize: subtitleFontSize,
                                    ),
                                    TextSpan(
                                      children: [
                                        ...game
                                            .firstMovesText(
                                              ref.watch(moveNotationProvider),
                                              isTablet ? 6 : 4,
                                            )
                                            .mapIndexed(
                                              (index, move) =>
                                                  TextSpan(text: '${index + 1}. $move '),
                                            ),
                                        TextSpan(text: '\u2026 ${moveList.length} moves'),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
