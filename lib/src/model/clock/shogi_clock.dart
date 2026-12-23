import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/src/model/clock/byoyomi_countdown.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/utils/monotonic_time.dart';

const _emergencyDelay = Duration(seconds: 20);
const _tickDelay = Duration(milliseconds: 100);

/// [nextEmergency] is a [ShogiClock.now] timestamp.
typedef _EmergencyState = ({bool shouldTriggerEmergencyCallback, Duration? nextEmergency});

/// A shogi clock, with byoyomi.
///
/// Like the web client's clock, it never subtracts time in steps: the active side's clock is always
/// computed from its state when the clock started and the time elapsed since. Ticks only publish it
/// to [sente] and [gote], on the boundaries of the time shown, and check whether the active side
/// entered a new period or ran out of time.
///
/// Time is measured with [now], a monotonic clock, so a change to the device time does not affect
/// the clock.
class ShogiClock({
  required SideClock sente,
  required SideClock gote,

  /// The length of a byoyomi period, zero without byoyomi.
  Duration byoyomi = Duration.zero,

  /// The number of byoyomi periods each side has.
  int totalPeriods = 0,

  /// The threshold at which the clock will call [onEmergency] if provided.
  final Duration? emergencyThreshold,

  /// Callback when the active side has used all its time and periods.
  var VoidCallback? onFlag,

  /// Called when one clock timers reaches the emergency threshold.
  final void Function(Side activeSide)? onEmergency,

  /// Called when the active side enters byoyomi or uses up a period while there is another one.
  final void Function(Side activeSide)? onNewPeriod,

  /// Called at each second of a byoyomi period of the active side, see [ByoyomiCountdown].
  final void Function(Side activeSide, int secondsLeft)? onByoyomiSecond,

  /// The time source: [monotonicNow] keeps counting while the device is asleep, [stopwatchNow]
  /// stops on Android.
  final Duration Function() now = monotonicNow,
}) {
  this : _activeSide = Side.sente;

  Timer? _timer;

  final _byoyomiCountdown = ByoyomiCountdown();

  /// When the active side started counting down, after the start delay, as a [now] timestamp: it
  /// can be in the future.
  Duration? _lastStarted;

  /// The active side's clock at [_lastStarted].
  SideClock _clockAtStart = sente;
  _EmergencyState _senteEmergencyState = (
    shouldTriggerEmergencyCallback: true,
    nextEmergency: null,
  );
  _EmergencyState _goteEmergencyState = (shouldTriggerEmergencyCallback: true, nextEmergency: null);

  final ValueNotifier<SideClock> _sente = ValueNotifier(sente);
  final ValueNotifier<SideClock> _gote = ValueNotifier(gote);
  Duration _senteByoyomi = byoyomi;
  Duration _goteByoyomi = byoyomi;
  int _sentePeriods = totalPeriods;
  int _gotePeriods = totalPeriods;
  Side _activeSide;

  bool get isRunning {
    return _lastStarted != null;
  }

  /// The current clock of sente.
  ValueListenable<SideClock> get sente => _sente;

  /// The current clock of gote.
  ValueListenable<SideClock> get gote => _gote;

  /// The current clock of the active side.
  ValueListenable<SideClock> get active => _active;

  /// Returns the current active side.
  Side get activeSide => _activeSide;

  /// The number of byoyomi periods [side] has in the game, none after going berserk.
  int totalPeriodsOf(Side side) => side == Side.sente ? _sentePeriods : _gotePeriods;

  /// The length of a byoyomi period of [side], zero without byoyomi.
  Duration byoyomiOf(Side side) => side == Side.sente ? _senteByoyomi : _goteByoyomi;

  set _activeSideEmergencyState(_EmergencyState state) {
    if (_activeSide == Side.sente) {
      _senteEmergencyState = state;
    } else {
      _goteEmergencyState = state;
    }
  }

  _EmergencyState get _activeSideEmergencyState =>
      _activeSide == Side.sente ? _senteEmergencyState : _goteEmergencyState;

  /// Sets the clocks of both sides.
  void setClocks({SideClock? sente, SideClock? gote}) {
    if (sente != null) setClock(Side.sente, sente);
    if (gote != null) setClock(Side.gote, gote);
  }

  /// Sets the clock of the given side.
  ///
  /// The time of a running side is its time left now: the time it ran so far is not subtracted
  /// from it again.
  void setClock(Side side, SideClock clock) {
    if (isRunning && side == _activeSide) {
      // Keep [_lastStarted], from which the think time is measured.
      _clockAtStart = clock.copyWith(timeLeft: clock.timeLeft + _elapsed);
      _scheduleTick();
    }
    _notifierOf(side).value = clock;
  }

  /// Gives time to [side].
  ///
  /// The server can cover used periods with the time given: [spentPeriods] is the number of periods
  /// used after that. A period refunded that way is taken from the time.
  void giveTime(Side side, Duration time, {int? spentPeriods}) {
    final clock = isRunning && side == _activeSide ? _current : _notifierOf(side).value;
    final spent = spentPeriods ?? clock.spentPeriods;
    final timeLeft = clock.timeLeft + time + byoyomiOf(side) * (spent - clock.spentPeriods);
    setClock(
      side,
      SideClock(timeLeft: timeLeft.isNegative ? Duration.zero : timeLeft, spentPeriods: spent),
    );
  }

  /// Takes the byoyomi of [side], who went berserk.
  void removePeriods(Side side) => setByoyomi(side, Duration.zero, periods: 0);

  /// Changes the byoyomi of [side], and the number of [periods] it has in the game.
  void setByoyomi(Side side, Duration byoyomi, {required int periods}) {
    if (side == Side.sente) {
      _senteByoyomi = byoyomi;
      _sentePeriods = periods;
    } else {
      _goteByoyomi = byoyomi;
      _gotePeriods = periods;
    }
  }

  /// Starts the clock and switch to the given side.
  ///
  /// Trying to start an already running clock on the same side is a no-op.
  ///
  /// The [delay] parameter can be used to add a delay before the clock starts counting down. This
  /// is useful for lag compensation.
  ///
  /// Returns the think time of the active side before switching or `null` if the clock is not
  /// running.
  Duration? startSide(Side side, {Duration? delay}) {
    if (isRunning && _activeSide == side) {
      return _thinkTime;
    }
    final thinkTime = isRunning ? stop() : null;
    _activeSide = side;
    start(delay: delay);
    return thinkTime;
  }

  /// Credits the side that just moved: a full period in byoyomi, else the [increment].
  void creditMove(Side side, {Duration increment = Duration.zero}) {
    setClock(
      side,
      _notifierOf(side).value.afterMove(byoyomi: byoyomiOf(side), increment: increment),
    );
  }

  /// Starts the clock.
  ///
  /// The [delay] parameter can be used to add a delay before the clock starts counting down. This
  /// is useful for lag compensation.
  void start({Duration? delay}) {
    if (isRunning) stop();
    _byoyomiCountdown.reset();
    _lastStarted = now() + (delay ?? Duration.zero);
    _clockAtStart = _active.value;
    _scheduleTick();
  }

  /// Pauses the clock.
  ///
  /// Returns the current think time for the active side.
  Duration stop() {
    _timer?.cancel();
    if (!isRunning) return Duration.zero;
    _active.value = _current;
    final thinkTime = _thinkTime!;
    _lastStarted = null;
    return thinkTime;
  }

  void dispose() {
    _timer?.cancel();
    _sente.dispose();
    _gote.dispose();
  }

  /// Returns the current think time for the active side, negative during the start delay.
  Duration? get _thinkTime {
    if (_lastStarted == null) {
      return null;
    }
    return now() - _lastStarted!;
  }

  /// The time the active side has run since [_lastStarted], zero during the start delay.
  Duration get _elapsed {
    final thinkTime = _thinkTime;
    return thinkTime == null || thinkTime.isNegative ? Duration.zero : thinkTime;
  }

  /// The active side's clock now.
  SideClock get _current => _clockAtStart.run(
    _elapsed,
    byoyomi: byoyomiOf(_activeSide),
    totalPeriods: totalPeriodsOf(_activeSide),
  );

  ValueNotifier<SideClock> _notifierOf(Side side) => side == Side.sente ? _sente : _gote;

  ValueNotifier<SideClock> get _active => _notifierOf(_activeSide);

  /// Schedules the next tick when the time shown changes: after the start delay, at the next
  /// [_tickDelay] boundary of the time left.
  void _scheduleTick() {
    _timer?.cancel();
    final untilStart = _lastStarted! - now();
    final sinceBoundary = Duration(
      microseconds: _current.timeLeft.inMicroseconds % _tickDelay.inMicroseconds,
    );
    final delay =
        (untilStart.isNegative ? Duration.zero : untilStart) +
        (sinceBoundary == Duration.zero ? _tickDelay : sinceBoundary);
    // Timers wait whole milliseconds, rounded down: round up, so that the tick does not come just
    // before the boundary, from where it would schedule zero-length timers until the boundary.
    _timer = Timer(Duration(milliseconds: (delay.inMicroseconds + 999) ~/ 1000), _tick);
  }

  void _tick() {
    final spentBefore = _active.value.spentPeriods;
    _active.value = _current;
    if (_active.value.spentPeriods > spentBefore) {
      onNewPeriod?.call(_activeSide);
    }
    if (_byoyomiCountdown.update(_active.value) case final secondsLeft?) {
      onByoyomiSecond?.call(_activeSide, secondsLeft);
    }
    _checkEmergency();
    if (_active.value.isOutOfTime(totalPeriods: totalPeriodsOf(_activeSide))) {
      onFlag?.call();
    }
    // [onFlag] may have stopped the clock.
    if (isRunning) {
      _scheduleTick();
    }
  }

  void _checkEmergency() {
    final timeLeft = _active.value.timeLeft;
    if (emergencyThreshold != null &&
        timeLeft <= emergencyThreshold! &&
        _activeSideEmergencyState.shouldTriggerEmergencyCallback &&
        (_activeSideEmergencyState.nextEmergency == null ||
            _activeSideEmergencyState.nextEmergency! < now())) {
      _activeSideEmergencyState = (
        shouldTriggerEmergencyCallback: false,
        nextEmergency: now() + _emergencyDelay,
      );
      onEmergency?.call(_activeSide);
    } else if (emergencyThreshold != null && timeLeft > emergencyThreshold! * 1.5) {
      _activeSideEmergencyState = (
        shouldTriggerEmergencyCallback: true,
        nextEmergency: _activeSideEmergencyState.nextEmergency,
      );
    }
  }
}
