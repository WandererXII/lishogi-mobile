import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:material_ui/material_ui.dart';

typedef AcplChartParams = ({
  /// The evaluation data points to display on the chart
  IList<ExternalEval> acplChartData,

  /// The ply number at the root of the analysis tree
  int rootPly,

  /// The ply number of the current position being viewed
  int currentNodePly,

  /// Whether the current node is on the main line
  bool isOnMainline,

  /// Callback when user taps/drags to jump to a specific node
  void Function(int nodeIndex) onJumpToNode,
});

/// A chart displaying average centipawn loss (ACPL) analysis over the course of a game.
///
/// This widget shows the evaluation curve for the game, with a line at the
/// current position.
class const AcplChart({required final AcplChartParams params, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mainLineColor = Theme.of(context).colorScheme.secondary;
    final brightness = Theme.of(context).brightness;
    final sente = Theme.of(context).colorScheme.surfaceContainerHighest;
    final gote = Theme.of(context).colorScheme.outline;
    // Note: below/above are inverted in fl_chart
    final belowLineColor = brightness == .light ? sente : gote;
    final aboveLineColor = brightness == .light ? gote : sente;

    final spots = params.acplChartData
        .mapIndexed((i, e) => FlSpot(i.toDouble(), e.winningChances(Side.sente)))
        .toList(growable: false);

    return Center(
      child: AspectRatio(
        aspectRatio: 3.9,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The chart is drawn without axis titles or border, so the spots span the full
              // width of the constraints.
              void jumpToOffset(Offset offset) {
                if (spots.length < 2) return;
                final index = (offset.dx / constraints.maxWidth * (spots.length - 1)).round().clamp(
                  0,
                  spots.length - 1,
                );
                params.onJumpToNode(index);
              }

              return Semantics(
                label: context.l10n.advantage,
                child: GestureDetector(
                  behavior: .opaque,
                  onTapUp: (details) => jumpToOffset(details.localPosition),
                  onHorizontalDragUpdate: (details) => jumpToOffset(details.localPosition),
                  child: LineChart(
                    LineChartData(
                      lineTouchData: const LineTouchData(enabled: false),
                      minY: -1.0,
                      maxY: 1.0,
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: false,
                          barWidth: 1,
                          color: mainLineColor.withValues(alpha: 0.7),
                          aboveBarData: BarAreaData(
                            show: true,
                            color: aboveLineColor,
                            applyCutOffY: true,
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: belowLineColor,
                            applyCutOffY: true,
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          if (params.isOnMainline)
                            VerticalLine(
                              x: (params.currentNodePly - 1 - params.rootPly).toDouble(),
                              color: mainLineColor,
                              strokeWidth: 1.0,
                            ),
                        ],
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(show: false),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
