import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';

Duration s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

void main() {
  const byoyomi = Duration(seconds: 10);

  SideClock run(SideClock clock, num seconds, {int totalPeriods = 3}) =>
      clock.run(s(seconds), byoyomi: byoyomi, totalPeriods: totalPeriods);

  group('SideClock.run', () {
    test('uses the main time first', () {
      expect(run(SideClock(timeLeft: s(60)), 20), SideClock(timeLeft: s(40)));
    });

    test('enters byoyomi when the main time is over', () {
      expect(run(SideClock(timeLeft: s(5)), 8), SideClock(timeLeft: s(7), spentPeriods: 1));
    });

    test('enters byoyomi exactly at zero', () {
      expect(run(SideClock(timeLeft: s(5)), 5), SideClock(timeLeft: s(10), spentPeriods: 1));
    });

    test('uses several periods for a long think', () {
      expect(run(SideClock(timeLeft: s(5)), 28), SideClock(timeLeft: s(7), spentPeriods: 3));
    });

    test('runs out of time once every period is used', () {
      final clock = run(SideClock(timeLeft: s(5)), 36);
      expect(clock, const SideClock(timeLeft: Duration.zero, spentPeriods: 3));
      expect(clock.isOutOfTime(totalPeriods: 3), isTrue);
      expect(run(SideClock(timeLeft: s(5)), 34).isOutOfTime(totalPeriods: 3), isFalse);
    });

    test('has no period without byoyomi', () {
      final clock = SideClock(timeLeft: s(5)).run(s(6), byoyomi: Duration.zero, totalPeriods: 0);
      expect(clock, const SideClock(timeLeft: Duration.zero));
      expect(clock.isOutOfTime(totalPeriods: 0), isTrue);
    });
  });

  group('SideClock.afterMove', () {
    test('adds the increment in main time', () {
      expect(
        SideClock(timeLeft: s(5)).afterMove(byoyomi: byoyomi, increment: s(3)),
        SideClock(timeLeft: s(8)),
      );
    });

    test('gives back a full period in byoyomi, and no increment', () {
      expect(
        SideClock(timeLeft: s(2), spentPeriods: 2).afterMove(byoyomi: byoyomi, increment: s(3)),
        SideClock(timeLeft: s(10), spentPeriods: 2),
      );
    });

    test('keeps the time given by the opponent', () {
      final clock = SideClock(timeLeft: s(17), spentPeriods: 1);
      expect(clock.afterMove(byoyomi: byoyomi, increment: Duration.zero), clock);
    });
  });

  test('a clock without main time starts in the first period', () {
    final clock = SideClock.start(const ClockConfig(0, byoyomi: 10, periods: 3));
    expect(clock, SideClock(timeLeft: s(10), spentPeriods: 1));
    expect(run(clock, 25), SideClock(timeLeft: s(5), spentPeriods: 3));
    expect(run(clock, 30).isOutOfTime(totalPeriods: 3), isTrue);
  });

  test('is restored from JSON', () {
    final clock = SideClock(timeLeft: s(7.25), spentPeriods: 1);
    expect(SideClock.fromJson(clock.toJson()), clock);
  });
}
