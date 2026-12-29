import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

void main() {
  Future<ClockConfig Function()> pumpSetting(
    WidgetTester tester,
    ClockConfig initial, {
    bool hasIncrement = true,
  }) async {
    var config = initial;
    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ClockConfigSetting(
            value: config,
            hasIncrement: hasIncrement,
            onChanged: (value) => setState(() => config = value),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    return () => config;
  }

  Future<void> dragToZero(WidgetTester tester, String title) async {
    await tester.drag(
      find.descendant(
        of: find.ancestor(of: find.textContaining(title), matching: find.byType(SliderSetting)),
        matching: find.byType(Slider),
      ),
      const Offset(-2000, 0),
    );
    await tester.pumpAndSettle();
  }

  const time = 'Minutes per side';
  const byoyomi = 'Byoyomi in seconds';
  const increment = 'Increment in seconds';

  testWidgets('each slider can be set to zero while another one has time', (tester) async {
    final config = await pumpSetting(tester, const ClockConfig(300, byoyomi: 10, increment: 5));

    await dragToZero(tester, time);
    expect(config(), const ClockConfig(0, byoyomi: 10, increment: 5));
    await dragToZero(tester, increment);
    expect(config(), const ClockConfig(0, byoyomi: 10));
  });

  for (final (title, initial, expected) in [
    (time, const ClockConfig(300), const ClockConfig(0, byoyomi: 10)),
    (byoyomi, const ClockConfig(0, byoyomi: 30), const ClockConfig(300)),
    (increment, const ClockConfig(0, increment: 5), const ClockConfig(300)),
  ]) {
    testWidgets('there is some time left when the last one is set to zero: $title', (tester) async {
      final config = await pumpSetting(tester, initial);

      await dragToZero(tester, title);
      expect(config(), expected);
      expect(find.text('$time: ${clockLabelInMinutes(expected.time)}'), findsOneWidget);
      expect(find.text('$byoyomi: ${expected.byoyomi}'), findsOneWidget);
      expect(find.text('$increment: 0'), findsOneWidget);
    });
  }

  testWidgets('a time control with several periods gets a single one', (tester) async {
    final config = await pumpSetting(
      tester,
      const ClockConfig(300, byoyomi: 10, increment: 5, periods: 3),
    );

    await dragToZero(tester, increment);
    expect(config(), const ClockConfig(300, byoyomi: 10));
    expect(config().periods, 1);
  });

  testWidgets('has no increment for a game', (tester) async {
    final config = await pumpSetting(
      tester,
      const ClockConfig(300, byoyomi: 10, increment: 5),
      hasIncrement: false,
    );

    expect(find.textContaining(increment), findsNothing);
    await dragToZero(tester, byoyomi);
    expect(config(), const ClockConfig(300));
  });
}
