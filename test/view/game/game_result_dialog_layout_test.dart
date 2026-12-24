import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/view/game/game_result_dialog_layout.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  // As much as a dialog can have.
  const labels = ['Back to tournament', 'Pause', 'Rematch', 'New opponent', 'Analysis board'];

  for (final (name, size, textScale) in [
    ('phone', const Size(360, 640), 1.0),
    ('phone, large text', const Size(360, 640), 1.5),
    ('landscape', const Size(640, 360), 1.0),
    ('landscape, large text', const Size(640, 360), 1.5),
  ]) {
    testWidgets('shows everything on a small screen: $name', (tester) async {
      final pressed = <String>[];
      final app = await makeTestProviderScopeApp(
        tester,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(
            body: GameResultDialogLayout(
              result: const GameResultData(
                outcome: .loss,
                headline: 'Defeat',
                reason: 'Shitate resigned after a long and difficult game',
                facts: ['123 moves', '10|30'],
              ),
              rating: (value: '1500?', diff: -12),
              message: 'Your opponent wants to play a new game with you',
              actions: [
                for (final label in labels)
                  GameResultAction(label: label, onPressed: () => pressed.add(label)),
              ],
              onShare: () => pressed.add('Share'),
            ),
          ),
        ),
        surfaceSize: size,
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Defeat').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Close').hitTestable(), findsOneWidget);

      expect(find.textContaining('1500?', findRichText: true), findsOneWidget);
      for (final label in labels) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
      }
      expect(pressed, labels);

      // The buttons in the corners don't scroll away.
      await tester.tap(find.byIcon(Icons.share_outlined));
      expect(pressed.last, 'Share');

      final dialog = tester.getRect(find.byType(SingleChildScrollView).first);
      expect(dialog.left, greaterThanOrEqualTo(0));
      expect(dialog.right, lessThanOrEqualTo(size.width));
      expect(dialog.bottom, lessThanOrEqualTo(size.height));
    }, variant: kPlatformVariant);
  }

  testWidgets('the first action that can be the main one is, the others are tonal', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: GameResultDialogLayout(
          result: const GameResultData(outcome: .win, headline: 'Victory'),
          actions: [
            GameResultAction(label: 'Cancel rematch offer', primary: false, onPressed: () {}),
            GameResultAction(label: 'New opponent', onPressed: () {}),
            const GameResultAction(label: 'Analysis board', onPressed: null),
          ],
        ),
      ),
    );
    await tester.pumpWidget(app);

    Color? background(String label) => tester
        .widget<Material>(
          find
              .descendant(
                of: find.widgetWithText(FilledButton, label),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    final colorScheme = ColorScheme.of(tester.element(find.byType(GameResultDialogLayout)));
    expect(background('New opponent'), colorScheme.primary);
    expect(background('Cancel rematch offer'), colorScheme.secondaryContainer);
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Analysis board')).onPressed,
      isNull,
    );
  });
}
