import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_actions.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_player_widget.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_settings_screen.dart';
import 'package:lichess_mobile/src/view/analysis/board_size.dart';
import 'package:lichess_mobile/src/view/analysis/conditional_premoves.dart';
import 'package:lichess_mobile/src/view/analysis/game_analysis_board.dart';
import 'package:lichess_mobile/src/view/analysis/retro_screen.dart';
import 'package:lichess_mobile/src/view/analysis/server_analysis.dart';
import 'package:lichess_mobile/src/view/analysis/tree_view.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/view/engine/engine_lines.dart';
import 'package:lichess_mobile/src/view/game/exported_game_title.dart';
import 'package:lichess_mobile/src/view/game/game_common_widgets.dart';
import 'package:lichess_mobile/src/view/study/add_to_study_screen.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/move_times_chart.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:lichess_mobile/src/widgets/variant_setting.dart';
import 'package:lichess_mobile/src/widgets/variant_title.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

final _logger = Logger('AnalysisScreen');

/// The fields of [AnalysisState] shown by [_AnalysisScreen] and its app bar.
typedef _AnalysisScreenData = ({ExportedGame? archivedGame, Variant variant, bool hasMoveTimes});

class const AnalysisScreen({required final AnalysisOptions options, super.key})
    extends StatelessWidget {
  static Route<dynamic> buildRoute(AnalysisOptions options) {
    return buildScreenRoute(screen: AnalysisScreen(options: options));
  }

  @override
  Widget build(BuildContext context) {
    return _AnalysisScreen(options: options);
  }
}

class const _AnalysisScreen({required final AnalysisOptions options})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState() extends ConsumerState<_AnalysisScreen> {
  @override
  Widget build(BuildContext context) {
    final ctrlProvider = analysisControllerProvider(widget.options);
    // Only the fields shown by the screen and its app bar: the screen is not rebuilt on every move,
    // which would also redraw the pinned bar buttons on iOS 26.
    final asyncState = ref.watch(
      ctrlProvider.select(
        (s) => switch (s) {
          AsyncData(value: final state) => AsyncData<_AnalysisScreenData>((
            archivedGame: state.archivedGame,
            variant: state.variant,
            hasMoveTimes: state.chartMoveTimes.isNotEmpty,
          )),
          AsyncError(:final error, :final stackTrace) => AsyncError<_AnalysisScreenData>(
            error,
            stackTrace,
          ),
          _ => const AsyncLoading<_AnalysisScreenData>(),
        },
      ),
    );

    final value = asyncState.value;
    if (asyncState case AsyncError(:final error, :final stackTrace)) {
      _logger.severe('Cannot load analysis:', error, stackTrace);
    }
    // The same tree in every state, so that the scaffold and its app bar are updated, not replaced,
    // once the analysis is loaded.
    return WakelockWidget(
      child: PlatformScaffold(
        extendBodyBehindAppBar: false,
        resizeToAvoidBottomInset: false,
        appBar: PlatformAppBar(
          compactButtons: true,
          title: switch (value?.archivedGame) {
            final archivedGame? => ExportedGameTitle(
              meta: archivedGame.meta,
              lastMoveAt: archivedGame.data.lastMoveAt,
              isImport: archivedGame.source.isImport,
              isTournament: archivedGame.data.tournamentId != null,
            ),
            null when value != null => VariantTitle(
              variant: value.variant,
              title: AppBarTitleText(context.l10n.analysis),
              subtitle: Text(context.l10n.analysis),
            ),
            null => const ExportedGameTitleLoading(),
          },
        ),
        body: switch (asyncState) {
          AsyncData(:final value) => _TabbedBody(
            options: widget.options,
            // Move times can only be shown for games played with a clock.
            showMoveTimes: value.hasMoveTimes,
          ),
          AsyncError() => FullScreenRetryRequest(onRetry: () => ref.invalidate(ctrlProvider)),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }
}

/// Owns the tab list and its controller.
///
/// Which tabs are available depends on the loaded game, so the list can only be built once the
/// analysis state is available.
class const _TabbedBody({required final AnalysisOptions options, required final bool showMoveTimes})
    extends StatefulWidget {
  @override
  State<_TabbedBody> createState() => _TabbedBodyState();
}

class _TabbedBodyState() extends State<_TabbedBody> with SingleTickerProviderStateMixin {
  late final List<AnalysisTab> tabs;
  late final TabController _tabController;

  /// Whether the board is small, once switched in the menu; not persisted.
  bool? _smallBoard;

  @override
  void initState() {
    super.initState();

    tabs = [
      AnalysisTab.moves,
      if (widget.options case ArchivedGame()) AnalysisTab.summary,
      if (widget.showMoveTimes) AnalysisTab.moveTimes,
      if (widget.options case ActiveCorrespondenceGame()) AnalysisTab.conditionalPremoves,
    ];

    _tabController = TabController(
      vsync: this,
      initialIndex: tabs.indexOf(AnalysisTab.moves),
      length: tabs.length,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final smallBoard = _smallBoard ?? isSmallBoardByDefault(context);
    return _Body(
      options: widget.options,
      controller: _tabController,
      tabs: tabs,
      smallBoard: smallBoard,
      onToggleSmallBoard: () => setState(() => _smallBoard = !smallBoard),
    );
  }
}

class const _Body({
  required final AnalysisOptions options,
  required final TabController controller,
  required final List<AnalysisTab> tabs,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisPrefs = ref.watch(analysisPreferencesProvider);
    final enginePrefs = ref.watch(engineEvaluationPreferencesProvider);
    final showEvaluationGauge = analysisPrefs.showEvaluationGauge;
    final numEvalLines = enginePrefs.numEvalLines;

    final ctrlProvider = analysisControllerProvider(options);
    final analysisState = ref.watch(ctrlProvider).requireValue;

    final isEngineAvailable = analysisState.isEngineAvailable(enginePrefs);
    final pov = analysisState.pov;

    Widget? boardFooter;
    Widget? boardHeader;
    if (analysisState.archivedGame != null) {
      final archivedGame = analysisState.archivedGame!;
      // Not the ply, which is 1 at the start of a handicap game and can be anything from a position.
      final step = analysisState.currentPath.size;
      final hasClock = analysisState.isOnMainline && step < archivedGame.steps.length;
      final footerPlayer = archivedGame.playerOf(pov);
      final headerPlayer = archivedGame.playerOf(pov.opposite);
      final footerClock = hasClock ? archivedGame.archivedClockOf(pov, step) : null;
      final headerClock = hasClock ? archivedGame.archivedClockOf(pov.opposite, step) : null;
      final result = analysisState.gameResult;
      boardFooter = AnalysisPlayerWidget(
        playerNameWidget: _PlayerName(player: footerPlayer),
        clock: footerClock,
        isSideToMove: analysisState.currentPosition.turn == pov,
        result: result,
        side: pov,
      );
      boardHeader = AnalysisPlayerWidget(
        playerNameWidget: _PlayerName(player: headerPlayer),
        clock: headerClock,
        isSideToMove: analysisState.currentPosition.turn == pov.opposite,
        result: result,
        side: pov.opposite,
      );
    } else if (options
        case AnalysisLine(:final sente, :final gote, :final clockConfig, :final result)
        when sente != null || gote != null || clockConfig != null) {
      // A game that is not on the server.
      AnalysisPlayerWidget makePlayer(Side side) {
        final isSideToMove = analysisState.currentPosition.turn == side;
        final clocks = analysisState.clocks;
        final clock = isSideToMove ? clocks?.parentClock : clocks?.clock;
        final player = side == .sente ? sente : gote;
        return AnalysisPlayerWidget(
          playerNameWidget: player != null
              ? AnalysisPlayerName(player: player)
              : Text(
                  context.l10n.sideName(side),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
          clock: clock,
          isSideToMove: isSideToMove,
          result: result,
          side: side,
        );
      }

      boardFooter = makePlayer(pov);
      boardHeader = makePlayer(pov.opposite);
    }

    return FocusDetector(
      onFocusRegained: () {
        if (context.mounted) {
          ref.read(analysisControllerProvider(options).notifier).onFocusRegained();
        }
      },
      child: AnalysisLayout(
        rule: analysisState.variant.rule,
        tabs: tabs,
        tabController: controller,
        pov: pov,
        boardBuilder: (context, layout, borderRadius) =>
            GameAnalysisBoard(options: options, layout: layout, boardRadius: borderRadius),
        smallBoard: smallBoard,
        boardHeader: boardHeader,
        boardFooter: boardFooter,
        engineGaugeBuilder: showEvaluationGauge && analysisState.hasAvailableEval(enginePrefs)
            ? (context) {
                return EngineGauge(params: analysisState.engineGaugeParams(enginePrefs));
              }
            : null,
        engineLines: isEngineAvailable && numEvalLines > 0 && analysisPrefs.showEngineLines
            ? EngineLines(
                filters: (
                  context: analysisState.evaluationContext,
                  path: analysisState.currentPath,
                ),
                onTapMove: ref.read(ctrlProvider.notifier).onUserMove,
                analysisState: analysisState,
              )
            : null,
        bottomBar: _BottomBar(
          options: options,
          tabController: controller,
          smallBoard: smallBoard,
          onToggleSmallBoard: onToggleSmallBoard,
        ),
        bottomBarOverContent: true,
        children: [
          AnalysisTreeView(options),
          if (options case ArchivedGame())
            ServerAnalysisSummary(
              serverAnalysisSource: analysisState.serverAnalysisSource,
              playersAnalysis: analysisState.playersAnalysis,
              result: analysisState.gameResult,
              senteName: analysisState.archivedGame?.sente.fullName(context.l10n),
              goteName: analysisState.archivedGame?.gote.fullName(context.l10n),
              senteUser: analysisState.archivedGame?.sente.user,
              goteUser: analysisState.archivedGame?.gote.user,
              acplChartParams: analysisState.acplChartData != null
                  ? (
                      acplChartData: analysisState.acplChartData!,
                      rootPly: analysisState.root.position.ply,
                      currentNodePly: analysisState.currentPosition.ply,
                      isOnMainline: analysisState.isOnMainline,
                      onJumpToNode: ref
                          .read(analysisControllerProvider(options).notifier)
                          .jumpToNthNodeOnMainline,
                    )
                  : null,
              onRequestServerAnalysis: ref.read(ctrlProvider.notifier).requestServerAnalysis,
            ),
          if (tabs.contains(AnalysisTab.moveTimes))
            ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                  child: ListSectionHeader(title: Text(context.l10n.moveTimes)),
                ),
                MoveTimesChart(
                  params: (
                    moveTimes: analysisState.chartMoveTimes,
                    clocks: analysisState.chartClocks,
                    rootPly: analysisState.root.position.ply,
                    currentNodePly: analysisState.currentPosition.ply,
                    isOnMainline: analysisState.isOnMainline,
                    onJumpToNode: ref
                        .read(analysisControllerProvider(options).notifier)
                        .jumpToNthNodeOnMainline,
                  ),
                ),
              ],
            ),
          if (options case ActiveCorrespondenceGame()) ConditionalPremoves(options),
        ],
      ),
    );
  }
}

class const _PlayerName({required final Player player}) extends StatelessWidget {
  static const _kMinWidthWithRating = 180.0;

  @override
  Widget build(BuildContext context) {
    if (player.user == null) {
      final name = Text(player.fullName(context.l10n), maxLines: 1, overflow: .ellipsis);
      // "Anonymous" is only a little too wide next to a hand. The long name of an engine would be
      // too small to read.
      return player.isAI ? name : FittedBox(fit: .scaleDown, child: name);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Next to a hand, there is only room for the name.
        final isNarrow = constraints.maxWidth < _kMinWidthWithRating;
        return UserFullNameWidget.player(
          user: player.user,
          name: player.displayName(context.l10n),
          rating: isNarrow ? null : player.rating,
          ratingDiff: isNarrow ? null : player.ratingDiff,
          provisional: player.provisional,
          aiLevel: player.aiLevel,
          showPatron: !isNarrow,
          style: const TextStyle(fontWeight: FontWeight.bold),
          onTap: () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(player.user!)),
        );
      },
    );
  }
}

class const _BottomBar({
  required final AnalysisOptions options,
  required final TabController tabController,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = analysisControllerProvider(options);
    final analysisState = ref.watch(ctrlProvider).requireValue;

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarButton(
          label: context.l10n.menu,
          onTap: () => _showAnalysisMenu(context, ref),
          icon: Icons.menu,
        ),
        if (analysisState.isComputerAnalysisAllowed)
          EngineToggleButton(
            filters: (context: analysisState.evaluationContext, path: analysisState.currentPath),
            savedEval: analysisState.currentNode.eval,
            isEnabled: analysisState.isEngineAllowed,
            onToggle: () => ref.read(ctrlProvider.notifier).toggleEngine(),
            onGoDeeper: () => ref.read(ctrlProvider.notifier).requestEval(goDeeper: true),
          ),
        BottomBarGroup(
          navigation: true,
          children: [
            RepeatButton(
              onLongPress: analysisState.canGoBack
                  ? () => _moveBackward(ref, fastSeek: true)
                  : null,
              child: BottomBarButton(
                key: const ValueKey('goto-previous'),
                onTap: analysisState.canGoBack ? () => _moveBackward(ref) : null,
                label: context.l10n.prev,
                icon: CupertinoIcons.chevron_back,
                showTooltip: false,
              ),
            ),
            RepeatButton(
              onLongPress: analysisState.canGoNext ? () => _moveForward(ref, fastSeek: true) : null,
              child: BottomBarButton(
                key: const ValueKey('goto-next'),
                icon: CupertinoIcons.chevron_forward,
                label: context.l10n.next,
                onTap: analysisState.canGoNext ? () => _moveForward(ref) : null,
                showTooltip: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _moveForward(WidgetRef ref, {bool fastSeek = false}) =>
      ref.read(analysisControllerProvider(options).notifier).userNext(fastSeek: fastSeek);

  void _moveBackward(WidgetRef ref, {bool fastSeek = false}) =>
      ref.read(analysisControllerProvider(options).notifier).userPrevious(fastSeek: fastSeek);

  Future<void> _showAnalysisMenu(BuildContext context, WidgetRef ref) {
    final analysisState = ref.read(analysisControllerProvider(options)).requireValue;
    final evalPrefs = ref.watch(engineEvaluationPreferencesProvider);
    final authUser = ref.read(authControllerProvider);
    final mySide = authUser != null
        ? analysisState.archivedGame?.playerSideOf(authUser.user.id)
        : null;
    // The position can be used to quickly analyze it elsewhere, so the engine must be allowed.
    final canExportPosition =
        analysisState.isComputerAnalysisAllowed || !analysisState.variant.hasEngine;

    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          leading: const Icon(Icons.swap_vert),
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: () => ref.read(analysisControllerProvider(options).notifier).toggleBoard(),
        ),
        if (canToggleBoardSize(context))
          makeBoardSizeAction(smallBoard: smallBoard, onToggle: onToggleSmallBoard),
        if (options case Standalone()) ...[
          BottomSheetAction(
            leading: const Icon(Icons.category_outlined),
            makeLabel: (context) => Text(context.l10n.variant),
            onPressed: () => showVariantPicker(
              context,
              selected: analysisState.variant,
              onSelected: ref.read(analysisControllerProvider(options).notifier).changeVariant,
            ),
          ),
          BottomSheetAction(
            leading: const Icon(Icons.delete_outline),
            makeLabel: (context) => Text(context.l10n.mobileClearMoves),
            onPressed: () => ref
                .read(analysisControllerProvider(options).notifier)
                .clearSavedStandaloneAnalysis(),
          ),
        ],
        if (analysisState.isEngineAvailable(evalPrefs) && analysisState.canShowThreat)
          BottomSheetAction(
            leading: const Icon(Icons.crisis_alert),
            makeLabel: (context) => Text(
              analysisState.engineInThreatMode
                  ? context.l10n.mobileStopShowingThreat
                  : context.l10n.showThreat,
            ),
            onPressed: () =>
                ref.read(analysisControllerProvider(options).notifier).toggleEngineThreatMode(),
          ),
        if (options case ArchivedGame())
          if (analysisState.canRequestServerAnalysis)
            BottomSheetAction(
              leading: const Icon(Icons.analytics_outlined),
              makeLabel: (context) => Text(context.l10n.requestAComputerAnalysis),
              onPressed: () {
                if (authUser == null) {
                  showSnackBar(context, context.l10n.youNeedAnAccountToDoThat);
                  return;
                }
                ref
                    .read(analysisControllerProvider(options).notifier)
                    .requestServerAnalysis()
                    .catchError((Object e) {
                      if (context.mounted) {
                        showSnackBar(context, e.toString(), type: SnackBarType.error);
                      }
                    });
                tabController.animateTo(2);
              },
            ),
        if (options case ArchivedGame())
          if (analysisState.isComputerAnalysisAllowed)
            if (mySide != null)
              BottomSheetAction(
                leading: const Icon(Icons.school_outlined),
                makeLabel: (context) => Text(context.l10n.learnFromYourMistakes),
                onPressed: () => Navigator.of(context).push(
                  RetroScreen.buildRoute((id: options.gameId!, initialSide: analysisState.pov)),
                ),
              )
            else ...[
              BottomSheetAction(
                leading: const Icon(Icons.school_outlined),
                makeLabel: (context) => Text(context.l10n.reviewXMistakes(context.l10n.sente)),
                onPressed: () => Navigator.of(context)
                    .push(RetroScreen.buildRoute((id: options.gameId!, initialSide: Side.sente))),
              ),
              BottomSheetAction(
                leading: const Icon(Icons.school_outlined),
                makeLabel: (context) => Text(context.l10n.reviewXMistakes(context.l10n.gote)),
                onPressed: () => Navigator.of(context)
                    .push(RetroScreen.buildRoute((id: options.gameId!, initialSide: Side.gote))),
              ),
            ],
        if (canExportPosition) ...[
          BottomSheetAction(
            leading: const Icon(Icons.edit_outlined),
            makeLabel: (context) => Text(context.l10n.boardEditor),
            onPressed: () => openBoardEditor(
              context,
              analysisState.variant,
              analysisState.currentPosition.sfen,
              analysisState.pov,
            ),
          ),
          BottomSheetAction(
            leading: const Icon(Icons.play_circle_outline),
            makeLabel: (context) => Text(context.l10n.continueFromHere),
            onPressed: () => showContinueFromHereMenu(
              context,
              analysisState.variant,
              analysisState.currentPosition.sfen,
            ),
          ),
          if (authUser != null)
            BottomSheetAction(
              leading: const Icon(Icons.library_add_outlined),
              makeLabel: (context) => Text(context.l10n.mobileAddToStudy),
              onPressed: () => Navigator.of(context).push(
                AddToStudyScreen.buildRoute(
                  usiLine: ref.read(analysisControllerProvider(options).notifier).makeExportUsi(),
                  variant: analysisState.variant,
                  orientation: analysisState.pov,
                ),
              ),
            ),
        ],
        if (analysisState.archivedGame?.data.tournamentId != null)
          BottomSheetAction(
            leading: const Icon(Icons.emoji_events_outlined),
            makeLabel: (context) => Text(context.l10n.viewTournament),
            onPressed: () {
              Navigator.of(
                context,
              ).push(TournamentScreen.buildRoute(analysisState.archivedGame!.data.tournamentId!));
            },
          ),
        if (analysisState.archivedGame case final archivedGame?)
          BottomSheetAction(
            leading: Icon(
              archivedGame.data.bookmarked == true
                  ? Icons.bookmark_remove_outlined
                  : Icons.bookmark_add_outlined,
            ),
            makeLabel: (context) => Text(
              archivedGame.data.bookmarked == true
                  ? context.l10n.mobileRemoveBookmark
                  : context.l10n.bookmarkThisGame,
            ),
            onPressed: () =>
                ref.read(analysisControllerProvider(options).notifier).toggleBookmark(),
          ),
        if (analysisState.archivedGame != null || canExportPosition)
          BottomSheetAction(
            leading: const Icon(Icons.share_outlined),
            makeLabel: (context) => Text(context.l10n.mobileShare),
            onPressed: () => _showShareSheet(context, ref, canExportPosition: canExportPosition),
          ),
        BottomSheetAction(
          leading: const Icon(Icons.settings_outlined),
          makeLabel: (context) => Text(context.l10n.settingsSettings),
          onPressed: () =>
              Navigator.of(context).push(AnalysisSettingsScreen.buildRoute(options: options)),
        ),
      ],
    );
  }

  Future<void> _showShareSheet(
    BuildContext context,
    WidgetRef ref, {
    required bool canExportPosition,
  }) {
    final AnalysisState(:archivedGame, :variant, :pov, :currentPosition) = ref
        .read(analysisControllerProvider(options))
        .requireValue;
    final notifier = ref.read(analysisControllerProvider(options).notifier);

    return showShareActionSheet(
      context: context,
      actions: [
        // Share the original game from the server: URL, GIF and KIF downloads.
        if (archivedGame != null)
          ...makeGameShareActions(
            context,
            ref,
            gameId: archivedGame.id,
            orientation: pov,
            finished: archivedGame.finished,
            variant: variant,
          ),
        // The website writes the KIF and CSA of its own games.
        if (archivedGame == null && canExportPosition) ...[
          BottomSheetAction(
            leading: const Icon(Icons.description_outlined),
            makeLabel: (_) => const Text('KIF'),
            onPressed: () =>
                launchShareDialog(context, ShareParams(text: makeKif(notifier.makeExportRecord()))),
          ),
          if (variant == .standard)
            BottomSheetAction(
              leading: const Icon(Icons.description_outlined),
              makeLabel: (_) => const Text('CSA'),
              onPressed: () => launchShareDialog(
                context,
                ShareParams(text: makeCsa(notifier.makeExportRecord())),
              ),
            ),
        ],
        if (canExportPosition) ...[
          BottomSheetAction(
            leading: const Icon(Icons.grid_on),
            makeLabel: (context) => Text(context.l10n.mobileSharePositionAsSfen),
            onPressed: () => launchShareDialog(context, ShareParams(text: currentPosition.sfen)),
          ),
          // Shares the main line.
          BottomSheetAction(
            leading: const Icon(Icons.format_list_numbered),
            makeLabel: (context) => Text(context.l10n.mobileShareMoves),
            onPressed: () =>
                launchShareDialog(context, ShareParams(text: notifier.makeExportUsi())),
          ),
        ],
      ],
    );
  }
}
