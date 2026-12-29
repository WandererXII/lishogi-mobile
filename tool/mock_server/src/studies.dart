import 'dart:async';

import 'package:dartshogi/dartshogi.dart';

import 'analysis.dart';
import 'game.dart';
import 'http.dart';
import 'sockets.dart';
import 'study.dart';
import 'users.dart';

/// The studies, and what happens in them.
class Studies(final Map<String, User> users, final Ids ids, final Iterable<Game> games) {
  this {
    _seed();
  }

  final all = <String, Study>{};

  User get _owner => users['kaede']!;

  List<Study> list(String category, String order, User? viewer) {
    final studies = [
      for (final study in all.values)
        if (switch (category) {
          'mine' => study.owner == viewer,
          'member' => study.owner != viewer && study.isMember(viewer),
          'public' => study.owner == viewer && study.visibility == 'public',
          'private' => study.owner == viewer && study.visibility != 'public',
          'likes' => study.likes.contains(viewer?.id) && study.isVisibleTo(viewer),
          _ => study.visibility == 'public',
        })
          study,
    ];
    return studies..sort(
      (a, b) => switch (order) {
        'newest' => b.createdAt.compareTo(a.createdAt),
        'oldest' => a.createdAt.compareTo(b.createdAt),
        'updated' => b.updatedAt.compareTo(a.updatedAt),
        _ => b.likes.length.compareTo(a.likes.length),
      },
    );
  }

  List<Study> search(String query, User? viewer) {
    final words = query.toLowerCase().split(' ');
    return [
      for (final study in all.values)
        if (study.isVisibleTo(viewer))
          if ([
                study.name,
                study.owner.name,
                ...study.topics,
                for (final chapter in study.chapters) chapter.name,
              ].join(' ').toLowerCase()
              case final text when words.every(text.contains))
            study,
    ];
  }

  Study create(User owner, Map<String, String> form) {
    final study = Study(
      id: ids.next(8),
      owner: owner,
      name: form['name'] ?? 'Study of ${owner.name}',
      chapters: [Chapter(id: ids.next(8), owner: owner, name: 'Chapter 1', root: _start())],
      visibility: form['visibility'] ?? 'public',
      settings: {
        for (final key in ['computer', 'cloneable', 'chat']) key: ?form[key],
      },
      sticky: form['sticky'] == 'true',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return all[study.id] = study;
  }

  /// Adds the chapter of a line written `startpos moves ...` or `sfen ... moves ...`.
  ///
  /// Null if the position or a move is not right.
  Chapter? import(Study study, User user, Map<String, String> form) {
    final [start, ...rest] = (form['usi'] ?? '').split(' moves ');
    final position = start.trim() == 'startpos' || start.isEmpty
        ? positionOf(startSfen)
        : positionOf(start.replaceFirst('sfen ', ''));
    if (position == null) return null;
    final root = StudyNode(position);
    var node = root;
    for (final usi in rest.join(' ').split(' ').where((usi) => usi.isNotEmpty)) {
      final next = node.add(usi);
      if (next == null) return null;
      node = next;
    }
    final chapter = Chapter(
      id: ids.next(8),
      owner: user,
      name: form['name'] ?? 'Chapter ${study.chapters.length + 1}',
      root: root,
      orientation: form['orientation'] == 'gote' ? .gote : .sente,
    );
    // The empty chapter that a new study has.
    if (form['initial'] == 'true') study.chapters.clear();
    study
      ..chapters.add(chapter)
      ..updatedAt = DateTime.now();
    study.room.emit('chapters', [for (final chapter in study.chapters) chapter.metadata]);
    return chapter;
  }

  // Sockets

  void talk(Study study, User user, String text) {
    final line = compact({'u': user.name, 't': text, 'title': user.title});
    study.chat.add(line);
    study.room.emit('message', line);
  }

  void like(Study study, User user, {required bool isLiked, String sri = ''}) {
    isLiked ? study.likes.add(user.id) : study.likes.remove(user.id);
    for (final member in study.room.members) {
      member.client.send('liking', {
        'l': {'likes': study.likes.length, 'me': study.likes.contains(member.client.user?.id)},
        'w': {'u': user.id, 's': sri},
      });
    }
  }

  void onMessage(Study study, Client client, String type, Object? data) {
    final user = client.user;
    if (user == null) return;
    if (type == 'talk') {
      if (study.allows('chat', user)) talk(study, user, '$data');
      return;
    }
    if (type == 'like') {
      like(study, user, isLiked: (data! as Json)['liked'] == true, sri: client.sri);
      return;
    }
    if (!study.canWrite(user)) return;
    if (type == 'requestAnalysis') {
      if (study.chapter('$data') case final chapter?) _analyse(study, chapter);
      return;
    }
    if (data is! Json) return;
    final chapter = study.chapter('${data['ch']}');
    final path = '${data['path'] ?? ''}';
    if (chapter == null) return;
    // To the author of a change that is refused.
    void reload() => client.send('reload', {'chapterId': chapter.id});
    final node = chapter.root.at(path);
    if (node == null) {
      reload();
      return;
    }
    final who = {'u': user.id, 's': client.sri};
    final position = {'chapterId': chapter.id, 'path': path};
    study.updatedAt = DateTime.now();
    switch (type) {
      case 'anaUsi':
        final child = node.add('${data['usi']}');
        if (child == null) {
          client.send('stepFailure');
          reload();
          return;
        }
        client.send('node', {'path': path, 'node': child.json(), 'ch': chapter.id});
        study.room.emit('addNode', {'n': child.json(), 'p': position, 'w': who, 's': study.sticky});
      case 'deleteNode' when path.isNotEmpty:
        final parent = chapter.root.at(path.substring(0, path.length - 2))!;
        parent.children.remove(node);
        study.room.emit('deleteNode', {'p': position, 'w': who});
      case 'promote':
        final toMainline = data['toMainline'] == true;
        for (var end = path.length; end > 0; end -= 2) {
          final parent = chapter.root.at(path.substring(0, end - 2))!;
          final child = chapter.root.at(path.substring(0, end))!;
          if (parent.children.first == child) continue;
          parent.children
            ..remove(child)
            ..insert(0, child);
          if (!toMainline) break;
        }
        study.room.emit('promote', {'p': position, 'toMainline': toMainline, 'w': who});
    }
  }

  void _analyse(Study study, Chapter chapter) {
    if (chapter.isAnalysing || chapter.analysedGame != null) return;
    final game = chapter.asGame();
    if (game.moves.length < 5) {
      study.room.tell('serverEvalDeclined', {'chapterId': chapter.id});
      return;
    }
    chapter.isAnalysing = true;
    final analysis = Analysis(game);
    var part = 0;
    Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      part++;
      if (part == 4) {
        timer.cancel();
        game.analysis = analysis;
        chapter
          ..analysedGame = game
          ..isAnalysing = false;
      }
      final progress = analysis.progressJson(game, upTo: game.moves.length * part ~/ 4);
      study.room.tell('analysisProgress', {
        // Unlike that of a game, it does not say whether it is `partial`.
        'analysis': {...progress['analysis']! as Json}..remove('partial'),
        'tree': progress['tree'],
        'ch': chapter.id,
        'serverEval': {'path': '', 'done': part == 4},
      });
    });
  }

  // Seeds

  static StudyNode _start([String sfen = startSfen]) => StudyNode(positionOf(sfen)!);

  void _seed() {
    final hayato = users['hayato']!;
    final minori = users['minori']!;
    final now = DateTime.now();

    // The opening, with everything that a chapter can have.
    final opening = _start()
      ..comment('A static rook opening. See http://localhost:9999/learn for the rules.', by: _owner)
      ..arrow('7g', '7f')
      ..circle('8h', brush: 'blue');
    final afterPawns = opening.line('7g7f 8c8d 2g2f 8d8e')
      ..comment('Gote attacks the head of the bishop.', by: hayato)
      ..circle('8g', brush: 'red');
    afterPawns.line('8h7g 3c3d 7i6h 2b7g+ 6h7g 3a2b')
      ..comment('The bishops are exchanged: both can drop theirs now.', by: _owner)
      ..arrow({'role': 'bishop', 'color': 'sente'}, '5e', brush: 'yellow')
      ..arrow({'role': 'bishop', 'color': 'gote'}, '6e', brush: 'red')
      ..circle('5e', piece: {'role': 'bishop', 'color': 'sente'});
    afterPawns.line('2f2e 8e8f 8g8f 8b8f')
      ..comment('Too slow, the rook comes through.', by: _owner)
      ..arrow('8f', '8h', brush: 'red');
    afterPawns.children.last.glyph('?!');
    afterPawns.children.first.glyph('!');
    afterPawns.children.first.line('4a3b 7i6h');
    opening.line('2g2f 3c3d 7g7f 4c4d').comment('Another order of the moves.');
    opening.line('5g5f').glyph('!?');

    // A lesson.
    const lessonSfen = '4k4/9/4P4/9/9/9/9/9/4K4 b GR 1';
    final lesson = _start(lessonSfen)
      ..comment('Mate with a piece from your hand.', by: _owner)
      ..gamebook = {'hint': 'The pawn protects a square in front of the king.'};
    lesson.line('G*5b').comment('Well done! The pawn protects the gold.', by: _owner);
    lesson.children.first.glyph('!!');
    lesson.line('R*5b').comment('A rook is not enough: the king steps aside.', by: _owner);
    lesson.gamebook!['deviation'] = 'Not mate. Which piece covers all the squares around it?';

    final source = games.first;
    final game = _start();
    var node = game;
    for (final (i, move) in source.moves.indexed) {
      node = node.add(move.usi)!..clock = (600 - i * 4) * 100;
    }

    // Not a position of a game: only a board to look at.
    final board = StudyNode(
      parseSfen(Rule.shogi, '9/9/9/9/4P4/9/9/9/9 b - 1', strict: false).getOrThrow(),
    )..comment('A pawn moves one square forward.', by: _owner);

    void add(Study study) => all[study.id] = study;
    Chapter chapter(String id, String name, StudyNode root, {User? owner}) =>
        Chapter(id: id, owner: owner ?? _owner, name: name, root: root);

    add(
      Study(
          id: 'mockStu1',
          owner: _owner,
          name: 'First steps in the opening',
          writers: {hayato.id: hayato},
          readers: {'sora': users['sora']!},
          topics: ['Opening', 'Static rook'],
          chapters: [
            chapter('mockCh01', 'Bishop exchange', opening),
            Chapter(
              id: 'mockCh02',
              owner: _owner,
              name: 'Lesson: a gold on the head',
              root: lesson,
              isGamebook: true,
            ),
            Chapter(
              id: 'mockCh03',
              owner: _owner,
              name: '${source.sente.user!.name} - ${source.gote.user!.name}',
              root: game,
              gameId: source.id,
              tags: {'Sente': source.sente.user!.name, 'Gote': source.gote.user!.name},
            ),
            chapter('mockCh04', 'The pawn', board),
          ],
          createdAt: now.subtract(const Duration(days: 60)),
          updatedAt: now.subtract(const Duration(hours: 3)),
          likes: ['hayato', 'sora', 'tsubaki'],
        )
        ..chat.addAll([
          {'u': 'Hayato', 't': 'I added a line with the rook.'},
          {'u': 'Kaede', 't': 'Thanks!'},
        ]),
    );

    final mate = _start('7k1/9/3L1+Rl2/3N5/4p2n1/9/9/9/9 b BG 1')
      ..line('B*3b 2a1a 4c4a 1a1b G*2c').comment('Mate in five.', by: minori)
      ..line('4c4a 2a1b');
    add(
      Study(
        id: 'mockStu2',
        owner: minori,
        name: 'Mates to know',
        topics: ['Tsume'],
        chapters: [chapter('mockCh11', 'Bishop drop', mate, owner: minori)],
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 2)),
        likes: ['kaede', 'hayato', 'sora', 'botan', 'tsubaki'],
      ),
    );
    add(
      Study(
        id: 'mockStu3',
        owner: _owner,
        name: 'My notes',
        visibility: 'private',
        chapters: [chapter('mockCh21', 'Chapter 1', _start())],
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 12)),
      ),
    );
    add(
      Study(
        id: 'mockStu4',
        owner: hayato,
        name: 'Team preparation',
        visibility: 'private',
        writers: {_owner.id: _owner},
        settings: {'computer': 'nobody', 'chat': 'member'},
        chapters: [
          chapter('mockCh31', 'Ranging rook', _start()..line('7g7f 3c3d 6g6f'), owner: hayato),
        ],
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    );
    // Enough for two pages.
    final others = users.values.where((user) => user != _owner && user.title != 'BOT').toList();
    const lines = ['7g7f 8c8d', '2g2f 3c3d 2f2e', '5g5f 5c5d 2h5h', '7g7f 3c3d 6g6f 8c8d 2h6h'];
    for (var i = 0; i < 18; i++) {
      final owner = others[i % others.length];
      add(
        Study(
          id: 'mockSt${10 + i}',
          owner: owner,
          name: 'Study ${i + 1} of ${owner.name}',
          chapters: [
            for (var j = 0; j <= i % 6; j++)
              chapter(
                'mCh${i.toString().padLeft(2, '0')}${j.toString().padLeft(3, '0')}',
                'Chapter ${j + 1}',
                _start()..line(lines[(i + j) % lines.length]),
                owner: owner,
              ),
          ],
          createdAt: now.subtract(Duration(days: 20 + i)),
          updatedAt: now.subtract(Duration(days: i, hours: 5)),
          likes: others.take(i % 4).map((user) => user.id),
        ),
      );
    }
  }
}
