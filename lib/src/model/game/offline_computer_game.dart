import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

export 'package:lichess_mobile/src/model/engine/opponent_level.dart';

part 'offline_computer_game.freezed.dart';
part 'offline_computer_game.g.dart';

/// An offline game played against the local engine.
@Freezed(fromJson: true, toJson: true)
abstract class const OfflineComputerGame._()
    with BaseGame, _$OfflineComputerGame, LocalGame, IndexableSteps {
  @Assert('steps.isNotEmpty')
  factory({
    required StringId id,
    required GameMeta meta,
    required String? initialSfen,
    required GameStatus status,
    @JsonKey(fromJson: stepsFromJson, toJson: stepsToJson) required IList<GameStep> steps,

    /// The side the human player is playing as.
    required Side playerSide,

    /// The level the computer plays at.
    required StockfishLevel stockfishLevel,

    /// Whether the game is casual (allows takebacks and hints).
    @Default(true) bool casual,

    /// Whether the game is in practice mode (evaluates player moves and gives feedback).
    @Default(false) bool practiceMode,

    /// The player's data.
    @Default(Player(onGame: true)) Player humanPlayer,

    /// The engine player's data.
    @Default(Player(onGame: true)) Player enginePlayer,

    Side? winner,
  }) = _OfflineComputerGame;

  factory fromJson(Map<String, dynamic> json) => _$OfflineComputerGameFromJson(json);

  @override
  Side? get youAre => playerSide;

  @override
  IList<ExternalEval>? get evals => null;

  /// What decides on the engine of the game, which plays it and evaluates it.
  EvaluationContext get evaluationContext => EvaluationContext(
    id: id,
    variant: meta.variant,
    initialPosition: initialPosition,
    opponentLevel: stockfishLevel,
  );

  bool get abortable => playable && !bothPlayersHavePlayed;

  bool get resignable => playable && !abortable;

  @override
  Player get sente => playerSide == Side.sente ? humanPlayer : enginePlayer;

  @override
  Player get gote => playerSide == Side.gote ? humanPlayer : enginePlayer;
}

Player enginePlayerFor(StockfishLevel level, EngineSpec engine) => Player(
  onGame: true,
  user: LightUser(
    id: const UserId('stockfish'),
    name: '${engine.displayName} level ${level.level}',
    title: 'BOT',
  ),
);
