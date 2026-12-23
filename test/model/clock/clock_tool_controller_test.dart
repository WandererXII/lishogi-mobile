import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_controller.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_preferences.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

import '../../service/fake_sound_service.dart';

class FakeClockToolPreferences() extends ClockToolPreferences {
  @override
  ClockToolPrefs build() => ClockToolPrefs.defaults;

  @override
  Future<void> setClockConfig(ClockConfig clockConfig) async {
    await Future<void>.delayed(Duration.zero);
    state = state.copyWith(
      clockConfig: clockConfig,
      topClockConfig: clockConfig,
      bottomClockConfig: clockConfig,
    );
  }

  @override
  Future<void> setTopClockConfig(ClockConfig clockConfig) async {
    state = state.copyWith(topClockConfig: clockConfig);
  }
}

void main() {
  ProviderContainer makeClockContainer() {
    final container = ProviderContainer(
      overrides: [
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        clockToolPreferencesProvider.overrideWith(FakeClockToolPreferences.new),
      ],
    );
    final subscription = container.listen(clockToolControllerProvider, (_, _) {});
    addTearDown(subscription.close);
    addTearDown(container.dispose);
    return container;
  }

  test('flag as soon as the time runs out, then ignore taps and pause', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const ClockConfig(1, increment: 2))
        ..start(ClockSide.top);

      async.elapse(const Duration(milliseconds: 550));
      controller.onTap(ClockSide.bottom);
      expect(
        container.read(clockToolControllerProvider).bottom.value.timeLeft,
        const Duration(milliseconds: 2450),
      );

      async.elapse(const Duration(milliseconds: 100));
      controller.onTap(ClockSide.top);

      async.elapse(const Duration(milliseconds: 2449));
      expect(container.read(clockToolControllerProvider).flagged, isNull);
      expect(
        container.read(clockToolControllerProvider).bottom.value.timeLeft,
        const Duration(milliseconds: 100),
      );
      async.elapse(const Duration(milliseconds: 1));
      expect(container.read(clockToolControllerProvider).flagged, ClockSide.bottom);

      controller.onTap(ClockSide.bottom);
      controller.pause();

      final state = container.read(clockToolControllerProvider);
      expect(state.flagged, ClockSide.bottom);
      expect(state.activeSide, ClockSide.bottom);
      expect(state.bottomMoves, 1);
      expect(state.paused, isFalse);
      // no increment after running out of time
      expect(state.bottom.value.timeLeft, Duration.zero);
    });
  });

  test('uses the periods, and flags after the last one', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const ClockConfig(5, byoyomi: 3, periods: 2))
        ..start(ClockSide.top);
      expect(
        container.read(clockToolControllerProvider).bottom.value,
        const SideClock(timeLeft: Duration(seconds: 5)),
      );

      async.elapse(const Duration(seconds: 6));
      expect(
        container.read(clockToolControllerProvider).bottom.value,
        const SideClock(timeLeft: Duration(seconds: 2), spentPeriods: 1),
      );

      // a move gives back the full period
      controller.onTap(ClockSide.bottom);
      expect(
        container.read(clockToolControllerProvider).bottom.value,
        const SideClock(timeLeft: Duration(seconds: 3), spentPeriods: 1),
      );
      async.elapse(const Duration(seconds: 1));
      controller.onTap(ClockSide.top);

      async.elapse(const Duration(seconds: 4));
      expect(
        container.read(clockToolControllerProvider).bottom.value,
        const SideClock(timeLeft: Duration(seconds: 2), spentPeriods: 2),
      );
      expect(container.read(clockToolControllerProvider).flagged, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(container.read(clockToolControllerProvider).flagged, ClockSide.bottom);
      expect(
        container.read(clockToolControllerProvider).top.value,
        const SideClock(timeLeft: Duration(seconds: 4)),
      );
    });
  });

  test('without main time, both sides start in byoyomi', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const ClockConfig(0, byoyomi: 5))
        ..start(ClockSide.top);
      async.elapse(const Duration(seconds: 2));
      controller.pause();
      expect(container.read(clockToolControllerProvider).flagged, isNull);
      expect(container.read(clockToolControllerProvider).paused, isTrue);

      // the time does not run during the pause
      async.elapse(const Duration(seconds: 10));
      controller.resume();
      async.elapse(const Duration(seconds: 1));
      expect(
        container.read(clockToolControllerProvider).bottom.value,
        const SideClock(timeLeft: Duration(seconds: 2), spentPeriods: 1),
      );
      controller.onTap(ClockSide.bottom);

      final state = container.read(clockToolControllerProvider);
      expect(state.flagged, isNull);
      expect(state.activeSide, ClockSide.top);
      expect(state.bottomMoves, 1);
      expect(state.bottom.value, const SideClock(timeLeft: Duration(seconds: 5), spentPeriods: 1));
    });
  });

  test('each side can have its own time control', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const ClockConfig(5))
        ..updateOptionsCustom(const ClockConfig(2, byoyomi: 3), ClockSide.top)
        ..start(ClockSide.bottom);
      async.elapse(const Duration(seconds: 3));
      controller.onTap(ClockSide.top);
      expect(
        container.read(clockToolControllerProvider).top.value,
        const SideClock(timeLeft: Duration(seconds: 3), spentPeriods: 1),
      );
      async.elapse(const Duration(seconds: 5));
      expect(container.read(clockToolControllerProvider).flagged, ClockSide.bottom);

      controller.reset();
      final state = container.read(clockToolControllerProvider);
      expect(state.flagged, isNull);
      expect(state.top.value, const SideClock(timeLeft: Duration(seconds: 2)));
      expect(state.bottom.value, const SideClock(timeLeft: Duration(seconds: 5)));
    });
  });
}
