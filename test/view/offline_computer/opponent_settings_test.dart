import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:lichess_mobile/src/view/offline_computer/opponent_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  Future<void> showSettings(
    WidgetTester tester, {
    required ValueChanged<StockfishLevel> onChanged,
  }) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: ListView(
          children: [
            OpponentSettings(
              engine: const YaneuraOuSpec(),
              level: StockfishLevel.level4,
              onChanged: onChanged,
              children: const [ListTile(title: Text('Other setting'))],
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  group('Opponent settings', () {
    testWidgets('shows what the engine is, above the other settings', (tester) async {
      await showSettings(tester, onChanged: (_) {});

      expect(find.text('YaneuraOu'), findsOneWidget);
      expect(find.text('Other setting'), findsOneWidget);
    });

    testWidgets('reports the level once the drag ends', (tester) async {
      final reported = <StockfishLevel>[];
      await showSettings(tester, onChanged: reported.add);

      await tester.drag(find.byType(Slider), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(reported, [StockfishLevel.level1]);
    });
  });
}
