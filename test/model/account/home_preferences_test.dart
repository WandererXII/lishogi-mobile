import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/account/home_preferences.dart';
import 'package:lichess_mobile/src/model/account/home_widgets.dart';

void main() {
  group('HomePrefs', () {
    test('serialization round-trip', () {
      final prefs = HomePrefs(disabledWidgets: IList(const [HomeEditableWidget.friends]));

      expect(HomePrefs.fromJson(prefs.toJson()), prefs);
    });

    test('reads the preferences of former versions, with the time controls to show', () {
      final oldJson = jsonDecode(
        '{"disabledWidgets":["quickPairing"],"disabledTimeControls":'
        '[{"time":300,"increment":0}],"customButtonEnabled":false}',
      ) as Map<String, dynamic>;
      final prefs = HomePrefs.fromJson(oldJson);

      expect(prefs.disabledWidgets, contains(HomeEditableWidget.quickPairing));
      // The presets are always shown, even if the quick pairing was not.
      expect(HomeEditableWidget.quickPairing.alwaysEnabled, isTrue);
    });

    test('fromJson with invalid data returns defaults', () {
      final badJson = {'disabledWidgets': 'not_a_list'};
      final prefs = HomePrefs.fromJson(badJson);

      expect(prefs, equals(HomePrefs.defaults));
    });
  });
}
