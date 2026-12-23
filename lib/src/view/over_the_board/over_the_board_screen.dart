import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_clock.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_storage.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_preferences.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/game_player.dart';
import 'package:lichess_mobile/src/view/game/game_result_dialog.dart';
import 'package:lichess_mobile/src/view/over_the_board/configure_over_the_board_game.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/local_game_clock_widget.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

class const OverTheBoardScreen({
  /// Optional initial SFEN to start the game from a custom position.
  final String? initialSfen,

  super.key,
}) extends StatelessWidget {
  static Route<void> buildRoute({String? initialSfen}) {
    return buildScreenRoute(screen: OverTheBoardScreen(initialSfen: initialSfen));
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      appBar: PlatformAppBar(
        title: Text(context.l10n.mobileOverTheBoard),
        actions: [
          SemanticIconButton(
            onPressed: () => showConfigureDisplaySettings(context),
            semanticsLabel: context.l10n.settingsSettings,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _Body(initialSfen: initialSfen),
    );
  }
}

class const _Body({final String? initialSfen}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  final _boardKey = GlobalKey(debugLabel: 'boardOnOverTheBoardScreen');

  Side orientation = Side.sente;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // If we have an initial SFEN, always show the new game dialog
      if (widget.initialSfen != null) {
        if (!mounted) return;
        showConfigureGameSheet(context, isDismissible: true, initialSfen: widget.initialSfen);
        return;
      }

      final ongoingGame = await ref.read(overTheBoardGameStorageProvider).fetchOngoingGame();
      if (ongoingGame != null && ongoingGame.game.steps.length > 1 && !ongoingGame.game.finished) {
        ref.read(overTheBoardGameControllerProvider.notifier).loadOngoingGame(ongoingGame.game);

        ref
            .read(overTheBoardClockProvider.notifier)
            .setupClock(
              ongoingGame.clockConfig,
              sente: ongoingGame.senteClock,
              gote: ongoingGame.goteClock,
            );
      } else {
        if (!mounted) return;
        showConfigureGameSheet(context, isDismissible: true);
      }
    });
  }

  Future<void> _saveGameState() async {
    if (!context.mounted) return;
    ref.read(overTheBoardClockProvider.notifier).pause();
    final clockState = ref.read(overTheBoardClockProvider);
    final gameState = ref.read(overTheBoardGameControllerProvider);
    await ref
        .read(overTheBoardGameStorageProvider)
        .save(
          gameState.game,
          clockConfig: clockState.config,
          senteClock: clockState.sente,
          goteClock: clockState.gote,
        );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(overTheBoardGameControllerProvider);
    final overTheBoardPrefs = ref.watch(overTheBoardPreferencesProvider);

    ref.listen(overTheBoardClockProvider.select((value) => value.flagSide), (previous, flagSide) {
      if (previous == null && flagSide != null) {
        ref.read(overTheBoardGameControllerProvider.notifier).onFlag(flagSide);
      }
    });

    ref.listen(overTheBoardGameControllerProvider, (previous, newGameState) {
      if (previous?.finished == false && newGameState.finished) {
        ref.read(overTheBoardClockProvider.notifier).pause();
        Timer(const Duration(milliseconds: 500), () {
          if (context.mounted) {
            showAdaptiveDialog<void>(
              context: context,
              builder: (context) => OverTheBoardGameResultDialog(
                game: newGameState.game,
                onRematch: () {
                  setState(() {
                    orientation = orientation.opposite;
                    ref.read(overTheBoardGameControllerProvider.notifier).rematch();
                    ref.read(overTheBoardClockProvider.notifier).restart();
                    Navigator.pop(context);
                  });
                },
                onAnalysis: (options) =>
                    Navigator.of(this.context).push(AnalysisScreen.buildRoute(options)),
              ),
              barrierDismissible: true,
            );
          }
        });
      }
    });

    final blindfoldMode = overTheBoardPrefs.blindfoldMode;

    return WakelockWidget(
      child: PopScope(
        onPopInvokedWithResult: (_, _) async {
          await _saveGameState();
        },
        child: FocusDetector(
          onForegroundLost: _saveGameState,
          child: Column(
            children: [
              Expanded(
                child: SafeArea(
                  child: GameLayout(
                    key: _boardKey,
                    topTable: _Player(
                      side: orientation.opposite,
                      clockKey: const ValueKey('topClock'),
                    ),
                    topTableUpsideDown:
                        !overTheBoardPrefs.flipPiecesAfterMove || orientation != gameState.turn,
                    bottomTable: _Player(
                      side: orientation,
                      clockKey: const ValueKey('bottomClock'),
                    ),
                    bottomTableUpsideDown:
                        overTheBoardPrefs.flipPiecesAfterMove && orientation != gameState.turn,
                    orientation: orientation,
                    boardParams: GameBoardParams.interactive(
                      position: gameState.currentPosition,
                      playerSide: gameState.game.finished
                          ? PlayerSide.none
                          : gameState.turn == Side.sente
                          ? PlayerSide.sente
                          : PlayerSide.gote,
                      lastMove: gameState.lastMove,
                      onMove: (move, {viaDragAndDrop}) {
                        ref.read(overTheBoardGameControllerProvider.notifier).makeMove(move);
                      },
                    ),
                    moves: gameState.game.movesText(ref.watch(moveNotationProvider)),
                    firstMoveNumber: gameState.game.steps.first.position.moveNumber,
                    currentMoveIndex: gameState.stepCursor,
                    boardSettingsOverrides: BoardSettingsOverrides(
                      drawShape: const DrawShapeOptions(enable: false),
                      pieceOrientationBehavior: overTheBoardPrefs.flipPiecesAfterMove
                          ? PieceOrientationBehavior.sideToPlay
                          : PieceOrientationBehavior.opponentUpsideDown,
                      enablePremoves: false,
                      blindfoldMode: blindfoldMode,
                    ),
                    userActionsBar: _BottomBar(
                      onFlipBoard: () {
                        setState(() {
                          orientation = orientation.opposite;
                        });
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _BottomBar({required final VoidCallback onFlipBoard}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(overTheBoardGameControllerProvider);
    final clock = ref.watch(overTheBoardClockProvider);

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarButton(
          label: context.l10n.menu,
          onTap: () {
            _showOtbGameMenu(context, ref);
          },
          icon: Icons.menu,
        ),
        if (!clock.config.isInfinite)
          BottomBarButton(
            label: clock.active ? context.l10n.pause : context.l10n.mobileResume,
            onTap: gameState.finished
                ? null
                : () {
                    if (clock.active) {
                      ref.read(overTheBoardClockProvider.notifier).pause();
                    } else {
                      ref.read(overTheBoardClockProvider.notifier).resume(gameState.turn);
                    }
                  },
            icon: clock.active ? CupertinoIcons.pause : CupertinoIcons.play,
          ),
        BottomBarGroup(
          navigation: true,
          children: [
            BottomBarButton(
              label: context.l10n.prev,
              onTap: gameState.canGoBack
                  ? () {
                      ref.read(overTheBoardGameControllerProvider.notifier).goBack();
                      if (clock.active) {
                        ref
                            .read(overTheBoardClockProvider.notifier)
                            .switchSide(newSideToMove: gameState.turn.opposite, creditMove: false);
                      }
                    }
                  : null,
              icon: CupertinoIcons.chevron_back,
            ),
            BottomBarButton(
              label: context.l10n.next,
              onTap: gameState.canGoForward
                  ? () {
                      ref.read(overTheBoardGameControllerProvider.notifier).goForward();
                      if (clock.active) {
                        ref
                            .read(overTheBoardClockProvider.notifier)
                            .switchSide(newSideToMove: gameState.turn.opposite, creditMove: false);
                      }
                    }
                  : null,
              icon: CupertinoIcons.chevron_forward,
            ),
          ],
        ),
        BottomBarButton(
          label: context.l10n.mobileTakeback,
          onTap: gameState.canGoBack
              ? () {
                  ref.read(overTheBoardGameControllerProvider.notifier).goBack();
                  if (clock.active) {
                    ref
                        .read(overTheBoardClockProvider.notifier)
                        .switchSide(newSideToMove: gameState.turn.opposite, creditMove: false);
                  }
                }
              : null,
          icon: Icons.undo,
        ),
      ],
    );
  }

  Future<void> _showOtbGameMenu(BuildContext context, WidgetRef ref) {
    final gameState = ref.read(overTheBoardGameControllerProvider);
    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.mobileNewGame),
          onPressed: () => showConfigureGameSheet(context, isDismissible: true),
        ),
        if (gameState.game.finished)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.analysis),
            onPressed: () => Navigator.of(context).push(
              AnalysisScreen.buildRoute(
                AnalysisOptions.line(
                  id: const StringId('otb_finished_game_analysis'),
                  orientation: Side.sente,
                  initialMoveCursor: gameState.stepCursor,
                  usiLine: gameState.game.usiLine.toString(),
                  clocks: gameState.game.clocks,
                  clockConfig: gameState.game.meta.clock?.config,
                  isComputerAnalysisAllowed: true,
                  variant: gameState.game.meta.variant,
                ),
              ),
            ),
          ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: onFlipBoard,
        ),
        if (gameState.game.drawable)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.offerDraw),
            onPressed: () {
              final offerer = context.l10n.sideName(
                gameState.turn,
                isHandicap: isHandicapSfen(gameState.game.initialSfen),
              );
              showAdaptiveDialog<void>(
                context: context,
                builder: (context) => YesNoDialog(
                  title: Text('${context.l10n.draw}?'),
                  content: Text('$offerer offers draw. Does opponent accept?'),
                  onYes: () {
                    Navigator.pop(context);
                    ref.read(overTheBoardGameControllerProvider.notifier).draw();
                  },
                  onNo: () => Navigator.pop(context),
                ),
              );
            },
          ),
        if (gameState.game.resignable)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.resign),
            onPressed: () {
              final offerer = context.l10n.sideName(
                gameState.turn,
                isHandicap: isHandicapSfen(gameState.game.initialSfen),
              );
              showAdaptiveDialog<void>(
                context: context,
                builder: (context) => YesNoDialog(
                  title: Text('${context.l10n.resign}?'),
                  content: Text(context.l10n.mobileResignAsX(offerer)),
                  onYes: () {
                    Navigator.pop(context);
                    ref.read(overTheBoardGameControllerProvider.notifier).resign();
                  },
                  onNo: () => Navigator.pop(context),
                ),
              );
            },
          ),
      ],
    );
  }
}

class const _Player({required final Key clockKey, required final Side side})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(overTheBoardGameControllerProvider.select((state) => state.game));
    final hasClock = ref.watch(overTheBoardClockProvider.select((c) => !c.config.isInfinite));

    return GamePlayer(
      game: game,
      side: side,
      shouldLinkToUserProfile: false,
      clock: hasClock ? _PlayerClock(side: side, key: clockKey) : null,
    );
  }
}

/// The clock of [side], self-watching so that a running clock rebuilds only itself.
class const _PlayerClock({required final Side side, super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      LocalGameClockWidget(clock: ref.watch(overTheBoardClockProvider), side: side);
}
