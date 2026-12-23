import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/view/settings/engine_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  testWidgets('saves the settings of the engine', (tester) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(tester, home: const EngineSettingsScreen()),
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(EngineSettingsScreen)));
    EngineEvaluationPrefState prefs() => container.read(engineEvaluationPreferencesProvider);

    Future<void> slideToEnd(String title) async {
      final slider = find.descendant(
        of: find.widgetWithText(SliderSettingsTile, title),
        matching: find.byType(Slider),
      );
      await tester.drag(slider, const Offset(600, 0));
      await tester.pumpAndSettle();
    }

    expect(prefs().numEvalLines, 2);
    await slideToEnd('Multiple lines');
    expect(prefs().numEvalLines, 3);

    expect(prefs().engineSearchTime, isNot(kMaxEngineSearchTime));
    await slideToEnd('Search time');
    expect(prefs().engineSearchTime, kMaxEngineSearchTime);
  });
}
