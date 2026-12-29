import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'ongoing_game.freezed.dart';

@freezed
sealed class const OngoingGame._() with _$OngoingGame {
  factory({
    required GameId id,
    required GameFullId fullId,
    required Side orientation,
    required String sfen,
    required Perf perf,
    required Variant variant,
    LightUser? opponent,
    required bool isMyTurn,
    int? opponentRating,
    bool? opponentProvisional,
    int? opponentAiLevel,
    String? opponentAiCode,
    MoveOrDrop? lastMove,
    int? secondsLeft,
  }) = _OngoingGame;

  /// Whether the game has a clock, which its perf tells for the standard variant.
  bool get isRealTime => perf != Perf.correspondence;

  factory fromServerJson(Map<String, dynamic> json) {
    return _ongoingGameFromPick(pick(json).required());
  }
}

IList<OngoingGame> ongoingGamesFromServerJson(Map<String, dynamic> json) {
  final list = json['nowPlaying'];
  if (list is! List<dynamic>) {
    throw Exception('Could not read json object as {nowPlaying: []}');
  }
  return list.map((e) => OngoingGame.fromServerJson(e as Map<String, dynamic>)).toIList();
}

OngoingGame _ongoingGameFromPick(RequiredPick pick) {
  return OngoingGame(
    id: GameId(pick('gameId').asStringOrThrow()),
    fullId: GameFullId(pick('fullId').asStringOrThrow()),
    orientation: pick('color').asSideOrThrow(),
    sfen: pick('sfen').asStringOrThrow(),
    // Empty before the first move.
    lastMove: pick('lastMove').asUsiMoveOrNull(),
    perf: pick('perf').asPerfOrThrow(),
    variant: pick('variant').asVariantOrThrow(),
    opponent: pick('opponent').asLightUserOrNull(),
    opponentRating: pick('opponent', 'rating').asIntOrNull(),
    opponentProvisional: pick('opponent', 'prov').asBoolOrNull(),
    opponentAiLevel: pick('opponent', 'ai').asIntOrNull(),
    opponentAiCode: pick('opponent', 'aiCode').asStringOrNull(),
    secondsLeft: pick('secondsLeft').asIntOrNull(),
    isMyTurn: pick('isMyTurn').asBoolOrThrow(),
  );
}
