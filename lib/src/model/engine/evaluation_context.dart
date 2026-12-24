import 'package:dartshogi/dartshogi.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';

part 'evaluation_context.freezed.dart';

@freezed
sealed class EvaluationContext with _$EvaluationContext {
  const factory({
    /// Identifier to associate the evaluation with a game, puzzle, study, etc.
    required StringId id,
    required Variant variant,
    required Position initialPosition,

    /// The level of the computer, for a game against it. It decides which engine plays the game, and
    /// that engine also evaluates it, so that only one has to be kept in memory.
    StockfishLevel? opponentLevel,
  }) = _EvaluationContext;
}
