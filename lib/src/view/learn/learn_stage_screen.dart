import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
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
import 'package:lichess_mobile/src/view/learn/learn_screen.dart';
import 'package:lichess_mobile/src/view/settings/sound_toggle_button.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart';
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
    final stageNumber = learnStages.indexOf(stage) + 1;
    return WakelockWidget(
      child: PlatformScaffold(
        extendBodyBehindAppBar: false,
        appBar: PlatformAppBar(
          compactButtons: true,
          title: Text('${context.l10n.learnStageX('$stageNumber')}: ${stage.title(context.l10n)}'),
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
          child: BoardTableLayout(
            minBottomHeight: 160.0,
            boardBuilder: (layout) => _LearnBoard(
              layout: layout,
              level: state.level,
              controller: _boardController,
              settings: ref
                  .watchBoardSettings(context)
                  .forPlay(context)
                  .copyWith(enablePremoves: false),
              onMove: controller.onUserMove,
              onTextTapped: controller.onTextTapped,
            ),
            bottom: _Table(state: state),
            side: _Table(state: state),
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

/// The board, with the stars and hints of the level.
class const _LearnBoard({
  required final BoardLayout layout,
  required final LearnLevelState level,
  required final ShogiboardController controller,
  required final ShogiboardSettings settings,
  required final void Function(MoveOrDrop move) onMove,
  required final VoidCallback onTextTapped,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = level.isPlaying ? level.level.text : null;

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
      boardOverlay: text != null
          ? GestureDetector(
              onTap: onTextTapped,
              child: Card(
                child: Padding(
                  padding: Styles.bodyPadding,
                  child: Column(
                    mainAxisSize: .min,
                    spacing: 16.0,
                    children: [
                      Text(text(context.l10n), textAlign: .center),
                      FilledButton(onPressed: onTextTapped, child: Text(context.l10n.learnNext)),
                    ],
                  ),
                ),
              ),
            )
          : null,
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

/// The goal of the level, its result, and the progress through the stage.
class const _Table({required final LearnStageState state}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(learnStageControllerProvider(state.stage).notifier);
    final level = state.level;
    final l10n = context.l10n;
    final progress = ref.watch(learnProgressProvider).value ?? LearnProgress.empty;

    final Widget result;
    if (level.isFailed) {
      result = Column(
        children: [
          Text(
            l10n.learnPuzzleFailed,
            style: Styles.title.copyWith(color: context.lichessColors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12.0),
          FilledButton.icon(
            onPressed: controller.retry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.learnRetry),
          ),
        ],
      );
    } else if (level.isCompleted) {
      result = Column(
        children: [
          Text(
            _congrats(l10n, state.levelIndex),
            style: Styles.title.copyWith(color: context.lichessColors.green),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12.0),
          LearnStars(level.score!, size: 32.0),
        ],
      );
    } else {
      result = Column(
        children: [
          Text(
            level.level.goal(l10n),
            style: Styles.callout.copyWith(fontSize: 18.0),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return ListView(
      padding: Styles.bodyPadding,
      children: [
        Row(
          children: [
            LearnStageIcon(stage: state.stage, size: 48.0),
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                state.stage.subtitle(l10n),
                style: TextStyle(color: textShade(context, Styles.subtitleOpacity)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24.0),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(
            key: ValueKey((state.levelIndex, level.isFailed, level.isCompleted)),
            child: result,
          ),
        ),
        const SizedBox(height: 24.0),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            for (final index in Iterable<int>.generate(state.stage.levels.length))
              _LevelChip(
                number: index + 1,
                isCurrent: index == state.levelIndex,
                stars: progress.levelScore(state.stage, index),
                onTap: () => controller.goToLevel(index),
              ),
          ],
        ),
      ],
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

/// A level of the stage, with its stars once completed.
class const _LevelChip({
  required final int number,
  required final bool isCurrent,

  /// The stars won, 0 if the level is not completed.
  required final int stars,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return Material(
      color: isCurrent
          ? colorScheme.primaryContainer
          : stars > 0
          ? colorScheme.secondaryContainer
          : colorScheme.surfaceContainerHighest,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44.0, minHeight: 36.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Center(
              widthFactor: 1.0,
              child: stars > 0 ? LearnStars(stars, size: 14.0) : Text('$number'),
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
