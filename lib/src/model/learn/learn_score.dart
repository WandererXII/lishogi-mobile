import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';

/// Scoring of the learn levels and stages, from 1 to 3 stars, as lishogi does.

const kLearnMaxScore = 3;

/// The stars for completing [level] with [moves].
int learnLevelScore(LearnLevel level, IList<LearnMove> moves) {
  final late = moves.where((played) => played.side == level.side).length - level.nbMoves;
  return late <= 0
      ? 3
      : late == 1
      ? 2
      : 1;
}

/// The stars of a stage, given the [scores] of all its levels.
int learnStageStars(IList<int> scores) =>
    scores.isEmpty ? 0 : scores.fold(0, (a, b) => a + b) ~/ scores.length;
