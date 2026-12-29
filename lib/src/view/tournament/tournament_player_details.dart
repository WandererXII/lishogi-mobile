import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_providers.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/side_indicator.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

void showTournamentPlayerDetails(BuildContext context, TournamentId tournamentId, UserId userId) {
  showAdaptiveNavigationSheet<void>(
    context: context,
    builder: (_) => TournamentPlayerDetailsScreen(tournamentId: tournamentId, userId: userId),
  );
}

/// The details of a player of the tournament: the first page of the player details sheet, or a
/// page pushed in the team details sheet.
class const TournamentPlayerDetailsScreen({
  required final TournamentId tournamentId,
  required final UserId userId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerAsync = ref.watch(tournamentPlayerProvider((tournamentId, userId)));
    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: _TournamentPlayerDetailsTitle(tournamentId: tournamentId, userId: userId),
      ),
      body: WhenRouteSettled(
        ready: playerAsync.hasValue || playerAsync.hasError,
        placeholder: const Center(child: CircularProgressIndicator.adaptive()),
        builder: (context) => switch (playerAsync) {
          AsyncData(value: final player) => _TournamentPlayerDetails(
            player: player,
            tournamentId: tournamentId,
          ),
          AsyncError(:final error) => Center(child: Text('Error loading player data: $error')),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }
}

/// The title of the player details sheet: the rank and name of the player, once loaded and the
/// sheet open.
class const _TournamentPlayerDetailsTitle({
  required final TournamentId tournamentId,
  required final UserId userId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(tournamentPlayerProvider((tournamentId, userId))).value;
    final isSpectator = ref.watch(
      tournamentControllerProvider(tournamentId).select((s) => s.value?.isSpectator == true),
    );
    return WhenRouteSettled(
      ready: player != null,
      placeholder: const SizedBox.shrink(),
      builder: (context) => Row(
        mainAxisSize: .min,
        children: [
          Text('#${player!.rank}'),
          const SizedBox(width: 8),
          Flexible(
            child: UserFullNameWidget(
              user: player.user,
              rating: player.rating,
              onTap: isSpectator
                  ? () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(player.user))
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class const _TournamentPlayerDetails({
  required final TournamentPlayer player,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentState = ref.watch(tournamentControllerProvider(tournamentId));
    final teamName = player.teamId != null
        ? tournamentState.value?.tournament.meta.teamBattle?.teams[player.teamId!]
        : null;
    return ListView(
      padding: const EdgeInsets.all(16).add(MediaQuery.paddingOf(context)),
      children: [
        if (teamName != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              teamName,
              textAlign: .center,
              style: const TextStyle(fontWeight: .w500, fontSize: 14),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            child: Column(
              children: [
                TournamentStatRow(
                  label: context.l10n.stormScore,
                  value: '${player.score}',
                  prefix: player.fire
                      ? Icon(LichessIcons.streak, size: 15, color: context.lichessColors.brag)
                      : null,
                ),
                if (player.performance != null)
                  TournamentStatRow(
                    label: context.l10n.performance,
                    value: player.performance.toString() + (player.stats.game < 3 ? '?' : ''),
                  ),
                if (player.stats.game > 0) ...[
                  TournamentStatRow(label: context.l10n.gamesPlayed, value: '${player.stats.game}'),
                  if (player.stats.win > 0)
                    TournamentStatRow(
                      label: context.l10n.winRate,
                      value: '${((player.stats.win / player.stats.game) * 100).round()}%',
                    ),
                  if (tournamentState.value?.tournament.isArena != false)
                    TournamentStatRow(
                      label: context.l10n.berserkRate,
                      value: '${((player.stats.berserk / player.stats.game) * 100).round()}%',
                    ),
                ],
                if (player.pairings.isNotEmpty)
                  TournamentStatRow(
                    label: context.l10n.averageOpponent,
                    value: '${_calculateAverageOpponentRating(player)}',
                  ),
              ],
            ),
          ),
        ),

        if (tournamentState.value?.tournament case final tournament?
            when tournament.isFinished != true &&
                tournament.isOrganizer(ref.watch(authControllerProvider)?.user.id) &&
                tournament.playerOf(player.user.id)?.isKicked != true)
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(48.0),
              foregroundColor: context.lichessColors.red,
            ),
            onPressed: () => showConfirmDialog<void>(
              context,
              title: Text('${context.l10n.kickPlayer} (${player.user.name})'),
              isDestructiveAction: true,
              onConfirm: () => ref
                  .read(tournamentControllerProvider(tournamentId).notifier)
                  .kickPlayer(player.user.id),
            ),
            child: Text(context.l10n.kickPlayer),
          ),

        if (player.pairings.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(context.l10n.games, style: Styles.sectionTitle),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.hardEdge,
            child: Column(
              children: [
                ...player.pairings.asMap().entries.map(
                  (entry) => _PairingTile(
                    pairing: entry.value,
                    tournamentId: tournamentId,
                    player: player.user,
                    index: entry.key,
                    nbGames: max(player.stats.game, player.pairings.length),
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

class const TournamentStatRow({
  required final String label,
  required final String value,
  final Widget? prefix,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: textShade(context, 0.6))),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?prefix,
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

class const _PairingTile({
  required final TournamentPairing pairing,
  required final LightUser player,
  required final int index,
  required final int nbGames,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentState = ref.watch(tournamentControllerProvider(tournamentId));

    // Only arenas give the points of a game: elsewhere they are those of its arrangement.
    final arrangement = tournamentState.value?.tournament.arrangements.firstWhereOrNull(
      (arrangement) => arrangement.gameId == pairing.gameId,
    );
    final score = pairing.score ?? arrangement?.pointsOf(player.id);

    final resultColor = score != null && score >= 4 && arrangement == null
        ? context.lichessColors.brag
        : pairing.win == true
        ? context.lichessColors.green
        : pairing.status == GameStatus.draw || pairing.status == GameStatus.repetition
        ? null
        : context.lichessColors.red;

    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: VisualDensity.compact,
      tileColor: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      onTap: tournamentState.value?.isSpectator == true
          ? () {
              // If game is finished (status neither started nor created), go to analysis board
              if (pairing.status != GameStatus.started && pairing.status != GameStatus.created) {
                Navigator.of(context).pushHidingTabBar(
                  AnalysisScreen.buildRoute(
                    AnalysisOptions.archivedGame(
                      orientation: pairing.color,
                      gameId: pairing.gameId,
                    ),
                  ),
                );
              } else {
                // If game is still in progress, go to TV view
                Navigator.of(context).pushHidingTabBar(
                  TvScreen.buildRoute(
                    gameId: pairing.gameId,
                    orientation: pairing.color,
                    user: player,
                  ),
                );
              }
            }
          : null,

      leading: Text((nbGames - index).toString().padLeft(2)),

      title: UserFullNameWidget(user: pairing.opponent, rating: pairing.opponentRating),

      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pairing.berserk)
            const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Icon(LichessIcons.berserk, size: 20),
            ),
          SideIndicator(side: pairing.color, size: 20),
          SizedBox(
            width: 24,
            height: 24,
            child: Center(
              child: Text(
                score?.toString() ?? '*',
                style: TextStyle(fontWeight: FontWeight.bold, color: resultColor, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

int _calculateAverageOpponentRating(TournamentPlayer player) {
  if (player.pairings.isEmpty) {
    return 0;
  }
  final totalRating = player.pairings.fold(
    0,
    (sum, pairing) => sum + (pairing.opponentRating ?? 0),
  );
  return (totalRating / player.pairings.length).round();
}
