import 'package:lichess_mobile/src/model/engine/engine_utils.dart';

/// The levels of the computer. Level 1 is the easiest, level 10 is the hardest.
///
/// They are the ones lishogi gives Fairy-Stockfish (`server-config.json` in shoginet). The depth, more
/// than the time, limits the lower ones: they are as strong on any device.
enum StockfishLevel({
  /// The skill level of the engine, from -20 to 20.
  ///
  /// Under 20, the engine picks its move at random among its best candidates, and the lower the
  /// level the worse the move can be.
  required final int skill,

  /// How long the engine may think about a move.
  required final Duration searchTime,

  /// How many moves ahead the engine may look.
  required final int depth,
}) {
  level1(skill: -9, searchTime: Duration(milliseconds: 50), depth: 5),
  level2(skill: -5, searchTime: Duration(milliseconds: 100), depth: 5),
  level3(skill: -1, searchTime: Duration(milliseconds: 150), depth: 5),
  level4(skill: 3, searchTime: Duration(milliseconds: 200), depth: 5),
  level5(skill: 6, searchTime: Duration(milliseconds: 300), depth: 5),
  level6(skill: 9, searchTime: Duration(milliseconds: 400), depth: 5),
  level7(skill: 12, searchTime: Duration(milliseconds: 500), depth: 8),
  level8(skill: 15, searchTime: Duration(milliseconds: 1000), depth: 13),
  level9(skill: 18, searchTime: Duration(milliseconds: 1500), depth: 17),
  level10(skill: 20, searchTime: Duration(milliseconds: 2000), depth: 22);

  /// The display level number (1-10).
  int get level => index + 1;

  /// The default level for new games.
  static const defaultLevel = StockfishLevel.level3;

  /// A short label for the UI.
  String get displayName => '$kEngineDisplayName level $level';
}
