import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_container.dart';
import '../../test_helpers.dart';
import '../auth/fake_auth_storage.dart';

void main() {
  final rook = learnStageByKey('rook')!;

  group('LearnProgress', () {
    test('keeps the best score', () {
      final progress = LearnProgress.empty
          .withScore(rook, 0, 3)
          .withScore(rook, 0, 1)
          .withScore(rook, 2, 2);
      expect(progress.levelScore(rook, 0), 3);
      expect(progress.stageScores(rook), [3, 0, 2, 0, 0]);
      expect(progress.completedLevels(rook), 2);
      expect(progress.nextLevelIndex(rook), 1);
      expect(progress.isStageComplete(rook), isFalse);
    });

    test('next level wraps around once the stage is complete', () {
      var progress = LearnProgress.empty;
      for (var i = 0; i < rook.levels.length; i++) {
        progress = progress.withScore(rook, i, 1);
      }
      expect(progress.isStageComplete(rook), isTrue);
      expect(progress.nextLevelIndex(rook), 0);
    });

    test('percent', () {
      expect(LearnProgress.empty.percent, 0);
      // Started, however little was done.
      expect(LearnProgress.empty.withScore(rook, 0, 1).percent, 1);

      var progress = LearnProgress.empty;
      for (final stage in learnStages) {
        for (var i = 0; i < stage.levels.length; i++) {
          progress = progress.withScore(stage, i, 3);
        }
      }
      expect(progress.percent, 100);
      expect(progress.withScore(rook, 0, 1).percent, 100);
    });

    test('the stage to play next', () {
      expect(LearnProgress.empty.nextStage, learnStages.first);
      expect(LearnProgress.empty.withScore(rook, 0, 1).nextStage, rook);

      var progress = LearnProgress.empty;
      for (var i = 0; i < rook.levels.length; i++) {
        progress = progress.withScore(rook, i, 3);
      }
      // Nothing is in progress: the first stage that is not complete.
      expect(progress.nextStage, learnStages.first);
    });
  });

  group('LearnProgressStorage', () {
    test('keeps the level ids of the website for the introduction', () async {
      final introduction = learnStageByKey('introduction')!;
      final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);
      final storage = LearnProgressStorage(db);
      // In the app: the pieces (1), the basics (only there), the first move (3), promotion (2).
      await storage.saveScore(stageKey: 'introduction', levelId: 1, score: 3);
      await storage.saveScore(stageKey: 'introduction', levelId: 2, score: 2);

      final progress = await storage.fetch();
      expect(
        [for (var i = 0; i < 4; i++) introduction.levelId(i)],
        [1, kFirstLocalLearnLevelId, 3, 2],
      );
      expect(progress.stageScores(introduction), [3, 0, 0, 2]);
      expect(progress.nextLevelIndex(introduction), 1);
    });

    test('a level that only the app has counts as done with those of the website', () {
      final introduction = learnStageByKey('introduction')!;
      var progress = LearnProgress.empty
          .withScore(introduction, 0, 3)
          .withScore(introduction, 1, 3)
          .withScore(introduction, 2, 3);
      expect(progress.isStageComplete(introduction), isFalse);
      // It leaves the percentage of the website alone.
      expect(
        progress.percent,
        LearnProgress.empty.withScore(rook, 0, 3).withScore(rook, 1, 3).percent,
      );

      progress = LearnProgress.empty
          .withScore(introduction, 0, 3)
          .withScore(introduction, 2, 3)
          .withScore(introduction, 3, 1);
      expect(progress.isStageComplete(introduction), isTrue);
      expect(progress.stageScores(introduction), [3, 3, 3, 1]);
    });

    test('saves only improvements, and resets', () async {
      final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
      final container = await makeContainer(
        overrides: {
          databaseProvider: databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        },
      );

      final storage = await container.read(learnProgressStorageProvider.future);
      await storage.saveScore(stageKey: 'rook', levelId: 1, score: 3);
      await storage.saveScore(stageKey: 'rook', levelId: 1, score: 1);
      await storage.saveScore(stageKey: 'rook', levelId: 2, score: 2);

      final progress = await storage.fetch();
      expect(progress.stageScores(rook), [3, 2, 0, 0, 0]);

      final rows = await db.query('learn_progress', orderBy: 'levelId');
      expect(rows.map((r) => r['levelId']), [1, 2], reason: 'level ids start at 1');

      await storage.reset();
      expect((await storage.fetch()).stageScores(rook), [0, 0, 0, 0, 0]);
    });

    test('the notifier updates its state', () async {
      final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
      final container = await makeContainer(
        overrides: {
          databaseProvider: databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        },
      );

      await container.read(learnProgressProvider.future);
      await container.read(learnProgressProvider.notifier).saveScore(rook, 3, 2);
      expect(container.read(learnProgressProvider).value!.levelScore(rook, 3), 2);

      await container.read(learnProgressProvider.notifier).reset();
      expect(container.read(learnProgressProvider).value!.levelScore(rook, 3), 0);
    });
  });

  group('LearnProgress of an account', () {
    late List<http.Request> posts;
    late bool isOnline;

    /// What the server answers to `GET /learn`.
    late Map<String, List<int>> serverScores;

    setUp(() {
      posts = [];
      isOnline = true;
      serverScores = {};
    });

    Future<ProviderContainer> makeSignedInContainer({
      required Future<void> Function(LearnProgressStorage storage) seed,
    }) async {
      final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
      await seed(LearnProgressStorage(db));
      final client = MockClient((request) {
        if (!isOnline) return mockResponse('', 503);
        if (request.method == 'POST') {
          posts.add(request);
          return mockResponse('{"ok":true}', 200);
        }
        if (request.url.path == '/learn') {
          return mockResponse(
            jsonEncode({
              '_id': 'user',
              'stages': serverScores.map((key, scores) => MapEntry(key, {'scores': scores})),
            }),
            200,
          );
        }
        return mockResponse('', 404);
      });
      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(() => client),
          ),
          databaseProvider: databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        },
      );
      container.listen(learnProgressProvider, (_, _) {});
      await container.read(learnProgressProvider.future);
      // The exchange with the server.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      return container;
    }

    test('sends the scores it does not have, and shows its own', () async {
      serverScores = {
        'rook': [3, 0, 1],
      };
      final container = await makeSignedInContainer(
        seed: (storage) async {
          await storage.saveScore(stageKey: 'rook', levelId: 2, score: 2);
        },
      );

      expect(posts.map((r) => r.url.path), ['/learn/scores']);
      expect(posts.single.bodyFields, {
        'scores[0].stage': 'rook',
        'scores[0].level': '2',
        'scores[0].score': '2',
      });
      // The answer of the server is authoritative for what it was given.
      expect(container.read(learnProgressProvider).requireValue.stageScores(rook), [3, 0, 1, 0, 0]);

      posts.clear();
      await container.read(learnProgressProvider.notifier).saveScore(rook, 3, 1);
      expect(posts.single.bodyFields['scores[0].level'], '4');
    });

    test('keeps the score of a level that the website does not have', () async {
      final introduction = learnStageByKey('introduction')!;
      final container = await makeSignedInContainer(seed: (_) async {});
      final notifier = container.read(learnProgressProvider.notifier);

      await notifier.saveScore(introduction, 1, 3);
      expect(posts, isEmpty);
      await notifier.saveScore(introduction, 3, 3);
      expect(posts.single.bodyFields, {
        'scores[0].stage': 'introduction',
        'scores[0].level': '2',
        'scores[0].score': '3',
      });

      // Not lost by the next exchange with the server either.
      serverScores = {
        'introduction': [0, 3],
      };
      container.invalidate(learnProgressProvider);
      await container.read(learnProgressProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(container.read(learnProgressProvider).requireValue.stageScores(introduction), [
        0,
        3,
        0,
        3,
      ]);
    });

    test('forgets the scores that were reset on the website', () async {
      await makeSignedInContainer(
        seed: (storage) async {
          await storage.saveScore(stageKey: 'rook', levelId: 2, score: 2);
          await storage.markSynced(await storage.fetchUnsynced());
        },
      ).then((container) {
        expect(posts, isEmpty);
        expect(container.read(learnProgressProvider).requireValue.percent, 0);
      });
    });

    test('keeps the scores when offline, and sends them with the next one', () async {
      isOnline = false;
      final container = await makeSignedInContainer(
        seed: (storage) => storage.saveScore(stageKey: 'rook', levelId: 2, score: 2),
      );
      expect(container.read(learnProgressProvider).requireValue.levelScore(rook, 1), 2);

      final notifier = container.read(learnProgressProvider.notifier);
      await expectLater(notifier.reset(), throwsA(isA<ServerException>()));
      expect(container.read(learnProgressProvider).requireValue.levelScore(rook, 1), 2);

      isOnline = true;
      await notifier.saveScore(rook, 0, 3);
      expect(posts.single.bodyFields, hasLength(6));

      await notifier.reset();
      expect(posts.last.url.path, '/learn/reset');
      expect(container.read(learnProgressProvider).requireValue.percent, 0);
    });
  });
}
