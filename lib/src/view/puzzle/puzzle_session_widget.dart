import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_session.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// The puzzles of the session as small marks in a row, in the middle of the width.
///
/// The row scrolls when it is too long, and shows the mark of the current puzzle.
class const PuzzleSessionWidget({required final PuzzleContext initialPuzzleContext, super.key})
    extends ConsumerStatefulWidget {
  static const height = 48.0;

  @override
  ConsumerState<PuzzleSessionWidget> createState() => _PuzzleSessionWidgetState();
}

class _PuzzleSessionWidgetState() extends ConsumerState<PuzzleSessionWidget> {
  final _currentMarkKey = GlobalKey(debugLabel: 'currentPuzzleMark');
  PuzzleId? _loadingPuzzleId;

  @override
  void initState() {
    super.initState();
    _showCurrentMark(Duration.zero);
  }

  void _showCurrentMark(Duration duration) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_currentMarkKey.currentContext case final markContext?) {
        Scrollable.ensureVisible(
          markContext,
          alignment: 0.5,
          duration: duration,
          curve: Curves.easeIn,
        );
      }
    });
  }

  Future<void> _loadPuzzle(PuzzleId id) async {
    setState(() => _loadingPuzzleId = id);
    try {
      final puzzle = await ref.read(puzzleProvider(id).future);
      if (!mounted) return;
      final PuzzleContext(:userId, :angle) = widget.initialPuzzleContext;
      ref
          .read(puzzleControllerProvider(widget.initialPuzzleContext).notifier)
          .onLoadPuzzle(PuzzleContext(userId: userId, angle: angle, puzzle: puzzle));
    } catch (_) {
      if (mounted) showSnackBar(context, 'Could not load the puzzle', type: SnackBarType.error);
    } finally {
      if (mounted) setState(() => _loadingPuzzleId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PuzzleContext(:userId, :angle) = widget.initialPuzzleContext;
    final attempts = ref.watch(
      puzzleSessionProvider((userId: userId, angle: angle)).select((session) => session.attempts),
    );
    final currentId = ref.watch(
      puzzleControllerProvider(widget.initialPuzzleContext).select((s) => s.puzzle.puzzle.id),
    );
    ref.listen(
      puzzleControllerProvider(widget.initialPuzzleContext).select((s) => s.puzzle.puzzle.id),
      (_, _) => _showCurrentMark(const Duration(milliseconds: 300)),
    );

    return SizedBox(
      height: PuzzleSessionWidget.height,
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Row(
            children: [
              for (final attempt in attempts)
                _SessionMark(
                  key: attempt.id == currentId ? _currentMarkKey : null,
                  attempt: attempt,
                  isCurrent: attempt.id == currentId,
                  isLoading: attempt.id == _loadingPuzzleId,
                  onTap: attempt.id != currentId && _loadingPuzzleId == null
                      ? () => _loadPuzzle(attempt.id)
                      : null,
                ),
              if (attempts.every((attempt) => attempt.id != currentId))
                _SessionMark(key: _currentMarkKey, isCurrent: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// The result of a puzzle: how much the rating changed, else whether it was solved.
class const _SessionMark({
  /// Null for the current puzzle, when it has no result yet.
  final PuzzleAttempt? attempt,
  required final bool isCurrent,
  final bool isLoading = false,
  final VoidCallback? onTap,
  super.key,
}) extends StatelessWidget {
  static const _borderRadius = BorderRadius.all(Radius.circular(6.0));

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final attempt = this.attempt;
    final color = switch (attempt?.win) {
      true => context.lichessColors.green,
      false => context.lichessColors.red,
      null => colorScheme.outline,
    };
    final mark = Container(
      width: 34.0,
      height: 24.0,
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: _borderRadius,
        border: isCurrent ? Border.all(color: color, width: 1.5) : null,
      ),
      child: FittedBox(
        fit: .scaleDown,
        child: switch (attempt) {
          _ when isLoading => const SizedBox.square(
            dimension: 14.0,
            child: CircularProgressIndicator.adaptive(strokeWidth: 2.0),
          ),
          null => Icon(Icons.circle, size: 8.0, color: color),
          PuzzleAttempt(:final ratingDiff?, :final ratingDiffString?) when ratingDiff != 0 => Text(
            ratingDiffString,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12.0,
              height: 1.0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          PuzzleAttempt(:final win) => Icon(
            win ? Icons.check : Icons.close,
            size: 16.0,
            color: color,
          ),
        },
      ),
    );

    // The area to tap is larger than the mark.
    final area = SizedBox(
      width: kMinInteractiveDimension,
      height: PuzzleSessionWidget.height,
      child: Center(child: mark),
    );
    if (attempt == null) return area;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: attempt.win ? context.l10n.puzzleSolved : context.l10n.puzzleFailed,
      child: TapRipple(onTap: onTap, foreground: true, child: area),
    );
  }
}
