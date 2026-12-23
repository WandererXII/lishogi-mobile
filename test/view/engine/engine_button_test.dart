import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassPopover;
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/engine/fake_engine.dart';
import 'test_engine_app.dart';

void main() {
  testWidgets('Engine button is not displayed if computer analysis is not allowed', (tester) async {
    await makeEngineTestApp(tester, isComputerAnalysisAllowed: false);
    expect(find.byType(EngineButton), findsNothing);
  });

  testWidgets('Engine starts immediately after the request eval delay', (tester) async {
    // loads a finished game, disable cloud eval because it is usually not available in mid/end game
    await makeEngineTestApp(tester, isCloudEvalEnabled: false, gameId: kResignedGameId);

    expect(find.byType(CircularProgressIndicator), findsOne);
    // wait for the game to be loaded
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(Shogiboard), findsOne);
    expect(find.byType(EngineButton), findsOne);

    // engine not yet started, so it still displays initial state
    expect(find.widgetWithText(EngineButton, '-'), findsOne);

    // wait for engine
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
    expect(find.widgetWithText(EngineButton, '16'), findsOne);
  });

  testWidgets('No engine is started when the user has turned the engine off', (tester) async {
    final engine = FakeEngine();
    await makeEngineTestApp(
      tester,
      isEngineEnabled: false,
      isCloudEvalEnabled: false,
      gameId: kResignedGameId,
      engine: engine,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);

    // Opening a screen with the engine off asks for no evaluation, so no engine is ever created:
    // an engine nobody is going to use must not be started, on this screen or the next.
    expect(engine.startCount, 0);
  });

  testWidgets('No engine is started for a position it cannot take', (tester) async {
    final engine = FakeEngine();
    await makeEngineTestApp(
      tester,
      sfen: '4k4/9/9/9/9/9/9/9/4K4 b 9R 1',
      isCloudEvalEnabled: false,
      engine: engine,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);

    expect(engine.startCount, 0);
    expect(find.byType(EngineButton), findsNothing);
  });

  testWidgets('The engine has nothing to do once a side is mated', (tester) async {
    final engine = FakeEngine();
    await makeEngineTestApp(
      tester,
      sfen: '4k4/4G4/4P4/9/9/9/9/9/4K4 w - 2',
      isCloudEvalEnabled: false,
      engine: engine,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);

    expect(engine.commands.where((command) => command.startsWith('go')), isEmpty);
    expect(find.widgetWithText(EngineButton, '-'), findsOne);
  });

  testWidgets('Long pressing the engine button opens the engine popup', (tester) async {
    await makeEngineTestApp(tester, isCloudEvalEnabled: false, gameId: kResignedGameId);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);

    await tester.longPress(
      find.descendant(of: find.byType(EngineButton), matching: find.byType(SemanticIconButton)),
    );
    await tester.pumpAndSettle();

    // The popup lists the engine in a ListTile, which needs a Material ancestor.
    expect(
      find.descendant(of: find.byType(ListTile), matching: find.textContaining('Fairy-Stockfish')),
      findsOne,
    );
  });

  testWidgets('The engine popup is an opaque glass popover on iOS', (tester) async {
    await makeEngineTestApp(tester, isCloudEvalEnabled: false, gameId: kResignedGameId);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);

    final popover = tester.widget<GlassPopover>(find.byType(GlassPopover));
    expect(popover.settings?.glassColor.a, 1.0);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
