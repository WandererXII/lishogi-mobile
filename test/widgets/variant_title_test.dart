import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/widgets/variant_title.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

void main() {
  Future<void> pumpTitle(WidgetTester tester, Variant variant, {double width = 200}) async {
    final app = await makeTestProviderScope(
      tester,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: VariantTitle(
                variant: variant,
                title: const Text('Title'),
                subtitle: const Text('A subtitle that is much longer than the app bar'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
  }

  testWidgets('standard shogi has the plain title', (tester) async {
    await pumpTitle(tester, Variant.standard);
    expect(find.text('Title'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  for (final variant in Variant.values.where((v) => v != Variant.standard)) {
    testWidgets('${variant.name} has its icon and its name, and explains itself', (tester) async {
      await pumpTitle(tester, variant);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.byIcon(variant.icon), findsOneWidget);
      expect(find.text(variant.label(l10n)), findsOneWidget);
      expect(find.text('Title'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(VariantTitle));
      await tester.pumpAndSettle();
      expect(find.text(variant.description(l10n)), findsOneWidget);
    });
  }

  testWidgets('is the same in the analysis and in the board editor', (tester) async {
    for (final screen in [
      const AnalysisScreen(options: AnalysisOptions.standalone(variant: Variant.annanshogi)),
      const BoardEditorScreen(
        params: (initialVariant: Variant.annanshogi, initialSfen: null, initialOrientation: null),
      ),
    ]) {
      await tester.pumpWidget(await makeTestProviderScopeApp(tester, home: screen));
      await tester.pumpAndSettle();
      expect(find.byIcon(Variant.annanshogi.icon), findsOneWidget);
      expect(find.text('Annanshogi'), findsWidgets);
    }
  });
}
