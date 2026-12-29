import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/correspondence/correspondence_game_storage.dart';
import 'package:lichess_mobile/src/model/correspondence/offline_correspondence_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/correspondence_clock_widget.dart';
import 'package:lichess_mobile/src/view/game/game_player.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/variant_title.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

class const OfflineCorrespondenceGameScreen({
  required final (DateTime, OfflineCorrespondenceGame) initialGame,
  super.key,
}) extends StatefulWidget {
  static Route<dynamic> buildRoute({required (DateTime, OfflineCorrespondenceGame) initialGame}) {
    return buildScreenRoute(screen: OfflineCorrespondenceGameScreen(initialGame: initialGame));
  }

  @override
  State<OfflineCorrespondenceGameScreen> createState() => _OfflineCorrespondenceGameScreenState();
}

class _OfflineCorrespondenceGameScreenState() extends State<OfflineCorrespondenceGameScreen> {
  late (DateTime, OfflineCorrespondenceGame) currentGame;

  @override
  void initState() {
    currentGame = widget.initialGame;
    super.initState();
  }

  void goToNextGame((DateTime, OfflineCorrespondenceGame) nextGame) {
    setState(() {
      currentGame = nextGame;
    });
  }

  @override
  Widget build(BuildContext context) {
    final (lastModified, game) = currentGame;
    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      appBar: PlatformAppBar(title: _Title(game)),
      body: _Body(game: game, lastModified: lastModified, onGameChanged: goToNextGame),
    );
  }
}

class const _Title(final OfflineCorrespondenceGame game) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mode = game.rated ? ' • ${context.l10n.rated}' : ' • ${context.l10n.casual}';
    final time = game.daysPerTurn != null ? context.l10n.nbDays(game.daysPerTurn!) : '∞';
    return VariantTitle(
      variant: game.variant,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(game.perf.icon, color: DefaultTextStyle.of(context).style.color),
          const SizedBox(width: 4.0),
          Text('$time$mode'),
        ],
      ),
      subtitle: Text('$time$mode'),
    );
  }
}

class const _Body({
  required final OfflineCorrespondenceGame game,
  required final DateTime lastModified,
  required final void Function((DateTime, OfflineCorrespondenceGame)) onGameChanged,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  late OfflineCorrespondenceGame game;
  int stepCursor = 0;
  (int, MoveOrDrop)? moveToConfirm;
  bool isBoardTurned = false;

  bool get isReplaying => stepCursor < game.steps.length - 1;
  bool get canGoForward => stepCursor < game.steps.length - 1;
  bool get canGoBackward => stepCursor > 0;

  @override
  void initState() {
    game = widget.game;
    stepCursor = widget.game.steps.length - 1;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant _Body oldWidget) {
    if (oldWidget.game.id != widget.game.id) {
      game = widget.game;
      stepCursor = widget.game.steps.length - 1;
      moveToConfirm = null;
      isBoardTurned = false;
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    final offlineOngoingGames = ref.watch(offlineOngoingCorrespondenceGamesProvider);

    final position = game.positionAt(stepCursor);
    final youAre = game.youAre;

    final gote = GamePlayer(
      game: game,
      side: Side.gote,
      shouldLinkToUserProfile: false,
      mePlaying: youAre == Side.gote,
      confirmMoveCallbacks: youAre == Side.gote && moveToConfirm != null
          ? (confirm: confirmMove, cancel: cancelMove)
          : null,
      clock: youAre == Side.gote && game.clock != null
          ? CorrespondenceClock(
              duration: activeClockSide == Side.gote
                  ? game.estimatedTimeLeft(Side.gote, widget.lastModified)!
                  : game.clock!.forSide(Side.gote),
              active: activeClockSide == Side.gote,
              // lastModified changes on every move write, so it serves as a
              // reliable signal that the server sent a new authoritative clock reading.
              resetId: widget.lastModified.millisecondsSinceEpoch,
            )
          : null,
    );
    final sente = GamePlayer(
      game: game,
      side: Side.sente,
      shouldLinkToUserProfile: false,
      mePlaying: youAre == Side.sente,
      confirmMoveCallbacks: youAre == Side.sente && moveToConfirm != null
          ? (confirm: confirmMove, cancel: cancelMove)
          : null,
      clock: game.clock != null
          ? CorrespondenceClock(
              duration: activeClockSide == Side.sente
                  ? game.estimatedTimeLeft(Side.sente, widget.lastModified)!
                  : game.clock!.forSide(Side.sente),
              active: activeClockSide == Side.sente,
              // lastModified changes on every move write, so it serves as a
              // reliable signal that the server sent a new authoritative clock reading.
              resetId: widget.lastModified.millisecondsSinceEpoch,
            )
          : null,
    );

    final topPlayer = youAre == Side.sente ? gote : sente;
    final bottomPlayer = youAre == Side.sente ? sente : gote;

    return Column(
      children: [
        Expanded(
          child: SafeArea(
            child: GameLayout(
              key: ValueKey(game.id),
              orientation: isBoardTurned ? youAre!.opposite : youAre!,
              boardParams: GameBoardParams.interactive(
                position: position,
                playerSide: game.playable && !isReplaying
                    ? youAre == Side.sente
                          ? PlayerSide.sente
                          : PlayerSide.gote
                    : PlayerSide.none,
                lastMove: game.moveAt(stepCursor),
                onMove: (move, {viaDragAndDrop}) {
                  onUserMove(move);
                },
              ),
              topTable: topPlayer,
              bottomTable: bottomPlayer,
              moves: game.movesText(ref.watch(moveNotationProvider)),
              firstMoveNumber: game.steps.first.position.moveNumber,
              currentMoveIndex: stepCursor,
              onSelectMove: (moveIndex) {
                // ref.read(ctrlProvider.notifier).cursorAt(moveIndex);
              },
              userActionsBar: BottomBar(
                cupertinoGlass: true,
                children: [
                  BottomBarButton(label: context.l10n.menu, onTap: _showGameMenu, icon: Icons.menu),
                  BottomBarButton(
                    label: context.l10n.analysis,
                    onTap: () {
                      Navigator.of(context).push(
                        AnalysisScreen.buildRoute(
                          AnalysisOptions.line(
                            id: game.id,
                            orientation: game.youAre!,
                            usiLine: game.usiLine.toString(),
                            isComputerAnalysisAllowed: false,
                            variant: game.variant,
                            initialMoveCursor: stepCursor,
                            // TODO implement offline storage and syncing of conditional premoves in CorrespondenceService and OfflineCorrespondenceGame
                            // Until then, we do not enable conditional premoves in offline correspondence games
                          ),
                        ),
                      );
                    },
                    icon: Icons.biotech,
                  ),
                  BottomBarButton(
                    label: context.l10n.mobileNextGame,
                    icon: Icons.skip_next,
                    onTap: offlineOngoingGames.maybeWhen(
                      data: (games) {
                        final nextTurn = games
                            .whereNot((g) => g.$2.id == game.id)
                            .firstWhereOrNull((g) => g.$2.isMyTurn);
                        return nextTurn != null
                            ? () {
                                widget.onGameChanged(nextTurn);
                              }
                            : null;
                      },
                      orElse: () => null,
                    ),
                  ),
                  BottomBarGroup(
                    navigation: true,
                    children: [
                      RepeatButton(
                        onLongPress: canGoBackward ? () => moveBackward() : null,
                        child: BottomBarButton(
                          onTap: canGoBackward ? () => moveBackward() : null,
                          label: context.l10n.prev,
                          icon: CupertinoIcons.chevron_back,
                          showTooltip: false,
                        ),
                      ),
                      RepeatButton(
                        onLongPress: canGoForward ? () => moveForward() : null,
                        child: BottomBarButton(
                          onTap: canGoForward ? () => moveForward() : null,
                          label: context.l10n.next,
                          icon: CupertinoIcons.chevron_forward,
                          showTooltip: false,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showGameMenu() => showAdaptiveActionSheet(
    context: context,
    actions: [
      BottomSheetAction(
        leading: const Icon(Icons.swap_vert),
        makeLabel: (context) => Text(context.l10n.flipBoard),
        onPressed: () => setState(() => isBoardTurned = !isBoardTurned),
      ),
      if (game.registeredMove != null)
        BottomSheetAction(
          leading: const Icon(Icons.delete_outline),
          makeLabel: (context) => Text(context.l10n.mobileCorrespondenceClearSavedMove),
          onPressed: () => showConfirmDialog<void>(
            context,
            title: Text(context.l10n.mobileCorrespondenceClearSavedMove),
            isDestructiveAction: true,
            onConfirm: deleteRegisteredMove,
          ),
        ),
    ],
  );

  void moveBackward() {
    if (stepCursor > 0) {
      setState(() {
        stepCursor = stepCursor - 1;
      });
      _replayCurrentMove();
    }
  }

  void moveForward() {
    if (stepCursor < game.steps.length - 1) {
      setState(() {
        stepCursor = stepCursor + 1;
      });
      _replayCurrentMove();
    }
  }

  void onUserMove(MoveOrDrop move) {
    final (position, playedMove) = game.lastPosition.playMove(move);
    final newStep = GameStep(position: position, playedMove: playedMove);

    setState(() {
      moveToConfirm = (game.lastPosition.ply, move);
      game = game.copyWith(steps: game.steps.add(newStep));
      stepCursor = stepCursor + 1;
    });

    ref.read(moveFeedbackServiceProvider).playedMove(playedMove);
  }

  Future<void> confirmMove() async {
    setState(() {
      game = game.copyWith(
        registeredMoveAtPly: moveToConfirm!.$1,
        registeredMove: moveToConfirm!.$2,
      );
      moveToConfirm = null;
    });

    final storage = await ref.read(correspondenceGameStorageProvider.future);
    storage.save(game);
  }

  void cancelMove() {
    setState(() {
      moveToConfirm = null;
      stepCursor = stepCursor - 1;
      game = game.copyWith(steps: game.steps.removeLast());
    });
  }

  Future<void> deleteRegisteredMove() async {
    setState(() {
      stepCursor = stepCursor - 1;
      game = game.copyWith(
        steps: game.steps.removeLast(),
        registeredMove: null,
        registeredMoveAtPly: null,
      );
    });

    final storage = await ref.read(correspondenceGameStorageProvider.future);
    storage.save(game);
  }

  Side? get activeClockSide {
    if (game.status == GameStatus.started) {
      final pos = game.lastPosition;
      if (game.steps.length > 2) {
        return moveToConfirm != null ? pos.turn.opposite : pos.turn;
      }
    }
    return null;
  }

  void _replayCurrentMove() {
    ref.read(moveFeedbackServiceProvider).replayedMove(game.stepAt(stepCursor).playedMove);
  }
}
