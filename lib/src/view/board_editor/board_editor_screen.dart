import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/board_editor/board_editor_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_actions.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_filters.dart';
import 'package:lichess_mobile/src/view/play/create_challenge_bottom_sheet.dart';
import 'package:lichess_mobile/src/view/user/pick_player_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/variant_setting.dart';
import 'package:lichess_mobile/src/widgets/variant_title.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shogiground/shogiground.dart';

class const BoardEditorScreen({super.key, final BoardEditorControllerParams? params})
    extends ConsumerWidget {
  static Route<dynamic> buildRoute(BoardEditorControllerParams? params) {
    return buildScreenRoute(screen: BoardEditorScreen(params: params));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boardEditorState = ref.watch(boardEditorControllerProvider(params));

    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      appBar: PlatformAppBar(
        title: VariantTitle(
          variant: boardEditorState.variant,
          title: Text(context.l10n.boardEditor),
          subtitle: Text(context.l10n.boardEditor),
        ),
      ),
      body: SafeArea(
        child: BoardTableLayout(
          rule: boardEditorState.variant.rule,
          minBottomHeight: _PiecePalette.heightFor(
            MediaQuery.widthOf(context),
            boardEditorState.variant.rule,
          ),
          boardBuilder: (layout) => _BoardEditor(layout: layout, params: params),
          bottom: Center(child: _PiecePalette(params: params)),
          side: Center(child: _PiecePalette(params: params)),
          bottomBar: _BottomBar(params),
        ),
      ),
    );
  }
}

/// The board and the hands.
///
/// A piece is put in hand by dragging it there, or by touching its place in the hand. In delete mode,
/// touching it takes it away.
class const _BoardEditor({
  required final BoardLayout layout,
  required final BoardEditorControllerParams? params,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = boardEditorControllerProvider(params);
    final editorState = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final settings = ref.watchBoardSettings(context, rule: layout.rule).forPlay(context);
    final BoardEditorState(:orientation, :hands) = editorState;
    final rule = layout.rule;

    return SizedBox.fromSize(
      size: layout.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final side in [if (layout.placement != .none) ...Side.values]) ...[
            Positioned.fromRect(
              rect: side == orientation ? layout.playerHandRect : layout.opponentHandRect,
              child: StaticShogiHand(
                rule: rule,
                sfen: editorState.sfen,
                side: side,
                orientation: orientation,
                squareWidth: layout.squareWidth,
                axis: layout.handAxis,
                pieceAssets: settings.pieceAssets,
              ),
            ),
            for (final role in handRoles(rule))
              Positioned.fromRect(
                rect: layout.handPieceRect(role, isPlayer: side == orientation),
                child: _HandPieceButton(
                  piece: Piece(side: side, role: role),
                  count: hands.side(side).countOf(role),
                  feedback: PieceDragFeedback(
                    piece: Piece(side: side, role: role),
                    squareSize: _squareSize(layout.squareWidth),
                    pieceAssets: settings.pieceAssets,
                    facingUp: side == orientation,
                  ),
                  onTap: () {
                    final piece = Piece(side: side, role: role);
                    editorState.deletePiecesActive
                        ? controller.removeFromHand(piece)
                        : controller.addToHand(piece);
                  },
                  onMovedAway: () => controller.removeFromHand(Piece(side: side, role: role)),
                ),
              ),
            // Over the buttons, which would otherwise hide it from the piece that is dropped. It lets
            // the touches through.
            Positioned.fromRect(
              rect: side == orientation ? layout.playerHandRect : layout.opponentHandRect,
              child: DragTarget<Piece>(
                onAcceptWithDetails: (details) =>
                    controller.addToHand(Piece(side: side, role: details.data.role)),
                builder: (context, candidates, _) => IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: candidates.isNotEmpty
                          ? Border.all(color: ColorScheme.of(context).primary, width: 2.0)
                          : null,
                      borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ],
          Positioned(
            left: layout.boardRect.left,
            top: layout.boardRect.top,
            child: ShogiboardEditor(
              width: layout.boardWidth,
              rule: rule,
              // unlockView is safe because shogiground will never modify the pieces
              pieces: editorState.pieces.unlockView,
              orientation: orientation,
              settings: settings,
              pointerMode: editorState.editorPointerMode,
              onDiscardedPiece: controller.discardPiece,
              onDroppedPiece: controller.movePiece,
              onEditedSquare: controller.editSquare,
            ),
          ),
        ],
      ),
    );
  }
}

Size _squareSize(double width) => Size(width, width / kSquareAspectRatio);

/// The invisible button over a piece in hand.
class const _HandPieceButton({
  required final Piece piece,
  required final int count,
  required final Widget feedback,
  required final VoidCallback onTap,

  /// Called when the piece was dragged to the board or to another hand.
  required final VoidCallback onMovedAway,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      label: '${context.l10n.sideName(piece.side)} ${context.l10n.roleName(piece.role)}: $count',
      child: GestureDetector(
        key: Key('hand-button-${piece.side.name}-${piece.role.name}'),
        behavior: .opaque,
        onTap: onTap,
        child: const SizedBox.expand(),
      ),
    );
    if (count == 0) return button;
    return Draggable<Piece>(
      dragAnchorStrategy: pointerDragAnchorStrategy,
      data: piece,
      feedback: feedback,
      onDragCompleted: onMovedAway,
      child: button,
    );
  }
}

/// The tools and the pieces of one side at a time, to put on the board or in hand.
///
/// Each promoted piece is below the piece it is made from.
class const _PiecePalette({required final BoardEditorControllerParams? params})
    extends ConsumerStatefulWidget {
  static const _columns = 9;
  static const _padding = 6.0;
  static const _maxSquareWidth = 64.0;

  static double _squareWidthFor(double width, int columns) =>
      math.min(_maxSquareWidth, width / columns);

  /// The pieces that are not made by promoting another one.
  static List<Role> _chushogiRoles() => [
    for (final role in allRoles(Rule.chushogi))
      if (unpromote(Rule.chushogi, role) == null) role,
  ];

  /// The height of the palette in portrait.
  static double heightFor(double width, Rule rule) {
    // The tools and every piece.
    final rows = rule == Rule.chushogi ? ((allRoles(rule).length + 3) / _columns).ceil() : 2;
    return rows * _squareSize(_squareWidthFor(width - 24.0, _columns)).height + 2 * _padding;
  }

  @override
  ConsumerState<_PiecePalette> createState() => _PiecePaletteState();
}

class _PiecePaletteState() extends ConsumerState<_PiecePalette> {
  Side? _side;

  @override
  Widget build(BuildContext context) {
    final provider = boardEditorControllerProvider(widget.params);
    final editorState = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final rule = editorState.variant.rule;
    final pieceAssets = ref
        .watch(boardPreferencesProvider.select((p) => p.pieceSetFor(rule)))
        .assets;
    final side = _side ?? editorState.orientation;
    final isChushogi = rule == Rule.chushogi;
    final basicRoles = isChushogi
        ? _PiecePalette._chushogiRoles()
        : [Role.king, ...handRoles(rule)];
    final promotedRoles = isChushogi ? basicRoles : handRoles(rule);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Next to the board there is less width, but more height.
        final isWide = constraints.maxWidth >= _PiecePalette._columns * 34.0;
        // The first row has the drag tool and the pieces that are not promoted, so that each
        // promoted piece is below the one it is made from.
        final columns = !isWide
            ? 6
            : isChushogi
            ? _PiecePalette._columns
            : basicRoles.length + 1;
        // The tiles keep the size of those of standard shogi on boards with fewer pieces.
        final squareSize = _squareSize(
          _PiecePalette._squareWidthFor(
            constraints.maxWidth,
            isWide ? _PiecePalette._columns : columns,
          ),
        );

        Widget pieceButton(Role role) {
          final piece = Piece(side: side, role: role);
          final isFacingUp = side == editorState.orientation;
          final pieceWidget = PieceWidget(
            piece: piece,
            size: squareSize,
            pieceAssets: pieceAssets,
            facingUp: isFacingUp,
          );
          return _PaletteButton(
            key: Key('piece-button-${side.name}-${role.name}'),
            size: squareSize,
            label: '${context.l10n.sideName(side)} ${context.l10n.roleName(role)}',
            isActive: editorState.activePieceOnEdit == piece,
            onTap: () => controller.updateMode(EditorPointerMode.edit, piece),
            child: Draggable<Piece>(
              dragAnchorStrategy: pointerDragAnchorStrategy,
              data: piece,
              feedback: PieceDragFeedback(
                piece: piece,
                squareSize: squareSize,
                pieceAssets: pieceAssets,
                facingUp: isFacingUp,
              ),
              onDragStarted: () => controller.updateMode(EditorPointerMode.drag),
              child: pieceWidget,
            ),
          );
        }

        final palette = Container(
          margin: const EdgeInsets.symmetric(vertical: _PiecePalette._padding),
          clipBehavior: .hardEdge,
          width: columns * squareSize.width,
          decoration: BoxDecoration(
            color: ColorScheme.of(context).surfaceContainerHighest,
            borderRadius: const BorderRadius.all(Radius.circular(5.0)),
          ),
          child: Wrap(
            children: [
              _PaletteButton(
                key: const Key('drag-button'),
                size: squareSize,
                label: context.l10n.preferencesDragPiece,
                isActive: editorState.editorPointerMode == EditorPointerMode.drag,
                onTap: () => controller.updateMode(EditorPointerMode.drag),
                child: Icon(CupertinoIcons.hand_draw, size: 0.7 * squareSize.width),
              ),
              ...basicRoles.map(pieceButton),
              _PaletteButton(
                key: const Key('delete-button'),
                size: squareSize,
                label: context.l10n.delete,
                isActive: editorState.deletePiecesActive,
                activeColor: context.lichessColors.red,
                onTap: () => controller.updateMode(EditorPointerMode.edit),
                child: Icon(CupertinoIcons.delete, size: 0.6 * squareSize.width),
              ),
              _PaletteButton(
                key: const Key('side-button'),
                size: squareSize,
                label: context.l10n.sideName(side.opposite),
                onTap: () {
                  setState(() => _side = side.opposite);
                  if (editorState.activePieceOnEdit case final piece?) {
                    controller.updateMode(
                      EditorPointerMode.edit,
                      Piece(side: side.opposite, role: piece.role),
                    );
                  }
                },
                child: Icon(Icons.swap_vert, size: 0.7 * squareSize.width),
              ),
              for (final role in promotedRoles)
                if (promote(rule, role) case final promoted?)
                  pieceButton(promoted)
                else if (isWide && !isChushogi)
                  SizedBox.fromSize(size: squareSize),
            ],
          ),
        );
        // The many pieces of chushogi may not fit.
        return isChushogi ? SingleChildScrollView(child: palette) : palette;
      },
    );
  }
}

/// A square of the palette.
class const _PaletteButton({
  required final Size size,
  required final String label,
  required final VoidCallback onTap,
  required final Widget child,
  final bool isActive = false,
  final Color? activeColor,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: GestureDetector(
        behavior: .opaque,
        onTap: onTap,
        child: SizedBox.fromSize(
          size: size,
          child: ColoredBox(
            color: isActive
                ? activeColor ?? ColorScheme.of(context).primary.withValues(alpha: 0.6)
                : Colors.transparent,
            child: child,
          ),
        ),
      ),
    );
  }
}

class const _BottomBar(final BoardEditorControllerParams? params) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorController = boardEditorControllerProvider(params);
    final editorState = ref.watch(editorController);
    final position = editorState.position;

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarButton(
          icon: Icons.menu,
          label: context.l10n.menu,
          onTap: () => showAdaptiveActionSheet<void>(
            context: context,
            actions: [
              BottomSheetAction(
                leading: const Icon(Icons.restart_alt),
                makeLabel: (context) => Text(context.l10n.startPosition),
                onPressed: () {
                  ref
                      .read(editorController.notifier)
                      .loadSfen(editorState.variant.initialPosition.sfen);
                },
              ),
              BottomSheetAction(
                leading: const Icon(Icons.paste),
                makeLabel: (context) => Text(context.l10n.mobileLoadPosition),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      _SfenDialog(onSfenLoaded: ref.read(editorController.notifier).loadSfen),
                ),
              ),
              BottomSheetAction(
                leading: const Icon(Icons.category_outlined),
                makeLabel: (context) => Text(context.l10n.variant),
                onPressed: () => showVariantPicker(
                  context,
                  selected: editorState.variant,
                  onSelected: ref.read(editorController.notifier).setVariant,
                ),
              ),
              BottomSheetAction(
                leading: const Icon(LichessIcons.challenge),
                makeLabel: (context) => Text(context.l10n.mobileChallengeFromPosition),
                onPressed: () {
                  final authUser = ref.read(authControllerProvider);
                  if (authUser == null) {
                    showSnackBar(
                      context,
                      context.l10n.registerToSendChallenges,
                      type: SnackBarType.error,
                    );
                    return;
                  }
                  Navigator.of(context).push(
                    PickPlayerScreen.buildRoute(
                      onUserTap: (user) {
                        if (user.id == authUser.user.id) {
                          showSnackBar(
                            context,
                            context.l10n.mobileYouCannotChallengeYourself,
                            type: SnackBarType.error,
                          );
                        }
                        showAdaptiveBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          useRootNavigator: true,
                          builder: (_) => CreateChallengeBottomSheet(
                            user: user,
                            positionSfen: editorState.sfen,
                            variant: editorState.variant,
                            navigator: Navigator.of(context),
                          ),
                        );
                      },
                      title: Text(context.l10n.mobileChallengeFromPosition),
                    ),
                  );
                },
              ),
              if (position != null && !position.isEnd())
                BottomSheetAction(
                  leading: const Icon(Icons.play_circle_outline),
                  makeLabel: (context) => Text(context.l10n.continueFromHere),
                  onPressed: () =>
                      showContinueFromHereMenu(context, editorState.variant, editorState.sfen),
                ),
              if (handRoles(editorState.variant.rule).isNotEmpty)
                BottomSheetAction(
                  leading: const Icon(Icons.back_hand_outlined),
                  makeLabel: (context) => Text(context.l10n.fillXHand(context.l10n.gote)),
                  onPressed: ref.read(editorController.notifier).fillGoteHand,
                ),
              BottomSheetAction(
                leading: const Icon(Icons.delete_outline),
                makeLabel: (context) => Text(context.l10n.clearBoard),
                onPressed: () {
                  ref.read(editorController.notifier).clearBoard();
                },
              ),
              BottomSheetAction(
                leading: const Icon(Icons.share_outlined),
                makeLabel: (context) => Text(context.l10n.mobileSharePositionAsSfen),
                onPressed: () => launchShareDialog(context, ShareParams(text: editorState.sfen)),
              ),
            ],
          ),
        ),
        BottomBarButton(
          key: const Key('flip-button'),
          label: context.l10n.flipBoard,
          onTap: ref.read(boardEditorControllerProvider(params).notifier).flipBoard,
          icon: Icons.swap_vert,
        ),
        BottomBarButton(
          key: const Key('analysis-board-button'),
          label: context.l10n.analysis,
          onTap: position != null
              ? () {
                  Navigator.of(context).push(
                    AnalysisScreen.buildRoute(
                      AnalysisOptions.line(
                        id: const StringId('board_editor_position'),
                        orientation: editorState.orientation,
                        usiLine: UsiLine(position: position, moves: const []).toString(),
                        isComputerAnalysisAllowed: true,
                        variant: editorState.variant,
                      ),
                    ),
                  );
                }
              : null,
          icon: Icons.biotech,
        ),
        BottomBarButton(
          label: context.l10n.mobileFilters,
          onTap: () => showAdaptiveBottomSheet<void>(
            context: context,
            builder: (BuildContext context) => BoardEditorFilters(params: params),
            showDragHandle: true,
            constraints: BoxConstraints(minHeight: MediaQuery.heightOf(context) * 0.5),
          ),
          icon: Icons.tune,
        ),
      ],
    );
  }
}

class const _SfenDialog({required final void Function(String sfen) onSfenLoaded})
    extends StatefulWidget {
  @override
  State<_SfenDialog> createState() => _SfenDialogState();
}

class _SfenDialogState() extends State<_SfenDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text == null || !mounted) return;

    final text = data!.text!.trim();
    if (text.isEmpty) return;

    _controller.text = text;
    try {
      widget.onSfenLoaded(text);
    } catch (_) {
      showSnackBar(context, context.l10n.invalidSfen, type: SnackBarType.error);
    } finally {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: TextField(
        controller: _controller,
        readOnly: true,
        onTap: _pasteFromClipboard,
        decoration: InputDecoration(
          hintText: context.l10n.mobilePasteSfenHere,
          hintMaxLines: 2,
          suffixIcon: IconButton(
            icon: const Icon(Icons.paste),
            onPressed: _pasteFromClipboard,
            tooltip: context.l10n.mobilePasteFromClipboard,
          ),
        ),
      ),
    );
  }
}
