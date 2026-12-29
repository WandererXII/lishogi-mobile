import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:logging/logging.dart';

part 'node.freezed.dart';

final _logger = Logger('Node');

/// A node in a game tree.
///
/// The tree is implemented with a linked list of nodes, using mutable [List] of
/// children.
///
/// It should not be directly used in a riverpod state, because it is mutable.
/// It can be converted into an immutable [ViewNode], using the [view] getter.
abstract class Node({
  required final Position position,

  /// The local evaluation of the position.
  var ClientEval? eval,

  /// The evaluation of the position by the computer analysis of the server.
  var ExternalEval? serverEval,

  /// The comments, glyphs and shapes of the position.
  var NodeAnnotations annotations = .empty,

  /// The time left to the side that played the move, or that both sides start with at the root.
  var Duration? clock,
}) {
  final List<Branch> children = [];

  /// Immutable view of this node.
  ///
  /// Use sparingly, it is relatively expensive to compute.
  ViewNode get view;

  /// Adds a child to this node, ensuring its [id] is unique among siblings.
  void addChild(Branch node) {
    if (children.any((c) => c.id == node.id)) {
      final baseId = node.id.basePair;
      final count = children.where((c) => c.id.basePair == baseId).length;
      node.id = UsiCharPair.disambiguated(baseId, count);
    }
    children.add(node);
  }

  /// Prepends a child to this node, ensuring its [id] is unique among siblings.
  void prependChild(Branch node) {
    final baseId = node.id.basePair;
    final matching = children.where((c) => c.id.basePair == baseId).toList();
    if (matching.isNotEmpty) {
      node.id = baseId;
      for (int i = 0; i < matching.length; i++) {
        matching[i].id = UsiCharPair.disambiguated(baseId, i + 1);
      }
    }
    children.insert(0, node);
  }

  /// Finds the child node with that id.
  Branch? childById(UsiCharPair id) {
    return children.firstWhereOrNull((node) => node.id == id);
  }

  /// An iterable of all nodes on the mainline.
  Iterable<Branch> get mainline sync* {
    Node current = this;
    while (current.children.isNotEmpty) {
      final child = current.children.first;
      yield child;
      current = child;
    }
  }

  bool isOnMainline(UsiPath path) {
    if (path.isEmpty) return true;
    final pathId = path.head;
    final child = children.firstOrNull;
    if (child != null && child.id == pathId) {
      return child.isOnMainline(path.tail);
    } else {
      return false;
    }
  }

  /// Selects all nodes on that path.
  Iterable<Node> nodesOn(UsiPath path) sync* {
    UsiPath currentPath = path;

    Branch? pickChild(Node node) {
      final id = currentPath.head;
      if (id == null) {
        return null;
      }
      return node.childById(id);
    }

    Node current = this;
    Node? child;

    yield current;

    while ((child = pickChild(current)) != null) {
      yield child!;
      current = child;
      currentPath = currentPath.tail;
    }
  }

  /// Selects all branches on that path.
  Iterable<Branch> branchesOn(UsiPath path) sync* {
    UsiPath currentPath = path;

    Branch? pickChild(Node node) {
      final id = currentPath.head;
      if (id == null) {
        return null;
      }
      return node.childById(id);
    }

    Node current = this;
    Branch? child;

    while ((child = pickChild(current)) != null) {
      yield child!;
      current = child;
      currentPath = currentPath.tail;
    }
  }

  /// Gets the path of the mainline.
  UsiPath get mainlinePath => UsiPath.fromNodeList(mainline);

  /// Updates the node at the given path.
  ///
  /// Returns the updated node, or null if the node was not found.
  Node? updateAt(UsiPath path, void Function(Node node) update) {
    final node = nodeAtOrNull(path);
    if (node != null) {
      update(node);
      return node;
    }
    return null;
  }

  /// Recursively applies [update] to all nodes of the tree.
  void updateAll(void Function(Node node) update) {
    update(this);
    for (final child in children) {
      child.updateAll(update);
    }
  }

  void merge(Node other) {
    eval = other.eval ?? eval;
    serverEval = other.serverEval ?? serverEval;
    clock = other.clock ?? clock;
    annotations = annotations.merge(other.annotations);
    for (final otherChild in other.children) {
      final child = childById(otherChild.id);
      if (child != null) {
        child.merge(otherChild);
      } else {
        addChild(otherChild);
      }
    }
  }

  /// Adds a new node at the given path and returns the new path.
  ///
  /// Returns a tuple of the new path and whether the node was added.
  /// Returns null if the node at path does not exist.
  ///
  /// If the node already exists, it is not added again.
  ///
  /// If [prepend] is true, the new node is added at the beginning of the children.
  /// If [replace] is true, the children of the existing node are replaced.
  (UsiPath?, bool) addNodeAt(
    UsiPath path,
    Branch newNode, {
    bool prepend = false,
    bool replace = false,
  }) {
    final node = nodeAtOrNull(path);
    if (node != null) {
      final existingChild = !prepend && !replace
          ? node.children.firstWhereOrNull((c) => c.id.basePair == newNode.id.basePair)
          : null;
      if (existingChild != null) {
        return (path + existingChild.id, false);
      }
      if (replace) {
        node.children.clear();
      }
      if (prepend) {
        node.prependChild(newNode);
      } else {
        node.addChild(newNode);
      }
      return (path + newNode.id, true);
    } else {
      return (null, false);
    }
  }

  /// Adds a list of nodes at the given path and returns the new path.
  UsiPath? addNodesAt(UsiPath path, Iterable<Branch> newNodes, {bool prepend = false}) {
    final node = newNodes.elementAtOrNull(0);
    if (node == null) return path;
    final (newPath, _) = addNodeAt(path, node, prepend: prepend);
    return newPath != null ? addNodesAt(newPath, newNodes.skip(1), prepend: prepend) : null;
  }

  /// Adds a new node with that [MoveOrDrop] at the given path.
  ///
  /// Returns a tuple of the new path and whether the node was added.
  /// Returns null if the node at path does not exist.
  ///
  /// If the node already exists, it is not added again.
  ///
  /// If [prepend] is true, the new node is added at the beginning of the children.
  /// If [replace] is true, the children of the existing node are replaced.
  /// If [isUserAdded] is true and the new node will be on the mainline, it is
  /// marked as user-added, which causes it to be displayed in italic in the move list.
  (UsiPath?, bool) addMoveAt(
    UsiPath path,
    MoveOrDrop move, {
    bool prepend = false,
    bool replace = false,
    Duration? clock,
    bool isUserAdded = false,
  }) {
    final parentNode = nodeAt(path);
    final (newPos, playedMove) = parentNode.position.playMove(move);
    final willBeMainline =
        (prepend || replace || parentNode.children.isEmpty) && isOnMainline(path);
    final newNode = Branch(
      playedMove: playedMove,
      position: newPos,
      clock: clock,
      isUserAdded: isUserAdded && willBeMainline,
    );
    return addNodeAt(path, newNode, prepend: prepend, replace: replace);
  }

  /// Adds a list of moves at the given path and returns the new path or null if the node at the path does not exist.
  UsiPath? addMovesAt(UsiPath path, Iterable<MoveOrDrop> moves, {bool prepend = false}) {
    final move = moves.elementAtOrNull(0);
    if (move == null) return path;
    final (newPath, _) = addMoveAt(path, move, prepend: prepend);
    return newPath != null ? addMovesAt(newPath, moves.skip(1), prepend: prepend) : null;
  }

  /// Deletes the node at the given path.
  void deleteAt(UsiPath path) {
    parentAt(path).children.removeWhere((child) => child.id == path.last);
  }

  /// Promotes the node at the given path.
  void promoteAt(UsiPath path, {required bool toMainline}) {
    final nodes = nodesOn(path).toList();
    for (int i = nodes.length - 2; i >= 0; i--) {
      final node = nodes[i + 1];
      final parent = nodes[i];
      if (node is Branch && parent.children[0].id != node.id) {
        parent.children.remove(node);
        parent.children.insert(0, node);
        if (!toMainline) break;
      }
    }
  }

  /// Gets the node at the given path.
  Node nodeAt(UsiPath path) {
    if (path.isEmpty) return this;
    final child = childById(path.head!);
    if (child != null) {
      return child.nodeAt(path.tail);
    } else {
      return this;
    }
  }

  /// Gets the node at the given path, or null if it does not exist.
  Node? nodeAtOrNull(UsiPath path) {
    if (path.isEmpty) return this;
    final child = childById(path.head!);
    if (child != null) {
      return child.nodeAtOrNull(path.tail);
    } else {
      return null;
    }
  }

  /// Gets the branch at the given path, or null if it does not exist.
  Branch? branchAt(UsiPath path) {
    final node = nodeAtOrNull(path);
    if (node != null && node is Branch) {
      return node;
    } else {
      return null;
    }
  }

  /// Gets the parent node at the given path
  Node parentAt(UsiPath path) {
    return nodeAt(path.penultimate);
  }

  /// The moves of the line going through [path], followed to its end by the first child of each
  /// node.
  Iterable<MoveOrDrop> lineMoves(UsiPath path) sync* {
    Node node = this;
    for (final branch in branchesOn(path)) {
      yield branch.playedMove.move;
      node = branch;
    }
    yield* node.mainline.map((branch) => branch.playedMove.move);
  }

  /// Writes the line going through [path] as USI: `sfen <sfen> moves 7g7f ...`.
  ///
  /// The part `sfen <sfen>` is `startpos` when the line starts from the usual position. Returns an
  /// empty string when the line has no move.
  String makeUsiLine(UsiPath path) {
    final moves = lineMoves(path);
    return moves.isEmpty ? '' : UsiLine(position: position, moves: moves.toList()).toString();
  }

  /// Adds the children described by a list of nodes of the server.
  ///
  /// With [areVariations], the first of them does not continue the line of this node.
  void _addChildrenFromPick(Pick pick, {int nesting = 1, bool areVariations = false}) {
    final nodes = pick.asListOrEmpty((node) => node);
    for (final (index, node) in nodes.indexed) {
      final isContinuation = !areVariations && index == 0 && (nodes.length == 1 || nesting == 1);
      final childNesting = isContinuation ? nesting : nesting + 1;
      _addChildFromPick(node, nesting: childNesting, isCollapsed: nesting > 2);
    }
  }

  Branch? _addChildFromPick(
    RequiredPick pick, {
    int nesting = 1,
    bool isCollapsed = false,
    bool withChildren = true,
  }) {
    final move = pick('usi').asUsiMoveOrNull();
    if (move == null || !position.isLegal(move)) {
      _logger.warning('Invalid move: ${pick('usi').value}, on position: ${position.sfen}');
      return null;
    }
    final (newPosition, playedMove) = position.playMove(move);
    final branch = Branch(
      position: newPosition,
      playedMove: playedMove,
      isComputerVariation: pick('comp').asBoolOrFalse(),
      forceVariation: pick('forceVariation').asBoolOrFalse(),
      isCollapsed: isCollapsed,
    ).._readAnnotations(pick);
    // The analysis says nothing about a checkmate, but the gauge should show it.
    if (branch.serverEval == null && serverEval != null && newPosition.isCheckmate) {
      branch.serverEval = ExternalEval(
        cp: null,
        mate: newPosition.turn == Side.sente ? -1 : 1,
        depth: 1,
      );
    }
    addChild(branch);
    if (withChildren) branch._addChildrenFromPick(pick('children'), nesting: nesting);
    return branch;
  }

  /// Adds the line of a game record, and the variations that branch off it.
  void _addSteps(IList<RecordStep> steps) {
    Node current = this;
    for (final step in steps) {
      if (!current.position.isLegal(step.move)) return;
      final (position, playedMove) = current.position.playMove(step.move);
      final next = Branch(
        playedMove: playedMove,
        position: position,
        annotations: NodeAnnotations(comments: _commentsOf(step.comments)),
      );
      current.addChild(next);
      for (final variation in step.variations) {
        current._addSteps(variation);
      }
      current = next;
    }
  }

  static IList<NodeComment> _commentsOf(IList<String> comments) => comments.isEmpty
      ? const IListConst([])
      // The comment of a file has one entry for each of its lines.
      : IList([NodeComment(text: comments.join('\n'))]);

  void _readAnnotations(RequiredPick pick) {
    annotations = NodeAnnotations.fromPick(pick);
    clock = pick('clock').asDurationFromCentiSecondsOrNull();
    serverEval = pick('eval').letOrNull(ExternalEval.fromServerPick);
  }
}

/// A branch node of a game tree
///
/// It has an associated [PlayedMove] and an id to identify it using an [UsiPath].
class Branch({
  required super.position,
  super.eval,
  super.serverEval,
  super.annotations,
  super.clock,

  /// The associated move.
  required final PlayedMove playedMove,

  UsiCharPair? id,

  /// Whether this branch is from a variation generated by the computer analysis.
  final bool isComputerVariation = false,

  /// Whether this branch is a variation, even if it is the first child of its parent.
  var bool forceVariation = false,

  /// Whether the branch should be hidden in the tree view.
  var bool isCollapsed = false,

  /// Whether this branch was added by the user during analysis (not from the original game).
  final bool isUserAdded = false,
}) extends Node {
  UsiCharPair? _id = id;

  /// The id of the branch, using a concise notation of associated move.
  UsiCharPair get id => _id ??= UsiCharPair.fromMove(playedMove.move, rule: position.rule);

  set id(UsiCharPair value) => _id = value;

  @override
  ViewBranch get view => ViewBranch(
    id: id,
    position: position,
    playedMove: playedMove,
    eval: eval,
    serverEval: serverEval,
    annotations: annotations,
    clock: clock,
    children: IList(children.map((child) => child.view)),
    isComputerVariation: isComputerVariation,
    forceVariation: forceVariation,
    isCollapsed: isCollapsed,
    isUserAdded: isUserAdded,
  );

  /// Gets the branch at the given path
  @override
  Branch branchAt(UsiPath path) => nodeAt(path) as Branch;

  @override
  String toString() {
    return 'Branch(id: $id, sfen: ${position.sfen}, playedMove: $playedMove, eval: $eval, children: $children)';
  }
}

/// The root node of a game tree.
///
/// Represents the initial position, where no move has been played yet.
class Root({required super.position, super.eval, super.serverEval, super.annotations, super.clock})
    extends Node {
  @override
  ViewRoot get view => ViewRoot(
    position: position,
    eval: eval,
    serverEval: serverEval,
    annotations: annotations,
    clock: clock,
    children: IList(children.map((child) => child.view)),
  );

  /// Creates a tree with a single line.
  ///
  /// Stops at the first move that is not legal.
  factory fromMoves(Position position, Iterable<MoveOrDrop> moves) {
    final root = Root(position: position);
    Node current = root;
    for (final move in moves) {
      if (!current.position.isLegal(move)) {
        _logger.warning('Invalid move: ${move.usi}, on position: ${current.position.sfen}');
        break;
      }
      final (newPosition, playedMove) = current.position.playMove(move);
      final branch = Branch(playedMove: playedMove, position: newPosition);
      current.addChild(branch);
      current = branch;
    }
    return root;
  }

  /// Creates the tree of a [record], with its variations and comments.
  ///
  /// Any illegal move is ignored, with what follows it.
  factory fromRecord(GameRecord record) {
    final root = Root(
      // Records the start of the game, which some rules depend on.
      position: positionFromSfen(record.initialPosition.sfen, rule: record.rule),
      annotations: NodeAnnotations(comments: Node._commentsOf(record.comments)),
    );
    root._addSteps(record.steps);
    return root;
  }

  /// The tree as a game record, which can be written as KIF or CSA.
  GameRecord toRecord({IMap<String, String> tags = const IMapConst({}), String? termination}) =>
      GameRecord(
        initialPosition: position,
        steps: _stepsFrom(this),
        tags: tags,
        comments: _textsOf(annotations.comments),
        termination: termination,
      );

  static IList<RecordStep> _stepsFrom(Node start) {
    final steps = <RecordStep>[];
    Node current = start;
    while (current.children.firstOrNull != null) {
      final [next, ...others] = current.children;
      steps.add(
        RecordStep(
          next.playedMove.move,
          comments: _textsOf(next.annotations.comments),
          variations: IList([
            for (final other in others)
              IList([
                RecordStep(other.playedMove.move, comments: _textsOf(other.annotations.comments)),
                ..._stepsFrom(other),
              ]),
          ]),
        ),
      );
      current = next;
    }
    return steps.lock;
  }

  static IList<String> _textsOf(IList<NodeComment> comments) =>
      comments.map((comment) => comment.text).toIList();

  /// Reads a tree of the server.
  ///
  /// It is either the root node, with its children, or `treeParts`: the list of the nodes of the
  /// mainline, starting with the root, in which only the variations are among the children.
  ///
  /// Any illegal move is ignored, with what follows it.
  factory fromServerPick(Pick pick, {Rule rule = Rule.shogi}) {
    final value = pick.required();
    final parts = value.value is List ? value.asListOrThrow((part) => part) : [value];
    final rootPick = parts.first;
    final root = Root(position: positionFromSfen(rootPick('sfen').asStringOrThrow(), rule: rule))
      .._readAnnotations(rootPick);

    Node current = root;
    Pick variations = rootPick('children');
    for (final part in parts.skip(1)) {
      final child = current._addChildFromPick(part, withChildren: false);
      // The variations are the siblings of the next mainline move, so they come after it.
      current._addChildrenFromPick(variations, areVariations: true);
      if (child == null) return root;
      current = child;
      variations = part('children');
    }
    current._addChildrenFromPick(variations);
    return root;
  }
}

/// An immutable view of a [Node].
abstract class const ViewNode() {
  UsiCharPair? get id;
  PlayedMove? get playedMove;
  Position get position;
  IList<ViewBranch> get children;
  ClientEval? get eval;
  ExternalEval? get serverEval;
  NodeAnnotations get annotations;
  Duration? get clock;

  IList<NodeComment> get comments => annotations.comments;
  IList<Glyph> get glyphs => annotations.glyphs;
  IList<NodeShape> get shapes => annotations.shapes;

  /// The comments that have something to show.
  Iterable<NodeComment> get textComments => comments.where((c) => c.text.isNotEmpty);

  bool get hasTextComment => textComments.isNotEmpty;

  Iterable<ViewBranch> get mainline sync* {
    ViewNode current = this;
    while (current.children.isNotEmpty) {
      final child = current.children.first;
      yield child;
      current = child;
    }
  }

  /// Finds the child node with that id.
  ViewBranch? childById(UsiCharPair id) {
    return children.firstWhereOrNull((node) => node.id == id);
  }

  /// Selects all branches on that path.
  Iterable<ViewBranch> branchesOn(UsiPath path) sync* {
    UsiPath currentPath = path;

    ViewBranch? pickChild(ViewNode node) {
      final id = currentPath.head;
      if (id == null) {
        return null;
      }
      return node.childById(id);
    }

    ViewNode current = this;
    ViewBranch? child;

    while ((child = pickChild(current)) != null) {
      yield child!;
      current = child;
      currentPath = currentPath.tail;
    }
  }
}

/// An immutable view of a [Root] node.
@freezed
sealed class const ViewRoot._() extends ViewNode with _$ViewRoot {
  const factory({
    required Position position,
    required IList<ViewBranch> children,
    ClientEval? eval,
    ExternalEval? serverEval,
    @Default(NodeAnnotations.empty) NodeAnnotations annotations,
    Duration? clock,
  }) = _ViewRoot;

  @override
  UsiCharPair? get id => null;

  @override
  PlayedMove? get playedMove => null;
}

/// An immutable view of a [Branch] node.
@freezed
sealed class const ViewBranch._() extends ViewNode with _$ViewBranch {
  const factory({
    required PlayedMove playedMove,
    required Position position,
    required IList<ViewBranch> children,
    required UsiCharPair id,
    @Default(false) bool isCollapsed,
    required bool isComputerVariation,
    @Default(false) bool forceVariation,
    @Default(false) bool isUserAdded,
    ClientEval? eval,
    ExternalEval? serverEval,
    @Default(NodeAnnotations.empty) NodeAnnotations annotations,
    Duration? clock,
  }) = _ViewBranch;

  /// Converts back to a mutable [Branch], without its children.
  Branch get branch => Branch(
    id: id,
    playedMove: playedMove,
    position: position,
    isCollapsed: isCollapsed,
    isComputerVariation: isComputerVariation,
    forceVariation: forceVariation,
    isUserAdded: isUserAdded,
    eval: eval,
    serverEval: serverEval,
    annotations: annotations,
    clock: clock,
  );
}

/// Callbacks for interaction with `DebouncedGameTreeView`.
abstract class GameTreeNotifier() {
  void expandVariations(UsiPath path);
  void collapseVariations(UsiPath path);
  void promoteVariation(UsiPath path, bool toMainLine);
  void deleteFromHere(UsiPath path);
  void userJump(UsiPath path);

  /// Exports the line going through [path], see [Node.makeUsiLine].
  String makeUsiLine(UsiPath path);
}
