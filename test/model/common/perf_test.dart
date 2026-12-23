import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';

void main() {
  test('the names of the perfs are translated', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ja = lookupAppLocalizations(const Locale('ja'));

    expect(Perf.realTime.label(en), 'Shogi');
    expect(Perf.realTime.label(ja), '将棋');
    expect(Perf.realTime.shortLabel(ja), '将棋');
    expect(Perf.chushogi.label(ja), '中将棋');
    expect(Perf.storm.label(ja), 'Storm');
  });
}
