import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  testWidgets('EngineGauge shows 0.0 when eval is 0', (WidgetTester tester) async {
    final params = (
      isLocalEngineAvailable: true,
      orientation: Side.sente,
      position: Variant.standard.initialPosition.playUnchecked(MoveOrDrop.parse('7g7f')!),
      savedEval: null,
      serverEval: const ExternalEval(cp: 0, mate: null),
      filters: (
        context: EvaluationContext(
          id: const StringId('test'),
          variant: Variant.standard,
          initialPosition: Variant.standard.initialPosition,
        ),
        path: null,
      ),
    );

    final widget = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: SizedBox(height: 400, child: EngineGauge(params: params)),
      ),
    );

    await tester.pumpWidget(widget);
    // The gauge has an animation, we need to wait for it.
    await tester.pumpAndSettle();

    expect(find.text('0.0'), findsOneWidget);
  });

  testWidgets('EngineGauge shows 0.0 (no sign) for small positive eval', (
    WidgetTester tester,
  ) async {
    final params = (
      isLocalEngineAvailable: true,
      orientation: Side.sente,
      position: Variant.standard.initialPosition.playUnchecked(MoveOrDrop.parse('7g7f')!),
      savedEval: null,
      serverEval: const ExternalEval(cp: 2, mate: null),
      filters: (
        context: EvaluationContext(
          id: const StringId('test'),
          variant: Variant.standard,
          initialPosition: Variant.standard.initialPosition,
        ),
        path: null,
      ),
    );

    final widget = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: SizedBox(height: 400, child: EngineGauge(params: params)),
      ),
    );

    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    expect(find.text('0.0'), findsOneWidget);
    expect(find.text('+0.0'), findsNothing);
  });

  testWidgets('EngineGauge shows 0.0 when game is a draw', (WidgetTester tester) async {
    // The fourth occurrence of the initial position.
    Position drawPosition = Variant.standard.initialPosition;
    for (var i = 0; i < 3; i++) {
      for (final usi in ['2h3h', '8b7b', '3h2h', '7b8b']) {
        drawPosition = drawPosition.playUnchecked(MoveOrDrop.parse(usi)!);
      }
    }
    final params = (
      isLocalEngineAvailable: true,
      orientation: Side.sente,
      position: drawPosition,
      savedEval: null,
      serverEval: null,
      filters: (
        context: EvaluationContext(
          id: const StringId('test'),
          variant: Variant.standard,
          initialPosition: Variant.standard.initialPosition,
        ),
        path: null,
      ),
    );

    final widget = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: SizedBox(height: 400, child: EngineGauge(params: params)),
      ),
    );

    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    expect(find.text('0.0'), findsOneWidget);
  });
}
