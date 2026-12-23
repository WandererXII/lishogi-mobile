import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';
import 'example_data.dart';
import 'mock_server_responses.dart';

void main() {
  group('PuzzleRepository', () {
    test('selectBatch', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(mockMixBatchResponse, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final client = container.read(lichessClientProvider);
      final repo = PuzzleRepository(client);

      final response = await repo.selectBatch(nb: 3);

      expect(response, isA<PuzzleBatchResponse>());
      expect(response.puzzles.length, 3);
    });

    test('selectBatch with the rating of the user', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(makePuzzleBatchJson([puzzle2], userRating: 1834), 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final client = container.read(lichessClientProvider);
      final repo = PuzzleRepository(client);

      final response = await repo.selectBatch(nb: 1);

      expect(response.puzzles, IList([puzzle2.copyWith(game: null)]));
      expect(response.userRating, const PuzzleUserRating(rating: 1834));
      expect(response.rounds, isNull);
    });

    test('selectBatch keeps only as many puzzles as asked for', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          expect(request.url.queryParameters, {'nb': '2', 'difficulty': 'harder'});
          return mockResponse(mockMixBatchResponse, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = PuzzleRepository(container.read(lichessClientProvider));

      final response = await repo.selectBatch(nb: 2, difficulty: .harder);

      expect(response.puzzles.map((p) => p.puzzle.id), const [
        PuzzleId('20yWT'),
        PuzzleId('7H5EV'),
      ]);
    });

    test('solveBatch sends the results, then fetches puzzles', () async {
      final requests = <String>[];
      final mockClient = MockClient((request) {
        requests.add('${request.method} ${request.url.path}');
        if (request.url.path == '/training/mobile-solve') {
          expect(jsonDecode(request.body), {
            'solutions': [
              {'id': 'pId1', 'theme': 'mix', 'win': true, 'rated': true},
              {'id': 'pId2', 'theme': 'mix', 'win': false, 'rated': false},
            ],
          });
          return mockResponse(
            '[{"id":"pId1","win":true,"ratingDiff":6},{"id":"pId2","win":false,"ratingDiff":0}]',
            200,
          );
        }
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(makePuzzleBatchJson([puzzle], userRating: 1840), 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = PuzzleRepository(container.read(lichessClientProvider));

      final response = await repo.solveBatch(nb: 1, solved: _solutions);

      expect(requests, ['POST /training/mobile-solve', 'GET /training/mobile/mix']);
      expect(response.puzzles, IList([puzzle]));
      expect(response.userRating, const PuzzleUserRating(rating: 1840));
      expect(
        response.rounds,
        IList(const [
          PuzzleRound(id: PuzzleId('pId1'), ratingDiff: 6, win: true),
          PuzzleRound(id: PuzzleId('pId2'), ratingDiff: 0, win: false),
        ]),
      );
    });

    test('solveBatch succeeds when only the results could be sent', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile-solve') {
          return mockResponse('[{"id":"pId1","win":true,"ratingDiff":6}]', 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = PuzzleRepository(container.read(lichessClientProvider));

      final response = await repo.solveBatch(nb: 1, solved: _solutions);

      expect(response.puzzles, isEmpty);
      expect(response.rounds?.length, 1);
    });

    test('daily puzzle made from a game', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/daily') {
          return mockResponse(makeDailyPuzzleJson(puzzle2), 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = PuzzleRepository(container.read(lichessClientProvider));

      expect(await repo.daily(), puzzle2.copyWith(isDailyPuzzle: true));
    });

    test('daily puzzle that is not from a game', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/daily') {
          return mockResponse(makeDailyPuzzleJson(puzzle), 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = PuzzleRepository(container.read(lichessClientProvider));

      final daily = await repo.daily();
      expect(daily, puzzle.copyWith(isDailyPuzzle: true));
      expect(daily.puzzle.author, 'Kanju');
    });

    test('storm', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/storm') {
          return mockResponse('''
{
  "puzzles": [
    {
      "id": "2nNdI",
      "sfen": "r2gk2n1/7sl/2+R1pp1gp/lp4pp1/p1p1bP2P/1P1+n2PPL/P1P3N2/1BS1GS3/LN2K3G b SP2p 89",
      "line": "7c5c P*5b S*4b",
      "rating": 1090,
      "lastUsi": "3c5e"
    },
    {"id": "6Sz3s", "sfen": "4k4/9/9/9/9/9/4p4/9/4K4 w g 1", "line": "G*5h", "rating": 1200}
  ],
  "high": {"day": 12, "week": 15, "month": 20, "allTime": 31},
  "key": "abc"
}
''', 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = PuzzleRepository(container.read(lichessClientProvider));

      final response = await repo.storm();
      expect(response.puzzles.first.solution, IList(const ['7c5c', 'P*5b', 'S*4b']));
      expect(response.puzzles.first.lastMove, MoveOrDrop.parse('3c5e'));
      expect(response.puzzles.first.position.turn, Side.sente);
      expect(response.puzzles.last.lastMove, isNull);
      expect(response.highscore?.allTime, 31);
      expect(response.key, 'abc');
    });

    test('puzzle dashboard', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/dashboard/30') {
          return mockResponse('''
      {"days":30,"global":{"nb":196,"firstWins":107,"replayWins":0,"puzzleRatingAvg":1607,"performance":1653},"themes":{"middlegame":{"theme":"Middlegame","results":{"nb":97,"firstWins":51,"replayWins":0,"puzzleRatingAvg":1608,"performance":1634}},"endgame":{"theme":"Endgame","results":{"nb":81,"firstWins":48,"replayWins":0,"puzzleRatingAvg":1604,"performance":1697}}}}
      ''', 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final client = container.read(lichessClientProvider);
      final repo = PuzzleRepository(client);
      final result = await repo.puzzleDashboard(30);

      expect(result, isA<PuzzleDashboard>());
    });

    test('puzzle replay', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/replay/30/mix') {
          return mockResponse(
            '{"replay":{"days":30,"theme":"mix","nb":3,"remaining":["EUX2q","B2dps","3ck12"]},"angle":{"key":"mix","name":"Puzzle Themes","desc":"A mix of everything."}}',
            200,
          );
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final client = container.read(lichessClientProvider);
      final repo = PuzzleRepository(client);

      final remaining = await repo.puzzleReplay(30, 'mix');

      expect(remaining.length, 3);
      expect(remaining.first, const PuzzleId('EUX2q'));
    });

    test('puzzle replay empty', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/replay/30/mix') {
          return mockResponse(
            '{"replay":{"days":30,"theme":"mix","nb":0,"remaining":[]},"angle":{"key":"mix","name":"Puzzle Themes","desc":"A mix of everything."}}',
            200,
          );
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final client = container.read(lichessClientProvider);
      final repo = PuzzleRepository(client);

      final remaining = await repo.puzzleReplay(30, 'mix');

      expect(remaining, isEmpty);
    });

    test('puzzle activity', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/activity') {
          return mockResponse(mockActivityResponse, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final client = container.read(lichessClientProvider);
      final repo = PuzzleRepository(client);
      final result = await repo.puzzleActivity(3);

      expect(result, isA<IList<PuzzleHistoryEntry>>());
      expect(result.length, 3);
      expect(result.first.id, const PuzzleId('BlOLL'));
      expect(result.first.rating, 2018);
      expect(result.first.win, isTrue);
      expect(result.first.lastMove, MoveOrDrop.parse('3c5e'));
      expect(result.first.preview.$2, Side.sente);
    });
  });
}

final _solutions = IList(const [
  PuzzleSolution(id: PuzzleId('pId1'), win: true, rated: true),
  PuzzleSolution(id: PuzzleId('pId2'), win: false, rated: false),
]);
