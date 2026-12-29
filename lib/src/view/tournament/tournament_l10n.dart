import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/game/game.dart' show TournamentFormat;
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/utils/duration.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:material_ui/material_ui.dart';

extension TournamentMetaL10n on TournamentMeta {
  /// The clock, or the number of days for a move.
  String timeControlLabel(AppLocalizations l10n) =>
      clockConfig?.display ?? l10n.nbDays(daysPerTurn ?? 1);

  /// How long the tournament lasts: in minutes, or in days and hours if it takes several days.
  String durationLabel(AppLocalizations l10n) {
    if (duration.inDays == 0) return l10n.nbMinutes(duration.inMinutes);
    return duration.inHours % 24 == 0
        ? l10n.nbDays(duration.inDays)
        : duration.toDaysHoursMinutes(l10n);
  }

  /// The name of the format, which says so when teams play each other.
  String formatLabel(AppLocalizations l10n) => teamBattle != null ? 'Team battle' : format.label;

  IconData get formatIcon => teamBattle != null ? Icons.groups_outlined : format.icon;
}

extension TournamentFormatIcon on TournamentFormat {
  IconData get icon => switch (this) {
    .arena => LichessIcons.trophy,
    .robin => Icons.grid_on,
    .organized => Icons.account_tree_outlined,
  };
}

/// The day and the time of [date], in the time zone of the user.
///
/// The year is only given if it is not the current one.
String formatTournamentDate(BuildContext context, DateTime date) {
  final local = date.toLocal();
  final day = local.year == DateTime.now().year ? DateFormat.MMMEd() : DateFormat.yMMMEd();
  return '${day.format(local)}, ${formatTimeOfDay(context, local)}';
}
