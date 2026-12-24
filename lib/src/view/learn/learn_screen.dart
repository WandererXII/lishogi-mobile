import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_score.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/learn/learn_stage_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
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
                .clamp(1, 4);
            // The cards are spread evenly over the rows, so that no row is left with a hole.
            final rows = (stages.length / columns).ceil();
            return Column(
              spacing: _spacing,
              children: [
                for (var row = 0; row < rows; row++)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: .stretch,
                      spacing: _spacing,
                      children: [
                        for (final stage in stages.sublist(
                          row * stages.length ~/ rows,
                          (row + 1) * stages.length ~/ rows,
                        ))
                          Expanded(
                            child: _StageCard(
                              stage: stage,
                              progress: progress,
                              isNext: stage == nextStage,
                            ),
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
                child: Center(
                  child: Text(
                    stage.title(context.l10n),
                    textAlign: TextAlign.center,
                    style: TextTheme.of(context).labelLarge,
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

/// The illustration of a learn stage: the piece it is about, or an icon.
class const LearnStageIcon({
  required final LearnStage stage,
  required final double size,

  /// The color of the icon, if it is not a piece.
  final Color? color,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = switch (stage.key) {
      'king' => Role.king,
      'gold' => Role.gold,
      'silver' => Role.silver,
      'knight' => Role.knight,
      'lance' => Role.lance,
      'bishop' => Role.bishop,
      'rook' => Role.rook,
      'pawn' => Role.pawn,
      _ => null,
    };
    if (role != null) {
      final asset = ref
          .watch(boardPreferencesProvider.select((prefs) => prefs.pieceSet))
          .assets
          .assetFor(Piece(side: Side.sente, role: role), facingUp: true);
      return Image.asset(
        asset.assetName,
        bundle: asset.bundle,
        package: asset.package,
        width: size,
        height: size,
      );
    }
    return SizedBox.square(
      dimension: size,
      child: Icon(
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
        size: size * 0.8,
        color: color,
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
