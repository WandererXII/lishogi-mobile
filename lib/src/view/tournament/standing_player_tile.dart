import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_player_details.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

class const StandingPlayerTile({
  required final StandingPlayer player,
  required final TournamentState state,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentId = state.id;
    final isMe = ref.watch(authControllerProvider)?.user.id == player.user.id;
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: VisualDensity.compact,
      selected: isMe,
      tileColor: player.rank.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      leading: player.withdraw
          ? Icon(Icons.pause, color: textShade(context, 0.3), size: 20)
          : Text(player.rank.toString().padLeft(2).padRight(3), textAlign: TextAlign.center),
      title: UserFullNameWidget(
        user: player.user,
        rating: player.rating,
        provisional: player.provisional,
        shouldShowOnline: false,
      ),
      subtitle: player.sheet.scores.isNotEmpty ? _Scores(player.sheet.scores) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Visibility.maintain(
            visible: player.sheet.fire,
            child: Icon(LichessIcons.streak, size: 15, color: context.lichessColors.brag),
          ),
          Text(
            player.isKicked ? '–' : player.score.toString().padLeft(2),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
      onTap: () {
        showTournamentPlayerDetails(context, tournamentId, player.user.id);
      },
    );
  }
}

class const _Scores(final IList<int> scores) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: scores.reversed
          .map(
            (score) => Text(
              softWrap: false,
              '$score',
              style: TextStyle(
                color: score >= 4
                    ? context.lichessColors.brag
                    : score > 1
                    ? context.lichessColors.green
                    : textShade(context, 0.5),
                letterSpacing: 0.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}
