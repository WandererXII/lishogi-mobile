import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_game.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_l10n.dart';
import 'package:lichess_mobile/src/widgets/side_indicator.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

/// A game of a tournament that is not an arena: its players, their points, and what comes next.
class const ArrangementTile({
  super.key,
  required final Tournament tournament,
  required final Arrangement arrangement,

  /// Whether to leave out the user, and show their opponent alone.
  final bool opponentOnly = false,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myId = ref.watch(authControllerProvider)?.user.id;
    final isMine = arrangement.isPlayer(myId);
    final primary = ColorScheme.of(context).primary;
    final opponentTime = isMine
        ? arrangement.suggestedBy(arrangement.opponentOf(myId!) ?? myId)
        : null;
    final (IconData?, String, Color?)? status = switch (arrangement) {
      Arrangement(isFinished: true) => null,
      Arrangement(isOngoing: true) => (
        Icons.play_arrow,
        isMine ? context.l10n.youArePlaying : context.l10n.playingRightNow,
        primary,
      ),
      Arrangement(:final scheduledAt?) => (
        Icons.event_available,
        formatTournamentDate(context, scheduledAt),
        null,
      ),
      _ when !isMine => null,
      _ when opponentTime != null => (
        Icons.event,
        'Suggested time: ${formatTournamentDate(context, opponentTime)}',
        primary,
      ),
      _ when arrangement.suggestedBy(myId!) != null => (
        Icons.event,
        context.l10n.waitingForOpponent,
        null,
      ),
      _ when tournament.isStarted == true => (null, context.l10n.challengeToPlay, primary),
      _ => (null, 'Suggest time', primary),
    };

    return ListTile(
      title: Column(
        crossAxisAlignment: .stretch,
        spacing: 4.0,
        children: [
          if (arrangement.name case final name?)
            Text(
              name,
              maxLines: 1,
              overflow: .ellipsis,
              style: TextStyle(fontSize: 13.0, color: textShade(context, Styles.subtitleOpacity)),
            ),
          if (opponentOnly && isMine)
            ArrangementPlayer(
              tournament: tournament,
              arrangement: arrangement,
              userId: arrangement.opponentOf(myId!),
              showSide: false,
            )
          else
            for (final userId in [arrangement.user1, arrangement.user2])
              ArrangementPlayer(tournament: tournament, arrangement: arrangement, userId: userId),
        ],
      ),
      subtitle: switch (status) {
        (final icon, final text, final color) => Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            spacing: 6.0,
            children: [
              if (icon != null) Icon(icon, size: 16.0, color: color),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: TextStyle(color: color),
                ),
              ),
            ],
          ),
        ),
        null => null,
      },
      onTap: canOpenArrangement(tournament, arrangement, myId: myId)
          ? () => openArrangement(context, ref, tournament, arrangement)
          : null,
    );
  }
}

/// A line with a player of [arrangement]: the side, the name, and the points once it is finished.
class const ArrangementPlayer({
  super.key,
  required final Tournament tournament,
  required final Arrangement arrangement,
  required final UserId? userId,
  final bool showSide = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final player = tournament.playerOf(userId);
    final side = showSide && userId != null ? arrangement.sideOf(userId!) : null;
    final points = arrangement.pointsOf(userId);
    return Row(
      children: [
        if (side != null) ...[SideIndicator(side: side, size: 14.0), const SizedBox(width: 8.0)],
        Expanded(
          child: userId == null
              ? const Text('?')
              : UserFullNameWidget(
                  user: player?.user,
                  name: userId!.value,
                  rating: player?.rating,
                  provisional: player?.provisional,
                  style: arrangement.winner == userId ? Styles.bold : null,
                ),
        ),
        if (points != null)
          Text(
            '$points',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.0,
              color: arrangement.winner == userId ? context.lichessColors.green : null,
            ),
          ),
      ],
    );
  }
}
