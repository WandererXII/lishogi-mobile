import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_glyph.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// The board of a puzzle screen, driven by the [PuzzleController] of [initialPuzzleContext].
///
/// Owns the [ShogiboardController] and keeps it in sync with the puzzle state and the board
/// preferences without rebuilding the board, and plays a premove once the opponent has replied.
/// Give it a [GlobalKey] when the layout can move it around, so that the board state survives.
class const PuzzleBoard({
  required final PuzzleContext initialPuzzleContext,
  required final BoardLayout layout,
  required final Side orientation,
  required final ShogiboardSettings settings,

  /// External shapes to draw on the board (e.g. the hint circle).
  final Set<Shape> shapes = const {},

  /// The pieces to circle in the hands.
  final Map<Piece, Color> handHighlights = const {},
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<PuzzleBoard> createState() => _PuzzleBoardState();
}

class _PuzzleBoardState() extends ConsumerState<PuzzleBoard> {
  late final ShogiboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ShogiboardController(game: _buildGameData());
  }

  @override
  void didUpdateWidget(PuzzleBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Swapping the puzzle context swaps the controller provider, so push the new puzzle onto the
    // board.
    if (oldWidget.initialPuzzleContext != widget.initialPuzzleContext) {
      _applyBoardUpdate(resetPremove: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PlayerSide _playerSide(PuzzleState state) {
    return state.mode == PuzzleMode.load ||
            state.currentPosition.isEnd() ||
            (state.mode == PuzzleMode.play && state.canGoNext)
        ? PlayerSide.none
        : state.mode == PuzzleMode.view
        ? PlayerSide.both
        : state.pov == Side.sente
        ? PlayerSide.sente
        : PlayerSide.gote;
  }

  GameData _buildGameData() {
    final state = ref.read(puzzleControllerProvider(widget.initialPuzzleContext));
    final boardPreferences = ref.read(boardPreferencesProvider);
    return buildGameData(
      position: state.currentPosition,
      playerSide: _playerSide(state),
      lastMove: state.lastMove,
      boardHighlights: boardPreferences.boardHighlights,
    );
  }

  /// Pushes the latest puzzle position to the board controller without rebuilding it.
  void _applyBoardUpdate({bool resetPremove = false}) {
    _controller.updatePosition(_buildGameData(), resetPremove: resetPremove);
  }

  /// Plays the queued premove, if any, once the opponent has replied and it is the user's turn.
  void _tryExecutePremove() {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final state = ref.read(ctrlProvider);
    if (state.mode != PuzzleMode.play || state.currentPosition.turn != state.pov) return;
    tryExecutePremove(
      _controller,
      state.currentPosition,
      (move) => ref.read(ctrlProvider.notifier).onUserMove(move),
    );
  }

  IMap<Square, BoardGlyph> _glyphs(PuzzleState state) {
    final feedback = state.currentMoveFeedback;
    final position = state.currentPosition;
    final outcome = state.feedback == .win ? position.outcome() : null;
    if (feedback == null && outcome == null) return const IMapConst({});

    final destination = state.lastMove?.to;
    return IMap({
      if (feedback != null && destination != null)
        destination: switch (feedback) {
          .good || .win => BoardGlyph.good,
          .bad => BoardGlyph.fail,
        },
      if (outcome case Outcome(winner: final winner?))
        for (final king in position.kingsOf(winner.opposite).squares) king: BoardGlyph.mate,
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);

    // Drive the board on position/interactivity changes without rebuilding it.
    ref.listen(
      ctrlProvider.select(
        (s) => (
          puzzleId: s.puzzle.puzzle.id,
          sfen: s.currentPosition.sfen,
          lastMoveUsi: s.lastMove?.usi,
          side: _playerSide(s),
          ply: s.currentPosition.ply,
        ),
      ),
      (previous, next) {
        // A forward ply in the same puzzle is a new move (ours or the reply): keep the premove and
        // try it. Anything else (takeback, solution, history, next puzzle) clears it.
        final isForwardMove =
            previous != null && previous.puzzleId == next.puzzleId && next.ply > previous.ply;
        _applyBoardUpdate(resetPremove: !isForwardMove);
        if (isForwardMove) _tryExecutePremove();
      },
    );
    ref.listen(
      boardPreferencesProvider.select((p) => p.boardHighlights),
      (_, _) => _applyBoardUpdate(),
    );

    // Clear drawn shapes when puzzle or position changes.
    ref.listen(ctrlProvider.select((state) => state.puzzle.puzzle.id), (previous, next) {
      if (previous != null && previous != next) {
        _controller.clearDrawnShapes();
      }
    });
    ref.listen(ctrlProvider.select((state) => state.currentPath), (previous, next) {
      if (previous != null && previous != next) {
        _controller.clearDrawnShapes();
      }
    });

    return BoardWidget(
      layout: widget.layout,
      handHighlights: widget.handHighlights,
      controller: _controller,
      onMove: (move, {viaDragAndDrop}) {
        ref.read(ctrlProvider.notifier).onUserMove(move);
      },
      orientation: widget.orientation,
      shapes: {
        ...widget.shapes,
        for (final glyph in ref.watch(ctrlProvider.select(_glyphs)).entries)
          glyph.value.shape(context, glyph.key),
      },
      settings: widget.settings,
    );
  }
}
