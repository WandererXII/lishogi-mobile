import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/move_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// Layout for game screens that adapts to screen size and aspect ratio
///
/// On portrait mode, the board will be displayed in the middle of the screen,
/// with the table spaces on top and bottom.
/// On landscape mode, the board will be displayed on the left side of the screen,
/// with the table spaces on the right side.
///
/// An optional move list can be displayed above the top table space.
///
/// An optional overlay or error message can be displayed on top of the board.
class GameLayout extends ConsumerStatefulWidget {
  /// Creates a game layout with the given values.
  ///
  /// Exactly one of [boardParams] (the screen lets [GameLayout] own the board
  /// controller) or [controllerParams] (the screen owns the controller, for the
  /// high-performance path) must be provided.
  const new({
    required this.orientation,
    this.boardParams,
    this.controllerParams,
    this.boardSettingsOverrides,
    this.topTable = const SizedBox.shrink(),
    this.bottomTable = const SizedBox.shrink(),
    this.topTableUpsideDown = false,
    this.bottomTableUpsideDown = false,
    this.topTableFlex = 1,
    this.bottomTableFlex = 1,
    this.minBottomTableHeight,
    this.handHighlights = const {},
    this.shapes,
    this.moves,
    this.firstMoveNumber = 1,
    this.currentMoveIndex = 0,
    this.onSelectMove,
    this.moveListBuilder,
    this.boardOverlay,
    this.errorMessage,
    this.boardKey,
    this.zenMode = false,
    this.userActionsBar,
    this.isReplaying = false,
    this.onPremove,
    super.key,
  }) : assert(
         (boardParams == null) != (controllerParams == null),
         'Provide exactly one of boardParams or controllerParams',
       );

  /// Creates an empty game layout (useful for loading).
  const new empty({this.moves, this.errorMessage})
    : orientation = Side.sente,
      boardParams = GameBoardParams.emptyBoard,
      controllerParams = null,
      boardSettingsOverrides = null,
      topTable = const SizedBox.shrink(),
      bottomTable = const SizedBox.shrink(),
      topTableUpsideDown = false,
      bottomTableUpsideDown = false,
      topTableFlex = 1,
      bottomTableFlex = 1,
      minBottomTableHeight = null,
      handHighlights = const {},
      shapes = null,
      firstMoveNumber = 1,
      currentMoveIndex = 0,
      onSelectMove = null,
      moveListBuilder = null,
      boardOverlay = null,
      boardKey = null,
      zenMode = false,
      userActionsBar = null,
      isReplaying = false,
      onPremove = null;

  /// Board parameters for the owned-controller path: [GameLayout] creates and
  /// drives the controller from these, updating it in [didUpdateWidget].
  ///
  /// Null in the [controllerParams] (high-performance) path.
  final GameBoardParams? boardParams;

  /// Board parameters for the high-performance path: the caller owns the
  /// [ShogiboardController] and drives it directly. [GameLayout] renders the
  /// board with it but never creates, disposes, or drives it, and does no
  /// position work in [didUpdateWidget].
  ///
  /// Null in the [boardParams] (owned-controller) path.
  final ControllerBoardParams? controllerParams;

  final Side orientation;

  final BoardSettingsOverrides? boardSettingsOverrides;

  final ISet<Shape>? shapes;

  /// [GlobalKey] for the board.
  ///
  /// Used to set gestures exclusion on android.
  final GlobalKey? boardKey;

  /// Widget that will appear at the top of the board.
  final Widget topTable;

  /// Widget that will appear at the bottom of the board.
  final Widget bottomTable;

  /// Whether to render the [topTable] upside down. Used for OTB games.
  final bool topTableUpsideDown;

  /// Whether to render the [bottomTable] upside down. Used for OTB games.
  final bool bottomTableUpsideDown;

  /// Flex factor for the top table in portrait mode (default: 1).
  final int topTableFlex;

  /// Flex factor for the bottom table in portrait mode (default: 1).
  final int bottomTableFlex;

  /// The height the bottom table needs in portrait mode, if it has more than a player.
  final double? minBottomTableHeight;

  /// The pieces to circle in the hands.
  final Map<Piece, Color> handHighlights;

  /// Optional list of moves that will be displayed on top of the board.
  final List<String>? moves;

  /// The number of the first of the [moves].
  final int firstMoveNumber;

  /// Index of the current move in the [moves] list.
  final int currentMoveIndex;

  /// Callback that will be called when a move is selected from the [moves] list.
  final void Function(int moveIndex)? onSelectMove;

  /// Optional builder for a self-watching move list (high-performance path).
  ///
  /// When provided, it takes precedence over [moves]/[currentMoveIndex]/[onSelectMove]
  /// and is responsible for rendering a [MoveList] of the requested [MoveListType].
  /// This lets the caller drive the move list from its own provider so that move
  /// updates do not force [GameLayout] to rebuild.
  final Widget Function(MoveListType type)? moveListBuilder;

  /// Optional error message that will be displayed on top of the board.
  final String? errorMessage;

  /// Optional widget that will be displayed on top of the board.
  final Widget? boardOverlay;

  /// If true, the move list will be hidden
  final bool zenMode;

  /// Optional widget that contains various user actions, usually a `BottomBar`.
  /// Displayed below the board, or below the move list if landscape mode is used.
  final Widget? userActionsBar;

  /// Whether the board is currently replaying move history (e.g. analysis navigation).
  ///
  /// When true, position changes animate and clear the premove (e.g. analysis navigation).
  final bool isReplaying;

  /// Called when a premove is ready to be executed after the opponent moves.
  final void Function(MoveOrDrop)? onPremove;

  @override
  ConsumerState<GameLayout> createState() => _GameLayoutState();
}

class _GameLayoutState() extends ConsumerState<GameLayout> {
  /// The controller created and owned by this state, used only in the
  /// [GameBoardParams] path. Null in the [ControllerBoardParams] path.
  ShogiboardController? _ownController;

  /// The controller actually rendered by the board: the externally owned one if
  /// provided, otherwise the one we created.
  ShogiboardController? get _controller => widget.controllerParams?.controller ?? _ownController;

  @override
  void initState() {
    super.initState();
    if (widget.controllerParams == null) {
      _initController();
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(GameLayout old) {
    super.didUpdateWidget(old);

    // External-controller path: the owner drives position updates.
    if (widget.controllerParams != null) return;

    final ctrl = _ownController;
    if (ctrl == null) return;

    final newParams = widget.boardParams!;
    final newSfen = newParams.sfen;
    final sfenChanged = old.boardParams?.sfen != newSfen;
    final newGameData = _gameDataFor(newParams);

    if (!sfenChanged) {
      // Only game metadata changed (e.g. playerSide, validMoves) — update without animation.
      ctrl.updatePosition(newGameData);
      return;
    }

    if (widget.isReplaying) {
      ctrl.updatePosition(newGameData, resetPremove: true);
      return;
    }

    // A revert (e.g. takeback) rolls the line back to a lower ply. A premove
    // must never be played in that case — clear it instead.
    final oldParams = old.boardParams;
    final isRevert =
        newParams is InteractiveBoardParams &&
        oldParams is InteractiveBoardParams &&
        newParams.position.ply < oldParams.position.ply;
    if (isRevert) {
      ctrl.updatePosition(newGameData, resetPremove: true);
      return;
    }

    ctrl.updatePosition(newGameData);
    if (newParams is InteractiveBoardParams) {
      final onPremove = widget.onPremove;
      if (onPremove != null) {
        tryExecutePremove(ctrl, newParams.position, onPremove);
      }
    }
  }

  void _initController() {
    final params = widget.boardParams;
    if (params == null) return;
    _ownController = ShogiboardController(game: _gameDataFor(params));
  }

  /// Whether a move list can be rendered (either inline moves or a builder).
  bool get _hasMoveList => widget.moves != null || widget.moveListBuilder != null;

  /// Builds the move list content for [type], using the [GameLayout.moveListBuilder]
  /// when provided, otherwise the inline [GameLayout.moves]. Must only be called
  /// when [_hasMoveList] is true. Does not apply zen-mode handling — callers do.
  Widget _moveListContent(MoveListType type) {
    final builder = widget.moveListBuilder;
    if (builder != null) return builder(type);
    return MoveList(
      type: type,
      moves: widget.moves!,
      firstMoveNumber: widget.firstMoveNumber,
      currentMoveIndex: widget.currentMoveIndex,
      onSelectMove: widget.onSelectMove,
    );
  }

  /// Builds the [GameData] driving the owned controller.
  ///
  /// Readonly boards are still controller-backed; they are made non-interactive
  /// by using [PlayerSide.none] (so the user cannot move) with no valid moves.
  GameData _gameDataFor(GameBoardParams params) {
    final boardHighlights = ref.read(boardPreferencesProvider).boardHighlights;
    return switch (params) {
      InteractiveBoardParams(:final position, :final playerSide, :final lastMove) => buildGameData(
        position: position,
        playerSide: playerSide,
        lastMove: lastMove,
        boardHighlights: boardHighlights,
      ),
      ReadonlyBoardParams(:final lastMove, :final position) => buildGameData(
        position: position,
        playerSide: PlayerSide.none,
        lastMove: lastMove,
        boardHighlights: boardHighlights,
      ),
      EmptyBoardParams() => GameData(
        sfen: params.sfen,
        playerSide: PlayerSide.none,
        sideToMove: Side.sente,
        validMoves: const {},
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final boardPrefs = ref.watch(boardPreferencesProvider);

    final cp = widget.controllerParams;
    final void Function(MoveOrDrop, {bool? viaDragAndDrop})? rawOnMove = cp != null
        ? cp.onMove
        : switch (widget.boardParams!) {
            InteractiveBoardParams(:final onMove) => onMove,
            _ => null,
          };

    return LayoutBuilder(
      builder: (context, constraints) {
        final orientation = constraints.maxWidth > constraints.maxHeight
            ? Orientation.landscape
            : Orientation.portrait;
        final isTablet = isTabletOrLarger(context);

        final defaultSettings = ref.watchBoardSettings(context).forPlay(context);

        final settings = widget.boardSettingsOverrides != null
            ? widget.boardSettingsOverrides!.merge(defaultSettings)
            : defaultSettings;

        final shapes = widget.shapes?.unlock ?? const <Shape>{};

        final topTable = RotatedBox(
          quarterTurns: widget.topTableUpsideDown ? 2 : 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [widget.topTable],
          ),
        );

        final bottomTable = RotatedBox(
          quarterTurns: widget.bottomTableUpsideDown ? 2 : 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [widget.bottomTable],
          ),
        );

        final borderWidth = settings.border?.width ?? 0.0;
        final rule =
            widget.boardParams?.rule ?? widget.controllerParams?.controller.rule ?? Rule.shogi;

        Widget board(BoardLayout layout) => BoardWidget(
          layout: layout,
          orientation: widget.orientation,
          controller: _controller!,
          onMove: rawOnMove,
          shapes: shapes,
          handHighlights: widget.handHighlights,
          settings: settings,
          boardKey: widget.boardKey,
          boardOverlay: widget.boardOverlay,
          error: widget.errorMessage,
        );

        if (orientation == Orientation.landscape) {
          const padding = kTabletBoardTableSidePadding;
          final layout = BoardLayout.fit(
            rule: rule,
            maxWidth: math.max(
              constraints.maxWidth / kGoldenRatio,
              constraints.maxWidth - kMinSideTableWidth,
            ),
            maxHeight: constraints.maxHeight - 2 * padding,
            placement: .beside,
            borderWidth: borderWidth,
          );

          return Padding(
            padding: const EdgeInsets.all(padding),
            child: Row(
              textDirection: boardPrefs.landscapeBoardPosition.textDirection,
              mainAxisSize: MainAxisSize.max,
              children: [
                board(layout),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      topTable,
                      if (boardPrefs.moveListDisplay && !widget.zenMode && _hasMoveList)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: _moveListContent(MoveListType.stacked),
                          ),
                        )
                      else
                        const Spacer(),

                      if (widget.userActionsBar != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: widget.userActionsBar,
                        ),

                      bottomTable,
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final isShortScreen = isShortVerticalScreen(context);
        // On a short screen there is no room for the players above and below the hands.
        final areTablesBesideHands =
            isShortScreen && !widget.topTableUpsideDown && !widget.bottomTableUpsideDown;
        final showMoveList = boardPrefs.moveListDisplay && _hasMoveList && !isShortScreen;
        final barHeight = widget.userActionsBar != null ? BottomBar.heightOf(context) : 0.0;
        final tablesHeight = areTablesBesideHands
            ? 0.0
            : isShortScreen
            ? 2 * _kMinShortTableHeight
            : _kMinTableHeight + (widget.minBottomTableHeight ?? _kMinTableHeight);
        final sidePadding = isTablet ? kTabletBoardTableSidePadding : 0.0;
        final layout = BoardLayout.fit(
          rule: rule,
          maxWidth: constraints.maxWidth - 2 * sidePadding,
          maxHeight:
              constraints.maxHeight -
              barHeight -
              tablesHeight -
              (showMoveList ? MoveList.inlineHeight : 0.0),
          placement: .aboveAndBelow,
          borderWidth: borderWidth,
        );
        final tablePadding = EdgeInsets.symmetric(
          horizontal: isTablet ? kTabletBoardTableSidePadding : 12.0,
        );

        return Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showMoveList)
              if (widget.zenMode)
                // display empty move list to keep the layout consistent in zen mode
                const MoveList(type: MoveListType.inline, moves: [], currentMoveIndex: 0)
              else
                _moveListContent(MoveListType.inline),
            Expanded(
              flex: widget.topTableFlex,
              child: areTablesBesideHands
                  ? const SizedBox.shrink()
                  : Padding(padding: tablePadding, child: topTable),
            ),
            // The board stays at the same place in the tree, so that its state is kept.
            BoardWithCompanions(
              layout: layout,
              opponentCompanion: areTablesBesideHands
                  ? CompactTable(child: Center(child: widget.topTable))
                  : null,
              playerCompanion: areTablesBesideHands
                  ? CompactTable(child: Center(child: widget.bottomTable))
                  : null,
              board: board(layout),
            ),
            Expanded(
              flex: widget.bottomTableFlex,
              child: areTablesBesideHands
                  ? const SizedBox.shrink()
                  : Padding(padding: tablePadding, child: bottomTable),
            ),
            if (widget.userActionsBar != null) widget.userActionsBar!,
          ],
        );
      },
    );
  }
}

/// The height kept for each player above and below the board.
const _kMinTableHeight = 46.0;

/// The height kept for each player on short screens.
const _kMinShortTableHeight = 38.0;

/// Tells the widgets that show a player that they are in the small space next to a hand.
class const CompactTable({super.key, required super.child}) extends InheritedWidget {
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CompactTable>() != null;

  @override
  bool updateShouldNotify(CompactTable oldWidget) => false;
}

/// A player in a [CompactTable]: the [name] over the [clock], shrunk to the space available.
class const CompactPlayerTable({required final Widget name, final Widget? clock, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      crossAxisAlignment: .start,
      children: [
        Flexible(child: name),
        if (clock != null)
          Flexible(
            flex: 2,
            child: FittedBox(fit: .scaleDown, alignment: .centerLeft, child: clock),
          ),
      ],
    );
  }
}

class const BoardSettingsOverrides({
  final Duration? animationDuration,
  final bool? blindfoldMode,
  final DrawShapeOptions? drawShape,
  final PieceOrientationBehavior? pieceOrientationBehavior,
  final PieceAssets? pieceAssets,
  final bool? enablePremoves,
}) {
  ShogiboardSettings merge(ShogiboardSettings settings) {
    return settings.copyWith(
      animationDuration: animationDuration,
      blindfoldMode: blindfoldMode,
      drawShape: drawShape,
      pieceOrientationBehavior: pieceOrientationBehavior,
      pieceAssets: pieceAssets,
      enablePremoves: enablePremoves,
    );
  }
}
