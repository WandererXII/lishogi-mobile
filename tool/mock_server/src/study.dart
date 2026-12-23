import 'package:dartshogi/dartshogi.dart';

import 'game.dart';
import 'http.dart';
import 'sockets.dart';
import 'users.dart';

/// A position of a chapter, with what was written about it.
class StudyNode(final Position position, {final MoveOrDrop? move}) {
  late final String? id = move == null ? null : scalashogiCharPair(move!, Rule.shogi);
  final children = <StudyNode>[];
  final comments = <Json>[];
  final glyphs = <Json>[];
  final shapes = <Json>[];
  Json? gamebook;
  int? clock;
  bool isForcedVariation = false;

  static const _glyphs = {
    '!': (1, 'Good move'),
    '?': (2, 'Mistake'),
    '!!': (3, 'Brilliant move'),
    '??': (4, 'Blunder'),
    '!?': (5, 'Interesting move'),
    '?!': (6, 'Dubious move'),
    '∞': (13, 'Unclear position'),
    '±': (16, 'Sente is better'),
  };

  /// Adds [usi], or finds it. Null if it is not legal.
  StudyNode? add(String usi) {
    final move = MoveOrDrop.parse(usi);
    if (move == null || !position.isLegal(move)) return null;
    final known = children.where((child) => child.move == move).firstOrNull;
    if (known != null) return known;
    final child = StudyNode(position.playUnchecked(move), move: move);
    children.add(child);
    return child;
  }

  /// The end of the line [moves], played from here.
  StudyNode line(String moves) => moves.split(' ').fold(this, (node, usi) => node.add(usi)!);

  void comment(String text, {User? by}) => comments.add({
    'id': 'c${comments.length}${id ?? ''}',
    'text': text,
    'by': by == null ? 'lishogi' : {'id': by.id, 'name': by.name},
  });

  void glyph(String symbol) {
    final (id, name) = _glyphs[symbol]!;
    glyphs.add({'id': id, 'symbol': symbol, 'name': name});
  }

  void circle(String square, {String brush = 'green', Json? piece}) =>
      shapes.add({'brush': brush, 'orig': square, 'dest': square, 'piece': piece});

  /// An arrow, from a square or from a piece in hand.
  void arrow(Object from, String to, {String brush = 'green'}) =>
      shapes.add({'brush': brush, 'orig': from, 'dest': to});

  StudyNode? at(String path) {
    if (path.isEmpty) return this;
    final child = children.where((child) => child.id == path.substring(0, 2)).firstOrNull;
    return child?.at(path.substring(2));
  }

  /// This one, and the first child of each.
  List<StudyNode> get mainline => [this, ...?children.firstOrNull?.mainline];

  Json json({bool isMainlinePart = false}) {
    final shown = isMainlinePart ? children.skip(1) : children;
    return {
      'ply': position.ply,
      'sfen': makeSfen(position),
      'id': ?id,
      'usi': ?move?.usi,
      if (position.isCheck()) 'check': true,
      if (comments.isNotEmpty) 'comments': comments,
      'gamebook': ?gamebook,
      if (glyphs.isNotEmpty) 'glyphs': glyphs,
      if (shapes.isNotEmpty) 'shapes': shapes,
      'clock': ?clock,
      if (!isMainlinePart || shown.isNotEmpty)
        'children': [for (final child in shown) child.json()],
      if (isForcedVariation) 'forceVariation': true,
    };
  }
}

class Chapter({
  required final String id,
  required final User owner,
  required var String name,
  required final StudyNode root,
  final Side orientation = Side.sente,
  final String? gameId,
  final String? description,
  final bool isGamebook = false,
  final Map<String, String> tags = const {},
}) {
  /// The main line as a game, once the computer has analysed it.
  Game? analysedGame;
  bool isAnalysing = false;

  Json get _setup => {
    'gameId': ?gameId,
    'variant': {'key': 'standard', 'name': 'Standard'},
    'orientation': orientation.name,
  };

  Json get metadata => {'id': id, 'name': name, 'variant': 'standard'};

  Json json({required bool allowsComputer}) => {
    'id': id,
    'ownerId': owner.id,
    'setup': _setup,
    'tags': [
      for (final MapEntry(:key, :value) in tags.entries) [key, value],
    ],
    'initialSfen': makeSfen(root.position),
    'features': {'computer': allowsComputer},
    'description': ?description,
    if (analysedGame != null) 'serverEval': {'path': '', 'done': true},
    if (isGamebook) 'gamebook': true,
  };

  List<Json> get treeParts {
    final parts = [for (final node in root.mainline) node.json(isMainlinePart: true)];
    final game = analysedGame;
    if (game == null) return parts;
    final analysed = <Json>[];
    Json? next = game.analysis!.treeJson(game, upTo: game.moves.length);
    while (next != null) {
      analysed.add(next);
      next = (next['children']! as List<Object?>).firstOrNull as Json?;
    }
    List<Object?> merged(String key, int index) => [
      ...?parts[index][key] as List<Object?>?,
      // The main line can have grown since the analysis.
      if (index < analysed.length) ...?analysed[index][key] as List<Object?>?,
    ];
    return [
      for (final (i, part) in parts.indexed)
        {
          ...part,
          if (i < analysed.length) 'eval': ?analysed[i]['eval'],
          for (final key in ['glyphs', 'comments'])
            if (merged(key, i) case final list when list.isNotEmpty) key: list,
        },
    ];
  }

  Json get analysisJson => {
    'treeParts': treeParts,
    if (analysedGame case final game?) 'analysis': game.analysis!.summaryJson(game),
  };

  /// The main line as a game, for the invented analysis.
  Game asGame() {
    final game = Game(
      id: id,
      sente: Player('stS1'),
      gote: Player('stG1'),
      initialSfen: makeSfen(root.position),
    );
    for (final node in root.mainline.skip(1)) {
      game.positions.add(node.position);
      game.moves.add(node.move!);
    }
    return game;
  }
}

class Study({
  required final String id,
  required final User owner,
  required final String name,
  required final List<Chapter> chapters,
  final String visibility = 'public',
  final Map<String, String> settings = const {},
  final bool sticky = true,
  final List<String> topics = const [],
  final Map<String, User> writers = const {},
  final Map<String, User> readers = const {},
  required final DateTime createdAt,
  required var DateTime updatedAt,
  Iterable<String> likes = const [],
}) {
  final likes = {owner.id, ...likes};
  final chat = <Json>[];
  final room = Room();

  bool isMember(User? user) =>
      user == owner || writers.containsKey(user?.id) || readers.containsKey(user?.id);
  bool canWrite(User? user) => user == owner || writers.containsKey(user?.id);
  bool isVisibleTo(User? user) => visibility != 'private' || isMember(user);

  static const _defaults = {'computer': 'everyone', 'cloneable': 'everyone', 'chat': 'everyone'};

  bool allows(String feature, User? user) => switch (settings[feature] ?? _defaults[feature]) {
    'nobody' => false,
    'owner' => user == owner,
    'contributor' => canWrite(user),
    'member' => isMember(user),
    _ => true,
  };

  Chapter? chapter(String id) => chapters.where((chapter) => chapter.id == id).firstOrNull;

  Json get _members => {
    for (final (user, role) in [
      (owner, 'w'),
      for (final user in writers.values) (user, 'w'),
      for (final user in readers.values) (user, 'r'),
    ])
      user.id: {'user': user.light, 'role': role},
  };

  Json pagerJson(User? viewer) => {
    'id': id,
    'name': name,
    'liked': likes.contains(viewer?.id),
    'likes': likes.length,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
    'owner': owner.light,
    'chapters': [for (final chapter in chapters.take(4)) chapter.name],
    'members': _members.values.take(4).toList(),
  };

  Json json(Chapter chapter, User? viewer) => {
    'study': {
      'id': id,
      'name': name,
      'members': _members,
      'position': {'chapterId': chapters.first.id, 'path': ''},
      'ownerId': owner.id,
      'settings': {..._defaults, ...settings, 'sticky': sticky, 'description': false},
      'visibility': visibility,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'secondsSinceUpdate': DateTime.now().difference(updatedAt).inSeconds,
      'from': 'scratch',
      'likes': likes.length,
      'liked': likes.contains(viewer?.id),
      'features': {
        'cloneable': allows('cloneable', viewer),
        'chat': allows('chat', viewer),
        'sticky': sticky,
      },
      'topics': topics,
      'chapters': [for (final chapter in chapters) chapter.metadata],
      'chapter': chapter.json(allowsComputer: allows('computer', viewer)),
      if (allows('chat', viewer)) 'chat': {'lines': chat, 'writeable': viewer != null},
      'socketVersion': room.version,
    },
    'analysis': chapter.analysisJson,
  };
}
