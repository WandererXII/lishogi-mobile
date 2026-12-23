import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n_en.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_l10n.dart';

void main() {
  String labelOf(int minutes) => TournamentMeta.fromServerJson({
    'fullName': 'Hourly Arena',
    'system': 'arena',
    'createdBy': 'lishogi',
    'rated': true,
    'minutes': minutes,
    'variant': 'standard',
    'clock': {'limit': 300, 'increment': 0, 'byoyomi': 10, 'periods': 1},
  }).durationLabel(AppLocalizationsEn());

  test('durations are in minutes up to a day, then in days and hours', () {
    expect(labelOf(57), '57 minutes');
    expect(labelOf(120), '120 minutes');
    expect(labelOf(10 * 24 * 60), '10 days');
    expect(labelOf(24 * 60 + 180), '1 day, 3 hours');
  });
}
