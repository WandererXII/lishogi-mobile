import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';

void main() {
  group('ClockConfig', () {
    test('Initialization', () {
      const config = ClockConfig(300, increment: 5);
      expect(config.time, 300);
      expect(config.increment, 5);
      expect(config.byoyomi, 0);
      expect(config.totalPeriods, 0);
    });

    test('JSON Serialization', () {
      final json = const ClockConfig(300, increment: 5).toJson();
      expect(json['time'], 300);
      expect(json['increment'], 5);

      final newClockConfig = ClockConfig.fromJson(json);
      expect(newClockConfig.time, 300);
      expect(newClockConfig.increment, 5);

      const byoyomi = ClockConfig(600, byoyomi: 30, periods: 3);
      expect(ClockConfig.fromJson(byoyomi.toJson()), byoyomi);
    });

    test('is read from the payloads of the server', () {
      expect(
        ClockConfig.fromPick(
          pick({'initial': 600, 'increment': 0, 'byoyomi': 30, 'periods': 2}).required(),
        ),
        const ClockConfig(600, byoyomi: 30, periods: 2),
      );
      // challenges and tournaments name the initial time `limit`
      expect(
        ClockConfig.fromPick(pick({'limit': 180, 'increment': 2, 'byoyomi': 0}).required()),
        const ClockConfig(180, increment: 2),
      );
    });

    test('Display Strings', () {
      expect(const ClockConfig(0).display, '∞');
      expect(const ClockConfig(0, increment: 5).display, '0+5');
      expect(const ClockConfig(45, increment: 5).display, '¾+5');
      expect(const ClockConfig(30, increment: 5).display, '½+5');
      expect(const ClockConfig(15, increment: 5).display, '¼+5');
      expect(const ClockConfig(90, increment: 5).display, '1.5+5');
      expect(const ClockConfig(600, increment: 5).display, '10+5');
    });

    test('Display Strings with byoyomi', () {
      expect(ClockConfig.defaultSetup.display, '10|30');
      expect(const ClockConfig(0, byoyomi: 10).display, '0|10');
      expect(const ClockConfig(0, byoyomi: 10, periods: 3).display, '0|10(3x)');
      expect(const ClockConfig(300, increment: 3, byoyomi: 10).display, '5+3|10');
      expect(const ClockConfig(180).display, '3|0');
    });

    // As `estimateTotalSeconds` in the clock of lishogi.
    test('Estimated Duration', () {
      expect(
        const ClockConfig(300, increment: 5).estimatedDuration,
        const Duration(seconds: 300 + 5 * 60),
      );
      expect(
        const ClockConfig(300, byoyomi: 10, periods: 3).estimatedDuration,
        const Duration(seconds: 300 + 25 * 3 * 10),
      );
      expect(const ClockConfig(0).estimatedDuration, Duration.zero);
    });

    test('starts in byoyomi without an initial time', () {
      const byoyomiOnly = ClockConfig(0, byoyomi: 10, periods: 2);
      expect(byoyomiOnly.startsInByoyomi, isTrue);
      expect(byoyomiOnly.startTime, const Duration(seconds: 10));
      expect(byoyomiOnly.startPeriods, 1);

      const mainTime = ClockConfig(60, byoyomi: 10, periods: 2);
      expect(mainTime.startsInByoyomi, isFalse);
      expect(mainTime.startTime, const Duration(minutes: 1));
      expect(mainTime.startPeriods, 0);
    });

    test('rated games have a single period, and either an increment or a byoyomi', () {
      expect(const ClockConfig(300, byoyomi: 10).allowsRated, isTrue);
      expect(const ClockConfig(300, increment: 3).allowsRated, isTrue);
      expect(const ClockConfig(300, byoyomi: 10, periods: 2).allowsRated, isFalse);
      expect(const ClockConfig(300, increment: 3, byoyomi: 10).allowsRated, isFalse);
    });

    test('forSetup always has some time and a single period', () {
      expect(const ClockConfig.infinite().forSetup(), ClockConfig.defaultSetup);
      expect(
        const ClockConfig.infinite().forSetup(fallback: const ClockConfig(300)),
        const ClockConfig(300),
      );
      final onePeriod = const ClockConfig(300, byoyomi: 10, periods: 3).forSetup();
      expect(onePeriod, const ClockConfig(300, byoyomi: 10));
      expect(onePeriod.periods, 1);
      expect(
        const ClockConfig(0, byoyomi: 30, periods: 0).forSetup(),
        const ClockConfig(0, byoyomi: 30),
      );
      // The app does not create games with an increment, only its clock tool has one.
      const withIncrement = ClockConfig(180, increment: 2);
      expect(withIncrement.forSetup(), const ClockConfig(180));
      expect(const ClockConfig(0, increment: 2).forSetup(), ClockConfig.defaultSetup);
      expect(withIncrement.forSetup(keepIncrement: true), withIncrement);
    });

    test('Equality and HashCode', () {
      const config1 = ClockConfig(300, increment: 5);
      const config2 = ClockConfig(300, increment: 5);
      const config3 = ClockConfig(600, increment: 10);

      expect(config1, config2);
      expect(config1.hashCode, config2.hashCode);
      expect(config1, isNot(config3));
      expect(const ClockConfig(300, byoyomi: 10), isNot(const ClockConfig(300)));
      // the number of periods means nothing without a byoyomi
      expect(const ClockConfig(300, periods: 3), const ClockConfig(300));
    });

    test('clockLabelInMinutes Function', () {
      expect(clockLabelInMinutes(0), '0');
      expect(clockLabelInMinutes(45), '¾');
      expect(clockLabelInMinutes(30), '½');
      expect(clockLabelInMinutes(15), '¼');
      expect(clockLabelInMinutes(60), '1');
      expect(clockLabelInMinutes(90), '1.5');
      expect(clockLabelInMinutes(600), '10');
      expect(clockLabelInMinutes(20), '0.33');
      expect(clockLabelInMinutes(63), '1.05');
      expect(clockLabelInMinutes(6000), '100');
    });
  });
}
