import 'dart:math' as math;

import 'package:deep_pick/deep_pick.dart';
import 'package:flutter/widgets.dart';

/// The time control of a game played with a clock: initial time, increment, byoyomi and periods.
///
/// Durations are in seconds, as in the payloads of the server.
@immutable
class ClockConfig implements Comparable<ClockConfig> {
  const new(this.time, {this.increment = 0, this.byoyomi = 0, this.periods = 1})
    : assert(time >= 0 && increment >= 0 && byoyomi >= 0 && periods >= 0);

  /// The time control of a game without a clock.
  const new infinite() : time = 0, increment = 0, byoyomi = 0, periods = 1;

  /// Initial time in seconds.
  final int time;

  /// Seconds added after each move, before entering byoyomi.
  final int increment;

  /// Length of a byoyomi period in seconds.
  final int byoyomi;

  /// Number of byoyomi periods, only meaningful with a [byoyomi]. See [totalPeriods].
  final int periods;

  new fromJson(Map<String, dynamic> json)
    : time = json['time'] as int,
      increment = json['increment'] as int,
      byoyomi = json['byoyomi'] as int? ?? 0,
      periods = json['periods'] as int? ?? 1;

  /// Reads the `initial` (or `limit`), `increment`, `byoyomi` and `periods` of a server payload.
  factory fromPick(RequiredPick pick) => ClockConfig(
    pick('initial').asIntOrNull() ?? pick('limit').asIntOrThrow(),
    increment: pick('increment').asIntOrNull() ?? 0,
    byoyomi: pick('byoyomi').asIntOrNull() ?? 0,
    periods: math.max(1, pick('periods').asIntOrNull() ?? 1),
  );

  Map<String, dynamic> toJson() => {
    'time': time,
    'increment': increment,
    'byoyomi': byoyomi,
    'periods': periods,
  };

  bool get isInfinite => time == 0 && increment == 0 && byoyomi == 0;

  bool get hasByoyomi => byoyomi > 0;

  /// The number of periods a player has, zero without byoyomi.
  int get totalPeriods => hasByoyomi ? math.max(periods, 1) : 0;

  /// Whether the players are in byoyomi from the first move.
  bool get startsInByoyomi => time == 0 && hasByoyomi;

  /// The time on the clock of a player before the first move.
  Duration get startTime => Duration(
    seconds: time > 0
        ? time
        : isInfinite
        ? 0
        : math.max(5, hasByoyomi ? byoyomi : increment),
  );

  /// The number of periods already used before the first move.
  int get startPeriods => startsInByoyomi ? 1 : 0;

  /// Whether the server accepts rated games with this clock: with a single period, and not both a
  /// byoyomi and an increment.
  bool get allowsRated => totalPeriods <= 1 && !(hasByoyomi && increment > 0);

  /// The estimated duration of a game, for 60 moves by each player of which 25 per period are played
  /// in byoyomi.
  Duration get estimatedDuration =>
      Duration(seconds: time + 60 * increment + 25 * totalPeriods * byoyomi);

  /// The remaining time under which the clock warns the player, in a game without byoyomi.
  Duration get emergencyThreshold => Duration(seconds: (time ~/ 8).clamp(10, 90));

  /// The time control as lishogi writes it: `10|30`, `5+3`, `0|10(3x)`, `3|0`.
  String get display {
    if (isInfinite) return '∞';
    final base = increment > 0
        ? '${clockLabelInMinutes(time)}+$increment'
        : clockLabelInMinutes(time);
    if (hasByoyomi) return '$base|$byoyomi${totalPeriods > 1 ? '(${totalPeriods}x)' : ''}';
    return increment > 0 ? base : '$base|0';
  }

  /// This time control as the setup forms of the app offer it: with a clock, a single period and no
  /// increment, unless [keepIncrement] is true.
  ///
  /// For the stored preferences, where a former version of the app may have saved a time control
  /// with several periods or an increment, or without a clock. [fallback] replaces one that leaves
  /// no time.
  ClockConfig forSetup({ClockConfig fallback = defaultSetup, bool keepIncrement = false}) {
    final config = copyWith(periods: 1, increment: keepIncrement ? increment : 0);
    return config.isInfinite ? fallback : config;
  }

  bool get isCustom => !presets.contains(this);

  ClockConfig copyWith({int? time, int? increment, int? byoyomi, int? periods}) => ClockConfig(
    time ?? this.time,
    increment: increment ?? this.increment,
    byoyomi: byoyomi ?? this.byoyomi,
    periods: periods ?? this.periods,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClockConfig &&
          runtimeType == other.runtimeType &&
          time == other.time &&
          increment == other.increment &&
          byoyomi == other.byoyomi &&
          totalPeriods == other.totalPeriods;

  @override
  int get hashCode => Object.hash(time, increment, byoyomi, totalPeriods);

  @override
  String toString() => 'ClockConfig($display)';

  @override
  int compareTo(ClockConfig other) => estimatedDuration.compareTo(other.estimatedDuration);

  /// The time control of the setup forms before the user has chosen one.
  static const defaultSetup = ClockConfig(600, byoyomi: 30);

  /// The time controls of the lobby presets of lishogi.
  static const presets = [
    ClockConfig(180),
    ClockConfig(0, byoyomi: 10),
    ClockConfig(300),
    ClockConfig(600),
    ClockConfig(600, byoyomi: 30),
    ClockConfig(900, byoyomi: 60),
  ];

  // The values the server accepts, in the steps of the setup form of lishogi.

  static const availableTimes = [
    ...[
      0,
      15,
      30,
      45,
      60,
      90,
      120,
      180,
      240,
      300,
      360,
      420,
      480,
      540,
      600,
      660,
      720,
      780,
      840,
      900,
    ],
    ...[960, 1020, 1080, 1140, 1200, 1500, 1800, 2100, 2400, 2700, 3600, 4500, 5400, 6300, 7200],
    ...[8100, 9000, 9900, 10800],
  ];

  static const availableByoyomis = [
    ...[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 25, 30, 35, 40],
    ...[45, 60, 90, 120, 150, 180],
  ];

  static const availableIncrements = availableByoyomis;
}

/// Displays a clock time in minutes from an amount of seconds.
String clockLabelInMinutes(num seconds) {
  switch (seconds) {
    case 0:
      return '0';
    case 45:
      return '¾';
    case 30:
      return '½';
    case 15:
      return '¼';
    default:
      // at most 2 decimals, as lishogi
      return (seconds / 60).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
