import 'dart:math';

import 'package:dartshogi/dartshogi.dart';

/// Settings of a real time clock, in seconds.
class const ClockConfig({
  required final int limit,
  final int increment = 0,
  final int byoyomi = 0,
  final int periods = 1,
}) {
  /// Of `limit+increment|byoyomi(periods)`, all but the limit optional: `300+0|30(1)`.
  static ClockConfig? parse(String text) {
    final match = RegExp(r'^(\d+)(?:[+ ](\d+))?(?:\|(\d+)(?:\((\d+)\))?)?$').firstMatch(text);
    if (match == null) return null;
    int number(int group, int orElse) => int.parse(match.group(group) ?? '$orElse');
    return ClockConfig(
      limit: number(1, 0),
      increment: number(2, 0),
      byoyomi: number(3, 0),
      periods: number(4, 1),
    );
  }

  int get periodsTotal => byoyomi > 0 ? max(periods, 1) : 0;

  int get estimatedTotal => limit + 60 * increment + 25 * periodsTotal * byoyomi;

  /// As lishogi writes it: `5+3|30(2x)`.
  String get show {
    final minutes = limit % 60 == 0 ? '${limit ~/ 60}' : (limit / 60).toStringAsFixed(1);
    final byo = periodsTotal > 1 ? '|$byoyomi(${periodsTotal}x)' : '|$byoyomi';
    return '$minutes+$increment${byoyomi > 0 ? byo : ''}';
  }
}

/// What a player has left: the time of the current period if some are [periods] spent, in
/// centiseconds.
typedef TimeLeft = ({int time, int periods});

/// The clock of a game with an increment and periods of byoyomi, as `Clock.scala` of scalashogi.
class GameClock(final ClockConfig config, var Side turn) {
  this {
    // Without a main time, the players begin in byoyomi or with one increment.
    final (time, periods) = config.limit > 0
        ? (config.limit, 0)
        : config.byoyomi > 0
        ? (max(config.byoyomi, 5), 1)
        : (max(config.increment, 5), 0);
    _left = {for (final side in Side.values) side: (time: time * 100, periods: periods)};
  }

  late final Map<Side, TimeLeft> _left;

  /// The players who gave up half of their time, the increment and the byoyomi.
  final _berserk = <Side>{};

  /// When the player to move began to think, null if the clock is stopped.
  DateTime? _since;

  bool get isRunning => _since != null;

  int get _byoyomi => config.byoyomi * 100;

  int get _elapsed =>
      _since == null ? 0 : max(DateTime.now().difference(_since!).inMilliseconds ~/ 10, 0);

  int _periodsLeft(Side side) =>
      _berserk.contains(side) ? 0 : max(config.periodsTotal - _left[side]!.periods, 0);

  /// How many more periods [side] entered after thinking for [elapsed].
  int _periodsEntered(Side side, int elapsed) {
    final over = elapsed - _left[side]!.time;
    return over >= 0 && _byoyomi > 0 ? min(over ~/ _byoyomi + 1, _periodsLeft(side)) : 0;
  }

  TimeLeft left(Side side) {
    final elapsed = side == turn ? _elapsed : 0;
    final entered = _periodsEntered(side, elapsed);
    return (
      time: max(_left[side]!.time - elapsed + _byoyomi * entered, 0),
      periods: _left[side]!.periods + entered,
    );
  }

  /// How long until the flag of the player to move falls, negative once it did.
  int get centisToFlag => _left[turn]!.time + _periodsLeft(turn) * _byoyomi - _elapsed;

  bool isOutOfTime(Side side, {int graceCentis = 0}) =>
      isRunning && side == turn && centisToFlag + graceCentis <= 0;

  void start() => _since = DateTime.now();

  void stop() {
    _left[turn] = left(turn);
    _since = null;
  }

  /// The player moved. [lagCentis] of the time it took is given back.
  ///
  /// Returns false if the flag fell before the move.
  bool step({int lagCentis = 0, bool gameActive = true}) {
    final side = turn;
    if (isRunning) {
      final spent = max(_elapsed - lagCentis, 0);
      final (:time, :periods) = _left[side]!;
      if (spent >= time + _periodsLeft(side) * _byoyomi) {
        _left[side] = (time: 0, periods: max(config.periodsTotal, periods));
        return false;
      }
      final entered = _periodsEntered(side, spent);
      _left[side] = periods > 0 || entered > 0
          ? (time: max(time - spent, _byoyomi), periods: periods + entered)
          : (
              time:
                  time -
                  spent +
                  (gameActive && !_berserk.contains(side) ? config.increment * 100 : 0),
              periods: 0,
            );
      _since = gameActive ? DateTime.now() : null;
    }
    turn = side.opposite;
    return true;
  }

  /// Returns the time that [side] loses for it.
  int goBerserk(Side side) {
    _berserk.add(side);
    final ClockConfig(:limit, :increment, :byoyomi) = config;
    final penalty = limit < 60 * increment || limit < 25 * byoyomi ? 0 : limit * 50;
    addTime(side, -penalty);
    return penalty;
  }

  void addTime(Side side, int centis) {
    final (:time, :periods) = _left[side]!;
    _left[side] = (time: time + centis, periods: periods);
  }

  /// Sets what a player has left, to see the end of a game without waiting for it.
  void setLeft(Side side, {required int centis, int? periods}) {
    _left[side] = (time: centis, periods: periods ?? _left[side]!.periods);
    if (side == turn && isRunning) _since = DateTime.now();
  }

  /// A move was taken back: [side] has to move again, with the time there was.
  void rewind(Side side, TimeLeft? timeLeft) {
    turn = side;
    if (timeLeft != null) _left[side] = timeLeft;
    if (isRunning) _since = DateTime.now();
  }
}
