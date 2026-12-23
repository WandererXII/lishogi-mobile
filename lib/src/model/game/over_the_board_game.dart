import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/string.dart';

part 'over_the_board_game.freezed.dart';
part 'over_the_board_game.g.dart';

/// An offline game played in real life by two human players on the same device.
///
/// See [PlayableGame] for a game that is played online.
@Freezed(fromJson: true, toJson: true)
abstract class const OverTheBoardGame._()
    with BaseGame, _$OverTheBoardGame, LocalGame, IndexableSteps {
  factory fromJson(Map<String, dynamic> json) => _$OverTheBoardGameFromJson(json);

  @override
  Player get sente => Player(
    onGame: true,
    user: LightUser(id: UserId(Side.sente.name), name: Side.sente.name.capitalize()),
  );

  @override
  Player get gote => Player(
    onGame: true,
    user: LightUser(id: UserId(Side.gote.name), name: Side.gote.name.capitalize()),
  );

  @override
  Side? get youAre => null;

  @override
  IList<ExternalEval>? get evals => null;

  bool get abortable => playable && !bothPlayersHavePlayed;

  bool get resignable => playable && !abortable;
  bool get drawable => playable && bothPlayersHavePlayed;

  @Assert('steps.isNotEmpty')
  factory({
    required StringId id,
    @JsonKey(fromJson: stepsFromJson, toJson: stepsToJson) required IList<GameStep> steps,
    required GameMeta meta,
    required String? initialSfen,
    required GameStatus status,
    Side? winner,
  }) = _OverTheBoardGame;
}
