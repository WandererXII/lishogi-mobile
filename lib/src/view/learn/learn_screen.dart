import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_score.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/learn/learn_stage_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:lichess_mobile/src/widgets/shogi_piece_icon.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The list of learn stages, grouped by category.
class const LearnScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const LearnScreen());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(learnProgressProvider);

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: Text(context.l10n.shogiBasics),
        largeTitle: true,
        actions: [
          if ((progress.value?.percent ?? 0) > 0)
            ContextMenuIconButton(
              icon: const Icon(Icons.more_horiz),
              semanticsLabel: context.l10n.menu,
              actions: [
                ContextMenuAction(
                  icon: Icons.restart_alt,
                  label: context.l10n.learnResetMyProgress,
                  onPressed: () => _confirmReset(context, ref),
                ),
              ],
            ),
        ],
      ),
      body: switch (progress) {
        AsyncData(:final value) => _Body(progress: value),
        AsyncError(:final error) => Center(child: Text('Could not load progress: $error')),
        _ => const Center(child: CircularProgressIndicator.adaptive()),
      },
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) {
    return showAdaptiveDialog<void>(
      context: context,
      builder: (dialogContext) => YesNoDialog(
        title: Text(context.l10n.learnResetMyProgress),
        content: Text(context.l10n.learnYouWillLoseAllYourProgress),
        onNo: () => Navigator.of(dialogContext).pop(),
        onYes: () async {
          Navigator.of(dialogContext).pop();
          try {
            await ref.read(learnProgressProvider.notifier).reset();
          } catch (_) {
            if (!context.mounted) return;
            showSnackBar(context, 'Could not reset your progress', type: SnackBarType.error);
          }
        },
      ),
    );
  }
}

class const _Body({required final LearnProgress progress}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final nextStage = progress.nextStage;
    return ListView(
      padding: Styles.bodyPadding,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640.0),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                if (nextStage != null) _NextStageCard(stage: nextStage, progress: progress),
                const SizedBox(height: 16.0),
                Row(
                  spacing: 12.0,
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress.percent / 100,
                        borderRadius: const BorderRadius.all(Radius.circular(4.0)),
                        minHeight: 8.0,
                      ),
                    ),
                    Text(
                      '${progress.percent}%',
                      semanticsLabel: context.l10n.learnProgressX('${progress.percent}%'),
                      style: TextTheme.of(context).labelLarge,
                    ),
                  ],
                ),
                for (final category in learnCategories)
                  _CategorySection(category: category, progress: progress, nextStage: nextStage),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

void _openStage(BuildContext context, LearnStage stage) =>
    Navigator.of(context).pushHidingTabBar(LearnStageScreen.buildRoute(stage));

class const _NextStageCard({required final LearnStage stage, required final LearnProgress progress})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final foreground = colorScheme.onPrimaryContainer;
    return Material(
      color: colorScheme.primaryContainer,
      borderRadius: const BorderRadius.all(Radius.circular(24.0)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openStage(context, stage),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            spacing: 16.0,
            children: [
              LearnStageIcon(stage: stage, size: 72.0, color: foreground),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 4.0,
                  children: [
                    Text(
                      progress.percent > 0 ? context.l10n.resumeLearning : context.l10n.learnLetsGo,
                      style: TextTheme.of(context).labelLarge?.copyWith(color: foreground),
                    ),
                    Text(
                      stage.title(context.l10n),
                      style: TextTheme.of(context).headlineSmall
                          ?.copyWith(color: foreground, fontWeight: .bold),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 24.0,
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                child: const Icon(Symbols.play_arrow_rounded, fill: 1, size: 32.0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _CategorySection({
  required final LearnCategory category,
  required final LearnProgress progress,
  required final LearnStage? nextStage,
}) extends StatelessWidget {
  static const _spacing = 8.0;
  static const _maxColumns = 4;

  @override
  Widget build(BuildContext context) {
    final stages = category.stages;
    final completed = stages.where(progress.isStageComplete).length;
    final minCardWidth = MediaQuery.textScalerOf(context).scale(100.0);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 28.0, bottom: 12.0),
          child: Row(
            spacing: 8.0,
            children: [
              Expanded(child: Text(category.name(context.l10n), style: Styles.sectionTitle)),
              Text(
                '$completed/${stages.length}',
                style: TextTheme.of(context).labelLarge
                    ?.copyWith(color: textShade(context, Styles.subtitleOpacity)),
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = ((constraints.maxWidth + _spacing) / (minCardWidth + _spacing))
                .floor()
                .clamp(1, _maxColumns);
            // All the cards of all the categories have the same size: the last row can have holes.
            return Column(
              spacing: _spacing,
              children: [
                for (var row = 0; row < stages.length; row += columns)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: .stretch,
                      spacing: _spacing,
                      children: [
                        for (var i = row; i < row + columns; i++)
                          Expanded(
                            child: i < stages.length
                                ? _StageCard(
                                    stage: stages[i],
                                    progress: progress,
                                    isNext: stages[i] == nextStage,
                                  )
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class const _StageCard({
  required final LearnStage stage,
  required final LearnProgress progress,

  required final bool isNext,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final completed = progress.completedLevels(stage);
    final isComplete = progress.isStageComplete(stage);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16.0)),
        side: isNext ? BorderSide(color: colorScheme.primary, width: 2.0) : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _openStage(context, stage),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
          child: Column(
            children: [
              LearnStageIcon(stage: stage, size: 52.0, color: colorScheme.primary),
              const SizedBox(height: 8.0),
              Expanded(
                child: ConstrainedBox(
                  // Two lines, for the cards of all the rows to be of the same height.
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.textScalerOf(context).scale(40.0),
                  ),
                  child: Center(
                    child: Text(
                      stage.title(context.l10n),
                      textAlign: TextAlign.center,
                      style: TextTheme.of(context).labelLarge,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              SizedBox(
                height: 18.0,
                child: Center(
                  child: completed > 0 && !isComplete
                      ? ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 80.0),
                          child: LinearProgressIndicator(
                            value: completed / stage.levels.length,
                            semanticsLabel: '$completed / ${stage.levels.length}',
                            borderRadius: const BorderRadius.all(Radius.circular(3.0)),
                            minHeight: 6.0,
                          ),
                        )
                      : LearnStars(learnStageStars(progress.stageScores(stage))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The illustration of a learn stage, always a line icon of the same size: the sign on the piece it is
/// about, or what it teaches.
class const LearnStageIcon({
  required final LearnStage stage,
  required final double size,
  final Color? color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? ColorScheme.of(context).primary;
    final sign = switch (stage.key) {
      'king' => '王',
      'gold' => '金',
      'silver' => '銀',
      'knight' => '桂',
      'lance' => '香',
      'bishop' => '角',
      'rook' => '飛',
      'pawn' => '歩',
      _ => null,
    };
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: sign != null
            ? Stack(
                alignment: .center,
                children: [
                  ShogiPieceIcon(size: size, color: iconColor),
                  Padding(
                    // The piece is wider at the bottom.
                    padding: EdgeInsets.only(top: size * 0.12),
                    child: Text(
                      sign,
                      locale: const Locale('ja'),
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: size * 0.42,
                        height: 1.0,
                        fontWeight: .w600,
                        color: iconColor,
                      ),
                    ),
                  ),
                ],
              )
            : Icon(
                switch (stage.key) {
                  'introduction' => Symbols.waving_hand,
                  'capture' => Symbols.swords,
                  'drop' => Symbols.place_item,
                  'protection' => Symbols.shield,
                  'check1' => Symbols.priority_high,
                  'outOfCheck' => Symbols.directions_run,
                  'checkmate1' => Symbols.trophy,
                  'setup' => Symbols.grid_on,
                  'repetition' => Symbols.repeat,
                  'value' => Symbols.balance,
                  _ => Symbols.school,
                },
                size: size * 0.88,
                color: iconColor,
              ),
      ),
    );
  }
}

/// The [stars] won, out of [kLearnMaxScore].
class const LearnStars(final int stars, {final double size = 18.0, final Color? emptyColor})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$stars / $kLearnMaxScore',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < kLearnMaxScore; i++)
            Icon(
              Symbols.star_rounded,
              fill: i < stars ? 1 : 0,
              size: size,
              color: i < stars
                  ? const Color(0xFFFFB300)
                  : emptyColor ?? ColorScheme.of(context).onSurfaceVariant.withValues(alpha: 0.4),
            ),
        ],
      ),
    );
  }
}
