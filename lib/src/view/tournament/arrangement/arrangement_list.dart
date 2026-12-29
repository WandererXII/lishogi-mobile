import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_tile.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

/// The games of a tournament that is not an arena: first those that the user has to play, then
/// those being played, to come, and finished.
class const ArrangementList({
  super.key,
  required final Tournament tournament,
  required final EdgeInsetsGeometry padding,

  /// Shown above the games.
  final Widget? header,
}) extends ConsumerWidget {
  /// The games that [myId] has to play, the most pressing first.
  List<Arrangement> _gamesToPlay(UserId myId) {
    if (tournament.isFinished == true || tournament.playerOf(myId) == null) return const [];
    final games = tournament.meta.format == .robin
        ? [
            for (final player in tournament.standing!.players)
              if (player.user.id != myId && !player.isKicked)
                tournament.arrangementBetween(myId, player.user.id),
          ]
        : tournament.arrangements.where((arrangement) => arrangement.isPlayer(myId));
    int urgency(Arrangement arrangement) => switch (arrangement) {
      Arrangement(isOngoing: true) => 0,
      Arrangement(scheduledAt: _?) => 1,
      _ when arrangement.suggestedBy(arrangement.opponentOf(myId) ?? myId) != null => 2,
      _ => 3,
    };
    return games.where((arrangement) => !arrangement.isFinished).sorted((a, b) {
      final byUrgency = urgency(a).compareTo(urgency(b));
      return byUrgency != 0 ? byUrgency : _compareTimes(a.scheduledAt, b.scheduledAt);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myId = ref.watch(authControllerProvider)?.user.id;
    final mine = myId != null ? _gamesToPlay(myId) : const <Arrangement>[];
    final myIds = {for (final arrangement in mine) arrangement.id};
    final others = tournament.arrangements.where((arrangement) => !myIds.contains(arrangement.id));
    final upcoming = others
        .where(
          (arrangement) =>
              arrangement.gameId == null &&
              tournament.isFinished != true &&
              // The others are games that were only suggested.
              (tournament.meta.format == .organized || arrangement.scheduledAt != null),
        )
        .sorted((a, b) => _compareTimes(a.scheduledAt, b.scheduledAt));
    final sections = [
      ('Your games', mine),
      (context.l10n.playingRightNow, others.where((arrangement) => arrangement.isOngoing).toList()),
      (context.l10n.tourUpcoming, upcoming),
      (
        context.l10n.finished,
        others
            .where((arrangement) => arrangement.isFinished)
            .sorted((a, b) => _compareTimes(b.startedAt, a.startedAt)),
      ),
    ].where((section) => section.$2.isNotEmpty).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding,
          sliver: SliverMainAxisGroup(
            slivers: [
              if (header != null) SliverToBoxAdapter(child: header),
              if (sections.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: Styles.bodySectionPadding,
                    child: Center(
                      child: Text(context.l10n.noGameFound, style: Styles.noResultTextStyle),
                    ),
                  ),
                ),
              for (final (index, (title, arrangements)) in sections.indexed) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.0, index == 0 ? 0.0 : 16.0, 16.0, 0.0),
                    child: ListSectionHeader(title: Text(title)),
                  ),
                ),
                SliverList.builder(
                  itemCount: arrangements.length,
                  itemBuilder: (context, i) => ListSectionRow(
                    isFirst: i == 0,
                    isLast: i == arrangements.length - 1,
                    child: ArrangementTile(
                      tournament: tournament,
                      arrangement: arrangements[i],
                      opponentOnly: arrangements == mine,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Compares two times, null being later than any other.
int _compareTimes(DateTime? a, DateTime? b) => switch ((a, b)) {
  (null, null) => 0,
  (null, _) => 1,
  (_, null) => -1,
  (final a?, final b?) => a.compareTo(b),
};
