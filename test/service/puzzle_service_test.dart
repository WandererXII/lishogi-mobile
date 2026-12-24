import 'dart:convert';
import 'dart:io';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_solve_limit.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';

import '../model/puzzle/example_data.dart';
import '../test_container.dart';
import '../test_helpers.dart';

void main() {
  Future<ProviderContainer> makeTestContainer(MockClient mockClient) {
    return makeContainer(
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith((ref) {
          return LichessClient(mockClient, ref);
        }),
      },
    );
  }

  group('PuzzleService', () {
    test('will download data if local queue is empty', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf3, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 3);

      final next = await service.nextPuzzle(userId: null);
      expect(nbReq, equals(1));
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('20yWT')));
      final data = await storage.fetch(userId: null);
      expect(data?.solved, equals(IList(const [])));
      expect(data?.unsolved.length, equals(3));
    });

    test('will not download data if local queue is full', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse('{"puzzles":[]}', 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);

      await storage.save(userId: null, data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]));

      final next = await service.nextPuzzle(userId: null);
      expect(nbReq, equals(0));
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('pId3')));
      final data = await storage.fetch(userId: null);
      expect(data?.unsolved.length, equals(1));
    });

    test('will fetch puzzle deficit if local queue is not full', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.url.path == '/training/mobile/mix') {
          // will fetch only 1 since queueLength is 2
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 2);
      await storage.save(userId: null, data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]));

      final next = await service.nextPuzzle(userId: null);
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('pId3')));
      expect(nbReq, equals(1));
      final data = await storage.fetch(userId: null);
      expect(data?.unsolved.length, equals(2));
    });

    test('will post solve request even if puzzle deficit is 0 (if userId is not null)', () async {
      int nbRequestedPuzzles = 0;
      int nbPOSTReq = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'POST' && request.url.path == '/training/mobile-solve') {
          nbPOSTReq++;
          return mockResponse('[{"id":"soAw","win":true,"ratingDiff":4}]', 200);
        }
        if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
          nbRequestedPuzzles += int.parse(request.url.queryParameters['nb']!);
          return mockResponse(emptyBatch, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      // queueLength is 1, so we will not fetch any puzzle
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(
          unsolved: [const PuzzleId('pId3')],
          solved: [const PuzzleSolution(id: PuzzleId('soAw'), win: true, rated: true)],
        ),
      );

      final next = await service.nextPuzzle(userId: const UserId('testUserId'));
      expect(nbPOSTReq, equals(1), reason: '1 POST request should be made to save solved puzzle');
      expect(nbRequestedPuzzles, equals(0), reason: 'only the rating is asked for');
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('pId3')));
      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.unsolved.length, equals(1));
      expect(data?.solved.length, equals(0));
    });

    test('a 429 on a solve flush arms the back-off and preserves the solved list', () async {
      int nbPOSTReq = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'POST' && request.url.path == '/training/mobile-solve') {
          nbPOSTReq++;
          return mockResponse('', 429);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(
          unsolved: [const PuzzleId('pId3')],
          solved: [const PuzzleSolution(id: PuzzleId('soAw'), win: true, rated: true)],
        ),
      );

      final next = await service.nextPuzzle(userId: const UserId('testUserId'));

      expect(nbPOSTReq, equals(1));
      // still serves the next puzzle from the local unsolved queue
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('pId3')));
      // the solved list is preserved, not lost
      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.solved.length, equals(1));
      // the back-off is armed, carrying the rejected count
      expect(container.read(puzzleSolveLimiterProvider.notifier).isLimited, isTrue);
      expect(container.read(puzzleSolveLimiterProvider)?.solvedCount, equals(1));
    });

    test('does not attempt a solve flush while the back-off is armed', () async {
      int nbPOSTReq = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'POST') nbPOSTReq++;
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      container.read(puzzleSolveLimiterProvider.notifier).markLimited(3);
      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(
          unsolved: [const PuzzleId('pId3')],
          solved: [const PuzzleSolution(id: PuzzleId('soAw'), win: true, rated: true)],
        ),
      );

      final next = await service.nextPuzzle(userId: const UserId('testUserId'));

      expect(nbPOSTReq, equals(0), reason: 'no solve flush is attempted while limited');
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('pId3')));
      // the pending solves are kept for a later flush
      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.solved.length, equals(1));
    });

    test('attempts a solve flush again once the back-off has expired', () async {
      int nbPOSTReq = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'POST' && request.url.path == '/training/mobile-solve') {
          nbPOSTReq++;
          return mockResponse('[{"id":"soAw","win":true,"ratingDiff":4}]', 200);
        }
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(emptyBatch, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      // an expired back-off (its timestamp is well past the duration)
      container
          .read(puzzleSolveLimiterProvider.notifier)
          .markLimitedAt(DateTime.now().subtract(kPuzzleSolveLimitDuration * 2), 3);
      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(
          unsolved: [const PuzzleId('pId3')],
          solved: [const PuzzleSolution(id: PuzzleId('soAw'), win: true, rated: true)],
        ),
      );

      await service.nextPuzzle(userId: const UserId('testUserId'));

      expect(nbPOSTReq, equals(1), reason: 'the flush is attempted again after expiry');
      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.solved.length, equals(0), reason: 'the flush succeeded and cleared solved');
    });

    test('a large solved backlog is sent in chunks the server accepts', () async {
      final sentBatchSizes = <int>[];
      final mockClient = MockClient((request) {
        if (request.method == 'POST' && request.url.path == '/training/mobile-solve') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final nbSolutions = (body['solutions'] as List<dynamic>).length;
          sentBatchSizes.add(nbSolutions);
          // lishogi rejects batches of more than 30 solutions
          if (nbSolutions > 30) return mockResponse('', 400);
          return mockResponse('[]', 200);
        }
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(emptyBatch, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(
          unsolved: [const PuzzleId('pId3')],
          solved: [
            for (int i = 0; i < 45; i++)
              PuzzleSolution(id: PuzzleId('solved$i'), win: true, rated: true),
          ],
        ),
      );

      await service.nextPuzzle(userId: const UserId('testUserId'));

      expect(sentBatchSizes, equals([kMaxSolvedPerBatch]));
      var data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.solved.length, equals(45 - kMaxSolvedPerBatch));
      expect(
        data?.solved.first.id,
        equals(const PuzzleId('solved$kMaxSolvedPerBatch')),
        reason: 'the oldest solves are sent first, the remainder is kept in order',
      );

      await service.nextPuzzle(userId: const UserId('testUserId'));

      expect(sentBatchSizes, equals([kMaxSolvedPerBatch, 45 - kMaxSolvedPerBatch]));
      data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.solved.length, equals(0));
    });

    test('nextPuzzle will always get the first puzzle of unsolved queue', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(userId: null, data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]));

      expect(nbReq, equals(0));
      final next = await service.nextPuzzle(userId: null);
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('pId3')));
      final data = await storage.fetch(userId: null);
      expect(data?.unsolved.length, equals(1));

      final next2 = await service.nextPuzzle(userId: null);
      expect(next2?.puzzle.puzzle.id, equals(const PuzzleId('pId3')));
      final data2 = await storage.fetch(userId: null);
      expect(data2?.unsolved.length, equals(1));
    });

    test('nextPuzzle returns null is unsolved queue is empty and is offline', () async {
      final mockClient = MockClient((request) {
        throw const SocketException('offline');
      });

      final container = await makeTestContainer(mockClient);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);

      final nextPuzzle = await service.nextPuzzle(userId: null);

      expect(nextPuzzle, isNull);
    });

    test('different batch is saved per userId', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(userId: null, data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]));

      final next = await service.nextPuzzle(userId: const UserId('testUserId'));
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('20yWT')));
      expect(nbReq, equals(1));

      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.unsolved.length, equals(1));
    });

    test('different batch is saved per angle', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.url.path == '/training/mobile/opening') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(userId: null, data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]));

      final next = await service.nextPuzzle(angle: PuzzleThemeKey.opening, userId: null);
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('20yWT')));
      expect(nbReq, equals(1));

      final data = await storage.fetch(userId: null, angle: PuzzleThemeKey.opening);
      expect(data?.unsolved.length, equals(1));
    });

    test('solve puzzle when online, no userId', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(userId: null, data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]));

      final next = await service.solve(
        puzzle: samplePuzzle,
        solution: const PuzzleSolution(id: PuzzleId('pId3'), win: true, rated: true),
        userId: null,
      );

      expect(nbReq, equals(1));

      final data = await storage.fetch(userId: null);
      expect(data?.solved, equals(IList(const [])));
      expect(data?.unsolved[0].puzzle.id, equals(const PuzzleId('20yWT')));
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('20yWT')));
      expect(next?.userRating, isNull);
      expect(next?.rounds, isNull);
    });

    test('solve puzzle when online, with a userId', () async {
      String? sentBody;
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.method == 'POST' && request.url.path == '/training/mobile-solve') {
          sentBody = request.body;
          return mockResponse('[{"id":"pId3","win":true,"ratingDiff":10}]', 200);
        }
        if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
          return mockResponse(
            makePuzzleBatchJson([makePuzzle(const PuzzleId('20yWT'))], userRating: 1834),
            200,
          );
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 1);
      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]),
      );

      final next = await service.solve(
        puzzle: samplePuzzle,
        solution: const PuzzleSolution(id: PuzzleId('pId3'), win: true, rated: true),
        userId: const UserId('testUserId'),
      );

      expect(nbReq, equals(2), reason: 'one to send the result, one to get the next puzzle');
      expect(sentBody, '{"solutions":[{"id":"pId3","theme":"mix","win":true,"rated":true}]}');

      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.solved, equals(IList<PuzzleSolution>(const [])));
      expect(data?.unsolved[0].puzzle.id, equals(const PuzzleId('20yWT')));
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('20yWT')));
      expect(next?.userRating, const PuzzleUserRating(rating: 1834));
      expect(
        next?.rounds,
        equals(IList(const [PuzzleRound(id: PuzzleId('pId3'), ratingDiff: 10, win: true)])),
      );
    });

    test('solve puzzle when offline', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        throw const SocketException('offline');
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 2);
      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(unsolved: [const PuzzleId('pId3'), const PuzzleId('pId4')]),
      );

      const solution = PuzzleSolution(id: PuzzleId('pId3'), win: true, rated: true);

      final next = await service.solve(
        puzzle: samplePuzzle,
        solution: solution,
        userId: const UserId('testUserId'),
      );

      expect(nbReq, equals(1));

      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(data?.solved, equals(IList(const [solution])));
      expect(data?.unsolved.length, equals(1));
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('pId4')));
    });

    test('without a network, a theme is played from the healthy mix', () async {
      final container = await makeTestContainer(
        MockClient((_) => throw const SocketException('offline')),
      );
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 3);
      Puzzle puzzleOf(String id, String theme) {
        final puzzle = makePuzzle(PuzzleId(id));
        return puzzle.copyWith(puzzle: puzzle.puzzle.copyWith(themes: ISet({theme})));
      }

      const userId = UserId('testUserId');
      await storage.save(
        userId: userId,
        data: PuzzleBatch(
          solved: IList(const []),
          unsolved: IList([puzzleOf('pin1', 'pin'), puzzleOf('fork1', 'fork')]),
        ),
      );
      await storage.save(
        userId: userId,
        angle: .fork,
        data: PuzzleBatch(solved: IList(const []), unsolved: IList([puzzleOf('fork2', 'fork')])),
      );

      // Those saved for the theme come first.
      final first = await service.nextPuzzle(userId: userId, angle: .fork);
      expect(first?.puzzle.puzzle.id, const PuzzleId('fork2'));

      const solution2 = PuzzleSolution(id: PuzzleId('fork2'), win: true, rated: true);
      final second = await service.solve(
        puzzle: first!.puzzle,
        solution: solution2,
        userId: userId,
        angle: .fork,
      );
      expect(second?.puzzle.puzzle.id, const PuzzleId('fork1'));
      expect(second?.angle, PuzzleThemeKey.fork);

      const solution1 = PuzzleSolution(id: PuzzleId('fork1'), win: false, rated: true);
      final third = await service.solve(
        puzzle: second!.puzzle,
        solution: solution1,
        userId: userId,
        angle: .fork,
      );
      expect(third, isNull);

      final mix = await storage.fetch(userId: userId);
      expect(mix?.solved, IList(const [solution1]));
      expect(mix?.unsolved.map((p) => p.puzzle.id), [const PuzzleId('pin1')]);
      final fork = await storage.fetch(userId: userId, angle: .fork);
      expect(fork?.solved, IList(const [solution2]));
      expect(fork?.unsolved, isEmpty);
    });

    test('resetBatch', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        if (request.url.path == '/training/mobile/mix') {
          return mockResponse(batchOf2, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final service = await container.read(puzzleServiceFactoryProvider)(queueLength: 2);

      await storage.save(
        userId: const UserId('testUserId'),
        data: makePuzzleBatch(unsolved: [const PuzzleId('pId3'), const PuzzleId('pId4')]),
      );

      final next = await service.resetBatch(userId: const UserId('testUserId'));

      expect(nbReq, equals(1));
      final data = await storage.fetch(userId: const UserId('testUserId'));
      expect(next?.puzzle.puzzle.id, equals(const PuzzleId('20yWT')));
      expect(data?.solved, equals(IList(const [])));
      expect(data?.unsolved.length, equals(2));
      expect(data?.unsolved[0].puzzle.id, equals(const PuzzleId('20yWT')));
      expect(data?.unsolved[1].puzzle.id, equals(const PuzzleId('7H5EV')));
    });
  });
}

final emptyBatch = makePuzzleBatchJson([], userRating: 1834);

final batchOf3 = makePuzzleBatchJson([
  makePuzzle(const PuzzleId('20yWT')),
  makePuzzle(const PuzzleId('7H5EV')),
  makePuzzle(const PuzzleId('1lwkiJ')),
]);

final batchOf1 = makePuzzleBatchJson([makePuzzle(const PuzzleId('20yWT'))]);

final batchOf2 = makePuzzleBatchJson([
  makePuzzle(const PuzzleId('20yWT')),
  makePuzzle(const PuzzleId('7H5EV')),
]);

final samplePuzzle = makePuzzle(const PuzzleId('pId3'));
