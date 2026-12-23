import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/utils/duration.dart';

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
}
