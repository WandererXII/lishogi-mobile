import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const androidOnly = TargetPlatformVariant({TargetPlatform.android});
  const iOSOnly = TargetPlatformVariant({TargetPlatform.iOS});

  // The ripple is painted by the Material of the button, not by the one of the Scaffold, which is
  // hidden by the opaque background.
  Future<void> press(WidgetTester tester, Widget button) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Scaffold(
          body: ColoredBox(
            color: Colors.white,
            child: Center(child: button),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(tester.getCenter(find.byType(button.runtimeType)));
    addTearDown(gesture.up);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Finder materialOf(Type button) =>
      find.descendant(of: find.byType(button), matching: find.byType(Material));

  for (final foreground in [false, true]) {
    testWidgets('TapRipple (foreground: $foreground) shows a ripple when pressed', (tester) async {
      await press(
        tester,
        TapRipple(
          onTap: () {},
          foreground: foreground,
          child: const SizedBox.square(dimension: 100.0),
        ),
      );
      expect(Material.of(tester.element(find.byType(InkWell))), paints..circle());
      expect(materialOf(TapRipple), findsOneWidget);
    }, variant: androidOnly);
  }

  testWidgets('OpacityButton shows a ripple when pressed', (tester) async {
    await press(
      tester,
      OpacityButton(onPressed: () {}, child: const SizedBox.square(dimension: 100.0)),
    );
    expect(Material.of(tester.element(find.byType(InkWell))), paints..circle());
    expect(materialOf(OpacityButton), findsOneWidget);
  }, variant: androidOnly);

  testWidgets('OpacityButton changes its opacity on iOS, without a ripple', (tester) async {
    await press(
      tester,
      OpacityButton(onPressed: () {}, child: const SizedBox.square(dimension: 100.0)),
    );
    expect(find.byType(InkWell), findsNothing);
    expect(tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity, 0.5);
  }, variant: iOSOnly);

  testWidgets('TapRipple calls onTap and keeps the text style around it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DefaultTextStyle(
            style: const TextStyle(fontSize: 33.0),
            maxLines: 1,
            overflow: .ellipsis,
            child: TapRipple(onTap: () => taps++, child: const Text('Title')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Title'));
    expect(taps, 1);
    final style = DefaultTextStyle.of(tester.element(find.text('Title')));
    expect(style.style.fontSize, 33.0);
    expect(style.maxLines, 1);
    expect(style.overflow, TextOverflow.ellipsis);
  }, variant: androidOnly);
}
