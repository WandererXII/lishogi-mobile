import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/crosstable.dart';
import 'package:lichess_mobile/src/view/tournament/standing_player_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The standing of a tournament that is not an arena: a crosstable if everyone plays everyone.
class const ArrangementStanding({super.key, required final TournamentState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final players = state.tournament.standing?.players;
    if (players == null || players.isEmpty) {
      return Center(child: Text(context.l10n.noPlayersJoinedYet, style: Styles.noResultTextStyle));
    }
    if (state.tournament.meta.format == .robin) {
      return RobinCrosstable(tournament: state.tournament);
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: .hardEdge,
      child: Column(
        children: [for (final player in players) StandingPlayerTile(player: player, state: state)],
      ),
    );
  }
}
