import 'dart:convert';
import 'dart:io';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_queue_filler.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';
import 'example_data.dart';

const _user = UserId('testUser');

class _MockPuzzleBatchStorage() extends Mock implements PuzzleBatchStorage;

/// A [PuzzlePreferences] that returns a fixed, unclamped offline queue length,
/// so tests can drive the fill with small (cheap) values that the real,
/// [kMinOfflinePuzzles]-clamped preference could never produce.
class _FakePuzzlePreferences(final int _nbOfflinePuzzles) extends PuzzlePreferences {
  @override
  PuzzlePrefs build() => PuzzlePrefs(
    id: null,
    difficulty: PuzzleDifficulty.normal,
    nbOfflinePuzzles: _nbOfflinePuzzles,
  );

  @override
  Future<void> setNbOfflinePuzzles(int nbOfflinePuzzles) async {}
}

void main() {
  setUpAll(() {
    registerFallbackValue(PuzzleThemeKey.mix);
  });

  Future<ProviderContainer> makeTestContainer(MockClient mockClient, {int nbOfflinePuzzles = 100}) {
    return makeContainer(
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith((ref) {
          return LichessClient(mockClient, ref);
        }),
        puzzlePreferencesProvider: puzzlePreferencesProvider.overrideWith(
          () => _FakePuzzlePreferences(nbOfflinePuzzles),
        ),
      },
    );
  }

  group('PuzzleQueueFiller', () {
    test('fills an empty queue up to the configured count over multiple requests', () async {
      // Each server batch is capped (50 in prod, 1 here), so a queue larger than
      // the cap must be filled with several sequential select requests.
      int nbReq = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
          nbReq++;
          // distinct id per request so each pass appends a new puzzle
          return mockResponse(_batchOf1.replaceFirst('"20yWT"', '"pz$nbReq"'), 200);
        }
        // The filler must never POST solves.
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 3);
      final storage = await container.read(puzzleBatchStorageProvider.future);

      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(nbReq, equals(3), reason: 'three GET requests to reach a queue of 3');
      final data = await storage.fetch(userId: _user);
      expect(data?.unsolved.length, equals(3));
      expect(data?.solved, equals(IList(const [])));
    });

    test('fills a queue longer than what one request can ask for', () async {
      final requested = <int>[];
      final mockClient = MockClient((request) {
        if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
          final nb = int.parse(request.url.queryParameters['nb']!);
          requested.add(nb);
          return mockResponse(
            makePuzzleBatchJson([
              for (var i = 0; i < nb; i++) makePuzzle(PuzzleId('p${requested.length}_$i')),
            ]),
            200,
          );
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 100);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(
        userId: _user,
        data: makePuzzleBatch(unsolved: [for (var i = 0; i < 30; i++) PuzzleId('old$i')]),
      );

      final filler = container.read(puzzleQueueFillerProvider.notifier);
      await filler.fill(userId: _user);

      expect(requested, [50, 50]);
      expect((await storage.fetch(userId: _user))?.unsolved.length, 100);

      // The queue is full: nothing more to ask for.
      await filler.fill(userId: _user);
      expect(requested, [50, 50]);
    });

    test('only fetches the deficit when the queue is partially full', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
          nbReq++;
          // request 1 needs nb=2 (queue 1 -> 3); serve two new puzzles at once
          return mockResponse(_batchOf2, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 3);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(
        userId: _user,
        data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]),
      );

      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(nbReq, equals(1));
      final data = await storage.fetch(userId: _user);
      expect(data?.unsolved.length, equals(3));
    });

    test('does nothing when the queue is already full', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 1);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(
        userId: _user,
        data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]),
      );

      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(nbReq, equals(0), reason: 'no request when there is no deficit');
      final data = await storage.fetch(userId: _user);
      expect(data?.unsolved.length, equals(1));
    });

    test('stops when the server runs out of puzzles', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          nbReq++;
          // first request yields one puzzle, then the server is exhausted
          return mockResponse(nbReq == 1 ? _batchOf1 : '{"puzzles":[]}', 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 10);
      final storage = await container.read(puzzleBatchStorageProvider.future);

      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(nbReq, equals(2), reason: 'one filling request, one empty response, then stop');
      final data = await storage.fetch(userId: _user);
      expect(data?.unsolved.length, equals(1));
    });

    test('stops and keeps existing puzzles when offline', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        throw const SocketException('offline');
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 5);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(
        userId: _user,
        data: makePuzzleBatch(unsolved: [const PuzzleId('pId3')]),
      );

      // must not throw
      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(nbReq, equals(1));
      final data = await storage.fetch(userId: _user);
      expect(data?.unsolved.length, equals(1));
    });

    test('never submits a solve request (select-only)', () async {
      int nbPost = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'POST') nbPost++;
        if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
          return mockResponse(_batchOf2, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 2);
      final storage = await container.read(puzzleBatchStorageProvider.future);

      // fills a queue with no pending solves: must download via GET, never POST
      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(nbPost, equals(0), reason: 'fill must only GET, never POST solves');
      final data = await storage.fetch(userId: _user);
      expect(data?.solved, equals(IList(const [])));
      expect(data?.unsolved.length, equals(2));
    });

    test('single-flight: a second concurrent fill is a no-op', () async {
      int nbReq = 0;
      final mockClient = MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
          nbReq++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return await mockResponse(_batchOf1.replaceFirst('"20yWT"', '"pz$nbReq"'), 200);
        }
        return await mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 2);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      final notifier = container.read(puzzleQueueFillerProvider.notifier);

      // fire two overlapping fills; the second must return immediately
      final first = notifier.fill(userId: _user);
      final second = notifier.fill(userId: _user);
      await Future.wait([first, second]);

      // only the first fill ran: exactly 2 requests to reach a queue of 2
      expect(nbReq, equals(2));
      final data = await storage.fetch(userId: _user);
      expect(data?.unsolved.length, equals(2));
    });

    test('caps a non-mix angle at kFixedOfflineQueueLength regardless of the setting', () async {
      // The configurable count applies only to the mix angle. A non-mix angle must never grow past
      // kFixedOfflineQueueLength, even when the setting (here the override) asks for more:
      // per-angle queues would otherwise multiply into enough offline solves to blow the server's
      // solve rate limit.
      const nonMixAngle = PuzzleThemeKey.strikingPawn;
      int nbReq = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'GET' && request.url.path == '/training/mobile/strikingPawn') {
          nbReq++;
          return mockResponse(_batchOf1.replaceFirst('"20yWT"', '"pz$nbReq"'), 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 300);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      // one short of the cap, so a correct fill tops up by exactly one
      await storage.save(
        userId: _user,
        angle: nonMixAngle,
        data: makePuzzleBatch(
          unsolved: [for (var i = 0; i < kFixedOfflineQueueLength - 1; i++) PuzzleId('p$i')],
        ),
      );

      await container
          .read(puzzleQueueFillerProvider.notifier)
          .fill(userId: _user, angle: nonMixAngle);

      expect(
        nbReq,
        equals(1),
        reason: 'fills up to kFixedOfflineQueueLength (one request), not to the requested 300',
      );
      final data = await storage.fetch(userId: _user, angle: nonMixAngle);
      expect(data?.unsolved.length, equals(kFixedOfflineQueueLength));
    });

    test('does not refill while there are pending (unflushed) solves', () async {
      // Solving is the binding constraint (lila caps solves at 400/h, far
      // tighter than puzzle fetching), so while a solved backlog waits to flush
      // the filler must not keep growing the unsolved queue.
      int nbReq = 0;
      final mockClient = MockClient((request) {
        nbReq++;
        return mockResponse('', 404);
      });

      final container = await makeTestContainer(mockClient);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(
        userId: _user,
        data: makePuzzleBatch(
          unsolved: [const PuzzleId('pId3')],
          solved: [const PuzzleSolution(id: PuzzleId('done'), win: true, rated: true)],
        ),
      );

      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(nbReq, equals(0), reason: 'no download while solves are pending flush');
      final data = await storage.fetch(userId: _user);
      expect(data?.unsolved.length, equals(1));
      expect(data?.solved.length, equals(1));
    });

    test('fills the queue of an anonymous user, whose results are never sent', () async {
      final mockClient = MockClient((request) {
        expect(request.method, 'GET');
        return mockResponse(_batchOf2, 200);
      });
      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 3);
      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(
        userId: null,
        data: makePuzzleBatch(
          unsolved: [const PuzzleId('pId3')],
          solved: [const PuzzleSolution(id: PuzzleId('done'), win: true, rated: false)],
        ),
      );

      final result = await container.read(puzzleQueueFillerProvider.notifier).fill(userId: null);

      expect(result, PuzzleFillResult.full);
      expect((await storage.fetch(userId: null))?.unsolved, hasLength(3));
    });

    test('goes on when the server gives puzzles that are already there', () async {
      var nbReq = 0;
      // Always 40 puzzles of before, and 10 new ones.
      final mockClient = MockClient((request) {
        nbReq++;
        return mockResponse(
          makePuzzleBatchJson([
            for (var i = 0; i < 50; i++) makePuzzle(PuzzleId('p${(nbReq - 1) * 10 + i}')),
          ]),
          200,
        );
      });
      final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 65);
      final storage = await container.read(puzzleBatchStorageProvider.future);

      final result = await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      expect(result, PuzzleFillResult.full);
      expect(nbReq, 3);
      final ids = (await storage.fetch(userId: _user))!.unsolved.map((p) => p.puzzle.id);
      expect(ids, hasLength(65));
      expect(ids.toSet(), hasLength(65));
    });

    test('a solve during an in-flight fetch is not clobbered (lost-update)', () async {
      // Seed one unsolved puzzle. During the network request the filler must
      // tolerate a concurrent solve that moves that puzzle unsolved -> solved
      // on the same storage row. If the fill merged into its pre-request
      // snapshot it would restore the solved puzzle to unsolved and drop its
      // solution: the exact silent data loss this test guards against.
      late final ProviderContainer container;
      container = await makeTestContainer(
        nbOfflinePuzzles: 3,
        MockClient((request) async {
          if (request.method == 'GET' && request.url.path == '/training/mobile/mix') {
            // Simulate a solve landing while the request is in flight: the
            // seeded puzzle 'seed' is now solved, unsolved is emptied.
            final storage = await container.read(puzzleBatchStorageProvider.future);
            await storage.save(
              userId: _user,
              data: PuzzleBatch(
                solved: IList(const [PuzzleSolution(id: PuzzleId('seed'), win: true, rated: true)]),
                unsolved: IList(const []),
              ),
            );
            return await mockResponse(_batchOf1, 200);
          }
          return await mockResponse('', 404);
        }),
      );
      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(
        userId: _user,
        data: makePuzzleBatch(unsolved: [const PuzzleId('seed')]),
      );

      await container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user);

      final data = await storage.fetch(userId: _user);
      // The mid-fill solve survives: 'seed' stays in solved, its solution intact.
      expect(data?.solved.map((s) => s.id).toList(), equals(const [PuzzleId('seed')]));
      // The freshly fetched puzzle is appended to the post-solve unsolved list.
      expect(data?.unsolved.any((p) => p.puzzle.id == const PuzzleId('20yWT')), isTrue);
      // 'seed' was NOT restored to unsolved.
      expect(data?.unsolved.any((p) => p.puzzle.id == const PuzzleId('seed')), isFalse);
    });

    test('never throws when storage read fails (best-effort contract)', () async {
      // fill() is documented "Never throws". A storage read failure (corrupt
      // prefs, sqflite I/O) must stop the fill quietly, not surface an
      // unhandled async error to the fire-and-forget caller.
      final throwingStorage = _MockPuzzleBatchStorage();
      when(
        () => throwingStorage.fetch(
          userId: any(named: 'userId'),
          angle: any(named: 'angle'),
        ),
      ).thenThrow(const FormatException('corrupt puzzle batch'));

      final container = await makeContainer(
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => Future.value(throwingStorage),
          ),
        },
      );

      // Must complete normally rather than throw.
      await expectLater(
        container.read(puzzleQueueFillerProvider.notifier).fill(userId: _user),
        completes,
      );
      // The single-flight guard is released so a later fill can run.
      expect(container.read(puzzleQueueFillerProvider), isFalse);
    });

    group('download', () {
      const fork = PuzzleThemeKey.fork;
      PuzzleSolution solution(String id) =>
          PuzzleSolution(id: PuzzleId(id), win: true, rated: true);

      test('sends the results of all the themes, then fills the queue', () async {
        final requests = <String>[];
        final sent = <String, List<String>>{};
        final mockClient = MockClient((request) {
          requests.add('${request.method} ${request.url.path}');
          if (request.method == 'POST') {
            final solutions =
                (jsonDecode(request.body) as Map<String, dynamic>)['solutions'] as List<dynamic>;
            for (final item in solutions.cast<Map<String, dynamic>>()) {
              (sent[item['theme'] as String] ??= []).add(item['id'] as String);
            }
            return mockResponse('[]', 200);
          }
          return mockResponse(_batchOf2, 200);
        });
        final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 2);
        final storage = await container.read(puzzleBatchStorageProvider.future);
        final mixIds = [for (var i = 0; i < 35; i++) 'm$i'];
        await storage.save(
          userId: _user,
          data: makePuzzleBatch(
            unsolved: const [],
            solved: [for (final id in mixIds) solution(id)],
          ),
        );
        await storage.save(
          userId: _user,
          angle: fork,
          data: makePuzzleBatch(unsolved: const [PuzzleId('f')], solved: [solution('forked')]),
        );

        final result = await container
            .read(puzzleQueueFillerProvider.notifier)
            .download(2, userId: _user);

        expect(result, PuzzleFillResult.full);
        expect(sent, {
          'mix': mixIds,
          'fork': ['forked'],
        });
        // The server takes 30 results at once.
        expect(requests, [
          ...List.filled(3, 'POST /training/mobile-solve'),
          'GET /training/mobile/mix',
        ]);
        final mix = await storage.fetch(userId: _user);
        expect(mix!.solved, isEmpty);
        expect(mix.unsolved, hasLength(2));
        final ofFork = await storage.fetch(userId: _user, angle: fork);
        expect(ofFork!.solved, isEmpty);
        expect(ofFork.unsolved, hasLength(1));
      });

      test('keeps the results and says that it failed when they cannot be sent', () async {
        final mockClient = MockClient((_) => throw const SocketException('offline'));
        final container = await makeTestContainer(mockClient, nbOfflinePuzzles: 2);
        final storage = await container.read(puzzleBatchStorageProvider.future);
        await storage.save(
          userId: _user,
          data: makePuzzleBatch(unsolved: const [], solved: [solution('a')]),
        );

        final result = await container
            .read(puzzleQueueFillerProvider.notifier)
            .download(2, userId: _user);

        expect(result, PuzzleFillResult.failed);
        expect((await storage.fetch(userId: _user))!.solved, hasLength(1));
      });

      test('says when the server has no other puzzles', () async {
        final container = await makeTestContainer(
          MockClient((_) => mockResponse('{"puzzles":[]}', 200)),
          nbOfflinePuzzles: 2,
        );
        final result = await container
            .read(puzzleQueueFillerProvider.notifier)
            .download(2, userId: null);
        expect(result, PuzzleFillResult.exhausted);
      });
    });
  });
}

final _batchOf1 = makePuzzleBatchJson([makePuzzle(const PuzzleId('20yWT'))]);

final _batchOf2 = makePuzzleBatchJson([
  makePuzzle(const PuzzleId('20yWT')),
  makePuzzle(const PuzzleId('7H5EV')),
]);
