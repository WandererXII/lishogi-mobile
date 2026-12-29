import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/view/clock/clock_settings.dart';
import 'package:lichess_mobile/src/view/clock/clock_tool_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  Future<void> openClock(WidgetTester tester) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(
        tester,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(ClockToolScreen.buildRoute()),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  // The clocks tick, so the frames never settle.
  Future<void> pumpFrames(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Finder inSettings(Finder finder) =>
      find.descendant(of: find.byType(ClockSettings), matching: finder);

  const stoppedOnly = ['Reset', 'Settings', 'Sound', 'Close'];

  testWidgets('has nothing but a pause button while the clock runs', (tester) async {
    await openClock(tester);
    for (final label in stoppedOnly) {
      expect(inSettings(findByTooltip(label)), findsOneWidget);
    }
    expect(findByTooltip('Pause'), findsNothing);
    expect(findByTooltip('Resume'), findsNothing);

    await tester.tap(find.byType(ClockTile).first);
    await pumpFrames(tester);
    expect(findByTooltip('Pause'), findsOneWidget);
    expect(inSettings(find.bySubtype<ButtonStyleButton>()), findsOneWidget);
    expect(inSettings(find.byType(IconButton)), findsNothing);

    await tester.tap(findByTooltip('Pause'));
    await pumpFrames(tester);
    expect(findByTooltip('Pause'), findsNothing);
    expect(findByTooltip('Resume'), findsOneWidget);
    for (final label in stoppedOnly) {
      expect(inSettings(findByTooltip(label)), findsOneWidget);
    }
  });

  testWidgets('leaves with the back gesture before the start', (tester) async {
    await openClock(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ClockToolScreen), findsNothing);
  });

  testWidgets('back pauses a running clock, then leaves', (tester) async {
    await openClock(tester);
    await tester.tap(find.byType(ClockTile).first);
    await pumpFrames(tester);

    await tester.binding.handlePopRoute();
    await pumpFrames(tester);
    expect(find.byType(ClockToolScreen), findsOneWidget);
    expect(findByTooltip('Resume'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ClockToolScreen), findsNothing);
  });
}
