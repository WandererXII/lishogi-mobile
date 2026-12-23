import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_state.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/view/engine/engine_lines.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../test_provider_scope.dart';

final _filters = (
  context: EvaluationContext(
    id: const StringId('test'),
    variant: Variant.standard,
    initialPosition: Variant.standard.initialPosition,
  ),
  path: null,
);

final _previousPositionEval = LocalEval(
  position: Variant.standard.initialPosition,
  depth: 20,
  nodes: 100000,
  millis: 1000,
  searchTime: const Duration(seconds: 1),
  threatMode: false,
  cp: 30,
  pvs: IList(const [
    PvData(moves: IListConst(['7g7f', '3c3d']), cp: 30),
  ]),
);

/// What the evaluator reports, set by each test.
final _evaluationProvider = NotifierProvider<_Evaluation, EngineEvaluationState>(_Evaluation.new);

class _Evaluation() extends Notifier<EngineEvaluationState> {
  @override
  EngineEvaluationState build() => PositionEvaluator.defaultState;

  EngineEvaluationState get evaluation => state;

  set evaluation(EngineEvaluationState evaluation) => state = evaluation;
}

class _AnalysisState() implements CommonAnalysisState {
  @override
  Position? get currentPosition => Variant.standard.initialPosition;

  @override
  AnalysisCurrentNodeInterface get currentNode => _Node();

  @override
  bool get engineInThreatMode => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Node() implements AnalysisCurrentNodeInterface {
  @override
  ClientEval? get eval => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<ProviderContainer> _pumpLines(WidgetTester tester) async {
  final app = await makeTestProviderScopeApp(
    tester,
    defaultPreferences: {
      PrefCategory.engineEvaluation.storageKey: jsonEncode(
        EngineEvaluationPrefState.defaults.copyWith(numEvalLines: 2).toJson(),
      ),
    },
    overrides: {
      engineEvaluationProvider: engineEvaluationProvider.overrideWith(
        (ref, _) => ref.watch(_evaluationProvider),
      ),
    },
    authUser: fakeAuthUser,
    home: Scaffold(
      body: EngineLines(filters: _filters, onTapMove: (_) {}, analysisState: _AnalysisState()),
    ),
  );
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(EngineLines)));
}

EngineEvaluationState _evaluation({
  AsyncValue<String?> engine = const AsyncData('engine'),
  LocalEval? eval,
}) => (engine: engine, eval: eval, isComputing: true, currentWork: null);

void main() {
  testWidgets('A local engine keeps the last lines while the next ones load', (tester) async {
    final container = await _pumpLines(tester);
    final evaluation = container.read(_evaluationProvider.notifier);
    evaluation.evaluation = _evaluation(eval: _previousPositionEval);
    await tester.pump();
    evaluation.evaluation = _evaluation();
    await tester.pump();

    expect(find.textContaining('P-76'), findsOne);
    expect(find.text('Loading engine...'), findsNothing);
  });
}
