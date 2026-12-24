import 'package:lichess_mobile/src/model/engine/engine_spec.dart';

/// The levels of the computer. Level 1 is the easiest, level 10 is the hardest.
///
/// They are the ones of lishogi (`server-config.json` in shoginet), for both of its engines. The depth,
/// more than the time, limits the lower ones: they are as strong on any device.
enum StockfishLevel({
  /// The skill level of Fairy-Stockfish, from -20 to 20.
  ///
  /// Under 20, the engine picks its move at random among its best candidates, and the lower the
  /// level the worse the move can be.
  required final int skill,

  /// How long Fairy-Stockfish may think about a move.
  required final Duration searchTime,

  /// How many moves ahead Fairy-Stockfish may look.
  required final int depth,

  /// The limits of YaneuraOu, or null at the levels it does not play.
  final ({Duration searchTime, int depth})? yaneuraOuLimit,
}) {
  level1(skill: -9, searchTime: Duration(milliseconds: 50), depth: 5),
  level2(skill: -5, searchTime: Duration(milliseconds: 100), depth: 5),
  level3(skill: -1, searchTime: Duration(milliseconds: 150), depth: 5),
  level4(skill: 3, searchTime: Duration(milliseconds: 200), depth: 5),
  level5(
    skill: 6,
    searchTime: Duration(milliseconds: 300),
    depth: 5,
    yaneuraOuLimit: (searchTime: Duration(milliseconds: 300), depth: 2),
  ),
  level6(
    skill: 9,
    searchTime: Duration(milliseconds: 400),
    depth: 5,
    yaneuraOuLimit: (searchTime: Duration(milliseconds: 400), depth: 4),
  ),
  level7(
    skill: 12,
    searchTime: Duration(milliseconds: 500),
    depth: 8,
    yaneuraOuLimit: (searchTime: Duration(milliseconds: 500), depth: 8),
  ),
  level8(
    skill: 15,
    searchTime: Duration(milliseconds: 1000),
    depth: 13,
    yaneuraOuLimit: (searchTime: Duration(milliseconds: 1000), depth: 13),
  ),
  level9(
    skill: 18,
    searchTime: Duration(milliseconds: 1500),
    depth: 17,
    yaneuraOuLimit: (searchTime: Duration(milliseconds: 1500), depth: 17),
  ),
  level10(
    skill: 20,
    searchTime: Duration(milliseconds: 2000),
    depth: 22,
    yaneuraOuLimit: (searchTime: Duration(milliseconds: 2500), depth: 22),
  );

  /// The display level number (1-10).
  int get level => index + 1;

  /// The default level for new games.
  static const defaultLevel = StockfishLevel.level3;
}

/// The engine that plays at the [level] of a game on the server, in standard shogi. An unusual initial
/// position may call for the other one: see [engineSpecFor].
EngineSpec engineOfLevel(int level) =>
    StockfishLevel.values.elementAtOrNull(level - 1)?.yaneuraOuLimit != null
    ? const YaneuraOuSpec()
    : const StockfishSpec.fairy();
