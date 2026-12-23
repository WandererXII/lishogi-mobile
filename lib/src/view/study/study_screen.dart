import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/study/study_controller.dart';
import 'package:lichess_mobile/src/model/study/study_preferences.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/game_share_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_board.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_player_widget.dart';
import 'package:lichess_mobile/src/view/analysis/board_size_toggle_button.dart';
import 'package:lichess_mobile/src/view/analysis/server_analysis.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/view/engine/engine_lines.dart';
import 'package:lichess_mobile/src/view/study/study_bottom_bar.dart';
import 'package:lichess_mobile/src/view/study/study_chapters_sheet.dart';
import 'package:lichess_mobile/src/view/study/study_gamebook.dart';
import 'package:lichess_mobile/src/view/study/study_tree_view.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/node_shapes.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shogiground/shogiground.dart';

final _logger = Logger('StudyScreen');

/// The scaffold is the same while the study is loading and once it is loaded: the iOS 26 pinned bar
/// buttons of the route are lost if its scaffold is replaced.
class const StudyScreen({required final StudyOptions options, super.key})
    extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute(StudyOptions options) {
    return buildScreenRoute(screen: StudyScreen(options: options));
  }

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState() extends ConsumerState<StudyScreen> {
  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(studyControllerProvider(widget.options));
    final studyState = switch (asyncState) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (asyncState case AsyncError(:final error, :final stackTrace)) {
      _logger.severe('Cannot load study:', error, stackTrace);
    }
    final isLoggedIn = ref.watch(authControllerProvider.select((user) => user != null));

    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      appBar: PlatformAppBar(
        centerTitle: false,
        compactButtons: true,
        title: switch (asyncState) {
          AsyncData(value: final studyState) => AppBarTitleText(
            studyState.currentChapterTitle,
            maxLines: 2,
          ),
          AsyncError() => null,
          _ => Shimmer(
            child: ShimmerLoading(
              isLoading: true,
              child: SizedBox(
                height: 24.0,
                width: 200.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
            ),
          ),
        },
        actions: [
          if (studyState != null) ...[
            SemanticIconButton(
              semanticsLabel: context.l10n.studyNbChapters(studyState.study.chapters.length),
              icon: const Icon(Icons.menu_book),
              onPressed: () => showStudyChaptersSheet(context, widget.options),
            ),
            ContextMenuIconButton(
              semanticsLabel: 'Study menu',
              icon: const Icon(Icons.more_horiz),
              actions: [
                if (isLoggedIn)
                  ContextMenuAction(
                    icon: studyState.study.liked ? Icons.favorite : Icons.favorite_border,
                    label: studyState.study.liked
                        ? context.l10n.mobileUnlike
                        : context.l10n.studyLike,
                    onPressed: () {
                      ref.read(studyControllerProvider(widget.options).notifier).toggleLike();
                    },
                  ),
                ContextMenuAction(
                  icon: Theme.of(context).platform == TargetPlatform.iOS
                      ? Icons.ios_share
                      : Icons.share,
                  label: context.l10n.mobileShare,
                  onPressed: null,
                  submenu: _shareMenuActions(studyState),
                ),
              ],
            ),
          ],
        ],
      ),
      body: switch (asyncState) {
        AsyncData(value: final studyState) => _TabbedBody(
          options: widget.options,
          studyState: studyState,
        ),
        AsyncError() => const _PlaceholderBody(child: Text('Failed to load study.')),
        _ => const _PlaceholderBody(child: CircularProgressIndicator.adaptive()),
      },
    );
  }

  List<ContextMenuAction> _shareMenuActions(StudyState state) {
    return [
      ContextMenuAction(
        label: context.l10n.studyStudyUrl,
        onPressed: () {
          launchShareDialog(context, ShareParams(uri: lichessUri('/study/${state.study.id}')));
        },
      ),
      ContextMenuAction(
        label: context.l10n.studyCurrentChapterUrl,
        onPressed: () {
          launchShareDialog(
            context,
            ShareParams(uri: lichessUri('/study/${state.study.id}/${state.study.chapter.id}')),
          );
        },
      ),
      if (!state.gamebookActive) ...[
        ContextMenuAction(
          label: 'KIF: ${context.l10n.studyMenu}',
          onPressed: () async {
            try {
              final kif = await ref.read(studyRepositoryProvider).getStudyKif(state.study.id);
              if (mounted) {
                launchShareDialog(context, ShareParams(text: kif));
              }
            } catch (e) {
              if (mounted) {
                showSnackBar(context, 'Failed to get KIF', type: SnackBarType.error);
              }
            }
          },
        ),
        ContextMenuAction(
          label: context.l10n.mobileChapterMoves,
          onPressed: () {
            launchShareDialog(
              context,
              ShareParams(
                text: ref
                    .read(studyControllerProvider(widget.options).notifier)
                    .makeUsiLine(state.currentPath),
              ),
            );
          },
        ),
        ContextMenuAction(
          label: 'GIF',
          onPressed: () async {
            try {
              final gif = await ref
                  .read(gameShareServiceProvider)
                  .chapterGif(state.study.id, state.study.chapter.id);
              if (mounted) {
                launchShareDialog(
                  context,
                  ShareParams(
                    files: [gif],
                    subject: context.l10n.studyChapterX(state.study.currentChapterMeta.name),
                  ),
                );
              }
            } catch (e) {
              debugPrint(e.toString());
              if (mounted) {
                showSnackBar(context, 'Failed to get GIF', type: SnackBarType.error);
              }
            }
          },
        ),
      ],
    ];
  }
}

/// An empty board, while the study is loading or when it could not be loaded.
class const _PlaceholderBody({required final Widget child}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 1,
      child: AnalysisLayout(
        pov: Side.sente,
        boardBuilder: (context, layout, borderRadius) => StaticBoardWidget(
          layout: layout,
          settings: ref
              .watchBoardSettings(context)
              .copyWith(
                borderRadius: borderRadius,
                boxShadow: borderRadius != null ? boardShadows : const <BoxShadow>[],
              ),
          orientation: .sente,
          sfen: kEmptySfen,
        ),
        smallBoard: isSmallBoardByDefault(context),
        children: [Center(child: child)],
      ),
    );
  }
}

class const _TabbedBody({required final StudyOptions options, required final StudyState studyState})
    extends StatefulWidget {
  @override
  State<_TabbedBody> createState() => _TabbedBodyState();
}

class _TabbedBodyState() extends State<_TabbedBody> with TickerProviderStateMixin {
  late List<AnalysisTab> tabs;
  late TabController _tabController;

  /// Whether the board is small, once switched with the bottom bar button; not persisted.
  bool? _smallBoard;

  void _initTabs() {
    tabs = [AnalysisTab.moves, if (widget.studyState.isServerAnalysisAllowed) AnalysisTab.summary];

    _tabController = TabController(
      vsync: this,
      initialIndex: tabs.indexOf(AnalysisTab.moves),
      length: tabs.length,
    );
  }

  @override
  void initState() {
    super.initState();

    _initTabs();
  }

  @override
  void didUpdateWidget(covariant _TabbedBody oldWidget) {
    if (oldWidget.studyState.currentChapter.id != widget.studyState.currentChapter.id) {
      _tabController.dispose();
      _initTabs();
    }

    super.didUpdateWidget(oldWidget);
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
      tabController: _tabController,
      tabs: tabs,
      smallBoard: smallBoard,
      onToggleSmallBoard: () => setState(() => _smallBoard = !smallBoard),
    );
  }
}

class const _CannotRequestServerAnalysisReason({required final String reason})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 16.0), child: Text(reason)),
    );
  }
}

class const _Body({
  required final StudyOptions options,
  required final TabController tabController,
  required final List<AnalysisTab> tabs,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studyState = ref.watch(studyControllerProvider(options)).requireValue;
    final studyPrefs = ref.watch(studyPreferencesProvider);
    final enginePrefs = ref.watch(engineEvaluationPreferencesProvider);
    final variant = studyState.variant;
    if (!variant.isReadSupported) {
      return DefaultTabController(
        length: 1,
        child: AnalysisLayout(
          pov: Side.sente,
          boardBuilder: (context, layout, borderRadius) => SizedBox.fromSize(
            size: layout.size,
            child: Center(
              child: Text(context.l10n.mobileUnsupportedVariant(variant.label(context.l10n))),
            ),
          ),
          smallBoard: smallBoard,
          children: const [SizedBox.shrink()],
        ),
      );
    }

    final showEvaluationGauge = studyPrefs.showEvaluationGauge;
    final numEvalLines = enginePrefs.numEvalLines;

    final gamebookActive = studyState.gamebookActive;
    final engineGaugeParams = studyState.engineGaugeParams(enginePrefs);
    final isComputerAnalysisAllowed = studyState.isComputerAnalysisAllowed;
    final isLocalEvaluationEnabled = studyState.isEngineAvailable(enginePrefs);
    final pov = studyState.pov;

    final bottomChild = gamebookActive
        ? StudyGamebook(options)
        : StudyTreeView(options, showTopDivider: tabs.length == 1);

    final playerWidgets = playerWidgetsFromTags(
      tags: studyState.currentChapter.tags,
      sideToMove: studyState.currentPosition?.turn ?? Side.sente,
      senteClock: studyState.currentPosition?.turn == Side.sente
          ? studyState.clocks?.parentClock
          : studyState.clocks?.clock,
      goteClock: studyState.currentPosition?.turn == Side.gote
          ? studyState.clocks?.parentClock
          : studyState.clocks?.clock,
    );

    return AnalysisLayout(
      tabController: tabController,
      pov: pov,
      boardBuilder: (context, layout, borderRadius) =>
          StudyAnalysisBoard(options: options, layout: layout, boardRadius: borderRadius),
      smallBoard: smallBoard,
      boardHeader: pov == Side.sente ? playerWidgets.gote : playerWidgets.sente,
      boardFooter: pov == Side.sente ? playerWidgets.sente : playerWidgets.gote,
      engineGaugeBuilder:
          isComputerAnalysisAllowed && showEvaluationGauge && engineGaugeParams != null
          ? (context) {
              return EngineGauge(params: engineGaugeParams);
            }
          : null,
      engineLines:
          isComputerAnalysisAllowed &&
              studyPrefs.showEngineLines &&
              isLocalEvaluationEnabled &&
              numEvalLines > 0
          ? EngineLines(
              filters: (context: studyState.evaluationContext, path: studyState.currentPath),
              analysisState: studyState,
              onTapMove: ref.read(studyControllerProvider(options).notifier).onUserMove,
            )
          : null,
      bottomBar: StudyBottomBar(
        options: options,
        smallBoard: smallBoard,
        onToggleSmallBoard: onToggleSmallBoard,
      ),
      bottomBarOverContent: true,
      tabs: tabs,
      children: tabs.map((tab) {
        switch (tab) {
          case AnalysisTab.summary:
            switch (studyState.chapterServerAnalysisStatus) {
              case ChapterServerAnalysisStatus.canRequest || ChapterServerAnalysisStatus.available:
                return ServerAnalysisSummary(
                  serverAnalysisSource: studyState.serverAnalysisSource,
                  playersAnalysis: studyState.playersAnalysis,
                  result: AnalysisGameResult.fromTag(studyState.currentChapter.tags.get('Result')),
                  senteName: playerWidgets.sente?.player.name,
                  goteName: playerWidgets.gote?.player.name,
                  acplChartParams: studyState.acplChartData != null
                      ? (
                          acplChartData: studyState.acplChartData!,
                          rootPly: studyState.root!.position.ply,
                          currentNodePly: studyState.currentPosition!.ply,
                          isOnMainline: studyState.isOnMainline,
                          onJumpToNode: ref
                              .read(studyControllerProvider(options).notifier)
                              .jumpToNthNodeOnMainline,
                        )
                      : null,
                  onRequestServerAnalysis: ref
                      .read(studyControllerProvider(options).notifier)
                      .requestServerAnalysis,
                );
              case ChapterServerAnalysisStatus.notEnoughMoves:
                return _CannotRequestServerAnalysisReason(
                  reason: context.l10n.studyTheChapterIsTooShortToBeAnalysed,
                );
              case ChapterServerAnalysisStatus.notWriteable:
                return _CannotRequestServerAnalysisReason(
                  reason: context.l10n.studyOnlyContributorsCanRequestAnalysis,
                );
            }
          case _:
            return bottomChild;
        }
      }).toList(),
    );
  }
}

class const StudyAnalysisBoard({
  required final StudyOptions options,
  required super.layout,
  super.boardRadius,
}) extends AnalysisBoard {
  @override
  ConsumerState<StudyAnalysisBoard> createState() => _StudyAnalysisBoardState();
}

class _StudyAnalysisBoardState()
    extends AnalysisBoardState<StudyAnalysisBoard, StudyState, StudyPrefs> {
  @override
  StudyState? readCurrentState() => ref.read(studyControllerProvider(widget.options)).value;

  @override
  void listenToStateChanges(void Function(StudyState? prev, StudyState? next) listener) =>
      ref.listenManual<StudyState?>(
        studyControllerProvider(widget.options).select((v) => v.value),
        listener,
      );

  @override
  StudyState get analysisState => ref.watch(studyControllerProvider(widget.options)).requireValue;

  @override
  bool computeInteractive(StudyState state) =>
      !state.gamebookActive || state.currentPosition?.turn == state.pov;

  @override
  StudyPrefs get analysisPrefs => ref.watch(studyPreferencesProvider);

  @override
  bool get showAnnotations => analysisPrefs.showAnnotations;

  @override
  bool get showEndgameGlyphs => analysisState.currentNode.children.isEmpty;

  @override
  void onUserMove(MoveOrDrop move) {
    ref.read(studyControllerProvider(widget.options).notifier).onUserMove(move);
  }

  @override
  EngineEvaluationFilters get engineEvaluationFilters =>
      (context: analysisState.evaluationContext, path: analysisState.currentPath);

  @override
  String computeSfen(StudyState state) => state.currentPosition?.sfen ?? kEmptySfen;

  @override
  ISet<Shape> get extraShapes {
    final showVariationArrows =
        ref.watch(studyPreferencesProvider.select((prefs) => prefs.showVariationArrows)) &&
        !analysisState.gamebookActive &&
        analysisState.currentNode.children.length > 1;

    final pieceAssets = ref.watch(boardPreferencesProvider.select((p) => p.pieceSet)).assets;
    final chapterShapes = analysisState.currentNode.shapes
        .expand((shape) => shape.toBoardShapes(pieceAssets))
        .toISet();

    final variationArrows = ISet<Shape>(
      showVariationArrows
          ? analysisState.currentNode.children
                .mapIndexed(
                  (i, move) => moveShapes(
                    move: move,
                    color: Colors.white.withValues(alpha: i == 0 ? 0.9 : 0.5),
                    sideToMove: analysisState.currentPosition!.turn,
                    pieceAssets: pieceAssets,
                  ),
                )
                .flattened
                .toList()
          : [],
    );

    return chapterShapes.union(variationArrows);
  }

  @override
  Widget build(BuildContext context) {
    // Clear shapes when switching to a new chapter.
    // This avoids "leftover" shapes from the previous chapter when the engine has not evaluated the new position yet.
    ref.listen(studyControllerProvider(widget.options).select((state) => state.hasValue), (
      prev,
      next,
    ) {
      if (prev != next) {
        clearDrawnShapes();
      }
    });

    return super.build(context);
  }
}
