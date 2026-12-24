import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:dynamic_system_colors/dynamic_system_colors.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/duration.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

const kInlineMovePadding = EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0);
const kIndexOpacity = 0.6;

/// Padding of the move tree
const kViewVerticalPadding = 10.0;
const kViewHorizontalPadding = 10.0;

const kCommentVerticalPadding = 8.0;

Color? _glyphTextColor(BuildContext context, Glyph glyph) {
  final colorScheme = ColorScheme.of(context);
  return switch (glyph) {
    .good => Colors.lightGreen.harmonizeWith(colorScheme.primary),
    .mistake => context.lichessColors.brag,
    .brilliant => Colors.teal.harmonizeWith(colorScheme.primary),
    .blunder => context.lichessColors.red,
    .interesting => context.lichessColors.purple,
    .dubious => context.lichessColors.cyan,
    _ => null,
  };
}

Color _annotationColor(Glyph glyph) => switch (glyph) {
  .good => Colors.lightGreen,
  .mistake => LichessColors.mistake,
  .brilliant => Colors.teal,
  .blunder => LichessColors.blunder,
  .interesting => Colors.purple,
  .dubious => LichessColors.inaccuracy,
  _ => Colors.grey,
};

String glyphsText(Iterable<Glyph> glyphs) => glyphs.map((glyph) => glyph.symbol).join();

/// The annotation shown on the board for the first of the [glyphs].
Annotation? makeAnnotation(Iterable<Glyph> glyphs) {
  final glyph = glyphs.firstOrNull;
  return glyph == null ? null : Annotation(symbol: glyph.symbol, color: _annotationColor(glyph));
}

// fast replay debounce delay, same as piece animation duration, to avoid piece
// animation jank at the end of the replay
const kFastReplayDebounceDelay = Duration(milliseconds: 150);

enum GameTreeDisplayMode() {
  /// Mainline moves are displayed in a table with two columns, where the first column are moves by sente and the second column are moves by gote.
  /// Sidelines are always displayed on a new line and indented.
  twoColumn,

  /// Mainline moves are displayed on a single line.
  /// Sidelines may be displayed inline with their parent mainline move if they are short and have no branching.
  ///Longer sidelines are displayed on a new line and indented.
  inlineNotation,
}

/// Displays a tree-like view of the moves of a game. Path changes are debounced to avoid rebuilding the whole tree on every move.
///
/// Every move has its number. For example, a game with variations is displayed as:
/// 1. P-76 2. P-34                       // [_MainLinePart]
/// |- 2. P-84                            // [_SideLinePart]
/// |- 2. P-54                            // [_SideLinePart]
/// 3. P-26 4. P-44 (4. P-84) 5. S-48     // [_MainLinePart], with inline sideline
/// Short sidelines without any branching are displayed inline with their parent line.
/// Longer sidelines are displayed on a new line and indented.
/// For [GameTreeDisplayMode.twoColumn], 1st level sidelines of the mainline are never displayed as inline (but nested sidelines may be).
/// The mainline is split into parts whenever a move has a non-inline sideline, this corresponds to the [_MainLinePart] widget.
/// Similarly, a [_SideLinePart] contains the moves sequence of a sideline where each node has only one child.
class const DebouncedGameTreeView({
  /// Root of the tree to display
  required final ViewNode root,

  /// Path to the currently selected move in the tree
  required final UsiPath currentPath,

  /// Path to the last live move in the tree if it is an ongoing game (usually correspondence).
  final UsiPath? livePath,

  /// Paths relative to [DebouncedGameTreeView.livePath] that are currently saved as premoves in an ongoing correspondence game.
  /// We highlight these in a different color
  final IList<UsiPath>? premovePaths,

  /// Callbacks for when the user interacts with the tree view, e.g. selecting a different move or collapsing variations
  final GameTreeNotifier? notifier,

  /// Whether to show a divider line above the first mainline part.
  final bool showTopDivider = true,

  /// Whether to show computer analysis informations.
  ///
  /// If `true`, the tree view will show computer analysis variations and evaluations.
  /// Only applied to lishogi game analysis.
  final bool shouldShowComputerAnalysis = true,

  /// Whether to show annotations like '!' and '??'.
  final bool shouldShowAnnotations = true,

  /// Whether to show comments associated with the moves.
  final bool shouldShowComments = true,

  /// Display mode of the tree view.
  ///
  /// Either [GameTreeDisplayMode.twoColumn] or [GameTreeDisplayMode.inlineNotation].
  final GameTreeDisplayMode displayMode = GameTreeDisplayMode.twoColumn,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<DebouncedGameTreeView> createState() => _DebouncedGameTreeViewState();
}

class _DebouncedGameTreeViewState() extends ConsumerState<DebouncedGameTreeView> {
  final currentMoveKey = GlobalKey();
  final _debounce = Debouncer(kFastReplayDebounceDelay);

  /// Path to the currently selected move in the tree. When widget.currentPath changes rapidly, we debounce the change to avoid rebuilding the whole tree on every played move.
  late UsiPath pathToCurrentMove;

  /// Path to the last live move in the tree if it is an ongoing game (usually correspondence).
  /// When widget.livePath changes rapidly, we debounce the change to avoid rebuilding the whole tree on every received move.
  late UsiPath? pathToLiveMove;

  @override
  void initState() {
    super.initState();
    pathToCurrentMove = widget.currentPath;
    pathToLiveMove = widget.livePath;

    // Scrollable.ensureVisible breaks animation when swiping between tabs (see https://github.com/lichess-org/mobile/issues/1232)
    // Explicitly use the Scrollable of our TreeView instead, so that it won't affect the TabController's state.
    //
    // The current move is centered, as when it changes (see [didUpdateWidget]): scrolling it only
    // into view would leave it at the bottom edge of the viewport, under the bars floating over
    // the moves.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (currentMoveKey.currentContext != null) {
        Scrollable.of(currentMoveKey.currentContext!).position.ensureVisible(
          currentMoveKey.currentContext!.findRenderObject()!,
          alignment: 0.5,
          alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        );
      }
    });
  }

  @override
  void dispose() {
    _debounce.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DebouncedGameTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentPath != widget.currentPath || oldWidget.livePath != widget.livePath) {
      // debouncing the current and live path changes to avoid rebuilding when using
      // the fast replay buttons or when receiving a lot of moves in a short time
      _debounce(() {
        setState(() {
          if (oldWidget.currentPath != widget.currentPath) {
            pathToCurrentMove = widget.currentPath;
          }
          if (oldWidget.livePath != widget.livePath) {
            pathToLiveMove = widget.livePath;
          }
        });
        if (oldWidget.currentPath != widget.currentPath) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (currentMoveKey.currentContext != null) {
              Scrollable.ensureVisible(
                currentMoveKey.currentContext!,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeIn,
                alignment: 0.5,
                alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
              );
            }
          });
        }
      });
    }
  }

  // This is the most expensive part of the tree view because of the tree
  // that may be very large.
  // Great care must be taken to avoid unnecessary rebuilds.
  // This should actually rebuild only when the current path changes or a new node
  // is added.
  // Debouncing the current path change is necessary to avoid rebuilding when
  // using the fast replay buttons.
  @override
  Widget build(BuildContext context) {
    return _GameTreeView(
      root: widget.root,
      params: (
        shouldShowComputerAnalysis: widget.shouldShowComputerAnalysis,
        shouldShowAnnotations: widget.shouldShowAnnotations,
        shouldShowComments: widget.shouldShowComments,
        currentMoveKey: currentMoveKey,
        pathToCurrentMove: pathToCurrentMove,
        pathToLiveMove: pathToLiveMove,
        premovePaths: widget.premovePaths,
        showTopDivider: widget.showTopDivider,
        displayMode: widget.displayMode,
        notation: ref.watch(moveNotationProvider),
        notifier: widget.notifier,
      ),
    );
  }
}

/// A group of parameters that are passed through various parts of the tree view
/// and ultimately evaluated in the [InlineMove] widget.
///
/// Grouped in this record to improve readability.
typedef _GameTreeViewParams = ({
  /// Path to the currently selected move in the tree.
  UsiPath pathToCurrentMove,

  /// Path to the last live move in the tree if it is an ongoing game (usually correspondence).
  UsiPath? pathToLiveMove,

  /// Paths relative to [_GameTreeViewParams.pathToLiveMove] that are currently saved as premoves in an ongoing correspondence game.
  IList<UsiPath>? premovePaths,

  /// Whether to show a divider line above the first mainline part.
  bool showTopDivider,

  /// Whether to show analysis variations.
  bool shouldShowComputerAnalysis,

  /// Whether to show annotations like '!' and '??'.
  bool shouldShowAnnotations,

  /// Whether to show comments associated with the moves.
  bool shouldShowComments,

  /// How the moves in the tree should be displayed.
  GameTreeDisplayMode displayMode,

  /// How the moves of the comments are written.
  MoveNotation notation,

  /// Key that will we assigned to the widget corresponding to [pathToCurrentMove].
  /// Can be used e.g. to ensure that the current move is visible on the screen.
  GlobalKey currentMoveKey,

  /// Callbacks for when the user interacts with the tree view, e.g. selecting a different move.
  GameTreeNotifier? notifier,
});

/// Filter node children when computer analysis is disabled
IList<ViewBranch> _filteredChildren(ViewNode node, bool shouldShowComputerAnalysis) {
  return node.children.where((c) => shouldShowComputerAnalysis || !c.isComputerVariation).toIList();
}

/// Whether to display the sideline inline.
///
/// Sidelines are usually rendered on a new line and indented.
/// However sidelines are rendered inline (in parantheses) if the side line has no branching and is less than 6 moves deep.
bool _displaySideLineAsInline(ViewBranch node, [int depth = 0]) {
  if (depth == 6) return false;
  if (node.children.isEmpty) return true;
  if (node.children.length > 1) return false;
  return _displaySideLineAsInline(node.children.first, depth + 1);
}

/// Returns whether this node has a sideline that should not be displayed inline.
bool _hasNonInlineSideLine(ViewNode node, _GameTreeViewParams params, {required bool isMainline}) {
  final children = _filteredChildren(node, params.shouldShowComputerAnalysis);
  return isMainline && params.displayMode == GameTreeDisplayMode.twoColumn
      ? children.length >= 2 ||
            (params.shouldShowComputerAnalysis &&
                params.shouldShowComments &&
                children.firstOrNull?.hasTextComment == true)
      : children.length > 2 || (children.length == 2 && !_displaySideLineAsInline(children[1]));
}

/// Splits the mainline into parts, where each part is a sequence of moves that are displayed on the same line.
///
/// A part ends when a mainline node has a sideline that should not be displayed inline.
Iterable<List<ViewNode>> _mainlineParts(ViewNode root, _GameTreeViewParams params) =>
    [root, ...root.mainline]
        .splitAfter((n) => _hasNonInlineSideLine(n, params, isMainline: true))
        .takeWhile((nodes) => nodes.firstOrNull?.children.isNotEmpty == true);

class const _GameTreeView({
  /// Root of the tree
  required final ViewNode root,
  required final _GameTreeViewParams params,
}) extends StatefulWidget {
  @override
  State<_GameTreeView> createState() => _GameTreeViewState();
}

/// A record that holds the rendered parts of a subtree.
typedef _CachedRenderedSubtree = ({
  /// The mainline part of the subtree.
  _MainLinePart mainLinePart,

  /// The sidelines part of the subtree.
  ///
  /// This is nullable since the very last mainline part might not have any sidelines.
  _IndentedSideLines? sidelines,

  /// Whether the subtree contains the current move.
  bool containsCurrentMove,
});

class _GameTreeViewState() extends State<_GameTreeView> {
  /// Caches the result of [_mainlineParts], it only needs to be recalculated when the root changes,
  /// but not when `params.pathToCurrentMove` changes.
  Iterable<List<ViewNode>> mainlineParts = [];

  /// Cache of the top-level subtrees obtained from the last `build()` method.
  ///
  /// Building the whole tree is expensive, so we cache the subtrees that did not change when the current move changes.
  /// The framework will skip the `build()` of each subtree since the widget reference is the same.
  List<_CachedRenderedSubtree> subtrees = [];

  UsiPath _mainlinePartOfCurrentPath() {
    var path = UsiPath.empty;
    for (final node in widget.root.mainline) {
      if (!widget.params.pathToCurrentMove.contains(path + node.id)) {
        break;
      }
      path = path + node.id;
    }
    return path;
  }

  List<_CachedRenderedSubtree> _buildChangedSubtrees({required bool fullRebuild}) {
    // Depends only on the root and the current path, so it must not be recomputed per part:
    // each call walks the whole mainline and allocates a few strings per node.
    final mainlinePartOfCurrentPath = _mainlinePartOfCurrentPath();
    final currentMoveIsOnMainline = mainlinePartOfCurrentPath == widget.params.pathToCurrentMove;

    var path = UsiPath.empty;
    return mainlineParts
        .mapIndexed((i, mainlineNodes) {
          final mainlineInitialPath = path;

          final sidelineInitialPath = UsiPath.join(
            path,
            UsiPath.fromIds(
              mainlineNodes.take(mainlineNodes.length - 1).map((n) => n.children.first.id),
            ),
          );

          path = sidelineInitialPath;
          if (mainlineNodes.last.children.isNotEmpty) {
            path = path + mainlineNodes.last.children.first.id;
          }

          final containsCurrentMove = currentMoveIsOnMainline
              ? mainlinePartOfCurrentPath.size > mainlineInitialPath.size &&
                    mainlinePartOfCurrentPath.size <= path.size
              : mainlinePartOfCurrentPath.size >= mainlineInitialPath.size &&
                    mainlinePartOfCurrentPath.size < path.size;

          if (fullRebuild || subtrees[i].containsCurrentMove || containsCurrentMove) {
            // Skip the first node which is the continuation of the mainline
            final filteredSidelineNodes = _filteredChildren(
              mainlineNodes.last,
              widget.params.shouldShowComputerAnalysis,
            ).skip(1);
            return (
              mainLinePart: _MainLinePart(
                params: widget.params,
                initialPath: mainlineInitialPath,
                nodes: mainlineNodes,
              ),
              sidelines: filteredSidelineNodes.isNotEmpty
                  ? _IndentedSideLines(
                      filteredSidelineNodes,
                      parent: mainlineNodes.last,
                      params: widget.params,
                      initialPath: sidelineInitialPath,
                      nesting: 1,
                    )
                  : null,
              containsCurrentMove: containsCurrentMove,
            );
          } else {
            // Avoid expensive rebuilds ([State.build]) of the entire tree by caching parts of the tree that did not change across a path change
            return subtrees[i];
          }
        })
        .toList(growable: false);
  }

  void _updateLines({required bool fullRebuild}) {
    setState(() {
      if (fullRebuild) {
        mainlineParts = _mainlineParts(widget.root, widget.params);
      }

      subtrees = _buildChangedSubtrees(fullRebuild: fullRebuild);
    });
  }

  @override
  void initState() {
    super.initState();
    _updateLines(fullRebuild: true);
  }

  @override
  void didUpdateWidget(covariant _GameTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateLines(
      fullRebuild:
          oldWidget.root != widget.root ||
          oldWidget.params.premovePaths != widget.params.premovePaths ||
          oldWidget.params.shouldShowComputerAnalysis != widget.params.shouldShowComputerAnalysis ||
          oldWidget.params.shouldShowComments != widget.params.shouldShowComments ||
          oldWidget.params.shouldShowAnnotations != widget.params.shouldShowAnnotations ||
          oldWidget.params.displayMode != widget.params.displayMode ||
          oldWidget.params.notation != widget.params.notation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final root = widget.root;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // trick to make auto-scroll work when returning to the root position
        if (widget.params.pathToCurrentMove.isEmpty)
          SizedBox.shrink(key: widget.params.currentMoveKey),

        if (widget.params.shouldShowComments && root.hasTextComment)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: kCommentVerticalPadding,
              horizontal: kViewHorizontalPadding,
            ),
            child: Text.rich(
              TextSpan(children: _comments(root, widget.params, textStyle: _baseTextStyle)),
            ),
          ),
        ...subtrees
            .map((part) => [part.mainLinePart, if (part.sidelines != null) part.sidelines!])
            .flattened,
      ],
    );
  }
}

List<InlineSpan> _buildInlineSideLine({
  required ViewBranch firstNode,
  required ViewNode parent,
  required UsiPath initialPath,
  required TextStyle textStyle,
  required bool followsComment,
  required _GameTreeViewParams params,
}) {
  final inlineTextStyle = textStyle.copyWith(
    fontSize: textStyle.fontSize != null ? textStyle.fontSize! - 2.0 : null,
  );

  final sidelineNodes = [firstNode, ...firstNode.mainline];

  var path = initialPath;
  return [
    if (followsComment) const WidgetSpan(child: SizedBox(width: 4.0)),
    ...sidelineNodes.mapIndexedAndLast((i, node, last) {
      final pathToNode = path;
      path = path + node.id;

      return [
        if (i == 0) ...[
          if (followsComment) const WidgetSpan(child: SizedBox(width: 4.0)),
          TextSpan(text: '(', style: inlineTextStyle),
        ],
        ..._moveWithComment(
          node,
          parent: i == 0 ? parent : sidelineNodes[i - 1],
          lineInfo: (
            type: _LineType.inlineSideline,
            startLine: i == 0 || (params.shouldShowComments && sidelineNodes[i - 1].hasTextComment),
            pathToLine: initialPath,
          ),
          pathToNode: pathToNode,
          textStyle: inlineTextStyle,
          params: params,
        ),
        if (last) TextSpan(text: ')', style: inlineTextStyle),
      ];
    }).flattened,
    const WidgetSpan(child: SizedBox(width: 4.0)),
  ];
}

const _baseTextStyle = TextStyle(fontSize: 16.0, height: 1.5);

/// The different types of lines (move sequences) that are displayed in the tree view.
enum _LineType() {
  /// (A part of) the game's main line.
  mainline,

  /// A sideline branching off the main line or a parent sideline.
  ///
  /// Each sideline is rendered on a new line and indented.
  sideline,

  /// A short sideline without any branching, displayed in parantheses inline with it's parent line.
  inlineSideline,
}

/// Metadata about a move's role in the tree view.
typedef _LineInfo = ({_LineType type, bool startLine, UsiPath pathToLine});

List<InlineSpan> _moveWithComment(
  ViewBranch branch, {
  required ViewNode parent,
  required TextStyle textStyle,
  required _LineInfo lineInfo,
  required UsiPath pathToNode,
  required _GameTreeViewParams params,

  /// Optional [GlobalKey] that will be assigned to the [InlineMove] widget.
  ///
  /// It should only be set if it is the first move of a sideline.
  /// We use this to track the position of the first move widget. See [_SideLinePart.firstMoveKey].
  GlobalKey? firstMoveKey,
}) {
  return [
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: InlineMove(
        key: firstMoveKey,
        branch: branch,
        parent: parent,
        lineInfo: lineInfo,
        path: pathToNode + branch.id,
        textStyle: textStyle,
        params: params,
      ),
    ),
    if (params.shouldShowComments && branch.hasTextComment)
      ..._comments(branch, params, parent: parent, textStyle: textStyle),
  ];
}

/// A widget that renders part of a sideline, where each move is displayed on the same line without branching.
///
/// Each node in the sideline has only one child (or two children where the second child is rendered as an inline sideline).
// The assert below isn't constant-evaluable, so this can't be const.
// ignore: prefer_const_constructors_in_immutables
class _SideLinePart(
  final List<ViewBranch> nodes, {

  /// The node from which the line starts.
  required final ViewNode parent,
  required final UsiPath initialPath,

  /// The key that will be assigned to the first move in this sideline.
  ///
  /// This is needed so that the indent guidelines can be drawn correctly.
  required final GlobalKey firstMoveKey,
  required final _GameTreeViewParams params,
}) extends ConsumerWidget {
  this : assert(nodes.isNotEmpty);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = _baseTextStyle.copyWith(
      color: _textColor(context, 0.6),
      fontSize: _baseTextStyle.fontSize! - 1.0,
    );

    var path = initialPath + nodes.first.id;
    final moves = [
      ..._moveWithComment(
        nodes.first,
        parent: parent,
        lineInfo: (type: _LineType.sideline, startLine: true, pathToLine: initialPath),
        firstMoveKey: firstMoveKey,
        pathToNode: initialPath,
        textStyle: textStyle,
        params: params,
      ),
      ...nodes.take(nodes.length - 1).map((node) {
        final moves = [
          ..._moveWithComment(
            node.children.first,
            parent: node,
            lineInfo: (
              type: _LineType.sideline,
              startLine: params.shouldShowComments && node.hasTextComment,
              pathToLine: initialPath,
            ),
            pathToNode: path,
            textStyle: textStyle,
            params: params,
          ),
          if (node.children.length == 2 && _displaySideLineAsInline(node.children[1]))
            ..._buildInlineSideLine(
              followsComment: node.children.first.hasTextComment,
              firstNode: node.children[1],
              parent: node,
              initialPath: path,
              textStyle: textStyle,
              params: params,
            ),
        ];
        path = path + node.children.first.id;
        return moves;
      }).flattened,
    ];

    return Padding(
      padding: params.displayMode == GameTreeDisplayMode.twoColumn
          ? const EdgeInsets.symmetric(vertical: kCommentVerticalPadding)
          : EdgeInsets.zero,
      child: Text.rich(TextSpan(children: moves)),
    );
  }
}

/// A widget that renders part of the mainline if the display mode is [GameTreeDisplayMode.twoColumn].
///
/// The mainline part is split into two columns, where the first column are moves by sente and the second column are moves by gote.
///
/// For example:
/// 1. P-76    2. P-34      -> mainline part
/// 3. P-26    ...          -> mainline part (continuation)
/// |- 3. P-66              -> sideline part
/// |- 3. S-48              -> sideline part
/// ...        4. P-44      -> mainline part
class const _TwoColumnMainlinePart({
  required final UsiPath initialPath,
  required final _GameTreeViewParams params,
  required final List<ViewNode> nodes,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dividerColor = theme.dividerColor;
    final textStyle = _baseTextStyle.copyWith(color: _textColor(context, 0.9));

    final threeDots = Container(padding: kInlineMovePadding, child: const Text('...'));

    final firstMoveIsGote = nodes.first.position.turn == Side.gote;

    final filteredNodes = nodes.takeWhile(
      (node) => _filteredChildren(node, params.shouldShowComputerAnalysis).isNotEmpty,
    );

    var path = initialPath;
    final moves = [
      if (firstMoveIsGote) threeDots,
      ...filteredNodes.mapIndexed((i, node) {
        final mainlineNode = _filteredChildren(node, params.shouldShowComputerAnalysis).first;
        final move = InlineMove(
          branch: mainlineNode,
          parent: node,
          textStyle: textStyle,
          lineInfo: (
            type: _LineType.mainline,
            startLine: i == 0 || (params.shouldShowComments && (node as ViewBranch).hasTextComment),
            pathToLine: initialPath,
          ),
          path: path + mainlineNode.id,
          params: params,
          alignIndex: true,
          canShowEval: true,
        );
        path = path + mainlineNode.id;
        return move as Widget;
      }),
      if (firstMoveIsGote == filteredNodes.length.isEven) threeDots,
    ];

    final lastBranch = _filteredChildren(nodes.last, params.shouldShowComputerAnalysis).firstOrNull;

    final isFirstPart = initialPath.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(4, 4, kViewHorizontalPadding, 4),
          decoration: BoxDecoration(
            border: Border(
              top: isFirstPart && !params.showTopDivider
                  ? BorderSide.none
                  : BorderSide(color: dividerColor),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in moves.slices(2))
                Row(children: [for (final move in line) Expanded(child: move)]),
            ],
          ),
        ),
        if (params.shouldShowComments && lastBranch?.hasTextComment == true)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: kViewHorizontalPadding),
            child: Text.rich(
              TextSpan(
                children: _comments(lastBranch!, params, parent: nodes.last, textStyle: textStyle),
              ),
            ),
          ),
      ],
    );
  }
}

/// A widget that renders part of the mainline if the display mode is [GameTreeDisplayMode.inlineNotation].
///
/// A part of the mainline is rendered on a single line. See [_mainlineParts].
///
/// For example:
/// 1. P-76 2. P-34                   <-- mainline part
/// |- 2. P-84                        <-- sideline part
/// |- 2. P-54                        <-- sideline part
/// 3. P-26 4. P-44 (4. P-84) 5. S-48 <-- mainline part
class const _InlineNotationMainlinePart({
  required final UsiPath initialPath,
  required final _GameTreeViewParams params,
  required final List<ViewNode> nodes,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = _baseTextStyle.copyWith(color: _textColor(context, 0.9));

    var path = initialPath;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: kViewVerticalPadding,
        horizontal: kViewHorizontalPadding,
      ),
      child: Text.rich(
        TextSpan(
          children: nodes
              .takeWhile(
                (node) => _filteredChildren(node, params.shouldShowComputerAnalysis).isNotEmpty,
              )
              .mapIndexed((i, node) {
                final children = _filteredChildren(node, params.shouldShowComputerAnalysis);
                final mainlineNode = children.first;
                final moves = [
                  _moveWithComment(
                    mainlineNode,
                    parent: node,
                    lineInfo: (
                      type: _LineType.mainline,
                      startLine:
                          i == 0 ||
                          (params.shouldShowComments && (node as ViewBranch).hasTextComment),
                      pathToLine: initialPath,
                    ),
                    pathToNode: path,
                    textStyle: textStyle,
                    params: params,
                  ),
                  if (children.length == 2 && _displaySideLineAsInline(children[1])) ...[
                    _buildInlineSideLine(
                      followsComment: mainlineNode.hasTextComment,
                      firstNode: children[1],
                      parent: node,
                      initialPath: path,
                      textStyle: textStyle,
                      params: params,
                    ),
                  ],
                ];
                path = path + mainlineNode.id;
                return moves.flattened;
              })
              .flattened
              .toList(growable: false),
        ),
      ),
    );
  }
}

class const _MainLinePart({
  required final UsiPath initialPath,
  required final _GameTreeViewParams params,
  required final List<ViewNode> nodes,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (params.displayMode) {
      GameTreeDisplayMode.twoColumn => _TwoColumnMainlinePart(
        initialPath: initialPath,
        params: params,
        nodes: nodes,
      ),
      GameTreeDisplayMode.inlineNotation => _InlineNotationMainlinePart(
        initialPath: initialPath,
        params: params,
        nodes: nodes,
      ),
    };
  }
}

/// A widget that renders a sideline.
///
/// The moves are rendered on the same line (see [_SideLinePart]) until further
/// branching is encountered, at which point the children sidelines are rendered
/// on new lines and indented (see [_IndentedSideLines]).
class const _SideLine({
  required final ViewBranch firstNode,
  required final ViewNode parent,
  required final GlobalKey firstMoveKey,
  required final UsiPath initialPath,
  required final _GameTreeViewParams params,
  required final int nesting,
}) extends StatelessWidget {
  List<ViewBranch> _getSidelinePartNodes() {
    final sidelineNodes = [firstNode];
    while (sidelineNodes.last.children.isNotEmpty &&
        !_hasNonInlineSideLine(sidelineNodes.last, params, isMainline: false)) {
      sidelineNodes.add(sidelineNodes.last.children.first);
    }
    return sidelineNodes.toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final sidelinePartNodes = _getSidelinePartNodes();

    final lastNodeChildren = sidelinePartNodes.last.children;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SideLinePart(
          sidelinePartNodes,
          parent: parent,
          firstMoveKey: firstMoveKey,
          initialPath: initialPath,
          params: params,
        ),
        if (lastNodeChildren.isNotEmpty)
          _IndentedSideLines(
            lastNodeChildren,
            parent: sidelinePartNodes.last,
            initialPath: UsiPath.join(
              initialPath,
              UsiPath.fromIds(sidelinePartNodes.map((node) => node.id)),
            ),
            params: params,
            nesting: nesting + 1,
          ),
      ],
    );
  }
}

class const _IndentPainter({
  required final List<Offset> sideLineStartPositions,
  required final Color color,
  required final double padding,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (sideLineStartPositions.isNotEmpty) {
      final paint = Paint()
        ..strokeWidth = 1.5
        ..color = color
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final origin = Offset(-padding, 0);

      final path = Path()..moveTo(origin.dx, origin.dy);
      path.lineTo(origin.dx, sideLineStartPositions.last.dy);
      for (final position in sideLineStartPositions) {
        path.moveTo(origin.dx, position.dy);
        path.lineTo(origin.dx + padding / 2, position.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_IndentPainter oldDelegate) {
    return oldDelegate.sideLineStartPositions != sideLineStartPositions ||
        oldDelegate.color != color;
  }
}

/// A widget that displays indented sidelines.
///
/// Will show one ore more sidelines indented on their own line and add indent
/// guides.
/// If there are hidden lines, a "+" button is displayed to expand them.
class const _IndentedSideLines(
  final Iterable<ViewBranch> sideLines, {
  required final ViewNode parent,
  required final UsiPath initialPath,
  required final _GameTreeViewParams params,
  required final int nesting,
}) extends StatefulWidget {
  @override
  State<_IndentedSideLines> createState() => _IndentedSideLinesState();
}

class _IndentedSideLinesState() extends State<_IndentedSideLines> {
  /// Keys for the first move of each sideline.
  ///
  /// Used to calculate the position of the indent guidelines. The keys are
  /// assigned to the first move of each sideline. The position of the keys is
  /// used to calculate the position of the indent guidelines. A [GlobalKey] is
  /// necessary because the exact position of the first move is not known until the
  /// widget is rendered, as the vertical space can vary depending on the length of
  /// the line, and if the line is wrapped.
  late List<GlobalKey> _sideLinesStartKeys;

  /// The position of the first move of each sideline computed relative to the column and derived from the [GlobalKey] found in [_sideLinesStartKeys].
  List<Offset> _sideLineStartPositions = [];

  /// The [GlobalKey] for the column that contains the side lines.
  final GlobalKey _columnKey = GlobalKey();

  /// Redraws the indents on demand.
  ///
  /// Will re-generate the [GlobalKey]s for the first move of each sideline and
  /// calculate the position of the indents in a post-frame callback.
  void _redrawIndents() {
    _sideLinesStartKeys = List.generate(
      _expandedSidelines.length + (_hasCollapsedLines ? 1 : 0),
      (_) => GlobalKey(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? columnBox = _columnKey.currentContext?.findRenderObject() as RenderBox?;
      final Offset rowOffset = columnBox?.localToGlobal(Offset.zero) ?? Offset.zero;

      final positions = _sideLinesStartKeys
          .map((key) {
            final context = key.currentContext;
            final renderBox = context?.findRenderObject() as RenderBox?;
            final height = renderBox?.size.height ?? 0;
            final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;
            return Offset(offset.dx, offset.dy + height / 2) - rowOffset;
          })
          .toList(growable: false);

      if (mounted) {
        setState(() {
          _sideLineStartPositions = positions;
        });
      }
    });
  }

  bool get _hasCollapsedLines => widget.sideLines.any((node) => node.isCollapsed);

  Iterable<ViewBranch> get _expandedSidelines =>
      widget.sideLines.whereNot((node) => node.isCollapsed);

  @override
  void initState() {
    super.initState();
    _redrawIndents();
  }

  @override
  void didUpdateWidget(covariant _IndentedSideLines oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sideLines != widget.sideLines) {
      _redrawIndents();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sideLineWidgets = _expandedSidelines
        .mapIndexed(
          (i, firstSidelineNode) => _SideLine(
            firstNode: firstSidelineNode,
            parent: widget.parent,
            firstMoveKey: _sideLinesStartKeys[i],
            initialPath: widget.initialPath,
            params: widget.params,
            nesting: widget.nesting,
          ),
        )
        .toList(growable: false);

    final padding = widget.nesting < 6 ? 12.0 : 0.0;

    return Padding(
      padding: EdgeInsets.only(
        left: padding + kViewHorizontalPadding,
        right: widget.nesting == 1 ? kViewHorizontalPadding : 0,
      ),
      child: CustomPaint(
        painter: _IndentPainter(
          sideLineStartPositions: _sideLineStartPositions,
          color: _textColor(context, 0.3)!,
          padding: padding,
        ),
        child: Column(
          key: _columnKey,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...sideLineWidgets,
            if (_hasCollapsedLines)
              TapRipple(
                borderRadius: const BorderRadius.all(Radius.circular(4.0)),
                onTap: widget.params.notifier != null
                    ? () {
                        widget.params.notifier?.expandVariations(widget.initialPath);
                      }
                    : null,
                child: Icon(
                  Icons.add_box,
                  color: _textColor(context, 0.6),
                  key: _sideLinesStartKeys.last,
                  size: _baseTextStyle.fontSize! + 5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Color? _textColor(BuildContext context, double opacity, {Glyph? glyph}) {
  final defaultColor = TextTheme.of(context).bodyLarge?.color?.withValues(alpha: opacity);

  return glyph != null ? _glyphTextColor(context, glyph) ?? defaultColor : defaultColor;
}

/// A widget that displays a single move in the tree view.
///
/// The move is preceded by its number, and can be followed by a glyph.
/// The move is displayed as a clickable button that will jump to the move when pressed.
/// The move is highlighted if it is the current move.
/// A long press on the move will display a context menu with options to promote the move to the main line, collapse variations, etc.
class const InlineMove({
  required final ViewBranch branch,

  /// The node before the move.
  required final ViewNode parent,
  required final UsiPath path,
  required final TextStyle textStyle,
  required final _LineInfo lineInfo,
  required final _GameTreeViewParams params,

  /// Whether the number has a fixed width, so that the moves of a column are aligned.
  final bool alignIndex = false,

  /// Whether to show the computer evaluation of the move.
  ///
  /// Default is `false` because we don't want to show the eval in the sidelines and in the mainline
  /// if the [GameTreeDisplayMode] is [GameTreeDisplayMode.inlineNotation].
  /// It is set to `true` in the mainline part of [GameTreeDisplayMode.twoColumn] view.
  final bool canShowEval = false,
  super.key,
}) extends ConsumerWidget {
  static const borderRadius = BorderRadius.all(Radius.circular(4.0));

  bool get isCurrentMove => params.pathToCurrentMove == path;

  bool get isLiveMove => params.pathToLiveMove == path;

  BoxDecoration? _boxDecoration(BuildContext context, bool isCurrentMove, bool isLiveMove) {
    return (isCurrentMove || isLiveMove)
        ? BoxDecoration(
            color: isCurrentMove ? Theme.of(context).focusColor : null,
            shape: BoxShape.rectangle,
            borderRadius: borderRadius,
            border: isLiveMove ? Border.all(width: 2, color: Colors.orange) : null,
          )
        : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notation = ref.watch(moveNotationProvider);
    final moveTextStyle = textStyle.copyWith(
      fontWeight: lineInfo.type == _LineType.inlineSideline ? FontWeight.normal : FontWeight.w600,
      fontStyle: branch.isUserAdded ? FontStyle.italic : FontStyle.normal,
    );

    final indexTextStyle = textStyle.copyWith(
      color: _textColor(context, kIndexOpacity),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final index = '${parent.position.moveNumber}.';

    final glyphs = params.shouldShowAnnotations ? branch.glyphs : const IList<Glyph>.empty();
    final moveWithGlyphs =
        moveText(notation, parent.position, branch.playedMove.move) + glyphsText(glyphs);

    final eval = params.shouldShowComputerAnalysis && canShowEval
        ? branch.eval ?? branch.serverEval
        : null;

    final isPremove =
        params.pathToLiveMove != null &&
        path != params.pathToLiveMove &&
        path.contains(params.pathToLiveMove!) &&
        params.premovePaths?.any((p) => p.contains(path.stripPrefix(params.pathToLiveMove!))) ==
            true;

    return InkWell(
      key: isCurrentMove ? params.currentMoveKey : null,
      borderRadius: borderRadius,
      onTap: params.notifier != null ? () => params.notifier?.userJump(path) : null,
      onLongPress: params.notifier != null
          ? () {
              showAdaptiveBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (context) => _MoveContextMenu(
                  notifier: params.notifier,
                  title: '$index $moveWithGlyphs',
                  path: path,
                  branch: branch,
                  parent: parent,
                  lineInfo: lineInfo,
                ),
              );
            }
          : null,
      child: Container(
        padding: kInlineMovePadding,
        decoration: _boxDecoration(context, isCurrentMove, isLiveMove),
        child: Row(
          mainAxisSize: eval != null ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (alignIndex)
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: MediaQuery.textScalerOf(context).scale(34.0)),
                child: Text(index, style: indexTextStyle),
              ),
            Text.rich(
              TextSpan(
                children: [
                  if (!alignIndex) TextSpan(text: '$index ', style: indexTextStyle),
                  TextSpan(
                    text: moveWithGlyphs,
                    style: moveTextStyle.copyWith(
                      color: isPremove
                          // TODO Possibly choose a more suitable color
                          ? LichessColors.brag
                          : _textColor(context, isCurrentMove ? 1 : 0.9, glyph: glyphs.firstOrNull),
                    ),
                  ),
                ],
              ),
            ),
            if (eval != null) ...[
              const Spacer(),
              Text(
                eval.evalString,
                style: moveTextStyle.copyWith(
                  fontSize: moveTextStyle.fontSize != null ? moveTextStyle.fontSize! - 3.0 : null,
                  color: _textColor(context, 0.4),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class const _MoveContextMenu({
  required final String title,
  required final UsiPath path,
  required final ViewBranch branch,
  required final ViewNode parent,
  required final _LineInfo lineInfo,
  required final GameTreeNotifier? notifier,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BottomSheetScrollableContainer(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextTheme.of(context).titleLarge),
              if (branch.clock != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.punch_clock),
                    const SizedBox(width: 4.0),
                    Text(
                      branch.clock!.toHoursMinutesSeconds(
                        showTenths: branch.clock! < const Duration(minutes: 1),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (branch.hasTextComment)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: kCommentVerticalPadding,
            ),
            child: Text(
              branch.textComments
                  .map((c) => _commentText(c, ref.watch(moveNotationProvider), branch, parent))
                  .join(' '),
            ),
          ),
        const PlatformDivider(indent: 0),
        if (lineInfo.type != _LineType.mainline) ...[
          BottomSheetContextMenuAction(
            icon: Icons.subtitles_off,
            child: Text(context.l10n.mobileCollapseVariations),
            onPressed: () => notifier?.collapseVariations(lineInfo.pathToLine),
          ),
          BottomSheetContextMenuAction(
            icon: Icons.expand_less,
            child: Text(context.l10n.promoteVariation),
            onPressed: () => notifier?.promoteVariation(path, false),
          ),
          BottomSheetContextMenuAction(
            icon: Icons.check,
            child: Text(context.l10n.makeMainLine),
            onPressed: () => notifier?.promoteVariation(path, true),
          ),
        ],
        BottomSheetContextMenuAction(
          icon: Icons.copy,
          child: Text(
            lineInfo.type == _LineType.mainline
                ? context.l10n.mobileCopyMainLine
                : context.l10n.mobileCopyVariation,
          ),
          onPressed: () async {
            final line = notifier?.makeUsiLine(path);
            if (line == null) return;
            // The bottom sheet can be disposed before the clipboard write completes.
            final snackBar = SnackBarPresenter.of(context);
            final copiedMessage = context.l10n.mobileMovesCopied;
            await Clipboard.setData(ClipboardData(text: line));
            if (!snackBar.mounted) return;
            snackBar.show(copiedMessage);
          },
        ),
        BottomSheetContextMenuAction(
          icon: Icons.delete,
          child: Text(context.l10n.deleteFromHere),
          onPressed: () => notifier?.deleteFromHere(path),
        ),
      ],
    );
  }
}

/// The text of a comment on [node], with its moves in the preferred notation.
String _commentText(
  NodeComment comment,
  MoveNotation notation,
  ViewNode node, [
  ViewNode? parent,
]) => replaceUsiInText(
  notation,
  replaceAdviceInText(comment.text),
  position: node.position,
  parent: parent?.position,
);

List<InlineSpan> _comments(
  ViewNode node,
  _GameTreeViewParams params, {
  required TextStyle textStyle,
  ViewNode? parent,
}) => [
  for (final comment in node.textComments)
    TextSpan(
      text: _commentText(comment, params.notation, node, parent),
      style: textStyle.copyWith(fontSize: textStyle.fontSize! - 2.0),
    ),
];
