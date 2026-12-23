import 'dart:async';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_player.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/local_game_clock.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/practice_comment.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/game/offline_computer_game.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_clock.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_controller.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_preferences.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_storage.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/status_l10n.dart';
import 'package:lichess_mobile/src/view/offline_computer/opponent_settings.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/local_game_clock_widget.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:lichess_mobile/src/widgets/start_position_setting.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

extension _MoveVerdictDisplay on MoveVerdict {
  IconData get icon => switch (this) {
    .goodMove => Icons.check_circle,
    .notBest => Icons.info,
    .inaccuracy => Icons.help,
    .mistake => Icons.error,
    .blunder => Icons.cancel,
  };

  Color get color => switch (this) {
    .goodMove || .notBest => Colors.lightGreen,
    .inaccuracy => LichessColors.inaccuracy,
    .mistake => LichessColors.mistake,
    .blunder => LichessColors.blunder,
  };
}

class const OfflineComputerGameScreen({
  /// Optional initial SFEN to start the game from a custom position.
  final String? initialSfen,
  super.key,
}) extends ConsumerWidget {
  static Route<void> buildRoute({String? initialSfen}) {
    return buildScreenRoute(screen: OfflineComputerGameScreen(initialSfen: initialSfen));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final practiceMode = ref.watch(
      offlineComputerGameControllerProvider.select((s) => s.game.practiceMode),
    );
    final title = practiceMode
        ? context.l10n.practiceWithComputer
        : context.l10n.playWithTheMachine;

    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      appBar: PlatformAppBar(
        title: AppBarTitleText(title),
        actions: [
          SemanticIconButton(
            icon: const Icon(Icons.settings),
            semanticsLabel: context.l10n.settingsSettings,
            onPressed: () {
              showAdaptiveBottomSheet<void>(
                context: context,
                builder: (_) => const _OfflineComputerGameSettingsSheet(),
              );
            },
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
  final _boardKey = GlobalKey(debugLabel: 'boardOnOfflineComputerScreen');

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // If we have an initial SFEN, always show the new game dialog
      if (widget.initialSfen != null) {
        if (!mounted) return;
        _showNewGameDialog();
        return;
      }

      final savedGame = await ref.read(offlineComputerGameStorageProvider).fetchGame();
      if (savedGame != null && savedGame.game.steps.length > 1) {
        ref.read(offlineComputerGameControllerProvider.notifier).loadGame(savedGame);
      } else {
        if (!mounted) return;
        _showNewGameDialog();
      }
    });
  }

  Future<void> _saveGameState() async {
    if (!mounted) return;
    ref.read(offlineComputerGameControllerProvider.notifier).suspendClock();
    final state = ref.read(offlineComputerGameControllerProvider);
    final clock = ref.read(offlineComputerClockProvider);
    await ref
        .read(offlineComputerGameStorageProvider)
        .save(
          SavedOfflineComputerGame(
            game: state.game,
            clockConfig: clock.config,
            senteClock: clock.sente,
            goteClock: clock.gote,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(offlineComputerGameControllerProvider);

    ref.listen(offlineComputerGameControllerProvider, (previous, newGameState) {
      if (previous?.finished == false && newGameState.finished) {
        Timer(const Duration(milliseconds: 500), () {
          if (context.mounted) {
            showAdaptiveDialog<void>(
              context: context,
              builder: (context) => OfflineComputerGameResultDialog(
                game: newGameState.game,
                onNewGame: () {
                  Navigator.pop(context);
                  _showNewGameDialog();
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

    final controller = ref.read(offlineComputerGameControllerProvider.notifier);
    final isBoardFlipped = ref.watch(_isBoardFlippedProvider);
    final orientation = gameState.game.playerSide;
    final isPlayerTurn = gameState.turn == orientation && !gameState.isEngineThinking;

    final blindfoldMode = ref.watch(
      offlineComputerGamePreferencesProvider.select((p) => p.blindfoldMode),
    );

    return WakelockWidget(
      child: PopScope(
        onPopInvokedWithResult: (_, _) async {
          // Save state even if the game is finished, we might want to analyse it later
          await _saveGameState();
        },
        child: FocusDetector(
          onForegroundLost: _saveGameState,
          onFocusLost: () {
            controller.suspendAnalysis();
            controller.suspendClock();
          },
          onFocusRegained: () {
            controller.resumeAnalysis();
            controller.resumeClock();
          },
          child: Column(
            children: [
              Expanded(
                child: SafeArea(
                  child: GameLayout(
                    key: _boardKey,
                    topTable: _Player(side: isBoardFlipped ? orientation : orientation.opposite),
                    bottomTable: _Player(side: isBoardFlipped ? orientation.opposite : orientation),
                    topTableFlex: gameState.game.practiceMode ? 2 : 1,
                    bottomTableFlex: gameState.game.practiceMode ? 5 : 1,
                    orientation: isBoardFlipped ? orientation.opposite : orientation,
                    shapes: _buildBoardShapes(gameState),
                    handHighlights: {
                      if (gameState.hintMove case DropMove(:final role))
                        Piece(side: gameState.game.playerSide, role: role): ShapeColor.green.color,
                    },
                    minBottomTableHeight: gameState.game.practiceMode ? 110.0 : null,
                    boardSettingsOverrides: BoardSettingsOverrides(
                      enablePremoves: false,
                      blindfoldMode: blindfoldMode,
                    ),
                    boardParams: GameBoardParams.interactive(
                      position: gameState.currentPosition,
                      playerSide: gameState.game.finished
                          ? PlayerSide.none
                          : isPlayerTurn && !gameState.isEvaluatingMove
                          ? (orientation == Side.sente ? PlayerSide.sente : PlayerSide.gote)
                          : PlayerSide.none,
                      lastMove: gameState.lastMove,
                      onMove: (move, {viaDragAndDrop}) {
                        ref.read(offlineComputerGameControllerProvider.notifier).makeMove(move);
                      },
                    ),
                    moves: gameState.game.movesText(ref.watch(moveNotationProvider)),
                    firstMoveNumber: gameState.game.steps.first.position.moveNumber,
                    currentMoveIndex: gameState.stepCursor,
                    userActionsBar: _BottomBar(onNewGame: () => _showNewGameDialog()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNewGameDialog() {
    // Draggable, so that it is dismissed by dragging it down: it is too tall to leave much room to
    // tap outside of it.
    showAdaptiveDraggableBottomSheet<void>(
      context: context,
      initialChildSize: 0.9,
      maxChildSize: 0.9,
      snap: true,
      builder: (context, scrollController) =>
          _NewGameSheet(initialSfen: widget.initialSfen, scrollController: scrollController),
    );
  }

  ISet<Shape>? _buildBoardShapes(OfflineComputerGameState gameState) {
    final suggestedMove = gameState.showingSuggestedMove;
    final suggestionColor = (gameState.practiceComment?.verdict.color ?? Colors.blue).withValues(
      alpha: 0.8,
    );
    final shapes = <Shape>{
      if (gameState.hintMove case NormalMove(:final from))
        Circle(color: ShapeColor.green.color, orig: from),
      if (suggestedMove != null)
        ...moveShapes(
          move: suggestedMove,
          color: suggestionColor,
          sideToMove: gameState.game.playerSide,
          pieceAssets: ref.read(boardPreferencesProvider).pieceSet.assets,
        ),
    };

    return shapes.isNotEmpty ? ISet(shapes) : null;
  }
}

class const _BottomBar({required final VoidCallback onNewGame}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(offlineComputerGameControllerProvider);

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarButton(
          label: context.l10n.menu,
          onTap: () => _showGameMenu(context, ref),
          icon: Icons.menu,
        ),
        BottomBarButton(
          label: context.l10n.resign,
          onTap: gameState.game.resignable ? () => _showResignDialog(context, ref) : null,
          icon: CupertinoIcons.flag,
        ),
        BottomBarButton(
          label: context.l10n.mobileTakeback,
          onTap: gameState.canTakeback && (gameState.game.casual || gameState.game.practiceMode)
              ? () => ref.read(offlineComputerGameControllerProvider.notifier).takeback()
              : null,
          icon: CupertinoIcons.arrow_uturn_left,
        ),
        BottomBarButton(
          label: context.l10n.getAHint,
          onTap: _canGetHint(gameState)
              ? () => ref.read(offlineComputerGameControllerProvider.notifier).hint()
              : null,
          icon: CupertinoIcons.lightbulb,
          highlighted: gameState.hintMove != null,
        ),
      ],
    );
  }

  Future<void> _showGameMenu(BuildContext context, WidgetRef ref) {
    final gameState = ref.read(offlineComputerGameControllerProvider);
    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: () {
            ref.read(_isBoardFlippedProvider.notifier).toggle();
          },
        ),
        if (gameState.game.finished || gameState.game.casual || gameState.game.practiceMode)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.analysis),
            onPressed: () => Navigator.of(context).push(
              AnalysisScreen.buildRoute(
                _analysisOptionsOf(gameState.game, initialMoveCursor: gameState.stepCursor),
              ),
            ),
          ),
        if (gameState.game.resignable)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.resign),
            onPressed: () => _showResignDialog(context, ref),
          ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.mobileNewGame),
          onPressed: onNewGame,
        ),
      ],
    );
  }

  void _showResignDialog(BuildContext context, WidgetRef ref) {
    showAdaptiveDialog<void>(
      context: context,
      builder: (context) => YesNoDialog(
        title: Text(context.l10n.resign),
        content: Text(context.l10n.mobileAreYouSure),
        onYes: () {
          Navigator.pop(context);
          ref.read(offlineComputerGameControllerProvider.notifier).resign();
        },
        onNo: () => Navigator.pop(context),
      ),
    );
  }

  bool _canGetHint(OfflineComputerGameState gameState) {
    return (gameState.game.casual || gameState.game.practiceMode) &&
        gameState.game.playable &&
        !gameState.isEngineThinking &&
        !gameState.isLoadingHint &&
        !gameState.isEvaluatingMove &&
        gameState.turn == gameState.game.playerSide;
  }
}

final _isBoardFlippedProvider = NotifierProvider.autoDispose<IsBoardFlippedNotifier, bool>(
  IsBoardFlippedNotifier.new,
  name: 'IsBoardFlippedProvider',
);

class IsBoardFlippedNotifier() extends Notifier<bool> {
  @override
  bool build() {
    return false;
  }

  void toggle() {
    state = !state;
  }
}

class const _Player({required final Side side}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(offlineComputerGameControllerProvider);
    final game = gameState.game;
    final isEngine = side != game.playerSide;
    final isCompact = CompactTable.isIn(context);
    final clock = _PlayerClock(side: side, key: ValueKey(isEngine ? 'engineClock' : 'playerClock'));

    if (isEngine) {
      final name = Row(
        spacing: 6.0,
        children: [
          if (isCompact) const Icon(Icons.memory, size: 18.0),
          Flexible(
            child: Text(
              isCompact
                  ? '${context.l10n.level} ${game.stockfishLevel.level}'
                  : context.l10n.engineName(kEngineShortName, game.stockfishLevel.level),
              style: const TextStyle(fontWeight: .w600),
              maxLines: 1,
              overflow: .ellipsis,
            ),
          ),
          if (gameState.isEngineThinking) const Icon(Icons.hourglass_top, size: 16),
        ],
      );
      if (isCompact) return CompactPlayerTable(name: name, clock: clock);
      return Row(
        spacing: 10.0,
        children: [
          const Icon(Icons.memory, size: 36.0),
          Expanded(child: name),
          clock,
        ],
      );
    }

    if (isCompact) {
      return CompactPlayerTable(
        name: game.practiceMode
            ? _CompactPracticeComment(gameState: gameState)
            : const SizedBox.shrink(),
        clock: clock,
      );
    }

    final practiceStatusLabel = gameState.isEvaluatingMove
        ? context.l10n.evaluatingYourMove
        : gameState.isEngineThinking
        ? context.l10n.computerThinking
        : !gameState.finished && gameState.turn == game.playerSide
        ? context.l10n.yourTurn
        : null;

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        if (game.practiceMode) ...[
          Text(
            practiceStatusLabel ?? '',
            style: TextStyle(fontStyle: .italic, color: textShade(context, 0.8)),
          ),
          const SizedBox(height: 4.0),
          _PracticeCommentCard(gameState: gameState),
        ] else
          Align(alignment: .centerRight, child: clock),
      ],
    );
  }
}

/// The clock of [side], or nothing at all when the game is played without a time control.
class const _PlayerClock({required final Side side, super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      LocalGameClockWidget(clock: ref.watch(offlineComputerClockProvider), side: side);
}

/// The verdict on the last move, where there is no room for a [_PracticeCommentCard].
class const _CompactPracticeComment({required final OfflineComputerGameState gameState})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hideEvaluation = ref.watch(
      offlineComputerGamePreferencesProvider.select((prefs) => prefs.hideEvaluation),
    );
    final comment = gameState.practiceComment;
    final eval = gameState.currentAnalysis?.evalString ?? comment?.evalAfter;
    return Row(
      spacing: 4.0,
      children: [
        if (comment != null)
          Icon(comment.verdict.icon, color: comment.verdict.color, size: 18.0)
        else if (gameState.isEvaluatingMove)
          const Icon(Icons.hourglass_top, size: 16.0),
        if (eval != null && !hideEvaluation) Text(eval),
      ],
    );
  }
}

class const _PracticeCommentCard({required final OfflineComputerGameState gameState})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<_PracticeCommentCard> createState() => _PracticeCommentCardState();
}

class _PracticeCommentCardState() extends ConsumerState<_PracticeCommentCard> {
  // Last non-null comment, kept so we can show it with opacity while a new evaluation is in
  // progress and no new comment has arrived yet.
  PracticeComment? _previousComment;

  @override
  void didUpdateWidget(_PracticeCommentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gameState.practiceComment != null && widget.gameState.practiceComment == null) {
      _previousComment = oldWidget.gameState.practiceComment;
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(offlineComputerGamePreferencesProvider);
    final hideBestMove = prefs.hideBestMove;
    final hideEvaluation = prefs.hideEvaluation;
    final gameState = widget.gameState;
    final isEvaluatingMove = gameState.isEvaluatingMove;
    final practiceComment =
        gameState.practiceComment ?? (isEvaluatingMove ? _previousComment : null);
    final showingSuggestedMove = gameState.showingSuggestedMove;
    final evalTextStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 14,
      color: textShade(context, 0.6),
    );

    Widget content;
    Color? backgroundColor;
    Color? iconColor;
    IconData? icon;

    if (gameState.finished) {
      content = Text(context.l10n.gameOver, style: const TextStyle(fontStyle: .italic));
    } else if (practiceComment != null) {
      final verdict = practiceComment.verdict;
      final eval = gameState.currentAnalysis?.evalString;
      icon = verdict.icon;
      iconColor = verdict.color;
      backgroundColor = verdict.color.withValues(alpha: 0.1);

      final verdictText = switch (verdict) {
        MoveVerdict.goodMove => context.l10n.goodMove,
        MoveVerdict.notBest => context.l10n.mobileGoodMoveButThereIsBetter,
        MoveVerdict.inaccuracy => context.l10n.inaccuracy,
        MoveVerdict.mistake => context.l10n.mistake,
        MoveVerdict.blunder => context.l10n.blunder,
      };

      Widget? suggestedMoveWidget;
      final suggestedMove = practiceComment.moveSuggestion;
      if (suggestedMove != null && !hideBestMove) {
        final notation = ref.watch(moveNotationProvider);
        // The comment is about the last move of the player, which the computer may have answered.
        final steps = gameState.game.steps;
        final commentedStep = steps.last.computerAnalysis?.practiceComment != null
            ? steps.length - 1
            : steps.length - 2;
        final suggestionText = moveText(notation, steps[commentedStep - 1].position, suggestedMove);
        final labelText = practiceComment.verdict == MoveVerdict.goodMove
            ? context.l10n.anotherWasX('')
            : context.l10n.bestWasX('');
        final label = labelText.replaceAll(' ', '').isEmpty
            ? ''
            : labelText.substring(0, labelText.length - 1);
        final isShowing = showingSuggestedMove == suggestedMove;

        suggestedMoveWidget = GestureDetector(
          onTap: () => ref
              .read(offlineComputerGameControllerProvider.notifier)
              .toggleSuggestedMove(suggestedMove),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: label),
                const TextSpan(text: ' '),
                TextSpan(
                  text: suggestionText,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isShowing ? iconColor : null,
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.dotted,
                  ),
                ),
              ],
            ),
            style: TextStyle(fontSize: 12, color: textShade(context, 0.6)),
          ),
        );
      }

      content = Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  verdictText,
                  style: TextStyle(fontWeight: FontWeight.w600, color: iconColor),
                ),
                ?suggestedMoveWidget,
              ],
            ),
          ),
          if ((eval ?? practiceComment.evalAfter) != null && !hideEvaluation)
            Text(eval ?? practiceComment.evalAfter!, style: evalTextStyle),
        ],
      );
    } else if (gameState.turn == gameState.game.playerSide) {
      final eval = gameState.currentAnalysis?.evalString;
      content = Row(
        children: [
          const Spacer(),
          if (!hideEvaluation)
            if (eval != null) Text(eval, style: evalTextStyle),
        ],
      );
    } else {
      content = const SizedBox.shrink();
    }

    return AnimatedOpacity(
      opacity: isEvaluatingMove && gameState.practiceComment == null ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        height: 54.0,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: backgroundColor ?? Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Align(alignment: Alignment.centerLeft, child: content),
      ),
    );
  }
}

class const _NewGameSheet({
  required final ScrollController scrollController,
  final String? initialSfen,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_NewGameSheet> createState() => _NewGameSheetState();
}

class _NewGameSheetState() extends ConsumerState<_NewGameSheet> {
  late StockfishLevel _level;
  late SideChoice _sideChoice;
  late bool _casual;
  late bool _practiceMode;
  late ClockConfig _clockConfig;

  /// The clock to go back to from a game without clock.
  late ClockConfig _lastClockConfig;
  late String? _initialSfen = widget.initialSfen;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(offlineComputerGamePreferencesProvider);
    _level = prefs.stockfishLevel;
    _casual = prefs.casual;
    _practiceMode = prefs.practiceMode;
    // From another position, by default the user plays the next move.
    _sideChoice = switch (_initialSfen) {
      null => prefs.sideChoice,
      final sfen => tryPositionFromSfen(sfen)?.turn == Side.gote ? .gote : .sente,
    };
    // Practice mode is played without a clock, so a game that starts in it starts untimed whatever
    // the last one was played with.
    _clockConfig = _practiceMode ? const ClockConfig.infinite() : prefs.clockConfig;
    _lastClockConfig = prefs.clockConfig.isInfinite
        ? const ClockConfig(600, byoyomi: 30)
        : prefs.clockConfig;
  }

  TimeControlType get _timeControlType => _clockConfig.isInfinite ? .unlimited : .clock;

  Future<void> _setClockConfig(ClockConfig config) async {
    setState(() {
      _clockConfig = config;
      if (!config.isInfinite) _lastClockConfig = config;
    });
    final preferences = ref.read(offlineComputerGamePreferencesProvider.notifier);
    final timeControlType = _timeControlType;
    await preferences.setClockConfig(config);
    await preferences.setTimeControlType(timeControlType);
  }

  /// Turning practice mode on takes the clock away: the feedback it gives is meant to be thought
  /// about, which is not something to do against a running clock.
  void _setPracticeMode(bool value) {
    setState(() {
      _practiceMode = value;
      if (value) _clockConfig = const ClockConfig.infinite();
    });
    ref.read(offlineComputerGamePreferencesProvider.notifier).setPracticeMode(value);
  }

  void _startGame() {
    final side = switch (_sideChoice) {
      .sente => Side.sente,
      .gote => Side.gote,
      .random => Side.values[Random().nextInt(2)],
    };
    ref
        .read(offlineComputerGameControllerProvider.notifier)
        .startNewGame(
          stockfishLevel: _level,
          playerSide: side,
          casual: _practiceMode || _casual,
          practiceMode: _practiceMode,
          initialSfen: _initialSfen,
          clockConfig: _clockConfig,
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final preferences = ref.read(offlineComputerGamePreferencesProvider.notifier);

    return BottomSheetScrollableContainer(
      scrollController: widget.scrollController,
      children: [
        OpponentSettings(
          level: _level,
          onChanged: (level) {
            setState(() => _level = level);
            preferences.setStockfishLevel(level);
          },
          children: [
            SettingsListTile(
              settingsLabel: Text(context.l10n.timeControl),
              settingsValue: _timeControlType.label(context.l10n),
              enabled: !_practiceMode,
              explanation: _practiceMode ? context.l10n.mobileNoPracticeClock : null,
              onTap: _practiceMode
                  ? null
                  : () {
                      showChoicePicker<TimeControlType>(
                        context,
                        title: Text(context.l10n.timeControl),
                        choices: TimeControlType.values,
                        selectedItem: _timeControlType,
                        labelBuilder: (control) => Text(control.label(context.l10n)),
                        onSelectedItemChanged: (control) => _setClockConfig(
                          control == .unlimited ? const ClockConfig.infinite() : _lastClockConfig,
                        ),
                      );
                    },
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _clockConfig.isInfinite
                  ? const SizedBox.shrink()
                  : ClockConfigSetting(value: _clockConfig, onChanged: _setClockConfig),
            ),
            StartPositionSetting(
              sfen: _initialSfen,
              onChanged: (sfen) => setState(() => _initialSfen = sfen),
              orientation: _sideChoice == .gote ? Side.gote : Side.sente,
              againstEngine: true,
            ),
            SettingsListTile(
              settingsLabel: Text(context.l10n.side),
              settingsValue: _sideChoiceLabel(context, _sideChoice),
              onTap: () {
                showChoicePicker(
                  context,
                  choices: SideChoice.values,
                  selectedItem: _sideChoice,
                  labelBuilder: (choice) => Text(_sideChoiceLabel(context, choice)),
                  onSelectedItemChanged: (choice) {
                    setState(() => _sideChoice = choice);
                    preferences.setSideChoice(choice);
                  },
                );
              },
            ),
            SwitchSettingTile(
              title: Text(context.l10n.mobilePracticeMode),
              subtitle: Text(context.l10n.mobileGetFeedbackOnMoves),
              value: _practiceMode,
              onChanged: _setPracticeMode,
            ),
            SwitchSettingTile(
              title: Text(context.l10n.casual),
              subtitle: Text(context.l10n.mobileAllowTakebacksAndHints),
              value: _practiceMode || _casual,
              onChanged: _practiceMode
                  ? null
                  : (value) {
                      setState(() => _casual = value);
                      preferences.setCasual(value);
                    },
            ),
          ],
        ),
        Padding(
          padding: Styles.horizontalBodyPadding,
          child: FilledButton(
            onPressed: isValidStartPosition(_initialSfen, againstEngine: true) ? _startGame : null,
            child: Text(context.l10n.play),
          ),
        ),
      ],
    );
  }

  String _sideChoiceLabel(BuildContext context, SideChoice choice) {
    final isHandicap = isHandicapSfen(_initialSfen);
    return switch (choice) {
      .sente => context.l10n.sideName(Side.sente, isHandicap: isHandicap),
      .random => context.l10n.randomColor,
      .gote => context.l10n.sideName(Side.gote, isHandicap: isHandicap),
    };
  }
}

class const _OfflineComputerGameSettingsSheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(offlineComputerGamePreferencesProvider);
    final practiceMode = ref.watch(
      offlineComputerGameControllerProvider.select((s) => s.game.practiceMode),
    );

    return BottomSheetScrollableContainer(
      children: [
        if (practiceMode)
          ListSection(
            header: Text(context.l10n.mobilePracticeSettings),
            materialFilledCard: true,
            children: [
              SwitchSettingTile(
                title: Text(context.l10n.hideBestMove),
                value: prefs.hideBestMove,
                onChanged: (_) {
                  ref.read(offlineComputerGamePreferencesProvider.notifier).toggleHideBestMove();
                },
              ),
              SwitchSettingTile(
                title: Text(context.l10n.mobileHideEvaluation),
                value: prefs.hideEvaluation,
                onChanged: (_) {
                  ref.read(offlineComputerGamePreferencesProvider.notifier).toggleHideEvaluation();
                },
              ),
            ],
          ),
        ListSection(
          header: Text(context.l10n.settingsSettings),
          materialFilledCard: true,
          children: [
            SwitchSettingTile(
              title: Text(context.l10n.mobileBlindfold),
              value: prefs.blindfoldMode,
              onChanged: (_) {
                ref.read(offlineComputerGamePreferencesProvider.notifier).toggleBlindfoldMode();
              },
            ),
          ],
        ),
      ],
    );
  }
}

class const OfflineComputerGameResultDialog({
  required final OfflineComputerGame game,
  required final VoidCallback onNewGame,

  /// Callback to open the analysis of the game, once the dialog is closed.
  ///
  /// It pushes with the game screen's context: the dialog is on the root navigator, the game screen
  /// may be in a tab navigator.
  required final void Function(AnalysisOptions options) onAnalysis,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final winner = game.winner;
    final playerWon = winner == game.playerSide;
    final isDraw = winner == null && game.finished;

    final String title;
    if (isDraw) {
      title = context.l10n.draw;
    } else if (playerWon) {
      title = context.l10n.victory;
    } else {
      title = context.l10n.gameOver;
    }

    final subtitle = gameStatusL10n(
      context,
      status: game.status,
      lastPosition: game.lastPosition,
      winner: game.winner,
      isHandicap: isHandicapSfen(game.initialSfen),
    );

    return PlatformAlertDialog(
      opaque: true,
      title: Text(title),
      content: Text(subtitle),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.close)),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onAnalysis(_analysisOptionsOf(game));
          },
          child: Text(context.l10n.analysis),
        ),
        TextButton(onPressed: onNewGame, child: Text(context.l10n.mobileNewGame)),
      ],
    );
  }
}

/// The options to analyse [game], played on this device, from [initialMoveCursor].
AnalysisOptions _analysisOptionsOf(OfflineComputerGame game, {int? initialMoveCursor}) {
  AnalysisPlayer? playerOf(Side side) {
    if (side != game.playerSide) {
      // Next to a hand, there is no room for its full name.
      return AnalysisPlayer(name: '$kEngineShortName ${game.stockfishLevel.level}', side: side);
    }
    final user = game.playerOf(side).user;
    return user != null ? AnalysisPlayer(name: user.name, side: side, title: user.title) : null;
  }

  return AnalysisOptions.line(
    id: game.id,
    orientation: game.playerSide,
    initialMoveCursor: initialMoveCursor,
    usiLine: game.usiLine.toString(),
    clocks: game.clocks,
    clockConfig: game.meta.clock?.config,
    sente: playerOf(.sente),
    gote: playerOf(.gote),
    result: game.finished ? AnalysisGameResult.ofGame(game) : null,
    isComputerAnalysisAllowed: true,
    variant: game.meta.variant,
  );
}
