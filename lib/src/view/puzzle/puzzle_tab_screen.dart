import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_queue_filler.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:lichess_mobile/src/view/account/account_menu.dart';
import 'package:lichess_mobile/src/view/puzzle/dashboard_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_history_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

const _kMaxContentWidth = 960.0;

const _kSpacing = 8.0;

class const PuzzleTabScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The recommended ones are the mix of all themes, which has its own card.
    final categories = ref.watch(puzzleThemeCategoriesProvider).skip(1);
    final isSignedIn = ref.watch(authControllerProvider.select((user) => user != null));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) {
          ref.read(currentBottomTabProvider.notifier).state = BottomTab.home;
        }
      },
      child: PlatformScaffold(
        appBar: PlatformAppBar(
          title: Text(context.l10n.puzzles),
          centerTitle: false,
          actions: const [AccountMenuButton()],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final margin = constraints.maxWidth > _kMaxContentWidth
                ? (constraints.maxWidth - _kMaxContentWidth) / 2
                : 0.0;
            return ListView(
              controller: puzzlesScrollController,
              padding: MediaQuery.paddingOf(context)
                  .add(Styles.bodyPadding)
                  .add(EdgeInsets.symmetric(horizontal: margin)),
              children: [
                const _NextPuzzleCard(),
                const _OfflinePuzzlesCard(),
                const DailyPuzzleTile(),
                if (isSignedIn) const _ProgressCards(),
                const SizedBox(height: 24.0),
                ListSectionHeader(title: Text(context.l10n.puzzlePuzzleThemes)),
                for (final category in categories) _ThemeCategory(category),
                const SizedBox(height: 16.0),
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: .hardEdge,
                  child: ListTile(
                    leading: const Icon(Icons.tune),
                    title: Text(context.l10n.settingsSettings),
                    onTap: () => Navigator.of(context).push(PuzzleSettingsScreen.buildRoute()),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class const _NextPuzzleCard() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final isOnline = ref.watch(isDeviceOnlineProvider);
    // Fills the queue if nothing was ever saved, so that puzzles can be played offline later.
    final nextPuzzle = ref.watch(nextPuzzlePreviewProvider(PuzzleThemeKey.mix));
    final isEmpty = !isOnline && !nextPuzzle.isLoading && nextPuzzle.value == null;
    final foreground = isEmpty ? colorScheme.onSurfaceVariant : colorScheme.onPrimaryContainer;

    return Semantics(
      button: true,
      enabled: !isEmpty,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: .hardEdge,
        color: isEmpty ? null : colorScheme.primaryContainer,
        child: InkWell(
          onTap: isEmpty
              ? null
              : () =>
                    Navigator.of(context)
                        .pushHidingTabBar(PuzzleScreen.buildRoute(angle: PuzzleThemeKey.mix)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 32.0),
            child: Row(
              spacing: 16.0,
              children: [
                Icon(
                  isEmpty ? Icons.cloud_off_outlined : PuzzleThemeKey.mix.icon,
                  size: 56.0,
                  color: foreground,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 4.0,
                    children: [
                      Text(
                        'Solve puzzles',
                        style: textTheme.headlineSmall?.copyWith(
                          color: foreground,
                          fontWeight: .bold,
                          height: 1.15,
                        ),
                      ),
                      Text(
                        isEmpty
                            ? context.l10n.mobileGoOnlineForPuzzles
                            : PuzzleThemeKey.mix.l10n(context.l10n).name,
                        style: textTheme.bodyLarge?.copyWith(color: foreground),
                      ),
                    ],
                  ),
                ),
                if (!isEmpty)
                  CircleAvatar(
                    radius: 32.0,
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    child: const Icon(Icons.play_arrow_rounded, size: 44.0),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How many puzzles can be played offline, and the way to download more of them.
class const _OfflinePuzzlesCard() extends ConsumerStatefulWidget {
  @override
  ConsumerState<_OfflinePuzzlesCard> createState() => _OfflinePuzzlesCardState();
}

class _OfflinePuzzlesCardState() extends ConsumerState<_OfflinePuzzlesCard> {
  /// How the last download ended.
  PuzzleFillResult? _result;

  @override
  void initState() {
    super.initState();
    // What was solved offline is sent as soon as possible.
    ref.listenManual(isDeviceOnlineProvider, (_, isOnline) {
      if (isOnline) {
        unawaited(ref.read(puzzleQueueFillerProvider.notifier).sendSolved(userId: _userId));
      }
    }, fireImmediately: true);
  }

  UserId? get _userId => ref.read(authControllerProvider)?.user.id;

  Future<void> _download(int nbPuzzles) async {
    setState(() => _result = null);
    final result = await ref
        .read(puzzleQueueFillerProvider.notifier)
        .download(nbPuzzles, userId: _userId);
    if (mounted) setState(() => _result = result);
  }

  Future<void> _chooseNumber(int nbSaved) {
    return showAdaptiveActionSheet<void>(
      context: context,
      title: const Text('How many puzzles to keep for offline use?'),
      actions: [
        for (final number in kOfflinePuzzlesChoices)
          if (number > nbSaved)
            BottomSheetAction(
              makeLabel: (_) => Text('$number'.localizeNumbers()),
              onPressed: () => _download(number),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isDeviceOnlineProvider);
    final isDownloading = ref.watch(puzzleQueueFillerProvider);
    final goal = ref.watch(puzzlePreferencesProvider.select((prefs) => prefs.nbOfflinePuzzles));
    final nbSaved = ref.watch(savedBatchNbUnsolvedProvider(PuzzleThemeKey.mix)).value;

    // Offline without puzzles, the card above says what to do.
    if (nbSaved == null || (!isOnline && nbSaved == 0)) return const SizedBox.shrink();

    final colorScheme = ColorScheme.of(context);
    final hasFailed = isOnline && _result == .failed;
    final canDownload = isOnline && !isDownloading && nbSaved < kMaxOfflinePuzzles;
    final count = '$nbSaved'.localizeNumbers();

    return Padding(
      padding: const EdgeInsets.only(top: _kSpacing),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: .hardEdge,
        child: Column(
          children: [
            ListTile(
              leading: Icon(
                nbSaved > 0 ? Icons.offline_pin_outlined : Icons.download_for_offline_outlined,
              ),
              title: Text(
                isDownloading
                    ? 'Downloading puzzles…'
                    : switch (nbSaved) {
                        0 => 'No puzzles downloaded',
                        1 => '1 puzzle downloaded',
                        _ => '$count puzzles downloaded',
                      },
              ),
              subtitle: Text(
                isDownloading
                    ? '$count / ${'$goal'.localizeNumbers()}'
                    : hasFailed
                    ? 'The download failed. Try again.'
                    : isOnline && _result == .exhausted
                    ? 'There are no other puzzles for now.'
                    : nbSaved > 0
                    ? 'Ready to play offline'
                    : 'Get some to play offline',
                style: hasFailed ? TextStyle(color: colorScheme.error) : null,
              ),
              trailing: canDownload
                  ? const Icon(Icons.download, semanticLabel: 'Download more')
                  : null,
              onTap: canDownload ? () => _chooseNumber(nbSaved) : null,
            ),
            if (isDownloading)
              LinearProgressIndicator(value: goal > 0 ? (nbSaved / goal).clamp(0.0, 1.0) : null),
          ],
        ),
      ),
    );
  }
}

class const DailyPuzzleTile({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final puzzle = ref.watch(dailyPuzzleProvider).value;
    if (puzzle == null) return const SizedBox.shrink();

    final side = PuzzlePreview.fromPuzzle(puzzle).orientation;
    final playedXTimes = context.l10n.puzzlePlayedXTimes(puzzle.puzzle.plays).localizeNumbers();
    return Padding(
      padding: const EdgeInsets.only(top: _kSpacing),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: .hardEdge,
        child: ListTile(
          leading: const Icon(Icons.today),
          title: Text(context.l10n.puzzlePuzzleOfTheDay),
          subtitle: Text('${context.l10n.xPlays(context.l10n.sideName(side))} • $playedXTimes'),
          onTap: () => Navigator.of(context)
              .pushHidingTabBar(PuzzleScreen.buildRoute(angle: PuzzleThemeKey.mix, puzzle: puzzle)),
        ),
      ),
    );
  }
}

class const _ProgressCards() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isDeviceOnlineProvider);

    return Padding(
      padding: const EdgeInsets.only(top: _kSpacing),
      child: _CardGrid(
        maxColumns: 2,
        children: [
          _SmallCard(
            icon: Icons.assessment_outlined,
            title: context.l10n.puzzlePuzzleDashboard,
            onTap: isOnline
                ? () => Navigator.of(context).push(PuzzleDashboardScreen.buildRoute())
                : null,
          ),
          _SmallCard(
            icon: Icons.history_outlined,
            title: context.l10n.puzzleHistory,
            onTap: isOnline
                ? () => Navigator.of(context).pushHidingTabBar(PuzzleHistoryScreen.buildRoute())
                : null,
          ),
        ],
      ),
    );
  }
}

class const _ThemeCategory(final PuzzleThemeCategory category) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (name, themes) = category;
    final isOnline = ref.watch(isDeviceOnlineProvider);
    final saved = ref.watch(savedThemeBatchesProvider).value;
    final available = isOnline ? ref.watch(puzzleThemesProvider).value : null;
    final counts = {
      for (final theme in themes)
        theme: isOnline ? available?.get(theme)?.count : saved?.get(theme),
    };

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12.0, bottom: 8.0),
          child: Semantics(
            headingLevel: 3,
            child: Text(
              name,
              style: TextTheme.of(context).titleSmall
                  ?.copyWith(color: textShade(context, Styles.subtitleOpacity)),
            ),
          ),
        ),
        _CardGrid(
          children: [
            for (final theme in themes)
              if (counts[theme] ?? 0 case final count)
                Tooltip(
                  message: theme.l10n(context.l10n).description,
                  child: _SmallCard(
                    icon: theme.icon,
                    title: theme.l10n(context.l10n).name,
                    subtitle: count > 0 ? '$count'.localizeNumbers() : null,
                    // Without a network, only the saved puzzles can be played.
                    onTap: isOnline || count > 0
                        ? () =>
                              Navigator.of(context)
                                  .pushHidingTabBar(PuzzleScreen.buildRoute(angle: theme))
                        : null,
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

/// Cards of the same width, as many in a row as the size of the text allows.
class const _CardGrid({required final List<Widget> children, final int maxColumns = 4})
    extends StatelessWidget {
  /// The smallest width of a card at the default text size.
  static const _minCardWidth = 150.0;

  @override
  Widget build(BuildContext context) {
    final minCardWidth = MediaQuery.textScalerOf(context).scale(_minCardWidth);

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + _kSpacing) / (minCardWidth + _kSpacing))
            .floor()
            .clamp(1, maxColumns);
        return Column(
          spacing: _kSpacing,
          children: [
            for (var row = 0; row < children.length; row += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: .stretch,
                  spacing: _kSpacing,
                  children: [
                    for (var i = row; i < row + columns; i++)
                      Expanded(child: children.elementAtOrNull(i) ?? const SizedBox.shrink()),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A card with an icon and a name, disabled without [onTap].
class const _SmallCard({
  required final IconData icon,
  required final String title,
  final String? subtitle,
  required final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: .hardEdge,
        child: InkWell(
          onTap: onTap,
          child: Opacity(
            opacity: onTap != null ? 1.0 : 0.45,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Row(
                  spacing: 12.0,
                  children: [
                    Icon(icon, size: 28.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .center,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: .ellipsis,
                            style: textTheme.bodyMedium?.copyWith(fontWeight: .w600, height: 1.2),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: textTheme.bodySmall?.copyWith(
                                color: textShade(context, Styles.subtitleOpacity),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
