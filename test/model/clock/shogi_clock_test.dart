import 'package:clock/clock.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/clock/shogi_clock.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/utils/monotonic_time.dart';

void main() {
  test('make clock', () {
    final clock = ShogiClock(
      sente: const SideClock(timeLeft: Duration(seconds: 5)),
      gote: const SideClock(timeLeft: Duration(seconds: 5)),
    );
    expect(clock.isRunning, false);
    expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
    expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
  });

  test('start clock', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      expect(clock.isRunning, true);
    });
  });

  test('clock ticking', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 3));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
    });
  });

  test('stop clock', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      expect(clock.isRunning, true);
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      final thinkTime = clock.stop();
      expect(clock.isRunning, false);
      expect(thinkTime, const Duration(seconds: 1));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
    });
  });

  test('start side', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      final thinkTime = clock.startSide(Side.gote);
      expect(thinkTime, null);
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 4));
    });
  });

  test('start side (running clock)', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      expect(clock.isRunning, true);
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      final thinkTime = clock.startSide(Side.gote);
      expect(thinkTime, const Duration(seconds: 1));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 4));
    });
  });

  test('start side (running clock, same side)', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      expect(clock.isRunning, true);
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      final thinkTime = clock.startSide(Side.sente);
      expect(thinkTime, const Duration(seconds: 1));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 3));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
    });
  });

  test('stop clock between two ticks', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      async.elapse(const Duration(milliseconds: 1050));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      final thinkTime = clock.stop();
      expect(thinkTime, const Duration(milliseconds: 1050));
      // the time elapsed since the last tick is not lost
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 3950));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 3950));
    });
  });

  test('start side (running clock, between two ticks)', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      async.elapse(const Duration(milliseconds: 1050));
      final thinkTime = clock.startSide(Side.gote);
      expect(thinkTime, const Duration(milliseconds: 1050));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 3950));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 3950));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 4));
    });
  });

  test('set times then start side (running clock, between two ticks)', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      async.elapse(const Duration(milliseconds: 1050));
      // e.g. times received from the server: they already account for the elapsed time
      clock.setClocks(
        sente: const SideClock(timeLeft: Duration(seconds: 3)),
        gote: const SideClock(timeLeft: Duration(seconds: 4)),
      );
      clock.startSide(Side.gote);
      expect(clock.sente.value.timeLeft, const Duration(seconds: 3));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 4));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 3));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 3));
    });
  });

  test('start side with delay (running clock)', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      async.elapse(const Duration(seconds: 1));
      clock.startSide(Side.gote, delay: const Duration(milliseconds: 500));
      // the new side does not run down during the delay
      async.elapse(const Duration(milliseconds: 500));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 4));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 4));
    });
  });

  test('start with delay', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start(delay: const Duration(milliseconds: 20));
      expect(clock.isRunning, true);
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(milliseconds: 10));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      // the start delay is reached, but clock not updated yet since tick delay is 100ms
      async.elapse(const Duration(milliseconds: 100));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(milliseconds: 10));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 4900));
      final thinkTime = clock.stop();
      expect(thinkTime, const Duration(milliseconds: 100));
    });
  });

  test('give time', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      clock.giveTime(Side.sente, const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 6));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      clock.giveTime(Side.gote, const Duration(seconds: 1));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 6));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 6));
    });
  });

  test('flag', () {
    fakeAsync((async) {
      int flagCount = 0;
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
        onFlag: () {
          flagCount++;
        },
      );
      clock.start();
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 5));
      expect(flagCount, 1);
      expect(clock.sente.value.timeLeft, Duration.zero);
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));

      // continue ticking and calling onFlag
      async.elapse(const Duration(milliseconds: 200));
      expect(flagCount, 3);
      clock.stop();

      // no more onFlag calls
      async.elapse(const Duration(seconds: 5));
      expect(flagCount, 3);
    });
  });

  test('ticks on the boundaries of the time shown, and flags as soon as the time runs out', () {
    fakeAsync((async) {
      int flagCount = 0;
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(milliseconds: 1050)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
        onFlag: () {
          flagCount++;
        },
      );
      clock.start();
      async.elapse(const Duration(milliseconds: 50));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 1));
      async.elapse(const Duration(milliseconds: 999));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 100));
      expect(flagCount, 0);
      async.elapse(const Duration(milliseconds: 1));
      expect(clock.sente.value.timeLeft, Duration.zero);
      expect(flagCount, 1);
    });
  });

  test('schedules ticks in whole milliseconds, not before the boundaries of the time shown', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(microseconds: 1050700)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      // The Dart VM rounds a timer down to whole milliseconds: 50.7 ms would fire before the
      // boundary.
      expect(async.pendingTimers.single.duration, const Duration(milliseconds: 51));
      async.elapse(const Duration(milliseconds: 51));
      expect(clock.sente.value.timeLeft, const Duration(microseconds: 999700));
      expect(async.pendingTimers.single.duration, const Duration(milliseconds: 100));
    });
  });

  test('set the time of the running side', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
      );
      clock.start();
      async.elapse(const Duration(milliseconds: 1050));
      // e.g. a time received from the server: it already accounts for the elapsed time
      clock.setClock(Side.sente, const SideClock(timeLeft: Duration(milliseconds: 2950)));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 2950));
      async.elapse(const Duration(milliseconds: 50));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 2900));
      clock.giveTime(Side.sente, const Duration(seconds: 2));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 4900));
      async.elapse(const Duration(milliseconds: 100));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 4800));
      // the think time still counts from the start of the turn
      expect(clock.stop(), const Duration(milliseconds: 1200));
      expect(clock.sente.value.timeLeft, const Duration(milliseconds: 4800));
    });
  });

  test('flag callback stopping the clock', () {
    fakeAsync((async) {
      int flagCount = 0;
      late final ShogiClock clock;
      clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 1)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
        onFlag: () {
          flagCount++;
          clock.stop();
        },
      );
      clock.start();
      async.elapse(const Duration(seconds: 1));
      expect(flagCount, 1);
      expect(clock.isRunning, isFalse);

      // the clock does not tick anymore
      async.elapse(const Duration(seconds: 1));
      expect(flagCount, 1);
    });
  });

  test('onEmergency', () {
    fakeAsync((async) {
      int onEmergencyCount = 0;
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 5)),
        gote: const SideClock(timeLeft: Duration(seconds: 5)),
        emergencyThreshold: const Duration(seconds: 2),
        onEmergency: (_) {
          onEmergencyCount++;
        },
      );
      clock.start();
      expect(clock.sente.value.timeLeft, const Duration(seconds: 5));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 2));
      expect(clock.sente.value.timeLeft, const Duration(seconds: 3));
      expect(clock.gote.value.timeLeft, const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 1));
      expect(onEmergencyCount, 1);
      async.elapse(const Duration(milliseconds: 100));
      expect(onEmergencyCount, 1);
    });
  });

  // This bug was caused by the "have we played the emergency sound" flag not being tracked separately per side.
  test('Regression tests for issue #1626', () {
    fakeAsync((async) {
      int onEmergencyCount = 0;
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 60)),
        gote: const SideClock(timeLeft: Duration(seconds: 60)),
        emergencyThreshold: const Duration(seconds: 30),
        onEmergency: (_) {
          onEmergencyCount++;
        },
      );
      clock.start();
      async.elapse(const Duration(seconds: 30));
      expect(onEmergencyCount, 1);

      // Switch to gote. We're above 1.5x the emergency threshold, so this used to reset the flag (for both sides).
      clock.startSide(Side.gote);
      // There's an internal 20s cooldown for the emergency callback, so wait for that.
      async.elapse(const Duration(seconds: 20));
      expect(onEmergencyCount, 1);

      // Switch back to sente, this used to incorrectly play the sound again
      clock.startSide(Side.sente);
      async.elapse(const Duration(milliseconds: 100));
      expect(onEmergencyCount, 1);
    });
  });

  test('measures time with the given time source', () {
    fakeAsync((async) {
      // A time source that counts the time the device is asleep, while timers do not run.
      var asleep = Duration.zero;
      final shogiClock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(minutes: 1)),
        gote: const SideClock(timeLeft: Duration(minutes: 1)),
        now: () => async.elapsed + asleep,
      );
      shogiClock.start();
      async.elapse(const Duration(seconds: 1));
      expect(shogiClock.sente.value.timeLeft, const Duration(seconds: 59));

      asleep += const Duration(seconds: 30);
      async.elapse(const Duration(milliseconds: 100));
      expect(shogiClock.sente.value.timeLeft, const Duration(seconds: 28, milliseconds: 900));
      expect(shogiClock.stop(), const Duration(seconds: 31, milliseconds: 100));
    });
  });

  test('ignores changes to the device time', () {
    fakeAsync((async) {
      final startTime = clock.now();
      // The device time: the fake time, shifted when the test changes the device time.
      var deviceTimeShift = Duration.zero;
      withMonotonicTime(() => async.elapsed, () {
        withClock(Clock(() => startTime.add(async.elapsed + deviceTimeShift)), () {
          int flagCount = 0;
          final shogiClock = ShogiClock(
            sente: const SideClock(timeLeft: Duration(seconds: 5)),
            gote: const SideClock(timeLeft: Duration(seconds: 5)),
            onFlag: () {
              flagCount++;
            },
          );
          shogiClock.start();
          async.elapse(const Duration(seconds: 1));
          expect(shogiClock.sente.value.timeLeft, const Duration(seconds: 4));

          // The device time jumps forward: sente must not lose that time.
          deviceTimeShift += const Duration(minutes: 1);
          async.elapse(const Duration(seconds: 1));
          expect(shogiClock.sente.value.timeLeft, const Duration(seconds: 3));
          expect(flagCount, 0);

          // The device time jumps back: sente must not get its time back, and setting the time
          // must not push the next tick away.
          deviceTimeShift -= const Duration(minutes: 10);
          shogiClock.setClock(Side.sente, const SideClock(timeLeft: Duration(seconds: 3)));
          async.elapse(const Duration(seconds: 1));
          expect(shogiClock.sente.value.timeLeft, const Duration(seconds: 2));

          expect(shogiClock.startSide(Side.gote), const Duration(seconds: 3));
          async.elapse(const Duration(seconds: 1));
          expect(shogiClock.gote.value.timeLeft, const Duration(seconds: 4));

          shogiClock.startSide(Side.sente);
          async.elapse(const Duration(seconds: 2));
          expect(shogiClock.sente.value.timeLeft, Duration.zero);
          expect(flagCount, 1);
        });
      });
    });
  });

  test('announces the seconds of the byoyomi periods', () {
    fakeAsync((async) {
      final seconds = <(Side, int)>[];
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 1)),
        gote: const SideClock(timeLeft: Duration(seconds: 4), spentPeriods: 1),
        byoyomi: const Duration(seconds: 4),
        totalPeriods: 2,
        onByoyomiSecond: (side, secondsLeft) => seconds.add((side, secondsLeft)),
        now: stopwatchNow,
      );
      clock.start();

      async.elapse(const Duration(seconds: 1));
      seconds.clear();
      // Each second comes 0.4 seconds early.
      async.elapse(const Duration(milliseconds: 500));
      expect(seconds, isEmpty);
      async.elapse(const Duration(milliseconds: 200));
      expect(seconds, [(Side.sente, 3)]);
      async.elapse(const Duration(seconds: 3));
      expect(seconds.map((e) => e.$2), [3, 2, 1, 0]);

      // The next period starts over.
      seconds.clear();
      async.elapse(const Duration(seconds: 1, milliseconds: 300));
      expect(seconds.map((e) => e.$2), [4, 3]);

      // And so does the clock of the other side.
      seconds.clear();
      clock.creditMove(Side.sente);
      clock.startSide(Side.gote);
      async.elapse(const Duration(seconds: 1));
      expect(seconds, [(Side.gote, 4), (Side.gote, 3)]);
      clock.dispose();
    });
  });

  test('goes through the periods, then flags', () {
    fakeAsync((async) {
      final periods = <Side>[];
      var flags = 0;
      late final ShogiClock clock;
      clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 3)),
        gote: const SideClock(timeLeft: Duration(seconds: 3)),
        byoyomi: const Duration(seconds: 5),
        totalPeriods: 2,
        onNewPeriod: periods.add,
        onFlag: () {
          flags++;
          clock.stop();
        },
        now: stopwatchNow,
      );
      clock.start();

      async.elapse(const Duration(seconds: 2));
      expect(clock.sente.value, const SideClock(timeLeft: Duration(seconds: 1)));
      expect(periods, isEmpty);

      async.elapse(const Duration(seconds: 3));
      expect(clock.sente.value.spentPeriods, 1);
      expect(clock.sente.value.timeLeft, const Duration(seconds: 3));
      expect(periods, [Side.sente]);

      async.elapse(const Duration(seconds: 5));
      expect(clock.sente.value.spentPeriods, 2);
      expect(periods, [Side.sente, Side.sente]);
      expect(flags, 0);

      async.elapse(const Duration(seconds: 4));
      expect(flags, 1);
      expect(clock.sente.value, const SideClock(timeLeft: Duration.zero, spentPeriods: 2));
      expect(clock.gote.value, const SideClock(timeLeft: Duration(seconds: 3)));
      clock.dispose();
    });
  });

  test('a move in byoyomi gives back a full period, in main time the increment', () {
    fakeAsync((async) {
      final clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 3)),
        gote: const SideClock(timeLeft: Duration(seconds: 3)),
        byoyomi: const Duration(seconds: 5),
        totalPeriods: 2,
      );
      clock.start();
      async.elapse(const Duration(seconds: 1));
      clock.startSide(Side.gote);
      clock.creditMove(Side.sente, increment: const Duration(seconds: 2));
      expect(clock.sente.value, const SideClock(timeLeft: Duration(seconds: 4)));

      async.elapse(const Duration(seconds: 6));
      expect(clock.gote.value, const SideClock(timeLeft: Duration(seconds: 2), spentPeriods: 1));
      clock.startSide(Side.sente);
      clock.creditMove(Side.gote, increment: const Duration(seconds: 2));
      expect(clock.gote.value, const SideClock(timeLeft: Duration(seconds: 5), spentPeriods: 1));
      clock.dispose();
    });
  });

  test('time given can refund periods', () {
    final clock = ShogiClock(
      sente: const SideClock(timeLeft: Duration(seconds: 3), spentPeriods: 2),
      gote: const SideClock(timeLeft: Duration(seconds: 3)),
      byoyomi: const Duration(seconds: 5),
      totalPeriods: 2,
    );
    clock.giveTime(Side.sente, const Duration(seconds: 15), spentPeriods: 0);
    // 3 s left, and 15 s of which 10 s pay the two periods back
    expect(clock.sente.value, const SideClock(timeLeft: Duration(seconds: 8)));
    clock.giveTime(Side.gote, const Duration(seconds: 15));
    expect(clock.gote.value, const SideClock(timeLeft: Duration(seconds: 18)));
    clock.dispose();
  });

  test('a side that goes berserk has no byoyomi any more', () {
    fakeAsync((async) {
      var flags = 0;
      late final ShogiClock clock;
      clock = ShogiClock(
        sente: const SideClock(timeLeft: Duration(seconds: 3)),
        gote: const SideClock(timeLeft: Duration(seconds: 3)),
        byoyomi: const Duration(seconds: 5),
        totalPeriods: 1,
        onFlag: () {
          flags++;
          clock.stop();
        },
      );
      clock
        ..removePeriods(Side.sente)
        ..start();
      expect(clock.totalPeriodsOf(Side.sente), 0);
      expect(clock.totalPeriodsOf(Side.gote), 1);
      async.elapse(const Duration(seconds: 3));
      expect(flags, 1);
      expect(clock.sente.value, const SideClock(timeLeft: Duration.zero));
      clock.dispose();
    });
  });
}
