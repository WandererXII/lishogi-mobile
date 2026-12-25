import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_board.dart';
import 'package:lichess_mobile/src/widgets/node_shapes.dart';
import 'package:shogiground/shogiground.dart';

class const GameAnalysisBoard({
  required final AnalysisOptions options,
  required super.layout,
  super.boardRadius,
  final bool shouldReplaceChildOnUserMove = false,
}) extends AnalysisBoard {
  @override
  ConsumerState<GameAnalysisBoard> createState() => _GameAnalysisBoardState();
}

class _GameAnalysisBoardState()
    extends AnalysisBoardState<GameAnalysisBoard, AnalysisState, AnalysisPrefs> {
  @override
  AnalysisState? readCurrentState() => ref.read(analysisControllerProvider(widget.options)).value;

  @override
  void listenToStateChanges(void Function(AnalysisState? prev, AnalysisState? next) listener) =>
      ref.listenManual<AnalysisState?>(
        analysisControllerProvider(widget.options).select((v) => v.value),
        listener,
      );

  @override
  AnalysisState get analysisState =>
      ref.watch(analysisControllerProvider(widget.options)).requireValue;

  @override
  EngineEvaluationFilters get engineEvaluationFilters =>
      (context: analysisState.evaluationContext, path: analysisState.currentPath);

  @override
  String computeSfen(AnalysisState state) => state.currentPosition.sfen;

  @override
  AnalysisPrefs get analysisPrefs => ref.watch(analysisPreferencesProvider);

  @override
  bool get showEndgameGlyphs => !analysisState.currentNode.hasChild;

  @override
  bool get showAnnotations =>
      analysisState.isComputerAnalysisAllowed &&
      analysisState.isServerAnalysisEnabled &&
      analysisPrefs.showAnnotations;

  @override
  void onUserMove(MoveOrDrop move) => ref
      .read(analysisControllerProvider(widget.options).notifier)
      .onUserMove(move, shouldReplace: widget.shouldReplaceChildOnUserMove);

  @override
  ISet<Shape> get extraShapes {
    final shapes = ref.watch(
      analysisControllerProvider(widget.options).select((s) => s.requireValue.currentNode.shapes),
    );
    final pieceAssets = ref
        .watch(boardPreferencesProvider.select((p) => p.pieceSetFor(widget.layout.rule)))
        .assets;
    return shapes.expand((shape) => shape.toBoardShapes(pieceAssets)).toISet();
  }
}
