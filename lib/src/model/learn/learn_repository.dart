import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// The score of a level, from 1 to 3 stars.
///
/// The levels have the ids of the server, see [LearnStage.levelId].
typedef LearnScore = ({String stageKey, int levelId, int score});

/// A provider for [LearnRepository].
final learnRepositoryProvider = Provider<LearnRepository>((Ref ref) {
  return LearnRepository(ref.watch(lichessClientProvider));
}, name: 'LearnRepositoryProvider');

/// The learn scores of the account.
class const LearnRepository(final Client _client) {
  /// The most scores that the server takes at once.
  static const _maxScores = 200;

  Future<IList<LearnScore>> getScores() => _client.readJson(
    Uri(path: '/learn'),
    headers: {'Accept': 'application/json'},
    mapper: (json) => [
      for (final MapEntry(key: stageKey, value: stage) in pick(
        json,
        'stages',
      ).asMapOrEmpty<String, dynamic>().entries)
        for (final (levelIndex, score) in pick(
          stage,
          'scores',
        ).asListOrEmpty((score) => score.asIntOrThrow()).indexed)
          if (score > 0) (stageKey: stageKey, levelId: levelIndex + 1, score: score),
    ].lock,
  );

  /// Saves the scores that are better than those of the server.
  Future<void> saveScores(IList<LearnScore> scores) async {
    for (var start = 0; start < scores.length; start += _maxScores) {
      await _client.postRead(
        Uri(path: '/learn/scores'),
        body: {
          for (final (i, (:stageKey, :levelId, :score))
              in scores.skip(start).take(_maxScores).indexed) ...{
            'scores[$i].stage': stageKey,
            'scores[$i].level': '$levelId',
            'scores[$i].score': '$score',
          },
        },
      );
    }
  }

  Future<void> reset() => _client.postRead(Uri(path: '/learn/reset'));
}
