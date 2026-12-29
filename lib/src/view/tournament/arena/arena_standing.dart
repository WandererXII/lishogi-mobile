import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/tournament/standing_player_tile.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';

class const ArenaStandingCard(final TournamentState state) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standing = state.tournament.standing;
    if (standing == null) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          _StandingControls(state: state),
          for (final player in standing.players.take(kStandingsPageSize))
            StandingPlayerTile(player: player, state: state),
        ],
      ),
    );
  }
}

class const _StandingControls({required final TournamentState state}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nbPlayers = state.tournament.nbPlayers;
    return Row(
      children: [
        SemanticIconButton(
          onPressed: state.hasPreviousPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadPreviousStandingsPage
              : null,
          onLongPress: state.hasPreviousPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadFirstStandingsPage
              : null,
          semanticsLabel: context.l10n.mobilePreviousPage,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            nbPlayers == 0
                ? '0 / 0'
                : '${state.firstRankOfPage}-${min(state.firstRankOfPage + kStandingsPageSize - 1, nbPlayers)} / $nbPlayers',
            style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
            textAlign: TextAlign.center,
          ),
        ),
        SemanticIconButton(
          onPressed: state.hasNextPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadNextStandingsPage
              : null,
          onLongPress: state.hasNextPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadLastStandingsPage
              : null,
          semanticsLabel: context.l10n.studyNext,
          icon: const Icon(Icons.chevron_right),
        ),
        if (state.tournament.me != null)
          SemanticIconButton(
            onPressed: ref.read(tournamentControllerProvider(state.id).notifier).jumpToMyPage,
            icon: const Icon(Icons.person_pin_circle_outlined),
            semanticsLabel: context.l10n.mobileTournamentJumpToMyPage,
          ),
      ],
    );
  }
}
