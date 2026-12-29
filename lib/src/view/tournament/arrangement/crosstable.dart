import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_game.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_player_details.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

/// The standing of a round-robin, with the result of everyone against everyone.
///
/// The ranks, players and points stay in place while the results scroll sideways. The players of the
/// columns are those of the rows, in the same order.
class const RobinCrosstable({super.key, required final Tournament tournament})
    extends ConsumerWidget {
  static const _cellSize = 44.0;
  static const _rankWidth = 32.0;
  static const _pointsWidth = 40.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = tournament.standing?.players ?? const IListConst<StandingPlayer>([]);
    final myId = ref.watch(authControllerProvider)?.user.id;
    final colors = ColorScheme.of(context);
    final border = BorderSide(color: colors.outlineVariant, width: 0.5);
    final headerStyle = TextStyle(
      fontSize: 13.0,
      color: textShade(context, Styles.subtitleOpacity),
    );
    final arrangements = {
      for (final arrangement in tournament.arrangements)
        {arrangement.user1, arrangement.user2}.lock: arrangement,
    };
    Color? rowColor(StandingPlayer player) =>
        player.user.id == myId ? colors.primary.withValues(alpha: 0.12) : null;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: .hardEdge,
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            crossAxisAlignment: .start,
            children: [
              SizedBox(
                width: (constraints.maxWidth * 0.52).clamp(170.0, 300.0),
                child: DecoratedBox(
                  position: .foreground,
                  decoration: BoxDecoration(border: Border(right: border)),
                  child: Column(
                    children: [
                      SizedBox(
                        height: _cellSize,
                        child: Row(
                          children: [
                            const SizedBox(width: _rankWidth),
                            Expanded(child: Text(context.l10n.player, style: headerStyle)),
                            SizedBox(
                              width: _pointsWidth,
                              child: Text('Σ', textAlign: .center, style: headerStyle),
                            ),
                          ],
                        ),
                      ),
                      for (final player in players)
                        Ink(
                          height: _cellSize,
                          decoration: BoxDecoration(
                            color: rowColor(player),
                            border: Border(top: border),
                          ),
                          child: InkWell(
                            onTap: () =>
                                showTournamentPlayerDetails(context, tournament.id, player.user.id),
                            child: Opacity(
                              opacity: player.isKicked ? 0.5 : 1.0,
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: _rankWidth,
                                    child: Text(
                                      '${player.rank}',
                                      textAlign: .center,
                                      style: headerStyle,
                                    ),
                                  ),
                                  Expanded(
                                    child: UserFullNameWidget(
                                      user: player.user,
                                      showPatron: false,
                                      style: const TextStyle(fontSize: 14.0),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _pointsWidth,
                                    child: Text(
                                      player.isKicked ? '–' : '${player.score}',
                                      textAlign: .center,
                                      style: Styles.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: .horizontal,
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        children: [
                          for (final player in players)
                            Container(
                              width: _cellSize,
                              height: _cellSize,
                              alignment: .center,
                              color: rowColor(player),
                              child: Text('${player.rank}', style: headerStyle),
                            ),
                        ],
                      ),
                      for (final player in players)
                        Row(
                          children: [
                            for (final opponent in players)
                              Ink(
                                width: _cellSize,
                                height: _cellSize,
                                decoration: BoxDecoration(
                                  color: player == opponent
                                      ? colors.onSurface.withValues(alpha: 0.12)
                                      : rowColor(player) ?? rowColor(opponent),
                                  border: Border(top: border, right: border),
                                ),
                                child: player == opponent
                                    ? null
                                    : _Cell(
                                        tournament: tournament,
                                        arrangement:
                                            arrangements[{player.user.id, opponent.user.id}.lock],
                                        player: player,
                                        opponent: opponent,
                                      ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The game between two players, from the point of view of [player].
///
/// Results are drawn as in Japanese crosstables: a circle for a win, a disc for a loss.
class const _Cell({
  required final Tournament tournament,

  /// Null if nothing happened to it yet.
  required final Arrangement? arrangement,
  required final StandingPlayer player,
  required final StandingPlayer opponent,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myId = ref.watch(authControllerProvider)?.user.id;
    final isMine = player.user.id == myId || opponent.user.id == myId;
    if (arrangement == null && (!isMine || tournament.isFinished == true)) {
      return const SizedBox.shrink();
    }
    final game = arrangement ?? tournament.arrangementBetween(player.user.id, opponent.user.id);
    final (icon, color, label) = switch (game) {
      Arrangement(isFinished: true, winner: null) => (
        Icons.change_history,
        textShade(context, 0.7),
        context.l10n.draw,
      ),
      Arrangement(isFinished: true, :final winner) when winner == player.user.id => (
        Icons.circle_outlined,
        context.lichessColors.green,
        context.l10n.victory,
      ),
      Arrangement(isFinished: true) => (
        Icons.circle,
        context.lichessColors.red,
        context.l10n.defeat,
      ),
      Arrangement(isOngoing: true) => (
        Icons.play_arrow,
        ColorScheme.of(context).primary,
        context.l10n.playingRightNow,
      ),
      Arrangement(scheduledAt: _?) => (Icons.event_available, textShade(context, 0.7), 'Scheduled'),
      _ when isMine && (game.suggestedAt1 ?? game.suggestedAt2) != null => (
        Icons.event,
        ColorScheme.of(context).primary,
        'Suggested time',
      ),
      _ => (null, null, null),
    };

    return Semantics(
      label: [context.l10n.xVsY(player.user.name, opponent.user.name), ?label].join(', '),
      button: true,
      child: InkWell(
        onTap: canOpenArrangement(tournament, game, myId: myId)
            ? () => openArrangement(context, ref, tournament, game)
            : null,
        child: icon == null ? null : Center(child: Icon(icon, size: 18.0, color: color)),
      ),
    );
  }
}
