import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/clock/byoyomi_countdown.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

part 'local_game_clock.freezed.dart';

/// Whether a locally played game is timed or has no time limit at all.
enum TimeControlType() {
  clock,
  unlimited;

  String label(AppLocalizations l10n) => switch (this) {
    TimeControlType.clock => l10n.clock,
    TimeControlType.unlimited => l10n.unlimited,
  };
}

/// The clock of a game played locally on the device: over the board, or against the engine.
///
/// Only one side's time runs at a time, and only once [switchSide] has been called for the first
/// time — so the clock starts on the first move, not when the game is set up.
abstract class LocalGameClock() extends Notifier<LocalGameClockState> {
  final Stopwatch _stopwatch = Stopwatch();
  final _byoyomiCountdown = ByoyomiCountdown();

  Timer? _updateTimer;

  /// The time control the clock starts on, before any game has set it up.
  ClockConfig get defaultClockConfig;

  @override
  LocalGameClockState build() {
    ref.onDispose(() {
      _updateTimer?.cancel();
    });

    _updateTimer = Timer.periodic(const Duration(milliseconds: 100), (_) => _flushElapsed());

    return LocalGameClockState.fromConfig(defaultClockConfig);
  }

  /// Charges the time run since the last reading to the side whose clock is running.
  ///
  /// Called on every tick, but also whenever the clock is about to stop or change hands, so that
  /// the fraction of a tick that has run since the last one is not silently given back.
  void _flushElapsed() {
    final activeSide = state.activeSide;
    if (!_stopwatch.isRunning || activeSide == null) return;

    final before = state.clockOf(activeSide)!;
    final totalPeriods = state.config.totalPeriods;
    final clock = before.run(
      _stopwatch.elapsed,
      byoyomi: state.byoyomi,
      totalPeriods: totalPeriods,
    );
    _stopwatch.reset();

    state = state._withClock(activeSide, clock);

    if (clock.isOutOfTime(totalPeriods: totalPeriods)) {
      state = state.copyWith(flagSide: activeSide);
      return;
    }
    if (clock.spentPeriods > before.spentPeriods) {
      ref.read(soundServiceProvider).play(Sound.byoyomi);
    }
    if (_byoyomiCountdown.update(clock) case final secondsLeft?) {
      ref
          .read(soundServiceProvider)
          .playCountdown(secondsLeft: secondsLeft, period: state.config.byoyomi);
    }
  }

  void setupClock(ClockConfig config, {SideClock? sente, SideClock? gote}) {
    _stopwatch.stop();
    _stopwatch.reset();

    state = LocalGameClockState.fromConfig(config, sente: sente, gote: gote);
  }

  void restart() {
    setupClock(state.config);
  }

  /// Hands the clock over to [newSideToMove].
  ///
  /// If [creditMove] is true the side that just moved gets its increment, or a full period if it is
  /// in byoyomi.
  void switchSide({required Side newSideToMove, required bool creditMove}) {
    if (state.config.isInfinite || state.flagSide != null) return;

    _flushElapsed();
    // Flushing can be what reveals that the side to move has just run out of time.
    if (state.flagSide != null) return;

    final moved = newSideToMove.opposite;
    if (creditMove) {
      state = state._withClock(
        moved,
        state
            .clockOf(moved)!
            .afterMove(
              byoyomi: state.byoyomi,
              increment: Duration(seconds: state.config.increment),
            ),
      );
    }
    state = state.copyWith(activeSide: newSideToMove);

    _byoyomiCountdown.reset();
    _stopwatch.reset();
    _stopwatch.start();
  }

  void onMove({required Side newSideToMove}) {
    switchSide(newSideToMove: newSideToMove, creditMove: state.active);
  }

  void pause() {
    if (_stopwatch.isRunning) {
      _flushElapsed();
      _stopwatch.stop();
      state = state.copyWith(activeSide: null);
    }
  }

  void resume(Side newSideToMove) {
    _stopwatch.reset();
    _stopwatch.start();

    state = state.copyWith(activeSide: newSideToMove);
  }
}

@freezed
sealed class const LocalGameClockState._() with _$LocalGameClockState {
  const factory({
    required ClockConfig config,

    /// The clock of sente, `null` in a game without clock.
    required SideClock? sente,

    /// The clock of gote, `null` in a game without clock.
    required SideClock? gote,
    required Side? activeSide,
    required Side? flagSide,
  }) = _LocalGameClockState;

  factory fromConfig(ClockConfig config, {SideClock? sente, SideClock? gote}) {
    final start = config.isInfinite ? null : SideClock.start(config);

    return LocalGameClockState(
      config: config,
      sente: sente ?? start,
      gote: gote ?? start,
      activeSide: null,
      flagSide: null,
    );
  }

  bool get active => activeSide != null || flagSide != null;

  Duration get byoyomi => Duration(seconds: config.byoyomi);

  SideClock? clockOf(Side side) => side == Side.sente ? sente : gote;

  Duration? timeLeft(Side side) => clockOf(side)?.timeLeft;

  LocalGameClockState _withClock(Side side, SideClock clock) =>
      side == Side.sente ? copyWith(sente: clock) : copyWith(gote: clock);
}
