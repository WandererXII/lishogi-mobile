import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The height of the players next to the board in the analysis layout, on landscape screens.
const kAnalysisBoardHeaderOrFooterHeight = 26.0;

/// The margin between the board and the eval gauge in portrait orientation.
const kAnalysisBoardInnerMargin = 3.0;

/// Scale factor for the small board in portrait orientation.
const kSmallBoardScale = 0.7;

/// The part of the height that the board and the engine lines leave to the tabs in portrait
/// orientation.
const _kTabViewHeightFactor = 0.28;

/// The smallest height of the tabs in portrait orientation.
const _kMinTabViewHeight = 110.0;

typedef BoardBuilder = Widget Function(
  BuildContext context,
  BoardLayout layout,
  BorderRadius? boardRadius,
);

typedef EngineGaugeBuilder = Widget Function(BuildContext context);

/// The space between the board and the eval gauge on landscape screens.
const _kLandscapeGaugeMargin = 4.0;

/// The smallest width of the tabs next to the board, on landscape screens.
const _kMinSideWidth = 282.0;

/// The part of the width that the board and its hands can always take on landscape screens, so that
/// the pieces are big enough to be touched on foldable phones.
const _kMinBoardWidthFactor = 0.64;

enum AnalysisTab(final IconData icon) {
  tags(Icons.sell_outlined),
  moves(Icons.account_tree_outlined),
  summary(Icons.area_chart),
  moveTimes(Icons.punch_clock),
  conditionalPremoves(Icons.save);

  String l10n(AppLocalizations l10n) {
    switch (this) {
      case AnalysisTab.tags:
        return l10n.mobileGameInformation;
      case AnalysisTab.moves:
        return l10n.movesPlayed;
      case AnalysisTab.summary:
        return l10n.computerAnalysis;
      case AnalysisTab.moveTimes:
        return l10n.moveTimes;
      case AnalysisTab.conditionalPremoves:
        return l10n.conditionalPremoves;
    }
  }
}

/// Layout for the analysis and similar screens (study, etc.).
///
/// The layout is responsive and adapts to the screen size and orientation.
///
/// It includes a [TabBarView] with the [children] widgets. If a [TabController]
/// is not provided, then there must be a [DefaultTabController] ancestor.
///
/// The length of the [children] list must match the [tabController]'s
/// [TabController.length] and the length of the [AppBarAnalysisTabIndicator.tabs]
class const AnalysisLayout({
  /// The tab controller for the tab view.
  final TabController? tabController,

  /// If non-null, a tab indicator bar will be shown above the tab view.
  final List<AnalysisTab>? tabs,

  /// The builder for the board widget.
  required final BoardBuilder boardBuilder,

  /// The children of the tab view.
  ///
  /// The length of this list must match the [tabController]'s [TabController.length]
  /// and the length of the [tabs] list.
  required final List<Widget> children,

  /// The side the board is displayed from.
  required final Side pov,

  /// The player at the top of the board.
  ///
  /// In portrait, it is on the right of the hand above the board, where it has the height of the
  /// hand. In landscape, it has a height of [kAnalysisBoardHeaderOrFooterHeight].
  final Widget? boardHeader,

  /// The player at the bottom of the board, on the left of the hand below it in portrait.
  final Widget? boardFooter,

  /// A builder for the engine gauge widget.
  final EngineGaugeBuilder? engineGaugeBuilder,

  /// A widget to show below the engine gauge, typically the engine lines.
  final Widget? engineLines,

  /// A widget to show at the bottom of the screen.
  final Widget? bottomBar,

  /// Whether the [bottomBar] floats over the tab view on iOS in portrait, like an iOS toolbar, with
  /// the tab content scrolling under it. The tab views then get the bar height as bottom
  /// `MediaQuery` padding, which their scroll views must apply; it is 0 otherwise.
  final bool bottomBarOverContent = false,

  /// If true, the board is displayed in a small size on portrait orientation.
  ///
  /// This is `false` by default.
  final bool smallBoard = false,

  /// The variant of the board.
  final Rule rule = Rule.shogi,

  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final floatingBar =
        bottomBarOverContent &&
        bottomBar != null &&
        Theme.of(context).platform == TargetPlatform.iOS &&
        MediaQuery.orientationOf(context) == Orientation.portrait;
    // The bar below the content takes care of the bottom inset itself.
    final tabViewBottomInset = floatingBar ? BottomBar.heightOf(context) : 0.0;

    final colorScheme = ColorScheme.of(context);
    // In light mode, a pure white tab view stands out too much from the background.
    final tabViewColor = Theme.of(context).brightness == Brightness.light
        ? Color.lerp(colorScheme.surface, colorScheme.surfaceContainerLowest, 0.5)!
        : colorScheme.surfaceContainerLowest;

    final content = SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final orientation = constraints.maxWidth > constraints.maxHeight
              ? Orientation.landscape
              : Orientation.portrait;
          final isTablet = isTabletOrLarger(context);
          const tabletBoardRadius = Styles.boardBorderRadius;

          if (orientation == Orientation.landscape) {
            const padding = kTabletBoardTableSidePadding;
            final gaugeWidth = engineGaugeBuilder != null
                ? getEvalGaugeWidth(context) + _kLandscapeGaugeMargin
                : 0.0;
            // On tablets the players are above and below the board. On phones the height is needed by
            // the board, so they are above and below the tabs.
            final areInColumn = !isTablet;
            final headerAndFooterHeight = areInColumn
                ? 0.0
                : (boardHeader != null ? kAnalysisBoardHeaderOrFooterHeight : 0.0) +
                      (boardFooter != null ? kAnalysisBoardHeaderOrFooterHeight : 0.0);

            final boardPrefs = ref.watch(boardPreferencesProvider);
            final layout = BoardLayout.fit(
              rule: rule,
              maxWidth:
                  math.max(
                    constraints.maxWidth * _kMinBoardWidthFactor,
                    constraints.maxWidth - _kMinSideWidth,
                  ) -
                  gaugeWidth,
              maxHeight: constraints.maxHeight - 2 * padding - headerAndFooterHeight,
              placement: .beside,
              hasBorder: boardPrefs.showBorder,
            );

            // The keys preserve the state of the players when the pov changes.
            final header = boardHeader != null
                ? SizedBox(
                    key: ValueKey(pov.opposite),
                    height: kAnalysisBoardHeaderOrFooterHeight,
                    child: boardHeader,
                  )
                : null;
            final footer = boardFooter != null
                ? SizedBox(
                    key: ValueKey(pov),
                    height: kAnalysisBoardHeaderOrFooterHeight,
                    child: boardFooter,
                  )
                : null;

            return Padding(
              padding: const EdgeInsets.all(padding),
              child: Row(
                textDirection: boardPrefs.landscapeBoardPosition.textDirection,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!areInColumn && header != null)
                        SizedBox(width: layout.boardWidth, child: header),
                      BoardWithCompanions(
                        layout: layout,
                        board: boardBuilder(context, layout, tabletBoardRadius),
                        gaugeWidth: getEvalGaugeWidth(context),
                        gaugeMargin: _kLandscapeGaugeMargin,
                        gauge: engineGaugeBuilder != null
                            ? ClipRRect(
                                borderRadius: tabletBoardRadius,
                                child: engineGaugeBuilder!(context),
                              )
                            : null,
                      ),
                      if (!areInColumn && footer != null)
                        SizedBox(width: layout.boardWidth, child: footer),
                    ],
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (areInColumn) ?header,
                        ?engineLines,
                        Expanded(
                          child: Card(
                            clipBehavior: Clip.hardEdge,
                            semanticContainer: false,
                            child: _AnalysisTabView(
                              bottomInset: 0.0,
                              tabs: tabs,
                              controller: tabController,
                              children: children,
                            ),
                          ),
                        ),
                        if (areInColumn) ?footer,
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          final boardPadding = isTablet
              ? const EdgeInsets.all(kTabletBoardTableSidePadding)
              : const EdgeInsets.symmetric(horizontal: kPhoneBoardSideMargin);

          final gaugeWidth = engineGaugeBuilder != null ? getEvalGaugeWidth(context) : 0.0;
          final gaugeMargin = engineGaugeBuilder != null ? kAnalysisBoardInnerMargin : 0.0;

          final tabView = Padding(
            padding: isTablet
                ? const EdgeInsets.symmetric(horizontal: kTabletBoardTableSidePadding)
                : EdgeInsets.zero,
            child: Container(
              decoration: BoxDecoration(color: tabViewColor),
              child: _AnalysisTabView(
                bottomInset: tabViewBottomInset,
                tabs: tabs,
                controller: tabController,
                children: children,
              ),
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ?engineLines,
              Expanded(
                child: LayoutBuilder(
                  builder: (context, boardConstraints) {
                    // The board and its hands shrink to leave room to the tabs.
                    final minTabViewHeight =
                        math.max(
                          _kMinTabViewHeight,
                          constraints.maxHeight * _kTabViewHeightFactor -
                              (constraints.maxHeight - boardConstraints.maxHeight),
                        ) +
                        tabViewBottomInset;
                    final scale = smallBoard ? kSmallBoardScale : 1.0;
                    // Without room next to the hands, the players have their own rows.
                    final hasRoom = BoardLayout.hasCompanionRoom(rule);
                    final rowsHeight = hasRoom
                        ? 0.0
                        : (boardHeader != null ? kAnalysisBoardHeaderOrFooterHeight : 0.0) +
                              (boardFooter != null ? kAnalysisBoardHeaderOrFooterHeight : 0.0);
                    final layout = BoardLayout.fit(
                      rule: rule,
                      maxWidth:
                          scale *
                          (boardConstraints.maxWidth -
                              boardPadding.horizontal -
                              gaugeWidth -
                              gaugeMargin),
                      maxHeight:
                          boardConstraints.maxHeight -
                          boardPadding.vertical -
                          minTabViewHeight -
                          rowsHeight,
                      placement: .aboveAndBelow,
                      hasBorder: ref.watch(boardPreferencesProvider.select((p) => p.showBorder)),
                    );
                    return Column(
                      children: [
                        if (!hasRoom && boardHeader != null)
                          SizedBox(
                            key: ValueKey(pov.opposite),
                            height: kAnalysisBoardHeaderOrFooterHeight,
                            width: layout.boardWidth,
                            child: boardHeader,
                          ),
                        Padding(
                          // The board stays in place in the tree when the players come and go.
                          key: const ValueKey('board'),
                          padding: boardPadding,
                          child: BoardWithCompanions(
                            layout: layout,
                            board: boardBuilder(context, layout, tabletBoardRadius),
                            // The keys preserve the state of the players when the pov changes.
                            opponentCompanion: hasRoom && boardHeader != null
                                ? KeyedSubtree(key: ValueKey(pov.opposite), child: boardHeader!)
                                : null,
                            playerCompanion: hasRoom && boardFooter != null
                                ? KeyedSubtree(key: ValueKey(pov), child: boardFooter!)
                                : null,
                            gaugeWidth: gaugeWidth,
                            gaugeMargin: gaugeMargin,
                            gauge: engineGaugeBuilder != null
                                ? ClipRRect(
                                    borderRadius: tabletBoardRadius,
                                    child: engineGaugeBuilder!(context),
                                  )
                                : null,
                          ),
                        ),
                        if (!hasRoom && boardFooter != null)
                          SizedBox(
                            key: ValueKey(pov),
                            height: kAnalysisBoardHeaderOrFooterHeight,
                            width: layout.boardWidth,
                            child: boardFooter,
                          ),
                        const SizedBox(height: kHandGap),
                        Expanded(child: tabView),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );

    if (floatingBar) {
      return Stack(
        children: [
          Positioned.fill(
            child: BottomBarScrollEdgeEffect(
              enabled: true,
              barHeight: tabViewBottomInset,
              color: tabViewColor,
              child: content,
            ),
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: ThickBottomBarGlass(child: bottomBar!)),
        ],
      );
    }

    return Column(
      children: [
        Expanded(child: content),
        ?bottomBar,
      ],
    );
  }
}

class const _AnalysisTabView({
  /// The bottom `MediaQuery` padding of the tab views: the height of a bar floating over them.
  required final double bottomInset,
  required final List<AnalysisTab>? tabs,
  required final TabController? controller,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const iconSize = 18.0;

    return Column(
      children: [
        if (tabs != null && tabs!.length > 1)
          Container(
            decoration: BoxDecoration(color: ColorScheme.of(context).surface),
            child: TabBar(
              controller: controller,
              tabs: tabs!
                  .map(
                    (tab) => Tooltip(
                      message: tab.l10n(context.l10n),
                      child: Tab(
                        height: iconSize + 8.0,
                        icon: Icon(tab.icon, size: iconSize, semanticLabel: tab.l10n(context.l10n)),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        Expanded(
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: MediaQuery.paddingOf(context).copyWith(bottom: bottomInset)),
            child: TabBarView(controller: controller, children: children),
          ),
        ),
      ],
    );
  }
}
