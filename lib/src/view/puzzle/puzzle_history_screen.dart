import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_activity.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a short preview of the puzzle history.
class const PuzzleHistoryPreview(
  final IList<PuzzleHistoryEntry> history, {
  final int? maxRows,
  final bool? shouldOpenCasualPuzzleRun,
  final bool showDates = true,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final entry in maxRows != null ? history.take(maxRows!) : history)
          PuzzleHistoryTile(
            entry,
            openCasual: shouldOpenCasualPuzzleRun ?? false,
            showDate: showDates,
          ),
      ],
    );
  }
}

/// A screen that displays the full puzzle history.
class const PuzzleHistoryScreen() extends StatelessWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const PuzzleHistoryScreen());
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.puzzleHistory), largeTitle: true),
      body: const _Body(),
    );
  }
}

class const _Body() extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      final currentState = ref.read(puzzleActivityProvider).value;
      if (currentState != null && !currentState.isLoading) {
        ref.read(puzzleActivityProvider.notifier).getNext();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(puzzleActivityProvider);

    return historyState.when(
      data: (state) {
        if (state.hasError) {
          showSnackBar(context, 'Error loading history', type: SnackBarType.error);
        }
        final list = <Object>[
          for (final MapEntry(key: day, value: entries) in state.historyByDay.entries) ...[
            day,
            ...entries,
          ],
        ];

        return ListView.builder(
          controller: _scrollController,
          itemCount: list.length + (state.isLoading ? 1 : 0),
          itemBuilder: (context, index) {
            if (state.isLoading && index == list.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32.0),
                child: CenterLoadingIndicator(),
              );
            }
            return switch (list[index]) {
              final PuzzleHistoryEntry entry => PuzzleHistoryTile(entry),
              final DateTime day => Padding(
                padding: Styles.horizontalBodyPadding.add(Styles.sectionTopPadding),
                child: Text(
                  formatDayHeader(context.l10n, day),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                ),
              ),
              _ => const SizedBox.shrink(),
            };
          },
        );
      },
      error: (e, s) {
        debugPrint('SEVERE: [PuzzleHistoryScreen] could not load puzzle history');
        return const Center(child: Text('Could not load Puzzle History'));
      },
      loading: () => const CenterLoadingIndicator(),
    );
  }
}

class const PuzzleHistoryTile(
  final PuzzleHistoryEntry entry, {
  final bool openCasual = false,

  /// Whether to show when it was played, in a list that is not grouped by day.
  final bool showDate = false,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final PuzzleHistoryEntry(:win, :id, :rating, :date) = entry;
    return ListTile(
      leading: Icon(
        win ? Icons.check_circle : Icons.cancel,
        color: win ? context.lichessColors.green : context.lichessColors.red,
        semanticLabel: win ? context.l10n.puzzleSolved : context.l10n.puzzleFailed,
      ),
      title: Text('#$id'),
      subtitle: Text(
        [
          context.l10n.puzzleRatingX(rating.toString()),
          if (showDate) relativeDate(context.l10n, date),
        ].join(' • '),
        maxLines: 1,
        overflow: .ellipsis,
      ),
      onTap: () => Navigator.of(context).pushHidingTabBar(
        PuzzleScreen.buildRoute(angle: PuzzleThemeKey.mix, puzzleId: id, openCasual: openCasual),
      ),
    );
  }
}
