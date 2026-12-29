import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_level_state.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_score.dart';
import 'package:lichess_mobile/src/model/learn/learn_stage_controller.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/learn/learn_piece_choice.dart';
import 'package:lichess_mobile/src/view/learn/learn_screen.dart';
import 'package:lichess_mobile/src/view/settings/sound_toggle_button.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart' show kMinSideTableWidth;
import 'package:lichess_mobile/src/widgets/glass_modal.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// Plays the levels of a learn stage.
class const LearnStageScreen({required final LearnStage stage, super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute(LearnStage stage) {
    return buildScreenRoute(screen: LearnStageScreen(stage: stage));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return WakelockWidget(
      child: PlatformScaffold(
        extendBodyBehindAppBar: false,
        appBar: PlatformAppBar(
          compactButtons: true,
          title: Text(stage.title(context.l10n)),
          actionsBuilder: (context, ref) => [soundToggleButton(ref)],
        ),
        // The controller reads the saved progress to pick the level to start with.
        body: switch (ref.watch(learnProgressProvider)) {
          AsyncData() => _Body(stage: stage),
          AsyncError(:final error) => Center(child: Text('Could not load progress: $error')),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }
}

class const _Body({required final LearnStage stage}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  late final ShogiboardController _boardController;

  @override
  void initState() {
    super.initState();
    final provider = learnStageControllerProvider(widget.stage);
    _boardController = ShogiboardController(game: _gameData(ref.read(provider).level));
    ref.listenManual(provider.select((s) => s.level), (prev, level) {
      // A new level replaces the position without animation.
      final isNewLevel =
          prev?.level != level.level || level.moves.length < (prev?.moves.length ?? 0);
      if (prev?.level != level.level) _boardController.resetZoom();
      _boardController.updatePosition(_gameData(level), animate: !isNewLevel, resetPremove: true);
    });
  }

  @override
  void dispose() {
    _boardController.dispose();
    super.dispose();
  }

  GameData _gameData(LearnLevelState level) => GameData(
    rule: level.position.rule,
    sfen: level.displayPosition.sfen,
    playerSide: level.isPlayerTurn
        ? (level.level.side == Side.sente ? PlayerSide.sente : PlayerSide.gote)
        : PlayerSide.none,
    sideToMove: level.level.side,
    validMoves: level.playerMoveDests,
    validDrops: level.playerDropDests,
    lastMove: level.lastMove,
    checks: level.checks,
  );

  @override
  Widget build(BuildContext context) {
    final provider = learnStageControllerProvider(widget.stage);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    return Stack(
      children: [
        SafeArea(
          child: _StageLayout(
            stage: widget.stage,
            levels: _LevelStrip(state: state),
            content: state.level.level.isPieceChoice
                ? LearnPieceChoice(
                    goal: state.level.goal(context.l10n),
                    onDone: controller.completePieceChoice,
                  )
                : null,
            instructionsBuilder: (style) => _Instructions(state: state, style: style),
            boardBuilder: (layout) => _LearnBoard(
              layout: layout,
              level: state.level,
              controller: _boardController,
              settings: ref
                  .watchBoardSettings(context)
                  .forPlay(context)
                  .copyWith(enablePremoves: false),
              onMove: controller.onUserMove,
            ),
          ),
        ),
        if (state.starting)
          _Overlay(
            onDismiss: controller.hideIntro,
            child: _StageIntro(stage: widget.stage, onStart: controller.hideIntro),
          )
        else if (state.stageCompleted)
          _Overlay(child: _StageComplete(stage: widget.stage)),
      ],
    );
  }
}

/// Fits the levels, the board and the instructions of a [stage] in the screen, without scrolling.
///
/// The sizes are the same for all the levels of the stage: room is made for the longest goal, and the
/// board takes what is left.
class const _StageLayout({
  required final LearnStage stage,
  required final Widget levels,

  /// Replaces the board and the instructions.
  final Widget? content,
  required final Widget Function(TextStyle style) instructionsBuilder,
  required final Widget Function(BoardLayout layout) boardBuilder,
}) extends ConsumerWidget {
  /// The font sizes of the goal, the largest one that fits is used.
  static const _fontSizes = [18.0, 17.0, 16.0, 15.0, 14.0];

  /// The largest width of the levels and of the goal in portrait.
  static const _maxTextWidth = 600.0;
  static const _padding = 12.0;
  static const _verticalPadding = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (hasBorder, textDirection) = ref.watch(
      boardPreferencesProvider.select(
        (prefs) => (prefs.showBorder, prefs.landscapeBoardPosition.textDirection),
      ),
    );
    final hasHands = stage.levels.any((level) => level.hasHands);
    // The button to retry must fit too.
    final minTextHeight = math.max(
      kMinInteractiveDimension,
      MediaQuery.textScalerOf(context).scale(40.0),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final BoxConstraints(:maxWidth, :maxHeight) = constraints;

        if (content case final content?) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
            child: Column(
              spacing: _verticalPadding,
              children: [
                SizedBox(width: math.min(_maxTextWidth, maxWidth - 2 * _padding), child: levels),
                Expanded(child: content),
              ],
            ),
          );
        }

        if (maxWidth > maxHeight) {
          final board = BoardLayout.fit(
            maxWidth:
                math.max(maxWidth / kGoldenRatio, maxWidth - kMinSideTableWidth) - 2 * _padding,
            maxHeight: maxHeight - 2 * _verticalPadding,
            placement: hasHands ? .beside : .none,
            hasBorder: hasBorder,
          );
          final sideWidth = maxWidth - board.size.width - 3 * _padding;
          final (:style, height: _) = _fitGoals(
            context,
            maxWidth: sideWidth,
            maxHeight:
                maxHeight -
                _LevelStrip.heightFor(stage.levels.length, sideWidth) -
                3 * _verticalPadding,
          );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: _padding, vertical: _verticalPadding),
            child: Row(
              textDirection: textDirection,
              spacing: _padding,
              children: [
                boardBuilder(board),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: _verticalPadding,
                    children: [
                      levels,
                      Expanded(child: instructionsBuilder(style)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        BoardLayout fitBoard(double maxHeight) => BoardLayout.fit(
          maxWidth: maxWidth - (isTabletOrLarger(context) ? 2 * kTabletBoardTableSidePadding : 0.0),
          maxHeight: maxHeight,
          placement: hasHands ? .aboveAndBelow : .none,
          hasBorder: hasBorder,
        );
        final textWidth = math.min(_maxTextWidth, maxWidth - 2 * _padding);
        final available =
            maxHeight -
            _LevelStrip.heightFor(stage.levels.length, textWidth) -
            4 * _verticalPadding;
        // The goal gets smaller before the board does.
        final (:style, height: goalHeight) = _fitGoals(
          context,
          maxWidth: textWidth,
          maxHeight: available - fitBoard(double.infinity).size.height,
        );
        final textHeight = math.max(minTextHeight, math.min(goalHeight, available * 0.45));

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
          child: Column(
            spacing: _verticalPadding,
            children: [
              SizedBox(width: textWidth, child: levels),
              boardBuilder(fitBoard(available - textHeight)),
              Expanded(
                child: SizedBox(width: textWidth, child: instructionsBuilder(style)),
              ),
            ],
          ),
        );
      },
    );
  }

  /// The largest style with which all the goals fit in the given space, or else the smallest one, and
  /// the height that the highest goal needs.
  ({TextStyle style, double height}) _fitGoals(
    BuildContext context, {
    required double maxWidth,
    required double maxHeight,
  }) {
    final l10n = context.l10n;
    final painter = TextPainter(
      textAlign: .center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final defaultStyle = DefaultTextStyle.of(context).style;
    TextStyle style = defaultStyle;
    double height = 0;
    for (final fontSize in _fontSizes) {
      style = defaultStyle.copyWith(fontSize: fontSize, height: 1.25, fontWeight: .w500);
      height = 0;
      for (final goal
          in stage.levels
              .where((level) => !level.isPieceChoice)
              .expand((level) => level.goals)
              .map((goal) => goal(l10n))
              .toSet()) {
        painter
          ..text = TextSpan(text: goal, style: style)
          ..layout(maxWidth: maxWidth);
        height = math.max(height, painter.height);
      }
      if (height <= maxHeight) break;
    }
    painter.dispose();
    return (style: style, height: height.ceilToDouble() + 1.0);
  }
}

/// The board, with the stars and hints of the level.
class const _LearnBoard({
  required final BoardLayout layout,
  required final LearnLevelState level,
  required final ShogiboardController controller,
  required final ShogiboardSettings settings,
  required final void Function(MoveOrDrop move) onMove,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BoardWidget(
      layout: layout,
      orientation: level.level.side,
      controller: controller,
      settings: settings,
      onMove: (move, {viaDragAndDrop}) => onMove(move),
      shapes: {
        for (final square in level.highlights)
          CustomShape(orig: square, child: const _SquareHighlight()),
        for (final star in level.obstacles)
          CustomShape(orig: star, scale: 0.8, child: const _Star()),
        for (final shape in level.shapes) ?_toBoardShape(shape),
      },
      handHighlights: {
        for (final shape in level.shapes)
          if (shape.orig case LearnHandPiece(:final role))
            Piece(side: level.level.side, role: role): _brushColor(shape.brush),
      },
    );
  }
}

Color _brushColor(LearnBrush brush) => switch (brush) {
  .green => ShapeColor.green.color,
  .red => ShapeColor.red.color,
};

/// The shape to draw on the board, if [shape] is not only about a piece in hand.
///
/// The destination of a drop is circled, the piece in hand is highlighted next to the board.
Shape? _toBoardShape(LearnShape shape) {
  final color = _brushColor(shape.brush);
  return switch (shape) {
    LearnShape(orig: LearnSquare(:final square), :final label?) => CustomShape(
      orig: square,
      child: _Label(label),
    ),
    LearnShape(orig: LearnSquare(:final square), :final dest?) => Arrow(
      color: color,
      orig: square,
      dest: dest,
    ),
    LearnShape(orig: LearnSquare(:final square)) => Circle(color: color, orig: square),
    LearnShape(orig: LearnHandPiece(), :final dest?) => Circle(color: color, orig: dest),
    LearnShape(orig: LearnHandPiece()) => null,
  };
}

/// Emphasizes a square of the board.
class const _SquareHighlight() extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: LichessColors.green.withValues(alpha: 0.35));
}

/// A short text over a square.
class const _Label(final String text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => FittedBox(
    child: Text(
      text,
      style: const TextStyle(
        color: LichessColors.green,
        fontWeight: .bold,
        shadows: [Shadow(color: Colors.white, blurRadius: 3.0)],
      ),
    ),
  );
}

/// A star to collect.
///
/// Scaled to the box the board gives it, so it must stay `const`: [CustomShape] compares its child
/// by equality to decide whether the shape layer changed.
class const _Star() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      child: Icon(
        Symbols.star_rounded,
        fill: 1,
        size: 48.0,
        color: Color(0xFFFFD43B),
        shadows: [Shadow(color: Color(0xAAD86D00), blurRadius: 4.0, offset: Offset(0, 1))],
      ),
    );
  }
}

/// The goal of the level, or its result.
class const _Instructions({required final LearnStageState state, required final TextStyle style})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = state.level;
    final l10n = context.l10n;

    return Center(
      // Only scrolls with a text too large for the screen.
      child: SingleChildScrollView(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(
            key: ValueKey((state.levelIndex, level.status, level.goal(l10n))),
            child: switch (level.status) {
              .playing => Text(level.goal(l10n), style: style, textAlign: .center),
              .completed => Row(
                mainAxisAlignment: .center,
                spacing: 16.0,
                children: [
                  Flexible(
                    child: Text(
                      _congrats(l10n, state.levelIndex),
                      style: Styles.title.copyWith(color: context.lichessColors.green),
                    ),
                  ),
                  LearnStars(level.score!, size: 32.0),
                ],
              ),
              .failed => Row(
                mainAxisAlignment: .center,
                spacing: 16.0,
                children: [
                  Flexible(
                    child: Text(
                      l10n.learnPuzzleFailed,
                      style: Styles.title.copyWith(color: context.lichessColors.red),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: ref.read(learnStageControllerProvider(state.stage).notifier).retry,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.learnRetry),
                  ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// All the levels of the stage, with their stars, to go to any of them.
class const _LevelStrip({required final LearnStageState state}) extends ConsumerWidget {
  static const _spacing = 4.0;
  static const _minLevelWidth = 32.0;

  static int _rowCount(int levels, double width) =>
      (levels / ((width + _spacing) / (_minLevelWidth + _spacing)).floor().clamp(1, levels)).ceil();

  static double _rowHeight(int rowCount) => rowCount == 1 ? 44.0 : 38.0;

  static double heightFor(int levels, double width) {
    final rowCount = _rowCount(levels, width);
    return rowCount * _rowHeight(rowCount) + (rowCount - 1) * _spacing;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(learnProgressProvider).value ?? LearnProgress.empty;
    final controller = ref.read(learnStageControllerProvider(state.stage).notifier);
    final levels = state.stage.levels.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final rowCount = _rowCount(levels, constraints.maxWidth);
        final columns = (levels / rowCount).ceil();
        return Column(
          mainAxisSize: .min,
          spacing: _spacing,
          children: [
            for (var row = 0; row < rowCount; row++)
              SizedBox(
                height: _rowHeight(rowCount),
                child: Row(
                  crossAxisAlignment: .stretch,
                  spacing: _spacing,
                  children: [
                    for (var index = row * columns; index < (row + 1) * columns; index++)
                      Expanded(
                        child: index < levels
                            ? _LevelButton(
                                number: index + 1,
                                isCurrent: index == state.levelIndex,
                                stars: progress.levelScore(state.stage, index),
                                onTap: () => controller.goToLevel(index),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

String _congrats(AppLocalizations l10n, int levelIndex) {
  final messages = [
    l10n.learnAwesome,
    l10n.learnExcellent,
    l10n.learnGreatJob,
    l10n.learnPerfect,
    l10n.learnOutstanding,
    l10n.learnWayToGo,
    l10n.learnYesYesYes,
    l10n.learnYoureGoodAtThis,
    l10n.learnNailedIt,
    l10n.learnRightOn,
  ];
  return messages[levelIndex % messages.length];
}

class const _LevelButton({
  required final int number,
  required final bool isCurrent,

  /// The stars won, 0 if the level is not completed.
  required final int stars,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final (background, foreground) = isCurrent
        ? (colorScheme.primaryContainer, colorScheme.onPrimaryContainer)
        : (colorScheme.surfaceContainerHighest, colorScheme.onSurfaceVariant);
    return Semantics(
      selected: isCurrent,
      button: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
          side: isCurrent ? BorderSide(color: colorScheme.primary, width: 2.0) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: .scaleDown,
              child: Column(
                mainAxisSize: .min,
                children: [
                  Text(
                    '$number',
                    style: TextStyle(color: foreground, fontWeight: .bold, height: 1.2),
                  ),
                  LearnStars(stars, size: 10.0, emptyColor: foreground.withValues(alpha: 0.5)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A scrim covering the screen, with a card in the middle.
class const _Overlay({required final Widget child, final VoidCallback? onDismiss})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: onDismiss,
        child: ColoredBox(
          color: Colors.black54,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500.0),
                child: Padding(
                  padding: Styles.bodyPadding,
                  child: GestureDetector(
                    onTap: () {},
                    child: Theme.of(context).platform == TargetPlatform.iOS
                        // Shown over the board, which the glass would let show through too much.
                        ? GlassModalCard(
                            tinted: true,
                            child: Material(
                              type: MaterialType.transparency,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24.0),
                                child: child,
                              ),
                            ),
                          )
                        : Card(
                            // The dialog color, opaque enough with a background theme.
                            color: DialogTheme.of(context).backgroundColor,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(24.0),
                              child: child,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _StageIntro({required final LearnStage stage, required final VoidCallback onStart})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${l10n.learnStageX('${learnStages.indexOf(stage) + 1}')}: ${stage.title(l10n)}',
          style: Styles.title,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16.0),
        LearnStageIcon(stage: stage, size: 80.0),
        const SizedBox(height: 16.0),
        Text(stage.intro(l10n), textAlign: TextAlign.center),
        const SizedBox(height: 24.0),
        FilledButton(onPressed: onStart, child: Text(l10n.learnLetsGo)),
      ],
    );
  }
}

class const _StageComplete({required final LearnStage stage}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final progress = ref.watch(learnProgressProvider).value ?? LearnProgress.empty;
    final stageIndex = learnStages.indexOf(stage);
    final next = stageIndex + 1 < learnStages.length ? learnStages[stageIndex + 1] : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LearnStars(learnStageStars(progress.stageScores(stage)), size: 48.0),
        const SizedBox(height: 16.0),
        Text(l10n.learnStageXComplete('${stageIndex + 1}'), style: Styles.title),
        const SizedBox(height: 8.0),
        Text(l10n.yourScore('${progress.stageScore(stage)}')),
        const SizedBox(height: 16.0),
        Text(stage.complete(l10n), textAlign: TextAlign.center),
        const SizedBox(height: 24.0),
        if (next != null)
          FilledButton.icon(
            onPressed: () =>
                Navigator.of(context).pushReplacement(LearnStageScreen.buildRoute(next)),
            icon: const Icon(Icons.chevron_right),
            iconAlignment: IconAlignment.end,
            label: Text('${l10n.learnNext}: ${next.title(l10n)}'),
          ),
        const SizedBox(height: 8.0),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.chevron_left),
          label: Text(l10n.learnBackToMenu),
        ),
      ],
    );
  }
}
