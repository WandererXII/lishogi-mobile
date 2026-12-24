import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/app.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/more/more_tab_screen.dart';
import 'package:lichess_mobile/src/view/tools/tools_tab_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'test_provider_scope.dart';

const _bottomInset = 24.0;

void main() {
  group('Android tab bar', () {
    Future<void> pumpApp(WidgetTester tester) async {
      tester.view.padding = FakeViewPadding(bottom: _bottomInset * tester.view.devicePixelRatio);
      addTearDown(tester.view.resetPadding);
      await tester.pumpWidget(
        await makeOfflineTestProviderScope(tester, child: const Application()),
      );
      await tester.pumpAndSettle();
    }

    BottomTab currentTab(WidgetTester tester) =>
        BottomTab.values[tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex];

    testWidgets('every corner of a cell selects its tab, down to the edge of the screen', (
      tester,
    ) async {
      await pumpApp(tester);
      final bar = tester.getRect(find.byType(NavigationBar));
      final screen = tester.getRect(find.byType(Application));
      expect(bar.bottom, screen.bottom);
      expect(bar.width, screen.width);
      expect(bar.height, greaterThan(_bottomInset + 48.0));

      final width = bar.width / BottomTab.values.length;
      for (final tab in BottomTab.values) {
        final cell = Rect.fromLTWH(
          bar.left + tab.index * width,
          bar.top,
          width,
          bar.height,
        ).deflate(1.0);
        for (final corner in [cell.topLeft, cell.topRight, cell.bottomLeft, cell.bottomRight]) {
          // From another tab, so that each tap has to change it.
          final other = tab == BottomTab.home ? BottomTab.more : BottomTab.home;
          await tester.tapAt(bar.topLeft + Offset((other.index + 0.5) * width, 20.0));
          await tester.pumpAndSettle();
          expect(currentTab(tester), other);

          await tester.tapAt(corner);
          await tester.pumpAndSettle();
          expect(currentTab(tester), tab, reason: 'tap at $corner');
        }
      }
    });

    testWidgets('a press held for a moment selects the tab', (tester) async {
      await pumpApp(tester);
      final gesture = await tester.startGesture(tester.getCenter(find.text('Tools')));
      await tester.pump(const Duration(milliseconds: 800));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(currentTab(tester), BottomTab.tools);
      expect(find.byType(ToolsTabScreen), findsOneWidget);
    });

    testWidgets('reacts while a screen hiding it is being popped', (tester) async {
      await pumpApp(tester);
      final navigator = homeNavigatorKey.currentState!;
      navigator.pushHidingTabBar(
        MaterialPageRoute<void>(builder: (_) => const Text('full screen')),
      );
      await tester.pumpAndSettle();
      final more = tester.getCenter(find.text('More', skipOffstage: false));
      await tester.tapAt(more);
      await tester.pumpAndSettle();
      expect(currentTab(tester), BottomTab.home);

      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(more);
      await tester.pumpAndSettle();
      expect(currentTab(tester), BottomTab.more);
      expect(find.byType(MoreTabScreen), findsOneWidget);
    });
  });

  testWidgets('More has the Watch, Articles and Forum entries, disabled offline', (tester) async {
    await tester.pumpWidget(await makeOfflineTestProviderScope(tester, child: const Application()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    for (final title in ['Watch', 'Articles', 'Forum']) {
      expect(tester.widget<ListTile>(find.widgetWithText(ListTile, title)).enabled, isFalse);
    }
    expect(find.widgetWithText(ListTile, 'Board editor'), findsNothing);
  });
}
