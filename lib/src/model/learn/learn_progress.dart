import 'dart:async';

import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_repository.dart';
import 'package:lichess_mobile/src/model/learn/learn_score.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:sqflite/sqflite.dart';

/// The learn scores, per stage key and level id.
///
/// A level without a score has not been completed.
@immutable
class const LearnProgress(final IMap<String, IMap<int, int>> _scores) {
  static const empty = LearnProgress(IMapConst({}));

  /// The most stars won in the level at [levelIndex] of [stage], or 0 if it was not completed.
  ///
  /// A level that only the app has counts as completed with the rest of its stage: who did the stage on
  /// the website has nothing left to do.
  int levelScore(LearnStage stage, int levelIndex) {
    final scores = _scores[stage.key];
    final score = scores?[stage.levelId(levelIndex)] ?? 0;
    if (score > 0 || !stage.levels[levelIndex].isLocal) return score;
    final isRestCompleted = stage.levels.indexed.every(
      (entry) => entry.$2.isLocal || (scores?[stage.levelId(entry.$1)] ?? 0) > 0,
    );
    return isRestCompleted ? kLearnMaxScore : 0;
  }

  /// The scores of each level of [stage], 0 for levels not completed.
  IList<int> stageScores(LearnStage stage) =>
      [for (var i = 0; i < stage.levels.length; i++) levelScore(stage, i)].lock;

  int stageScore(LearnStage stage) => stageScores(stage).fold(0, (a, b) => a + b);

  /// Whether any level of [stage] was completed.
  bool isStageStarted(LearnStage stage) => completedLevels(stage) > 0;

  int completedLevels(LearnStage stage) => stageScores(stage).where((s) => s > 0).length;

  bool isStageComplete(LearnStage stage) => completedLevels(stage) >= stage.levels.length;

  /// The index of the level to play when opening [stage]: the first one not completed, or the first
  /// one if they all are.
  int nextLevelIndex(LearnStage stage) {
    final index = stageScores(stage).indexWhere((s) => s == 0);
    return index == -1 ? 0 : index;
  }

  /// The stage to play next: the one to resume, or the first one not completed.
  ///
  /// Null once everything is done.
  LearnStage? get nextStage =>
      learnStages.firstWhereOrNull((stage) => isStageStarted(stage) && !isStageComplete(stage)) ??
      learnStages.firstWhereOrNull((stage) => !isStageComplete(stage));

  /// The overall progress, from 0 to 100.
  ///
  /// It is 0 without any star and 100 with all of them only. The levels that only the app has are left
  /// out, for the same progress as on the website.
  int get percent {
    final scores = [
      for (final stage in learnStages)
        for (final (index, level) in stage.levels.indexed)
          if (!level.isLocal) levelScore(stage, index),
    ];
    final max = scores.length * kLearnMaxScore;
    final total = scores.sum;
    if (total <= 0) return 0;
    if (total >= max) return 100;
    return (total / max * 100).round().clamp(1, 99);
  }

  /// Returns a copy with [score] for the level, if it improves on the saved one.
  LearnProgress withScore(LearnStage stage, int levelIndex, int score) {
    if (levelScore(stage, levelIndex) >= score) return this;
    final stageScores = _scores[stage.key] ?? const IMapConst({});
    return LearnProgress(_scores.add(stage.key, stageScores.add(stage.levelId(levelIndex), score)));
  }
}

/// A provider for [LearnProgressStorage].
final learnProgressStorageProvider = FutureProvider<LearnProgressStorage>((Ref ref) async {
  final db = await ref.watch(databaseProvider.future);
  return LearnProgressStorage(db);
}, name: 'LearnProgressStorageProvider');

const _tableName = 'learn_progress';

/// Local storage of the learn scores.
///
/// Only improvements are saved: a lower score never overwrites a higher one.
class const LearnProgressStorage(final Database _db) {
  Future<LearnProgress> fetch() async {
    final rows = await _db.query(_tableName, columns: ['stageKey', 'levelId', 'score']);
    final scores = <String, Map<int, int>>{};
    for (final row in rows) {
      final stageKey = row['stageKey']! as String;
      (scores[stageKey] ??= {})[row['levelId']! as int] = row['score']! as int;
    }
    return LearnProgress(scores.map((key, value) => MapEntry(key, value.lock)).lock);
  }

  Future<void> saveScore({
    required String stageKey,
    required int levelId,
    required int score,
  }) async {
    await _db.transaction((txn) async {
      final existing = await txn.query(
        _tableName,
        columns: ['score'],
        where: 'stageKey = ? AND levelId = ?',
        whereArgs: [stageKey, levelId],
      );
      final existingScore = existing.firstOrNull?['score'] as int?;
      if (existingScore != null && existingScore >= score) return;
      await txn.insert(_tableName, {
        'stageKey': stageKey,
        'levelId': levelId,
        'score': score,
        'lastModified': DateTime.now().toIso8601String(),
        'syncedAt': null,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  /// The scores that the server does not have yet, without those of the levels it does not know.
  Future<IList<LearnScore>> fetchUnsynced() async {
    final rows = await _db.query(
      _tableName,
      columns: ['stageKey', 'levelId', 'score'],
      where: 'syncedAt IS NULL AND levelId < ?',
      whereArgs: [kFirstLocalLearnLevelId],
    );
    return [
      for (final row in rows)
        (
          stageKey: row['stageKey']! as String,
          levelId: row['levelId']! as int,
          score: row['score']! as int,
        ),
    ].lock;
  }

  /// Marks [scores] as known by the server, but for the levels improved in the meantime.
  Future<void> markSynced(IList<LearnScore> scores) async {
    final batch = _db.batch();
    for (final (:stageKey, :levelId, :score) in scores) {
      batch.update(
        _tableName,
        {'syncedAt': DateTime.now().toIso8601String()},
        where: 'stageKey = ? AND levelId = ? AND score = ?',
        whereArgs: [stageKey, levelId, score],
      );
    }
    await batch.commit(noResult: true);
  }

  /// Replaces what the server had by [scores], and keeps the better ones it does not have yet.
  Future<void> replaceSynced(IList<LearnScore> scores) async {
    final now = DateTime.now().toIso8601String();
    await _db.transaction((txn) async {
      final batch = txn.batch()..delete(_tableName, where: 'syncedAt IS NOT NULL');
      for (final (:stageKey, :levelId, :score) in scores) {
        batch
          ..delete(
            _tableName,
            where: 'stageKey = ? AND levelId = ? AND score <= ?',
            whereArgs: [stageKey, levelId, score],
          )
          ..insert(_tableName, {
            'stageKey': stageKey,
            'levelId': levelId,
            'score': score,
            'lastModified': now,
            'syncedAt': now,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> reset() async {
    await _db.delete(_tableName);
  }
}

/// The learn progress, loaded from local storage, then from the account if the user is signed in.
final learnProgressProvider = AsyncNotifierProvider<LearnProgressNotifier, LearnProgress>(
  LearnProgressNotifier.new,
  name: 'LearnProgressProvider',
);

class LearnProgressNotifier() extends AsyncNotifier<LearnProgress> {
  static final _logger = Logger('LearnProgress');

  /// The last exchange with the server. They are made one after the other, so that none brings back
  /// what another one has just changed.
  Future<void> _lastExchange = Future.value();

  @override
  Future<LearnProgress> build() async {
    final isSignedIn = ref.watch(authControllerProvider.select((user) => user != null));
    final storage = await ref.watch(learnProgressStorageProvider.future);
    final progress = await storage.fetch();
    if (isSignedIn) unawaited(_sync(storage));
    return progress;
  }

  /// Saves [score] for the level at [levelIndex] of [stage], if it improves on the saved one.
  Future<void> saveScore(LearnStage stage, int levelIndex, int score) async {
    await future;
    final storage = await ref.read(learnProgressStorageProvider.future);
    await storage.saveScore(stageKey: stage.key, levelId: stage.levelId(levelIndex), score: score);
    if (!ref.mounted) return;
    state = AsyncData(state.requireValue.withScore(stage, levelIndex, score));
    if (_isSignedIn) await _exchange(() => _push(storage));
  }

  /// Forgets the scores, also those of the account.
  ///
  /// Throws and keeps them if the server cannot be reached.
  Future<void> reset() async {
    final storage = await ref.read(learnProgressStorageProvider.future);
    await _lastExchange;
    if (_isSignedIn) await ref.read(learnRepositoryProvider).reset();
    await storage.reset();
    state = const AsyncData(LearnProgress.empty);
  }

  bool get _isSignedIn => ref.read(authControllerProvider) != null;

  Future<void> _sync(LearnProgressStorage storage) => _exchange(() async {
    await _push(storage);
    await storage.replaceSynced(await ref.read(learnRepositoryProvider).getScores());
    final progress = await storage.fetch();
    if (ref.mounted) state = AsyncData(progress);
  });

  Future<void> _push(LearnProgressStorage storage) async {
    final scores = await storage.fetchUnsynced();
    if (scores.isEmpty) return;
    await ref.read(learnRepositoryProvider).saveScores(scores);
    await storage.markSynced(scores);
  }

  /// Runs [exchange] after the previous one. What fails is sent again with the next one.
  Future<void> _exchange(Future<void> Function() exchange) =>
      _lastExchange = _lastExchange.then((_) async {
        if (!ref.mounted) return;
        try {
          await exchange();
        } catch (e, st) {
          _logger.warning('Could not sync the learn progress', e, st);
        }
      });
}
