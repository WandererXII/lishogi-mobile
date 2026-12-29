import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:material_ui/material_ui.dart';

import '../test_helpers.dart';
import '../test_provider_scope.dart';

void main() {
  testWidgets('opens the menu and runs an action', variant: kPlatformVariant, (tester) async {
    var pressed = 0;

    final app = await makeTestProviderScopeApp(
      tester,
      home: PlatformScaffold(
        appBar: PlatformAppBar(
          title: const Text('Title'),
          actions: [
            ContextMenuIconButton(
              icon: const Icon(Icons.more_horiz),
              semanticsLabel: 'Menu',
              actions: [
                ContextMenuAction(
                  icon: Icons.settings,
                  label: 'Settings',
                  onPressed: () => pressed++,
                ),
              ],
            ),
          ],
        ),
        body: const SizedBox.shrink(),
      ),
    );

    await tester.pumpWidget(app);

    expect(find.text('Settings'), findsNothing);

    await tester.tap(find.byIcon(Icons.more_horiz).hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(pressed, 1);
  });

  testWidgets('marks the selected action with a check mark', variant: kPlatformVariant, (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: PlatformScaffold(
        appBar: PlatformAppBar(
          title: const Text('Title'),
          actions: [
            ContextMenuIconButton(
              icon: const Icon(Icons.more_horiz),
              semanticsLabel: 'Menu',
              actions: [
                ContextMenuAction(label: 'One day', onPressed: () {}),
                ContextMenuAction(label: 'One week', selected: true, onPressed: () {}),
              ],
            ),
          ],
        ),
        body: const SizedBox.shrink(),
      ),
    );

    await tester.pumpWidget(app);
    await tester.tap(find.byIcon(Icons.more_horiz).hitTestable());
    await tester.pumpAndSettle();

    // Before the label of each action, visible on the selected one only.
    final checks = find.byIcon(Icons.check);
    expect(checks, findsNWidgets(2));
    final selectedCheck = find.byWidgetPredicate(
      (widget) => widget is Icon && widget.icon == Icons.check && widget.color == null,
    );
    expect(selectedCheck, findsOneWidget);
    expect(
      tester.getCenter(selectedCheck).dx,
      lessThan(tester.getTopLeft(find.text('One week')).dx),
    );
    expect(
      tester.getCenter(selectedCheck).dy,
      moreOrLessEquals(tester.getCenter(find.text('One week')).dy, epsilon: 1.0),
    );
    // The invisible check keeps the labels aligned.
    expect(tester.getTopLeft(find.text('One day')).dx, tester.getTopLeft(find.text('One week')).dx);
  });

  testWidgets('reports the choices and the toggles to assistive technologies', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await makeTestProviderScopeApp(
      tester,
      home: PlatformScaffold(
        appBar: PlatformAppBar(
          title: const Text('Title'),
          actions: [
            ContextMenuIconButton(
              icon: const Icon(Icons.more_horiz),
              semanticsLabel: 'Menu',
              actions: [
                ContextMenuAction(label: 'One day', onPressed: () {}),
                ContextMenuAction(label: 'One week', selected: true, onPressed: () {}),
                ContextMenuSection(
                  actions: [
                    ContextMenuAction(label: 'Eval bar', toggled: true, onPressed: () {}),
                    ContextMenuAction(label: 'Arrows', toggled: false, onPressed: () {}),
                    ContextMenuAction(label: 'Share', onPressed: () {}),
                  ],
                ),
              ],
            ),
          ],
        ),
        body: const SizedBox.shrink(),
      ),
    );

    await tester.pumpWidget(app);
    await tester.tap(find.byIcon(Icons.more_horiz).hitTestable());
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('One week')),
      isSemantics(label: 'One week', hasSelectedState: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('One day')),
      isSemantics(label: 'One day', hasSelectedState: true, isSelected: false),
    );
    expect(
      tester.getSemantics(find.text('Eval bar')),
      isSemantics(label: 'Eval bar', hasCheckedState: true, isChecked: true),
    );
    expect(
      tester.getSemantics(find.text('Arrows')),
      isSemantics(label: 'Arrows', hasCheckedState: true, isChecked: false),
    );
    // Outside of a group of choices, an action is not a choice.
    expect(
      tester.getSemantics(find.text('Share')),
      isSemantics(label: 'Share', hasSelectedState: false, hasCheckedState: false),
    );
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(.iOS));

  testWidgets('shows a toggle, a titled section and a subtitle', variant: kPlatformVariant, (
    tester,
  ) async {
    var toggled = 0;
    String? picked;

    final app = await makeTestProviderScopeApp(
      tester,
      home: PlatformScaffold(
        appBar: PlatformAppBar(
          title: const Text('Title'),
          actions: [
            ContextMenuIconButton(
              icon: const Icon(Icons.more_horiz),
              semanticsLabel: 'Menu',
              actions: [
                ContextMenuAction(label: 'Eval bar', toggled: true, onPressed: () => toggled++),
                ContextMenuSection(
                  title: 'Filter',
                  actions: [
                    ContextMenuAction(label: 'All', selected: true, onPressed: () {}),
                    ContextMenuAction(
                      label: 'Team',
                      subtitle: 'All teams',
                      onPressed: () => picked = 'Team',
                    ),
                  ],
                ),
                ContextMenuAction(icon: Icons.share, label: 'Share', onPressed: () {}),
              ],
            ),
          ],
        ),
        body: const SizedBox.shrink(),
      ),
    );

    await tester.pumpWidget(app);
    await tester.tap(find.byIcon(Icons.more_horiz).hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('All teams'), findsOneWidget);

    final visibleChecks = find.byWidgetPredicate(
      (widget) => widget is Icon && widget.icon == Icons.check && widget.color == null,
    );
    if (debugDefaultTargetPlatformOverride == TargetPlatform.iOS) {
      // A checked circle before the toggle that is on, a check mark before the selected choice.
      expect(find.byIcon(CupertinoIcons.checkmark_circle_fill), findsOneWidget);
      expect(
        tester.getCenter(find.byIcon(CupertinoIcons.checkmark_circle_fill)).dx,
        lessThan(tester.getTopLeft(find.text('Eval bar')).dx),
      );
      expect(visibleChecks, findsOneWidget);
    } else {
      expect(tester.widget<CheckboxMenuButton>(find.byType(CheckboxMenuButton)).value, isTrue);
      expect(visibleChecks, findsOneWidget);
      // The check mark space is only in the group of choices: the icon of an action after it is
      // where the check marks are.
      expect(
        tester.getCenter(find.byIcon(Icons.share)).dx,
        moreOrLessEquals(tester.getCenter(visibleChecks).dx, epsilon: 1.0),
      );
    }
    // The check mark of the selected choice and the icons are before the labels.
    expect(
      tester.getCenter(visibleChecks.last).dx,
      lessThan(tester.getTopLeft(find.text('All')).dx),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.share)).dx,
      lessThan(tester.getTopLeft(find.text('Share')).dx),
    );

    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();
    expect(picked, 'Team');

    await tester.tap(find.byIcon(Icons.more_horiz).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eval bar'));
    await tester.pumpAndSettle();

    expect(toggled, 1);
  });

  group('ContextMenuRegion', () {
    Future<void> pumpRegion(WidgetTester tester, VoidCallback onCopy) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: PlatformScaffold(
          body: Center(
            child: ContextMenuRegion(
              actions: [ContextMenuAction(icon: Icons.copy, label: 'Copy', onPressed: onCopy)],
              child: const SizedBox(width: 200, height: 50, child: Text('Message')),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);
    }

    testWidgets('opens the menu on long press and runs an action', variant: kPlatformVariant, (
      tester,
    ) async {
      var pressed = 0;
      await pumpRegion(tester, () => pressed++);

      expect(find.text('Copy'), findsNothing);

      await tester.longPress(find.text('Message'));
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);

      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();

      expect(pressed, 1);
      expect(find.text('Copy'), findsNothing);
    });

    testWidgets('selects an action by sliding the long press onto it', variant: kPlatformVariant, (
      tester,
    ) async {
      var pressed = 0;
      await pumpRegion(tester, () => pressed++);

      final gesture = await tester.startGesture(tester.getCenter(find.text('Message')));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);

      // Only the iOS menu follows the finger; the Material menu waits for a tap.
      if (debugDefaultTargetPlatformOverride == TargetPlatform.iOS) {
        await gesture.moveTo(tester.getCenter(find.text('Copy')));
        await tester.pump();
        await gesture.up();
        await tester.pumpAndSettle();
        expect(pressed, 1);
      } else {
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
      }
    });
  });
}
