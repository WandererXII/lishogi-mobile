import 'package:dartshogi/dartshogi.dart' hide File;
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

class const ArenaFeaturedGame(
  final FeaturedGame featuredGame,
  final Rule rule,
  final bool isSpectator,
) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return BoardThumbnail(
          width: constraints.maxWidth,
          orientation: featuredGame.orientation,
          sfen: featuredGame.sfen,
          rule: rule,
          header: _FeaturedGamePlayer(game: featuredGame, side: featuredGame.orientation.opposite),
          footer: _FeaturedGamePlayer(game: featuredGame, side: featuredGame.orientation),
          lastMove: featuredGame.lastMove,
          onTap: isSpectator
              ? () {
                  Navigator.of(context).pushHidingTabBar(
                    TvScreen.buildRoute(
                      gameId: featuredGame.id,
                      orientation: featuredGame.orientation,
                      user: featuredGame.playerOf(featuredGame.orientation).user,
                    ),
                  );
                }
              : null,
        );
      },
    );
  }
}

class const _FeaturedGamePlayer({required final FeaturedGame game, required final Side side})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final player = game.playerOf(side);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Text('#${player.rank} ', style: const TextStyle(fontWeight: FontWeight.bold)),
                Flexible(
                  child: UserFullNameWidget(
                    user: player.user,
                    showPatron: false,
                    rating: player.rating,
                    provisional: player.provisional,
                  ),
                ),
              ],
            ),
          ),
          if (player.berserk == true) ...[
            const SizedBox(width: 5),
            const Icon(LichessIcons.berserk, size: 16),
          ],
        ],
      ),
    );
  }
}

/// The games being played between the best players of an arena, to watch.
class const ArenaTopGames({super.key, required final IList<TournamentDuel> duels})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListSection(
      margin: EdgeInsets.zero,
      header: Text(context.l10n.topGames),
      children: [
        for (final duel in duels)
          ListTile(
            title: Column(
              crossAxisAlignment: .start,
              spacing: 4.0,
              children: [
                for (final player in [duel.player1, duel.player2])
                  Row(
                    children: [
                      SizedBox(
                        width: 40.0,
                        child: Text('#${player.rank ?? '?'}', style: Styles.bold),
                      ),
                      Flexible(
                        child: UserFullNameWidget(user: player.user, rating: player.rating),
                      ),
                    ],
                  ),
              ],
            ),
            onTap: () => Navigator.of(context).pushHidingTabBar(
              TvScreen.buildRoute(
                gameId: duel.id,
                orientation: Side.sente,
                user: duel.player1.user,
              ),
            ),
          ),
      ],
    );
  }
}
