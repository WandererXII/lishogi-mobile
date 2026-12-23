import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';

/// The clock of one player: the time left and the byoyomi periods used so far.
///
/// Once a period is used, [timeLeft] is what is left of that period.
///
/// This is pure arithmetic, which mirrors `modules/game/src/main/clock/Clock.scala` of the server.
@immutable
class const SideClock({required final Duration timeLeft, final int spentPeriods = 0}) {
  /// The clock of a player before the first move.
  factory start(ClockConfig config) =>
      SideClock(timeLeft: config.startTime, spentPeriods: config.startPeriods);

  factory fromJson(Map<String, dynamic> json) => SideClock(
    timeLeft: Duration(microseconds: json['timeLeft'] as int),
    spentPeriods: json['spentPeriods'] as int,
  );

  Map<String, dynamic> toJson() => {
    'timeLeft': timeLeft.inMicroseconds,
    'spentPeriods': spentPeriods,
  };

  /// The clock after running for [elapsed].
  ///
  /// When the time runs out, the player enters the next period, as long as there is one. A think
  /// time longer than a period uses several of them.
  SideClock run(Duration elapsed, {required Duration byoyomi, required int totalPeriods}) {
    final timeLeft = this.timeLeft - elapsed;
    if (timeLeft > Duration.zero) {
      return SideClock(timeLeft: timeLeft, spentPeriods: spentPeriods);
    }

    final periodsLeft = totalPeriods - spentPeriods;
    if (byoyomi <= Duration.zero || periodsLeft <= 0) {
      return SideClock(timeLeft: Duration.zero, spentPeriods: spentPeriods);
    }

    final overrun = -timeLeft.inMicroseconds;
    final periods = (overrun ~/ byoyomi.inMicroseconds + 1).clamp(1, periodsLeft);
    final inPeriod = timeLeft + byoyomi * periods;
    return SideClock(
      timeLeft: inPeriod.isNegative ? Duration.zero : inPeriod,
      spentPeriods: spentPeriods + periods,
    );
  }

  /// The clock once the player has moved: a full period in byoyomi, else the increment is added.
  SideClock afterMove({required Duration byoyomi, required Duration increment}) {
    if (byoyomi > Duration.zero && spentPeriods > 0) {
      // Time given by the opponent can exceed a period, and is kept.
      return timeLeft >= byoyomi ? this : SideClock(timeLeft: byoyomi, spentPeriods: spentPeriods);
    }
    return SideClock(timeLeft: timeLeft + increment, spentPeriods: spentPeriods);
  }

  /// Whether the player has used all their time.
  bool isOutOfTime({required int totalPeriods}) =>
      timeLeft <= Duration.zero && spentPeriods >= totalPeriods;

  /// Whether the player is playing a byoyomi period.
  bool get isInByoyomi => spentPeriods > 0;

  /// The time left, plus that of the periods left.
  Duration total({required Duration byoyomi, required int totalPeriods}) =>
      totalPeriods > spentPeriods ? timeLeft + byoyomi * (totalPeriods - spentPeriods) : timeLeft;

  SideClock copyWith({Duration? timeLeft, int? spentPeriods}) => SideClock(
    timeLeft: timeLeft ?? this.timeLeft,
    spentPeriods: spentPeriods ?? this.spentPeriods,
  );

  @override
  bool operator ==(Object other) =>
      other is SideClock && other.timeLeft == timeLeft && other.spentPeriods == spentPeriods;

  @override
  int get hashCode => Object.hash(timeLeft, spentPeriods);

  @override
  String toString() => 'SideClock($timeLeft, spentPeriods: $spentPeriods)';
}
