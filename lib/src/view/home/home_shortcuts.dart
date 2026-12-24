import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/coordinate_training/coordinate_training_screen.dart';
import 'package:lichess_mobile/src/view/learn/learn_screen.dart';
import 'package:lichess_mobile/src/view/offline_computer/offline_computer_game_screen.dart';
import 'package:lichess_mobile/src/view/over_the_board/over_the_board_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/shogi_piece_icon.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class const OfflinePlayShortcuts({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _ShortcutsSection(
      title: 'Play offline',
      children: [
        _ShortcutCard(
          icon: const Icon(Icons.memory),
          title: context.l10n.playWithTheMachine,
          onTap: () =>
              Navigator.of(context).pushHidingTabBar(OfflineComputerGameScreen.buildRoute()),
        ),
        _ShortcutCard(
          icon: const Icon(Icons.table_restaurant_outlined),
          title: context.l10n.mobileOverTheBoard,
          onTap: () => Navigator.of(context).pushHidingTabBar(OverTheBoardScreen.buildRoute()),
        ),
      ],
    );
  }
}

class const TrainingShortcuts({
  /// Whether new puzzles can be fetched. If not, only the saved ones can be played.
  required final bool hasServer,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canPlayPuzzles =
        hasServer || (ref.watch(savedBatchNbUnsolvedProvider(PuzzleThemeKey.mix)).value ?? 0) > 0;

    return _ShortcutsSection(
      title: 'Training',
      children: [
        _ShortcutCard(
          icon: const Icon(Icons.extension_outlined),
          title: context.l10n.puzzles,
          subtitle: canPlayPuzzles ? null : 'None saved',
          onTap: canPlayPuzzles
              ? () =>
                    Navigator.of(context)
                        .pushHidingTabBar(PuzzleScreen.buildRoute(angle: PuzzleThemeKey.mix))
              : null,
        ),
        _ShortcutCard(
          icon: const ShogiPieceIcon(),
          title: context.l10n.shogiBasics,
          onTap: () => Navigator.of(context).push(LearnScreen.buildRoute()),
        ),
        _ShortcutCard(
          icon: const Icon(Symbols.where_to_vote),
          title: context.l10n.coordinatesCoordinates,
          onTap: () =>
              Navigator.of(context).pushHidingTabBar(CoordinateTrainingScreen.buildRoute()),
        ),
      ],
    );
  }
}

class const _ShortcutsSection({required final String title, required final List<Widget> children})
    extends StatelessWidget {
  static const _spacing = 8.0;

  /// The smallest width of a card at the default text size.
  static const _minCardWidth = 96.0;

  @override
  Widget build(BuildContext context) {
    // Android scales large font sizes less than small ones, so the scale is the one of the titles.
    const titleSize = 14.0;
    final textScale = MediaQuery.textScalerOf(context).scale(titleSize) / titleSize;
    final minCardWidth = _minCardWidth * textScale;

    return Padding(
      padding: Styles.bodySectionPadding,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          ListSectionHeader(title: Text(title)),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth =
                  (constraints.maxWidth - _spacing * (children.length - 1)) / children.length;
              return cardWidth < minCardWidth
                  ? Column(crossAxisAlignment: .stretch, spacing: _spacing, children: children)
                  : IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: .stretch,
                        spacing: _spacing,
                        children: [for (final child in children) Expanded(child: child)],
                      ),
                    );
            },
          ),
        ],
      ),
    );
  }
}

class const _ShortcutCard({
  required final Widget icon,
  required final String title,

  /// Null when the shortcut is not available, which [subtitle] explains.
  required final VoidCallback? onTap,
  final String? subtitle,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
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
            opacity: onTap != null ? 1.0 : 0.5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 14.0),
              child: Column(
                mainAxisSize: .min,
                spacing: 8.0,
                children: [
                  CircleAvatar(
                    radius: 22.0,
                    backgroundColor: colorScheme.secondaryContainer,
                    child: IconTheme.merge(
                      data: IconThemeData(color: colorScheme.onSecondaryContainer, size: 24.0),
                      child: icon,
                    ),
                  ),
                  Text(
                    title,
                    textAlign: .center,
                    style: textTheme.bodyMedium?.copyWith(fontWeight: .w600),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, textAlign: .center, style: textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
