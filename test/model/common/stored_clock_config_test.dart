import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_preferences.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_preferences.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/lobby/game_setup_preferences.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_preferences.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_preferences.dart';

/// Former versions of the app stored time controls that it no longer offers.
void main() {
  const infinite = {'time': 0, 'increment': 0, 'byoyomi': 0, 'periods': 1};
  const threePeriods = {'time': 300, 'increment': 0, 'byoyomi': 10, 'periods': 3};
  const onePeriod = ClockConfig(300, byoyomi: 10);

  Map<String, dynamic> stored(Object prefs) =>
      jsonDecode(jsonEncode(prefs)) as Map<String, dynamic>;

  final readers = <String, ClockConfig Function(Map<String, dynamic> clock)>{
    'over the board': (clock) => OverTheBoardPrefs.fromJson({
      'flipPiecesAfterMove': true,
      'timeControlType': 'unlimited',
      'clockConfig': clock,
      'blindfoldMode': true,
    }).clockConfig,
    'offline computer': (clock) => OfflineComputerGamePrefs.fromJson({
      ...stored(OfflineComputerGamePrefs.defaults),
      'timeControlType': 'unlimited',
      'clockConfig': clock,
      'blindfoldMode': true,
    }).clockConfig,
    'game setup': (clock) =>
        GameSetupPrefs.fromJson({...stored(GameSetupPrefs.defaults), 'clockConfig': clock})
            .clockConfig,
    'challenge': (clock) =>
        ChallengePrefs.fromJson({...stored(ChallengePrefs.defaults), 'clock': clock}).clock,
    for (final key in ['clockConfig', 'topClockConfig', 'bottomClockConfig'])
      'clock tool $key': (clock) {
        final prefs = ClockToolPrefs.fromJson({...stored(ClockToolPrefs.defaults), key: clock});
        return switch (key) {
          'clockConfig' => prefs.clockConfig,
          'topClockConfig' => prefs.topClockConfig,
          _ => prefs.bottomClockConfig,
        };
      },
  };

  for (final MapEntry(key: name, value: read) in readers.entries) {
    test('$name: a stored time control has some time and a single period', () {
      expect(read(infinite).isInfinite, isFalse);
      expect(read(threePeriods), onePeriod);
      expect(read(threePeriods).periods, 1);
    });
  }

  for (final MapEntry(key: name, value: read) in readers.entries) {
    final keepsIncrement = name.startsWith('clock tool');
    test('$name: a stored increment is ${keepsIncrement ? 'kept' : 'dropped'}', () {
      const stored = {'time': 180, 'increment': 2, 'byoyomi': 0, 'periods': 1};
      expect(read(stored).increment, keepsIncrement ? 2 : 0);
      expect(read(stored).time, 180);
    });
  }

  test('a stored challenge without a time control gets a clock', () {
    final prefs = ChallengePrefs.fromJson({
      ...stored(ChallengePrefs.defaults),
      'timeControl': 'unlimited',
    });
    expect(prefs.timeControl, ChallengeTimeControlType.clock);
  });

  test('a stored correspondence challenge stays one', () {
    final prefs = ChallengePrefs.fromJson({
      ...stored(ChallengePrefs.defaults),
      'timeControl': 'correspondence',
    });
    expect(prefs.timeControl, ChallengeTimeControlType.correspondence);
  });
}
