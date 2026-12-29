import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_providers.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_player_details.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

class const TeamStandingCard(final TournamentState state) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamStanding = state.tournament.teamStanding;
    if (teamStanding == null) {
      return const SizedBox.shrink();
    }

    final teamBattle = state.tournament.meta.teamBattle;
    if (teamBattle == null) {
      return const SizedBox.shrink();
    }
    final totalTeams = teamBattle.teams.length;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: .hardEdge,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(context.l10n.mobileTeamStandings, style: Styles.sectionTitle),
          ),
          ...teamStanding.map(
            (team) => _TeamStandingTile(
              team: team,
              teamName: teamBattle.teams[team.id],
              nbLeaders: teamBattle.nbLeaders,
              tournamentId: state.id,
            ),
          ),
          // Not among the first ones above.
          if (state.tournament.myTeam case final myTeam?
              when !teamStanding.any((team) => team.id == myTeam.id))
            _TeamStandingTile(
              team: myTeam,
              teamName: teamBattle.teams[myTeam.id],
              nbLeaders: teamBattle.nbLeaders,
              tournamentId: state.id,
            ),
          if (totalTeams > 10)
            ListTile(
              title: Text(
                context.l10n.arenaViewAllXTeams(totalTeams),
                textAlign: .center,
                style: TextStyle(color: context.lichessColors.primary),
              ),
              onTap: () {
                Navigator.of(context).push(_AllTeamsScreen.buildRoute(state.id, teamBattle));
              },
            ),
        ],
      ),
    );
  }
}

class const _TeamStandingTile({
  required final TeamStanding team,
  required final String? teamName,
  required final int nbLeaders,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: .compact,
      tileColor: team.rank.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      leading: Text(team.rank.toString().padLeft(2).padRight(3), textAlign: .center),
      title: Text(
        teamName ?? team.id.value,
        style: const TextStyle(fontWeight: .bold),
        overflow: .ellipsis,
      ),
      subtitle: team.players.isNotEmpty
          ? Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 14, color: textShade(context, 0.6)),
                children: [
                  WidgetSpan(
                    alignment: .middle,
                    child: UserFullNameWidget(
                      user: team.players.first.user,
                      style: TextStyle(fontSize: 14, color: textShade(context, 0.6)),
                      showPatron: false,
                    ),
                  ),
                  TextSpan(
                    text:
                        '  ${team.players.take(nbLeaders).map((p) => p.score.toString()).join(' + ')}',
                  ),
                ],
              ),
              overflow: .ellipsis,
              maxLines: 3,
            )
          : null,
      trailing: Text(
        team.score.toString().padLeft(2),
        style: const TextStyle(fontWeight: .bold, fontSize: 14),
      ),
      onTap: () {
        _showTeamDetails(context, tournamentId, team.id);
      },
    );
  }
}

void _showTeamDetails(BuildContext context, TournamentId tournamentId, TeamId teamId) {
  showAdaptiveNavigationSheet<void>(
    context: context,
    builder: (context) => PlatformScaffold(
      appBar: PlatformAppBar(
        title: _TournamentTeamDetailsTitle(tournamentId: tournamentId, teamId: teamId),
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final teamAsync = ref.watch(tournamentTeamProvider((tournamentId, teamId)));

          return WhenRouteSettled(
            ready: teamAsync.hasValue || teamAsync.hasError,
            placeholder: const Center(child: CircularProgressIndicator.adaptive()),
            builder: (context) => switch (teamAsync) {
              AsyncData(value: final team) => _TournamentTeamDetails(
                team: team,
                tournamentId: tournamentId,
              ),
              AsyncError(:final error) => Center(child: Text('Error loading team data: $error')),
              _ => const Center(child: CircularProgressIndicator.adaptive()),
            },
          );
        },
      ),
    ),
  );
}

/// The title of the team details sheet: the name of the team.
class const _TournamentTeamDetailsTitle({
  required final TournamentId tournamentId,
  required final TeamId teamId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamName = ref.watch(
      tournamentControllerProvider(tournamentId)
          .select((s) => s.value?.tournament.meta.teamBattle?.teams[teamId]),
    );
    return Text(teamName ?? teamId.value, overflow: .ellipsis);
  }
}

class const _TournamentTeamDetails({
  required final TournamentTeam team,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentState = ref.watch(tournamentControllerProvider(tournamentId));
    final nbLeaders = tournamentState.value?.tournament.meta.teamBattle?.nbLeaders;

    return ListView(
      padding: const EdgeInsets.all(16).add(MediaQuery.paddingOf(context)),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            child: Column(
              children: [
                TournamentStatRow(label: context.l10n.players, value: '${team.nbPlayers}'),

                TournamentStatRow(label: context.l10n.averageElo, value: '${team.rating}'),
                if (team.performance != null)
                  TournamentStatRow(
                    label: context.l10n.arenaAveragePerformance,
                    value: '${team.performance}',
                  ),
                TournamentStatRow(label: context.l10n.arenaAverageScore, value: '${team.score}'),
              ],
            ),
          ),
        ),
        if (team.topPlayers.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(context.l10n.players, style: Styles.sectionTitle),
          const SizedBox(height: 8),
          Card(
            clipBehavior: .hardEdge,
            child: Column(
              children: [
                ...team.topPlayers.asMap().entries.map(
                  (entry) => _TeamPlayerTile(
                    player: entry.value,
                    index: entry.key,
                    tournamentId: tournamentId,
                    nbLeaders: nbLeaders,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class const _TeamPlayerTile({
  required final TeamPlayerDetailed player,
  required final int index,
  required final TournamentId tournamentId,
  required final int? nbLeaders,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: .compact,
      tileColor: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      leading: Row(mainAxisSize: .min, children: [Text((index + 1).toString().padLeft(2))]),
      title: Row(
        children: [
          if (nbLeaders != null && index < nbLeaders!)
            Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: Icon(LichessIcons.crown, size: 16, color: context.lichessColors.brag),
            ),
          Flexible(
            child: UserFullNameWidget(
              user: player.user,
              rating: player.rating,
              shouldShowOnline: false,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: .min,
        children: [
          if (player.fire)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Icon(LichessIcons.streak, size: 15, color: context.lichessColors.brag),
            ),
          Text(
            player.score.toString().padLeft(2),
            style: const TextStyle(fontWeight: .bold, fontSize: 14),
          ),
        ],
      ),
      // In the team details sheet.
      onTap: () => Navigator.of(context).push(
        buildScreenRoute<void>(
          screen: TournamentPlayerDetailsScreen(tournamentId: tournamentId, userId: player.user.id),
        ),
      ),
    );
  }
}

class const _AllTeamsScreen({
  required final TournamentId tournamentId,
  required final TeamBattleData teamBattle,
}) extends ConsumerWidget {
  static Route<void> buildRoute(TournamentId tournamentId, TeamBattleData teamBattle) {
    return buildScreenRoute(
      screen: _AllTeamsScreen(tournamentId: tournamentId, teamBattle: teamBattle),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTeams = ref.watch(allTeamStandingsProvider(tournamentId));
    final tournamentFullName =
        ref.watch(tournamentControllerProvider(tournamentId)).value?.tournament.meta.fullName ??
        'Team Standings';

    return PlatformScaffold(
      appBar: PlatformAppBar(title: AppBarTitleText(tournamentFullName, maxLines: 2)),
      body: allTeams.when(
        data: (teams) => ListView.builder(
          itemCount: teams.length,
          itemBuilder: (context, index) {
            final team = teams[index];
            return _TeamStandingTile(
              team: team,
              teamName: teamBattle.teams[team.id],
              nbLeaders: teamBattle.nbLeaders,
              tournamentId: tournamentId,
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, _) => Center(child: Text('Error loading teams: $error')),
      ),
    );
  }
}
