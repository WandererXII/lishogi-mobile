import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';

part 'offline_correspondence_game.freezed.dart';
part 'offline_correspondence_game.g.dart';

/// An offline correspondence game.
///
/// This is always a game of the current user, so [youAre], [me] and [opponent]
/// are always guaranteed to be non-null.
@Freezed(fromJson: true, toJson: true)
sealed class const OfflineCorrespondenceGame._()
    with BaseGame, _$OfflineCorrespondenceGame, ServerGame, IndexableSteps
    implements ServerGame {
  @Assert('steps.isNotEmpty')
  factory({
    required GameId id,
    required GameFullId fullId,
    required GameMeta meta,
    @JsonKey(fromJson: stepsFromJson, toJson: stepsToJson) required IList<GameStep> steps,
    CorrespondenceClockData? clock,
    String? initialSfen,
    required bool rated,
    required GameStatus status,
    required Variant variant,
    required Perf perf,
    required Player sente,
    required Player gote,
    required Side? youAre,
    int? daysPerTurn,
    Side? winner,

    /// The move the player made while offline, to send once online.
    @MoveConverter() MoveOrDrop? registeredMove,

    /// The ply of the position in which [registeredMove] was made.
    int? registeredMoveAtPly,
  }) = _CorrespondenceGame;

  factory fromJson(Map<String, dynamic> json) => _$OfflineCorrespondenceGameFromJson(json);

  Side get orientation => youAre!;

  @override
  IList<Duration>? get clocks => null;

  @override
  IList<ExternalEval>? get evals => null;

  Side get sideToMove => lastPosition.turn;

  bool get isMyTurn => sideToMove == youAre;

  Duration? myTimeLeft(DateTime lastModifiedTime) => estimatedTimeLeft(youAre!, lastModifiedTime);

  Duration? estimatedTimeLeft(Side side, DateTime lastModifiedTime) {
    final timeLeft = side == Side.sente ? clock?.sente : clock?.gote;
    if (timeLeft != null) {
      return timeLeft - DateTime.now().difference(lastModifiedTime);
    }
    return null;
  }
}
