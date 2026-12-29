import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_solve_limit.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_board.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_error_board_widget.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_feedback_widget.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_session_widget.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/android_gesture_exclusion.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/move_tree.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shogiground/shogiground.dart';

class const PuzzleScreen({
  required final PuzzleThemeKey angle,
  final Puzzle? puzzle,
  final PuzzleId? puzzleId,

  /// If true, the result won't be recorded on the server for the provider [puzzleId].
  final bool openCasual = false,

  /// If set, load puzzles to replay from the given number of days.
  final int? replayDays,
  super.key,
}) extends ConsumerStatefulWidget {
  /// Creates a new puzzle screen.
  ///
  /// If [puzzle] or [puzzleId] are provided, the screen will load the puzzle with that id. Otherwise, it will load the next puzzle from the queue.
  this;

  static Route<dynamic> buildRoute({
    required PuzzleThemeKey angle,
    PuzzleId? puzzleId,
    Puzzle? puzzle,
    bool openCasual = false,
    int? replayDays,
  }) {
    return buildScreenRoute(
      screen: PuzzleScreen(
        angle: angle,
        puzzleId: puzzleId,
        puzzle: puzzle,
        openCasual: openCasual,
        replayDays: replayDays,
      ),
    );
  }

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState() extends ConsumerState<PuzzleScreen> with RouteAware {
  RouteObserver<PageRoute<void>>? _pageRouteObserver;

  final _boardKey = GlobalKey(debugLabel: 'boardOnPuzzleScreen');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route is PageRoute) {
      _pageRouteObserver = pageRouteObserverOf(context)..subscribe(this, route);
    }
  }

  @override
  void dispose() {
    _pageRouteObserver?.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPop() {
    super.didPop();
    if (mounted) {
      ref.invalidate(nextPuzzleProvider(widget.angle));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.replayDays != null) {
      return _LoadReplayPuzzle(boardKey: _boardKey, days: widget.replayDays!);
    }
    return widget.puzzle != null
        ? _LoadPuzzleFromPuzzle(boardKey: _boardKey, angle: widget.angle, puzzle: widget.puzzle!)
        : widget.puzzleId != null
        ? _LoadPuzzleFromId(
            boardKey: _boardKey,
            angle: widget.angle,
            id: widget.puzzleId!,
            openCasual: widget.openCasual,
          )
        : _LoadNextPuzzle(boardKey: _boardKey, angle: widget.angle);
  }
}

class const _Title({required final PuzzleThemeKey angle, final PuzzleContext? initialPuzzleContext})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDailyPuzzle = false;
    if (initialPuzzleContext != null) {
      isDailyPuzzle =
          ref.watch(puzzleControllerProvider(initialPuzzleContext!)).puzzle.isDailyPuzzle == true;
    }

    if (isDailyPuzzle) {
      return Text(context.l10n.puzzlePuzzleOfTheDay);
    }

    return Text(angle == PuzzleThemeKey.mix ? context.l10n.puzzles : angle.l10n(context.l10n).name);
  }
}

String _loadErrorMessage(BuildContext context, WidgetRef ref) => ref.watch(isDeviceOnlineProvider)
    ? 'Could not load the puzzle.'
    : context.l10n.mobileNoInternet;

class const _LoadNextPuzzle({
  required final GlobalKey boardKey,
  required final PuzzleThemeKey angle,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextPuzzle = ref.watch(nextPuzzleProvider(angle));

    switch (nextPuzzle) {
      case AsyncData(:final value):
        if (value == null) {
          return _PuzzleScaffold(
            angle: angle,
            initialPuzzleContext: null,
            body: PuzzleErrorBoardWidget(errorMessage: context.l10n.mobileGoOnlineForPuzzles),
          );
        } else {
          return _PuzzleScaffold(
            angle: angle,
            initialPuzzleContext: value,
            body: _Body(boardKey: boardKey, initialPuzzleContext: value),
          );
        }
      // Also while it is tried again.
      case AsyncValue(:final error?, :final stackTrace):
        debugPrint('SEVERE: [PuzzleScreen] could not load next puzzle; $error\n$stackTrace');
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: PuzzleErrorBoardWidget(errorMessage: _loadErrorMessage(context, ref)),
        );
      case _:
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: const Center(child: CircularProgressIndicator.adaptive()),
        );
    }
  }
}

class const _LoadReplayPuzzle({required final GlobalKey boardKey, required final int days})
    extends ConsumerWidget {
  static const _angle = PuzzleThemeKey.mix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final replayPuzzle = ref.watch(puzzleReplayProvider((days: days, theme: _angle.name)));

    switch (replayPuzzle) {
      case AsyncData(:final value):
        if (value == null) {
          return _PuzzleScaffold(
            angle: _angle,
            initialPuzzleContext: null,
            body: PuzzleErrorBoardWidget(errorMessage: context.l10n.mobileNoPuzzlesToReplay),
          );
        } else {
          return _PuzzleScaffold(
            angle: _angle,
            initialPuzzleContext: value,
            body: _Body(boardKey: boardKey, initialPuzzleContext: value),
          );
        }
      // Also while it is tried again.
      case AsyncValue(:final error?, :final stackTrace):
        debugPrint('SEVERE: [PuzzleScreen] could not load replay puzzles; $error\n$stackTrace');
        final errorMsg = error.toString().contains('404')
            ? context.l10n.mobileNoPuzzlesToReplay
            : _loadErrorMessage(context, ref);
        return _PuzzleScaffold(
          angle: _angle,
          initialPuzzleContext: null,
          body: PuzzleErrorBoardWidget(errorMessage: errorMsg),
        );
      case _:
        return const _PuzzleScaffold(
          angle: _angle,
          initialPuzzleContext: null,
          body: Center(child: CircularProgressIndicator.adaptive()),
        );
    }
  }
}

class const _LoadPuzzleFromPuzzle({
  required final GlobalKey boardKey,
  required final PuzzleThemeKey angle,
  required final Puzzle puzzle,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authControllerProvider);
    final initialPuzzleContext = PuzzleContext(
      angle: PuzzleThemeKey.mix,
      puzzle: puzzle,
      userId: authUser?.user.id,
    );
    return _PuzzleScaffold(
      angle: angle,
      initialPuzzleContext: initialPuzzleContext,
      body: _Body(boardKey: boardKey, initialPuzzleContext: initialPuzzleContext),
    );
  }
}

class const _LoadPuzzleFromId({
  required final GlobalKey boardKey,
  required final PuzzleThemeKey angle,
  required final PuzzleId id,
  final bool openCasual = false,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final puzzle = ref.watch(puzzleProvider(id));
    final authUser = ref.watch(authControllerProvider);
    switch (puzzle) {
      case AsyncData(value: final data):
        final initialPuzzleContext = PuzzleContext(
          angle: PuzzleThemeKey.mix,
          puzzle: data,
          userId: authUser?.user.id,
          casual: openCasual ? true : null,
        );
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: initialPuzzleContext,
          body: _Body(boardKey: boardKey, initialPuzzleContext: initialPuzzleContext),
        );
      // Also while it is tried again.
      case AsyncValue(:final error?, :final stackTrace):
        debugPrint('SEVERE: [PuzzleScreen] could not load next puzzle; $error\n$stackTrace');
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: PuzzleErrorBoardWidget(errorMessage: _loadErrorMessage(context, ref)),
        );
      case _:
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: const PuzzleErrorBoardWidget(),
        );
    }
  }
}

class const _PuzzleScaffold({
  required final PuzzleThemeKey angle,
  required final PuzzleContext? initialPuzzleContext,
  required final Widget body,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WakelockWidget(
      child: PlatformScaffold(
        extendBodyBehindAppBar: false,
        appBar: PlatformAppBar(
          title: _Title(angle: angle, initialPuzzleContext: initialPuzzleContext),
        ),
        body: body,
      ),
    );
  }
}

class const _Body({
  required final GlobalKey boardKey,
  required final PuzzleContext initialPuzzleContext,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  /// The height of the feedback, at least: a title and two lines.
  static const _feedbackHeight = 64.0;

  /// The height of the source, at the default text size.
  static const _sourceHeight = 20.0;

  bool _isBoardTurned = false;

  Future<void> _vote({required bool isUp}) async {
    try {
      await ref
          .read(puzzleControllerProvider(widget.initialPuzzleContext).notifier)
          .vote(isUp: isUp);
    } catch (_) {
      if (mounted) showSnackBar(context, 'Could not send the vote', type: SnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final boardPreferences = ref.watch(boardPreferencesProvider);
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final puzzleState = ref.watch(ctrlProvider);

    // Warn the user when the server starts rate-limiting solve submissions.
    ref.listen(puzzleSolveLimiterProvider, (previous, next) {
      if (next != null && next != previous) {
        showSnackBar(
          context,
          'You solved ${next.solvedCount} puzzles very quickly. Please wait a while before '
          'solving more so your results can be saved.',
          type: SnackBarType.error,
        );
      }
    });

    final boardSettings = ref
        .watchBoardSettings(context)
        .forPlay(context)
        .copyWith(enablePremoves: boardPreferences.premoves);
    final hintColor = ShapeColor.green.color;
    final feedback = PuzzleFeedbackWidget(puzzle: puzzleState.puzzle, state: puzzleState);
    final status = _PuzzleStatus(
      initialPuzzleContext: widget.initialPuzzleContext,
      onVote: (isUp) => _vote(isUp: isUp),
    );
    // It can tell the solution, so not before the end.
    final source = switch (puzzleState) {
      PuzzleState(mode: .view, puzzle: Puzzle(puzzle: final data)) when data.gameId == null =>
        PuzzleSourceText(author: data.author, description: data.description),
      _ => null,
    };

    final content = SafeArea(
      // view padding can change on Android when immersive mode is enabled, so to prevent any
      // board vertical shift, we set `maintainBottomViewPadding` to true.
      maintainBottomViewPadding: true,
      child: BoardTableLayout(
        minTopHeight: _feedbackHeight,
        minBottomHeight:
            PuzzleSessionWidget.height +
            4.0 +
            // The line of the source, from the start so that nothing moves.
            (puzzleState.puzzle.puzzle.gameId == null
                ? MediaQuery.textScalerOf(context).scale(_sourceHeight)
                : 0.0),
        boardBuilder: (layout) => PuzzleBoard(
          key: widget.boardKey,
          initialPuzzleContext: widget.initialPuzzleContext,
          layout: layout,
          orientation: _isBoardTurned ? puzzleState.pov.opposite : puzzleState.pov,
          shapes: {
            if (puzzleState.hint case NormalMove(:final from)) Circle(color: hintColor, orig: from),
          },
          handHighlights: {
            if (puzzleState.hint case DropMove(:final role))
              Piece(side: puzzleState.pov, role: role): hintColor,
          },
          settings: boardSettings,
        ),
        top: feedback,
        bottom: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 4.0),
          child: Column(crossAxisAlignment: .stretch, children: [status, ?source]),
        ),
        side: Column(
          crossAxisAlignment: .stretch,
          children: [
            SizedBox(height: _feedbackHeight, child: feedback),
            status,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Card(
                  clipBehavior: .hardEdge,
                  margin: EdgeInsets.zero,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: .stretch,
                      children: [
                        DebouncedGameTreeView(
                          root: puzzleState.root,
                          currentPath: puzzleState.currentPath,
                          shouldShowComputerAnalysis: false,
                          shouldShowComments: false,
                          shouldShowAnnotations: false,
                        ),
                        if (source != null)
                          Padding(padding: const EdgeInsets.all(8.0), child: source),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomBar: _BottomBar(
          initialPuzzleContext: widget.initialPuzzleContext,
          puzzleId: puzzleState.puzzle.puzzle.id,
          onFlipBoard: () => setState(() => _isBoardTurned = !_isBoardTurned),
        ),
      ),
    );

    return Theme.of(context).platform == TargetPlatform.android
        ? AndroidImmersiveModeWidget(
            enabled:
                puzzleState.mode != PuzzleMode.view &&
                (boardPreferences.immersiveModeWhilePlaying ?? false),
            child: content,
          )
        : content;
  }
}

/// The marks of the session. At the end of a puzzle, the rating and the votes join them.
///
/// Their places are kept free before that, so that nothing moves.
class const _PuzzleStatus({
  required final PuzzleContext initialPuzzleContext,
  required final void Function(bool isUp) onVote,
}) extends ConsumerWidget {
  static const _sideWidth = 2 * kMinInteractiveDimension;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(puzzleControllerProvider(initialPuzzleContext));
    final session = PuzzleSessionWidget(initialPuzzleContext: initialPuzzleContext);
    if (initialPuzzleContext.userId == null) return session;

    final nextRating = state.nextContext?.userRating?.rating;
    final rating = state.userRating?.rating ?? nextRating;

    return Row(
      children: [
        SizedBox(
          width: _sideWidth,
          height: PuzzleSessionWidget.height,
          child: state.mode == .view && rating != null
              ? FittedBox(
                  fit: .scaleDown,
                  child: Column(
                    children: [
                      Text(
                        context.l10n.rating,
                        style: TextTheme.of(context).labelSmall
                            ?.copyWith(color: textShade(context, Styles.subtitleOpacity)),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: rating.toDouble(),
                          end: (nextRating ?? rating).toDouble(),
                        ),
                        duration: const Duration(milliseconds: 500),
                        builder: (context, double rating, _) => Text(
                          rating.truncate().toString(),
                          style: const TextStyle(fontSize: 16.0, fontWeight: .bold, height: 1.2),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
        ),
        Expanded(child: session),
        SizedBox(
          width: _sideWidth,
          height: PuzzleSessionWidget.height,
          child: state.mode == .view && state.canVote && ref.watch(isDeviceOnlineProvider)
              ? Row(
                  children: [
                    for (final (isUp, icon, selectedIcon, label) in [
                      (
                        true,
                        Icons.thumb_up_outlined,
                        Icons.thumb_up,
                        context.l10n.mobilePuzzleUpVote,
                      ),
                      (
                        false,
                        Icons.thumb_down_outlined,
                        Icons.thumb_down,
                        context.l10n.mobilePuzzleDownVote,
                      ),
                    ])
                      Expanded(
                        child: SemanticIconButton(
                          icon: Icon(state.vote == isUp ? selectedIcon : icon),
                          iconSize: 20.0,
                          color: state.vote == isUp ? ColorScheme.of(context).primary : null,
                          semanticsLabel: label,
                          onPressed: () => onVote(isUp),
                        ),
                      ),
                  ],
                )
              : null,
        ),
      ],
    );
  }
}

/// Where a puzzle that does not come from a game of lishogi was found.
class const PuzzleSourceText({
  required final String? author,
  required final String? description,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = TextTheme.of(context).bodySmall
        ?.copyWith(color: textShade(context, Styles.subtitleOpacity));

    return Column(
      mainAxisSize: .min,
      children: [
        RichLinkText(
          text: context.l10n.puzzlePuzzleSource(author ?? context.l10n.puzzleUnknownAuthor),
          style: style,
          linkStyle: Styles.linkStyle(context),
          textAlign: .center,
          onOpen: (link) => ref.read(appLinksServiceProvider).onLinkifyOpen(context, link),
        ),
        if (description case final description?)
          Text(description, style: style, textAlign: .center),
      ],
    );
  }
}

class const _BottomBar({
  required final PuzzleContext initialPuzzleContext,
  required final PuzzleId puzzleId,
  required final VoidCallback onFlipBoard,
}) extends ConsumerStatefulWidget {
  static const _repeatTriggerDelays = [
    Duration(milliseconds: 500),
    Duration(milliseconds: 250),
    Duration(milliseconds: 100),
  ];

  @override
  ConsumerState<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState() extends ConsumerState<_BottomBar> {
  static const viewSolutionDelay = Duration(seconds: 4);

  Timer? _viewSolutionTimer;
  Completer<void> _viewSolutionCompleter = Completer<void>();

  @override
  void initState() {
    super.initState();

    _viewSolutionTimer = Timer(viewSolutionDelay, () {
      _viewSolutionCompleter.complete();
    });
  }

  @override
  void didUpdateWidget(covariant _BottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.puzzleId != widget.puzzleId) {
      _viewSolutionCompleter = Completer<void>();
      _viewSolutionTimer?.cancel();
      _viewSolutionTimer = Timer(viewSolutionDelay, () {
        _viewSolutionCompleter.complete();
      });
    }
  }

  @override
  void dispose() {
    super.dispose();

    _viewSolutionTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final puzzleState = ref.watch(ctrlProvider);

    return BottomBar(
      cupertinoGlass: true,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        BottomBarButton(
          label: context.l10n.menu,
          onTap: () {
            _showPuzzleMenu(context, ref);
          },
          icon: Icons.menu,
        ),
        if (puzzleState.mode != PuzzleMode.view) ...[
          FutureBuilder(
            future: _viewSolutionCompleter.future,
            builder: (context, snapshot) {
              return BottomBarButton(
                icon: Icons.flag_outlined,
                label: context.l10n.viewTheSolution,
                onTap: snapshot.connectionState == ConnectionState.done && !puzzleState.canGoNext
                    ? () => ref.read(ctrlProvider.notifier).viewSolution()
                    : null,
              );
            },
          ),
          FutureBuilder(
            future: _viewSolutionCompleter.future,
            builder: (context, snapshot) {
              return BottomBarButton(
                icon: Icons.lightbulb_outline,
                label: context.l10n.getAHint,
                highlighted: puzzleState.hint != null,
                onTap: snapshot.connectionState == ConnectionState.done && !puzzleState.canGoNext
                    ? () => ref.read(ctrlProvider.notifier).toggleHint()
                    : null,
              );
            },
          ),
        ],
        if (puzzleState.mode == PuzzleMode.view)
          BottomBarGroup(
            children: [
              BottomBarButton(
                onTap: () {
                  Navigator.of(context)
                      .push(AnalysisScreen.buildRoute(puzzleState.analysisOptions));
                },

                label: context.l10n.analysis,
                icon: Icons.biotech,
              ),
              BottomBarButton(
                onTap: puzzleState.nextContext != null
                    ? () => ref.read(ctrlProvider.notifier).onLoadPuzzle(puzzleState.nextContext!)
                    : puzzleState.isQueueEmpty
                    ? _loadNextPuzzle
                    : null,
                prominent: true,
                label: context.l10n.puzzleContinueTraining,
                icon: CupertinoIcons.play_arrow_solid,
              ),
            ],
          ),
        BottomBarGroup(
          navigation: true,
          children: [
            RepeatButton(
              triggerDelays: _BottomBar._repeatTriggerDelays,
              onLongPress: puzzleState.canGoBack ? () => _moveBackward(ref) : null,
              child: BottomBarButton(
                onTap: puzzleState.canGoBack ? () => _moveBackward(ref) : null,
                label: context.l10n.prev,
                icon: CupertinoIcons.chevron_back,
                showTooltip: false,
              ),
            ),
            RepeatButton(
              triggerDelays: _BottomBar._repeatTriggerDelays,
              onLongPress: puzzleState.canGoNext ? () => _moveForward(ref) : null,
              child: BottomBarButton(
                onTap: puzzleState.canGoNext ? () => _moveForward(ref) : null,
                label: context.l10n.next,
                icon: CupertinoIcons.chevron_forward,
                showTooltip: false,
                highlighted: puzzleState.shouldHighlightNextArrow,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _loadNextPuzzle() async {
    final isFound = await ref
        .read(puzzleControllerProvider(widget.initialPuzzleContext).notifier)
        .loadNextPuzzle();
    if (!isFound && mounted) showSnackBar(context, context.l10n.mobileGoOnlineForPuzzles);
  }

  Future<void> _showPuzzleMenu(BuildContext context, WidgetRef ref) {
    final puzzleState = ref.watch(puzzleControllerProvider(widget.initialPuzzleContext));
    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          leading: const Icon(Icons.swap_vert),
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: widget.onFlipBoard,
        ),
        // The game has the solution.
        if (puzzleState.puzzle.puzzle.gameId case final gameId?
            when puzzleState.mode == PuzzleMode.view)
          BottomSheetAction(
            leading: const Icon(Icons.open_in_new),
            makeLabel: (context) => Text(context.l10n.mobileViewGame),
            onPressed: () async {
              try {
                final game = await ref.read(gameRepositoryProvider).getGame(gameId);
                if (context.mounted) {
                  Navigator.of(context).push(
                    AnalysisScreen.buildRoute(
                      AnalysisOptions.archivedGame(
                        orientation: puzzleState.pov,
                        gameId: game.id,
                        initialMoveCursor: puzzleState.initialPosition.ply + 1,
                      ),
                    ),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  showSnackBar(context, 'Could not load the game', type: SnackBarType.error);
                }
              }
            },
          ),
        BottomSheetAction(
          leading: const Icon(Icons.share_outlined),
          makeLabel: (context) => Text(context.l10n.mobileSharePuzzle),
          onPressed: () {
            launchShareDialog(
              context,
              ShareParams(text: lichessUri('/training/${puzzleState.puzzle.puzzle.id}').toString()),
            );
          },
        ),
      ],
    );
  }

  void _moveForward(WidgetRef ref) {
    ref.read(puzzleControllerProvider(widget.initialPuzzleContext).notifier).userNext();
  }

  void _moveBackward(WidgetRef ref) {
    ref.read(puzzleControllerProvider(widget.initialPuzzleContext).notifier).userPrevious();
  }
}
