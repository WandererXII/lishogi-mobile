import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_filter.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';
import '../../tree_helpers.dart';

const _studyId = StudyId('JbWtuaeK');
const _chapterId = StudyChapterId('7OJXp679');

void main() {
  Future<StudyRepository> makeRepository(MockClient mockClient) async {
    final container = await lichessClientContainer(mockClient);
    return await container.read(studyRepositoryProvider);
  }

  group('StudyRepository.getStudy', () {
    test('correctly parse study JSON', () async {
      final repo = await makeRepository(
        MockClient((request) {
          if (request.url.path == '/study/$_studyId/$_chapterId') {
            return mockResponse(_studyJson(), 200);
          }
          return mockResponse('', 404);
        }),
      );

      final data = await repo.getStudy(id: _studyId, chapterId: _chapterId);

      expect(
        data.study,
        Study(
          id: _studyId,
          name: 'How to Solve Tsume Correctly',
          members: IMap(const {
            UserId('kyle-and-jess'): StudyMember(
              user: LightUser(
                name: 'Kyle-and-Jess',
                countryCode: 'JP',
                id: UserId('kyle-and-jess'),
              ),
              role: 'w',
            ),
            UserId('jessieu726'): StudyMember(
              user: LightUser(name: 'jessieu726', id: UserId('jessieu726')),
              role: 'r',
            ),
          }),
          liked: false,
          likes: 29,
          ownerId: const UserId('kyle-and-jess'),
          features: (cloneable: false, chat: true, sticky: false),
          topics: IList(const ['Tsume']),
          chapters: IList(const [
            StudyChapterMeta(
              id: StudyChapterId('EgqyeQIp'),
              name: 'Introduction',
              variant: Variant.standard,
            ),
            StudyChapterMeta(id: _chapterId, name: 'Use a Timer', variant: Variant.standard),
            StudyChapterMeta(
              id: StudyChapterId('Rgk6UlTP'),
              name: 'Minishogi',
              variant: Variant.minishogi,
            ),
          ]),
          chapter: StudyChapter(
            id: _chapterId,
            setup: const StudyChapterSetup(
              gameId: null,
              orientation: Side.gote,
              variant: Variant.standard,
            ),
            practise: false,
            conceal: null,
            gamebook: true,
            features: (computer: false),
            tags: IMap(const {'Sente': 'Kyle', 'Gote': 'Jess'}),
          ),
        ),
      );
      expect(data.study.currentChapterMeta.name, 'Use a Timer');
      expect(data.study.owner?.user.name, 'Kyle-and-Jess');
    });

    test('reads the tree of the chapter, with its annotations', () async {
      final repo = await makeRepository(MockClient((_) => mockResponse(_studyJson(), 200)));
      final StudyData(:tree!) = await repo.getStudy(id: _studyId, chapterId: _chapterId);

      expect(tree.position.sfen, _initialSfen);
      expect(treeToText(tree), '3c3d 7g7f ( 2g2f 8c8d ) 8c8d');

      expect(
        tree.annotations,
        NodeAnnotations(
          comments: IList(const [
            NodeComment(
              id: '4nZ6',
              text: 'Using a timer can be great.',
              by: CommentAuthor.user(id: 'kyle-and-jess', name: 'Kyle-and-Jess'),
            ),
          ]),
          gamebook: const Gamebook(hint: 'Open the way of the bishop.'),
        ),
      );

      final [first, second, third] = tree.mainline.toList();
      expect(first.annotations.gamebook?.deviation, 'Begin with the pawn of the bishop!');
      expect(first.annotations.shapes, [
        NodeShape(
          brush: 'green',
          orig: ShapeTarget.square(Square.parse('3d')!),
          dest: ShapeTarget.square(Square.parse('3e')!),
        ),
      ]);
      expect(second.annotations, NodeAnnotations.empty);
      expect(third.position.sfen, startsWith('lnsgkgsn1/1r5b1/p1pppp1pp/1p4p2/9/2P6/PP1PPPPPP'));

      final variation = first.children.last;
      expect(variation.annotations.glyphs, [Glyph.blunder]);
      expect(variation.annotations.comments.single.by, const CommentAuthor.computer());
    });

    test('reads the computer analysis', () async {
      final repo = await makeRepository(
        MockClient(
          (_) => mockResponse(
            _studyJson(
              analysis: '''
{
  "id": "YrDpIbAh",
  "sente": {"inaccuracy": 4, "mistake": 1, "blunder": 4, "acpl": 77},
  "gote": {"inaccuracy": 8, "mistake": 0, "blunder": 6, "acpl": 103}
}''',
            ),
            200,
          ),
        ),
      );

      final StudyData(:serverAnalysis) = await repo.getStudy(id: _studyId);

      expect(
        serverAnalysis?.sente,
        const PlayerAnalysis(inaccuracies: 4, mistakes: 1, blunders: 4, acpl: 77),
      );
      expect(
        serverAnalysis?.gote,
        const PlayerAnalysis(inaccuracies: 8, mistakes: 0, blunders: 6, acpl: 103),
      );
    });

    test('has no tree when the initial position cannot be read', () async {
      final repo = await makeRepository(
        MockClient(
          // A rank is missing.
          (_) => mockResponse(_studyJson(sfen: '4k4/9/9/9/9/9/9/4K4 b - 1'), 200),
        ),
      );

      final data = await repo.getStudy(id: _studyId);

      expect(data.tree, isNull);
      expect(data.study.name, 'How to Solve Tsume Correctly');
    });
  });

  test('StudyRepository.getStudies', () async {
    final repo = await makeRepository(
      MockClient((request) {
        if (request.url.path == '/study/all/all/hot') {
          expect(request.url.queryParameters, {'page': '2'});
          return mockResponse('''
{
  "paginator": {
    "currentPage": 2,
    "maxPerPage": 16,
    "currentPageResults": [
      {
        "id": "g26XbGpT",
        "name": "Castles",
        "liked": true,
        "likes": 12,
        "updatedAt": 1723817543350,
        "owner": {"name": "Tom", "id": "tom"},
        "chapters": ["Yagura", "Anaguma"],
        "members": [{"user": {"name": "Tom", "id": "tom"}, "role": "w"}]
      }
    ],
    "previousPage": 1,
    "nextPage": 3,
    "nbResults": 9999,
    "nbPages": 625
  }
}''', 200);
        }
        return mockResponse('', 404);
      }),
    );

    final (:studies, :nextPage) = await repo.getStudies(
      category: StudyCategory.all,
      order: StudyListOrder.hot,
      page: 2,
    );

    expect(nextPage, 3);
    expect(studies.single.name, 'Castles');
    expect(studies.single.liked, isTrue);
    expect(studies.single.chapters, ['Yagura', 'Anaguma']);
  });

  test('StudyRepository.createStudy sends the moves as USI', () async {
    final requests = <String, Map<String, String>>{};
    final repo = await makeRepository(
      MockClient((request) {
        requests[request.url.path] = request.bodyFields;
        return switch (request.url.path) {
          '/api/study' => mockResponse('{"id":"newStudy"}', 200),
          '/api/study/newStudy/import-usi' => mockResponse('{"chapters":[{"id":"chapter1"}]}', 200),
          _ => mockResponse('', 404),
        };
      }),
    );

    final (studyId, chapterIds) = await repo.createStudy(
      const CreateStudyPayload(
        name: 'My study',
        chat: .member,
        cloneable: .everyone,
        computer: .owner,
        visibility: .unlisted,
        sticky: false,
      ),
      const CreateStudyChapterPayload(
        usiLine: 'startpos moves 7g7f 3c3d',
        name: 'Chapter 1',
        orientation: Side.gote,
        variant: Variant.standard,
      ),
    );

    expect(studyId, const StudyId('newStudy'));
    expect(chapterIds, const [StudyChapterId('chapter1')]);
    expect(requests['/api/study'], {
      'name': 'My study',
      'chat': 'member',
      'cloneable': 'everyone',
      'computer': 'owner',
      'visibility': 'unlisted',
      'sticky': 'false',
    });
    expect(requests['/api/study/newStudy/import-usi'], {
      'usi': 'startpos moves 7g7f 3c3d',
      'name': 'Chapter 1',
      'orientation': 'gote',
      'variant': 'standard',
      'initial': 'true',
    });
  });
}

/// The start of a game with a lance handicap: gote plays first.
const _initialSfen = 'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1';

String _studyJson({String sfen = _initialSfen, String analysis = 'null'}) =>
    '''
{
  "study": {
    "id": "JbWtuaeK",
    "name": "How to Solve Tsume Correctly",
    "members": {
      "kyle-and-jess": {
        "user": {"name": "Kyle-and-Jess", "countryCode": "JP", "id": "kyle-and-jess"},
        "role": "w"
      },
      "jessieu726": {
        "user": {"name": "jessieu726", "id": "jessieu726"},
        "role": "r"
      }
    },
    "position": {"chapterId": "EgqyeQIp", "path": ""},
    "ownerId": "kyle-and-jess",
    "settings": {
      "computer": "contributor",
      "cloneable": "contributor",
      "chat": "everyone",
      "sticky": false,
      "description": false
    },
    "visibility": "public",
    "createdAt": 1729286237789,
    "secondsSinceUpdate": 4116,
    "from": "scratch",
    "likes": 29,
    "liked": false,
    "features": {"cloneable": false, "chat": true, "sticky": false},
    "topics": ["Tsume"],
    "chapters": [
      {"id": "EgqyeQIp", "name": "Introduction", "variant": "standard"},
      {"id": "7OJXp679", "name": "Use a Timer", "variant": "standard"},
      {"id": "Rgk6UlTP", "name": "Minishogi", "variant": "minishogi"}
    ],
    "chapter": {
      "id": "7OJXp679",
      "ownerId": "kyle-and-jess",
      "setup": {
        "variant": {"key": "standard", "name": "Standard"},
        "orientation": "gote",
        "fromSfen": true,
        "fromNotation": false
      },
      "tags": [["Sente", "Kyle"], ["Gote", "Jess"]],
      "initialSfen": "$sfen",
      "features": {"computer": false},
      "gamebook": true
    }
  },
  "analysis": {
    "game": {
      "id": "synthetic",
      "variant": {"key": "standard", "name": "Standard"},
      "initialSfen": "$sfen",
      "player": "gote",
      "status": {"id": 10, "name": "created"}
    },
    "player": {"color": "gote"},
    "opponent": {"color": "sente"},
    "orientation": "gote",
    "userAnalysis": true,
    "analysis": $analysis,
    "treeParts": [
      {
        "ply": 1,
        "sfen": "$sfen",
        "comments": [
          {
            "id": "4nZ6",
            "text": "Using a timer can be great.",
            "by": {"id": "kyle-and-jess", "name": "Kyle-and-Jess"}
          }
        ],
        "gamebook": {"hint": "Open the way of the bishop."}
      },
      {
        "ply": 2,
        "sfen": "lnsgkgsn1/1r5b1/pppppp1pp/6p2/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 2",
        "id": "FIL",
        "usi": "3c3d",
        "gamebook": {"deviation": "Begin with the pawn of the bishop!"},
        "shapes": [{"brush": "green", "orig": "3d", "dest": "3e"}],
        "children": [
          {
            "ply": 3,
            "sfen": "lnsgkgsn1/1r5b1/pppppp1pp/6p2/9/7P1/PPPPPPP1P/1B5R1/LNSGKGSNL w - 3",
            "id": "l^",
            "usi": "2g2f",
            "comments": [
              {"id": "lq80", "text": "Blunder. 7g7f was best.", "by": "lishogi"}
            ],
            "glyphs": [{"id": 4, "symbol": "??", "name": "Blunder"}],
            "children": [
              {
                "ply": 4,
                "sfen": "lnsgkgsn1/1r5b1/p1pppp1pp/1p4p2/9/7P1/PPPPPPP1P/1B5R1/LNSGKGSNL b - 4",
                "id": "D>",
                "usi": "8c8d",
                "children": []
              }
            ]
          }
        ]
      },
      {
        "ply": 3,
        "sfen": "lnsgkgsn1/1r5b1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL w - 3",
        "id": "qc",
        "usi": "7g7f"
      },
      {
        "ply": 4,
        "sfen": "lnsgkgsn1/1r5b1/p1pppp1pp/1p4p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL b - 4",
        "id": "D>",
        "usi": "8c8d"
      }
    ]
  }
}
''';
