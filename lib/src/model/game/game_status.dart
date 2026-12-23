import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';

enum GameStatus(final int value) {
  /// Unknown game status (not handled by the app).
  unknown(-1),

  /// The game is created but not started yet.
  created(10),
  started(20),

  /// The game is adjourned, with a sealed move.
  paused(21),

  /// From here on, the game is finished.
  aborted(25),
  mate(30),
  resign(31),
  stalemate(32),

  /// When a player leaves the game.
  timeout(33),
  draw(34),

  /// When a player runs out of time (clock flags).
  outoftime(35),
  cheat(36),

  /// The player did not make the first move in time.
  noStart(37),

  /// We don't know why the game ended.
  unknownFinish(38),

  /// A king reached the last rank safely, in the variants where it wins.
  tryRule(39),

  /// The player repeated the position by giving check, which loses.
  perpetualCheck(40),

  /// A player has enough points with their king in the promotion zone.
  impasse27(41),
  royalsLost(42),
  bareKing(43),

  /// The same position was reached for the fourth time: nobody wins.
  repetition(44),

  /// Giving check wins, in the variant of that name.
  check(45),
  illegalMove(46);

  static final nameMap = IMap(GameStatus.values.asNameMap());

  factory fromResult(GameResult result) => switch (result) {
    .checkmate => mate,
    .stalemate => stalemate,
    .draw => draw,
    .bareKing => bareKing,
    .kingsLost => royalsLost,
    .tryRule => tryRule,
    .impasse27 => impasse27,
    .check => check,
    .repetition => repetition,
    .perpetualCheck => perpetualCheck,
  };
}

extension GameExtension on Pick {
  GameStatus asGameStatusOrThrow() {
    final value = required().value;
    if (value is GameStatus) {
      return value;
    }
    if (value is String) {
      return GameStatus.nameMap[value] ?? GameStatus.unknownFinish;
    } else if (value is Map<String, dynamic>) {
      final name = value['name'];
      if (name is String && GameStatus.nameMap.containsKey(name)) {
        return GameStatus.nameMap[name]!;
      }
      final id = value['id'];
      if (id is int) return _statusFromId(id);
    } else if (value is int) {
      return _statusFromId(value);
    }
    throw PickException.fromPick(this, "can't be casted to GameStatus");
  }

  GameStatus? asGameStatusOrNull() {
    if (value == null) return null;
    try {
      return asGameStatusOrThrow();
    } catch (_) {
      return null;
    }
  }
}

GameStatus _statusFromId(int id) =>
    GameStatus.values.firstWhere((status) => status.value == id, orElse: () => GameStatus.unknown);
