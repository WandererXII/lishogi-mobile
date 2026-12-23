import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_state.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:material_ui/material_ui.dart';

const kEngineLineHeight = 24.0;
const kEngineLineFontSize = 11.0;

class const EngineLines({
  required final EngineEvaluationFilters filters,
  required final void Function(MoveOrDrop move) onTapMove,
  required final CommonAnalysisState analysisState,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<EngineLines> createState() => _EngineLinesState();
}

class _EngineLinesState() extends ConsumerState<EngineLines> {
  ClientEval? lastEval;

  @override
  Widget build(BuildContext context) {
    final numEvalLines = ref.watch(
      engineEvaluationPreferencesProvider.select((p) => p.numEvalLines),
    );
    final evaluation = ref.watch(engineEvaluationProvider(widget.filters));
    final eval = pickBestClientEval(
      localEval: evaluation.eval,
      savedEval: widget.analysisState.currentNode.eval,
    );
    // save the last eval to display when the current eval is not yet available to avoid flickering
    if (eval != null) lastEval = eval;

    final emptyLines = List.filled(numEvalLines, Engineline.empty());

    final evalOrLastEval = eval ?? lastEval;

    final content =
        widget.analysisState.currentPosition?.isEnd() != false &&
            !widget.analysisState.engineInThreatMode
        ? emptyLines
        : (evalOrLastEval != null
              ? evalOrLastEval.pvs
                    .take(numEvalLines)
                    .map(
                      (pv) => Engineline(
                        eval != null ? widget.onTapMove : null,
                        evalOrLastEval.position,
                        pv,
                      ),
                    )
                    .toList()
              : emptyLines);

    if (content.length < numEvalLines) {
      final padding = List.filled(numEvalLines - content.length, Engineline.empty());
      content.addAll(padding);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: content,
    );
  }
}

class Engineline extends ConsumerWidget {
  const new(this.onTapMove, this.fromPosition, this.pvData);

  new empty()
    : onTapMove = null,
      pvData = const PvData(moves: IListConst([])),
      fromPosition = Variant.standard.initialPosition;

  final void Function(MoveOrDrop move)? onTapMove;
  final Position fromPosition;
  final PvData pvData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (pvData.moves.isEmpty) {
      return const SizedBox(height: kEngineLineHeight, child: SizedBox.shrink());
    }

    final notation = ref.watch(moveNotationProvider);
    final line = lineText(
      notation,
      fromPosition,
      pvData.moves.map(MoveOrDrop.parse).nonNulls,
    ).mapIndexed((i, move) => '${fromPosition.moveNumber + i}. $move').join(' ');
    final evalString = pvData.evalString;

    return InkWell(
      onTap: () {
        final move = MoveOrDrop.parse(pvData.moves[0]);
        if (move != null) onTapMove?.call(move);
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kEngineLineHeight),
        child: Padding(
          padding: const EdgeInsets.all(2.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: pvData.winningSide == Side.gote
                      ? EngineGauge.goteColor(context)
                      : EngineGauge.senteColor(context),
                  borderRadius: BorderRadius.circular(4.0),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                child: Text(
                  evalString,
                  style: TextStyle(
                    color: pvData.winningSide == Side.gote ? Colors.black : Colors.white,
                    fontSize: kEngineLineFontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: Text(
                  line,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(color: textShade(context, onTapMove == null ? 0.8 : 1.0)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
