import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/coordinate_training/coordinate_training_controller.dart';
import 'package:lichess_mobile/src/model/coordinate_training/coordinate_training_preferences.dart';
import 'package:lichess_mobile/src/view/coordinate_training/coordinate_training_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

/// Returns true if the board has a highlight on [square].
bool _boardHasHighlight(WidgetTester tester, Square square) {
  return findBoardHighlightPainter(tester).squareHighlights.containsKey(square);
}

/// The coordinates of [square] in the default notation, like 76 for the square 7f.
String _label(Square square) => '${square.name[0]}${square.name.codeUnitAt(1) - 96}';

void main() {
  group('Coordinate Training', () {
    testWidgets('Initial state when started in FindSquare mode', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const CoordinateTrainingScreen());
      await tester.pumpWidget(app);

      await tester.tap(find.text('Start training'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(StaticShogiboard)));
      final controllerProvider = coordinateTrainingControllerProvider;

      final trainingPrefsNotifier = container.read(coordinateTrainingPreferencesProvider.notifier);
      trainingPrefsNotifier.setMode(TrainingMode.findSquare);
      await tester.pumpAndSettle();

      expect(container.read(controllerProvider).score, 0);
      expect(container.read(controllerProvider).currentCoord, isNotNull);
      expect(container.read(controllerProvider).nextCoord, isNotNull);
      expect(container.read(controllerProvider).trainingActive, true);

      // Current and next coordinate prompt should be displayed
      expect(find.text(_label(container.read(controllerProvider).currentCoord!)), findsOneWidget);
      expect(find.text(_label(container.read(controllerProvider).nextCoord!)), findsOneWidget);
    });

    testWidgets('Tap wrong square', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const CoordinateTrainingScreen());
      await tester.pumpWidget(app);

      final container = ProviderScope.containerOf(tester.element(find.byType(StaticShogiboard)));
      final trainingPrefsNotifier = container.read(coordinateTrainingPreferencesProvider.notifier);
      trainingPrefsNotifier.setMode(TrainingMode.findSquare);
      trainingPrefsNotifier.setSideChoice(SideChoice.sente);

      await tester.tap(find.text('Start training'));
      await tester.pumpAndSettle();

      final controllerProvider = coordinateTrainingControllerProvider;

      final currentCoord = container.read(controllerProvider).currentCoord;
      final nextCoord = container.read(controllerProvider).nextCoord;

      final wrongCoord = Square.parse(currentCoord!.name == '5e' ? '5d' : '5e')!;

      await tester.tapAt(squareOffset(wrongCoord, tester.getRect(find.byType(StaticShogiboard))));
      await tester.pump();

      expect(container.read(controllerProvider).score, 0);
      expect(container.read(controllerProvider).currentCoord, currentCoord);
      expect(container.read(controllerProvider).nextCoord, nextCoord);
      expect(container.read(controllerProvider).trainingActive, true);

      expect(_boardHasHighlight(tester, wrongCoord), isTrue);

      await tester.pump(const Duration(milliseconds: 300));
      expect(_boardHasHighlight(tester, wrongCoord), isFalse);
    });

    testWidgets('Tap correct square', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const CoordinateTrainingScreen());
      await tester.pumpWidget(app);

      final container = ProviderScope.containerOf(tester.element(find.byType(StaticShogiboard)));
      final trainingPrefsNotifier = container.read(coordinateTrainingPreferencesProvider.notifier);
      trainingPrefsNotifier.setMode(TrainingMode.findSquare);
      trainingPrefsNotifier.setSideChoice(SideChoice.sente);

      final controllerProvider = coordinateTrainingControllerProvider;

      await tester.tap(find.text('Start training'));
      await tester.pumpAndSettle();

      final currentCoord = container.read(controllerProvider).currentCoord;
      final nextCoord = container.read(controllerProvider).nextCoord;

      await tester.tapAt(
        squareOffset(currentCoord!, tester.getRect(find.byType(StaticShogiboard))),
      );

      await tester.pump();

      expect(_boardHasHighlight(tester, currentCoord), isTrue);

      expect(container.read(controllerProvider).score, 1);
      expect(container.read(controllerProvider).currentCoord, nextCoord);
      expect(container.read(controllerProvider).trainingActive, true);

      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(_boardHasHighlight(tester, currentCoord), isFalse);

      expect(find.text(_label(container.read(controllerProvider).currentCoord!)), findsOneWidget);
      expect(find.text(_label(container.read(controllerProvider).nextCoord!)), findsOneWidget);
    });

    for (final size in const [Size(360, 640), Size(800, 1280), Size(640, 360)]) {
      testWidgets('the options are always on screen at $size, and locked during a run', (
        tester,
      ) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: const CoordinateTrainingScreen(),
          surfaceSize: size,
        );
        await tester.pumpWidget(app);
        final container = ProviderScope.containerOf(tester.element(find.byType(StaticShogiboard)));
        CoordinateTrainingPrefs prefs() => container.read(coordinateTrainingPreferencesProvider);

        await tester.tap(find.text('Gote').hitTestable());
        await tester.tap(find.byIcon(Icons.all_inclusive).hitTestable());
        await tester.pumpAndSettle();
        expect(prefs().sideChoice, SideChoice.gote);
        expect(prefs().timeChoice, TimeChoice.unlimited);

        await tester.tap(find.text('Start training').hitTestable());
        await tester.pump();
        expect(find.text('0'), findsOneWidget);
        await tester.tap(find.text('Sente').hitTestable());
        await tester.tap(find.text('30s').hitTestable());
        await tester.pump();
        expect(prefs().sideChoice, SideChoice.gote);
        expect(prefs().timeChoice, TimeChoice.unlimited);
        expect(container.read(coordinateTrainingControllerProvider).trainingActive, isTrue);
      });
    }
  });
}
