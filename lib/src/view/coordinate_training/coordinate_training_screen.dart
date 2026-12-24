import 'dart:async';
import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/coordinate_training/coordinate_training_controller.dart';
import 'package:lichess_mobile/src/model/coordinate_training/coordinate_training_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/coordinate_training/coordinate_display.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

class const CoordinateTrainingScreen({super.key}) extends StatelessWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const CoordinateTrainingScreen());
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      appBar: PlatformAppBar(title: Text(context.l10n.coordinatesCoordinateTraining)),
      body: const _Body(),
    );
  }
}

class const _Body() extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  Square? highlightLastGuess;

  Timer? highlightTimer;

  @override
  void dispose() {
    super.dispose();
    highlightTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(coordinateTrainingControllerProvider);
    final trainingPrefs = ref.watch(coordinateTrainingPreferencesProvider);

    final IMap<Square, SquareHighlight> squareHighlights = <Square, SquareHighlight>{
      if (trainingState.trainingActive)
        if (trainingPrefs.mode == TrainingMode.findSquare) ...{
          if (highlightLastGuess != null) ...{
            highlightLastGuess!: SquareHighlight(
              details: HighlightDetails(
                solidColor:
                    (trainingState.lastGuess == Guess.correct
                            ? context.lichessColors.green
                            : context.lichessColors.red)
                        .withValues(alpha: 0.5),
              ),
            ),
          },
        } else ...{
          trainingState.currentCoord!: SquareHighlight(
            details: HighlightDetails(
              solidColor: context.lichessColors.green.withValues(alpha: 0.5),
            ),
          ),
        },
    }.lock;

    return SafeArea(
      child: BoardTableLayout(
        hasHands: false,
        minBottomHeight: _TimeBar.height + _TrainingPanel.heightOf(context),
        boardBuilder: (layout) => Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            _TrainingBoard(
              layout: layout,
              orientation: trainingState.orientation,
              squareHighlights: squareHighlights,
              onGuess: _onGuess,
            ),
            _TimeBar(
              maxWidth: layout.boardWidth,
              timeFractionElapsed: trainingState.timeFractionElapsed,
              color: trainingState.lastGuess == Guess.incorrect
                  ? context.lichessColors.red
                  : context.lichessColors.green,
            ),
          ],
        ),
        bottom: const _TrainingPanel(),
        side: const _TrainingPanel(),
      ),
    );
  }

  void _onGuess(Square square) {
    ref.read(coordinateTrainingControllerProvider.notifier).guessCoordinate(square);

    setState(() {
      highlightLastGuess = square;

      highlightTimer?.cancel();
      highlightTimer = Timer(const Duration(milliseconds: 200), () {
        setState(() {
          highlightLastGuess = null;
        });
      });
    });
  }
}

class const _TimeBar({
  required final double maxWidth,
  required final double? timeFractionElapsed,
  required final Color color,
}) extends StatelessWidget {
  static const height = 12.0;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: maxWidth * (timeFractionElapsed ?? 0.0),
        height: height,
        child: ColoredBox(color: color),
      ),
    );
  }
}

class const _TrainingPanel() extends ConsumerWidget {
  static const _spacing = 8.0;

  static double _rowHeightOf(BuildContext context) =>
      math.max(kMinInteractiveDimension, MediaQuery.textScalerOf(context).scale(36.0));

  static double heightOf(BuildContext context) => 3 * _rowHeightOf(context) + 4 * _spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainingState = ref.watch(coordinateTrainingControllerProvider);
    final trainingPrefs = ref.watch(coordinateTrainingPreferencesProvider);
    final controller = ref.read(coordinateTrainingControllerProvider.notifier);
    final prefsNotifier = ref.read(coordinateTrainingPreferencesProvider.notifier);
    final isActive = trainingState.trainingActive;
    final score = isActive ? trainingState.score : trainingState.lastScore;
    final rowHeight = _rowHeightOf(context);

    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480.0),
          child: Column(
            mainAxisSize: .min,
            spacing: _spacing,
            children: [
              SizedBox(
                height: rowHeight,
                child: _OptionSelector(
                  label: context.l10n.side,
                  choices: SideChoice.values,
                  selected: trainingPrefs.sideChoice,
                  choiceLabel: (choice) => Text(
                    choice.label(context.l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onSelected: isActive ? null : prefsNotifier.setSideChoice,
                ),
              ),
              SizedBox(
                height: rowHeight,
                child: _OptionSelector(
                  label: context.l10n.time,
                  choices: TimeChoice.values,
                  selected: trainingPrefs.timeChoice,
                  choiceLabel: (choice) => choice.label(context.l10n),
                  onSelected: isActive ? null : prefsNotifier.setTimeChoice,
                ),
              ),
              SizedBox(
                height: rowHeight,
                child: Row(
                  crossAxisAlignment: .stretch,
                  spacing: _spacing,
                  children: [
                    if (score != null)
                      _Score(
                        score: score,
                        color: trainingState.lastGuess == Guess.incorrect
                            ? context.lichessColors.red
                            : context.lichessColors.green,
                      ),
                    Expanded(
                      child: isActive
                          ? FilledButton.tonal(
                              onPressed: controller.abortTraining,
                              child: Text(context.l10n.mobileAbortTraining),
                            )
                          : FilledButton(
                              onPressed: () =>
                                  controller.startTraining(trainingPrefs.timeChoice.duration),
                              child: Text(context.l10n.coordinatesStartTraining),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _OptionSelector<T extends Object>({
  required final String label,
  required final List<T> choices,
  required final T selected,
  required final Widget Function(T choice) choiceLabel,

  /// Null when the option cannot be changed.
  required final void Function(T choice)? onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: SegmentedButton<T>(
        segments: [
          for (final choice in choices) ButtonSegment(value: choice, label: choiceLabel(choice)),
        ],
        selected: {selected},
        showSelectedIcon: false,
        expandedInsets: EdgeInsets.zero,
        onSelectionChanged: onSelected != null ? (choices) => onSelected!(choices.first) : null,
      ),
    );
  }
}

class const _Score({required final Color color, required final int score}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 64.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      alignment: Alignment.center,
      decoration: ShapeDecoration(shape: const StadiumBorder(), color: color),
      child: Text(
        score.toString(),
        style: Styles.bold.copyWith(color: Colors.white, fontSize: 24.0),
      ),
    );
  }
}

class const _TrainingBoard({
  required final BoardLayout layout,
  required final Side orientation,
  required final void Function(Square) onGuess,
  required final IMap<Square, SquareHighlight> squareHighlights,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TrainingBoard> createState() => _TrainingBoardState();
}

class _TrainingBoardState() extends ConsumerState<_TrainingBoard> {
  @override
  Widget build(BuildContext context) {
    final trainingPrefs = ref.watch(coordinateTrainingPreferencesProvider);
    final trainingState = ref.watch(coordinateTrainingControllerProvider);

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            StaticShogiboard(
              width: widget.layout.boardWidth,
              sfen: kInitialSfen,
              squareHighlights: widget.squareHighlights.unlock,
              orientation: widget.orientation,
              settings: StaticShogiboardSettings.fromBoardSettings(
                ref.watchBoardSettings(context).forPlay(context).copyWith(enableCoordinates: false),
              ),
              onTouchedSquare: (square) {
                if (trainingState.trainingActive && trainingPrefs.mode == TrainingMode.findSquare) {
                  widget.onGuess(square);
                }
              },
            ),
            if (trainingState.trainingActive && trainingPrefs.mode == TrainingMode.findSquare)
              CoordinateDisplay(
                currentCoord: trainingState.currentCoord!,
                nextCoord: trainingState.nextCoord!,
              ),
          ],
        ),
      ],
    );
  }
}
