import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_preferences.dart';
import 'package:lichess_mobile/src/model/clock/shogi_clock.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:lichess_mobile/src/utils/monotonic_time.dart';

part 'clock_tool_controller.freezed.dart';

enum ClockSide() {
  top,
  bottom;

  ClockSide get opposite => this == ClockSide.top ? ClockSide.bottom : ClockSide.top;

  /// The side of the [ShogiClock] that this one uses.
  Side get side => this == ClockSide.top ? Side.gote : Side.sente;
}

/// A provider for [ClockToolController].
final clockToolControllerProvider = NotifierProvider.autoDispose<ClockToolController, ClockState>(
  ClockToolController.new,
  name: 'ClockToolControllerProvider',
);

class ClockToolController() extends Notifier<ClockState> {
  late ShogiClock _clock;
  final Map<ClockSide, bool> _hasPlayedLowTimeSound = {
    ClockSide.top: false,
    ClockSide.bottom: false,
  };

  @override
  ClockState build() {
    // using read is good enough as config change updates in-memory state which re-renders the ui
    // and prefs are also saved
    final prefs = ref.read(clockToolPreferencesProvider);
    final options = ClockOptions(top: prefs.topClockConfig, bottom: prefs.bottomClockConfig);

    // The clock tool is used over the board, like the other offline clocks: a [Stopwatch], which
    // pauses the game when the device is put to sleep on Android.
    _clock = ShogiClock(
      sente: SideClock.start(options.bottom),
      gote: SideClock.start(options.top),
      onFlag: _onFlagged,
      onNewPeriod: (_) => ref.read(soundServiceProvider).play(Sound.byoyomi),
      onByoyomiSecond: (side, secondsLeft) => ref
          .read(soundServiceProvider)
          .playCountdown(secondsLeft: secondsLeft, period: _clock.byoyomiOf(side).inSeconds),
      now: stopwatchNow,
    );
    _setByoyomi(ClockSide.top, options.top);
    _setByoyomi(ClockSide.bottom, options.bottom);

    _clock.sente.addListener(_checkLowTime);
    _clock.gote.addListener(_checkLowTime);

    ref.onDispose(() {
      _clock.sente.removeListener(_checkLowTime);
      _clock.gote.removeListener(_checkLowTime);
      _clock.dispose();
    });

    return ClockState(
      options: options,
      top: _clock.gote,
      bottom: _clock.sente,
      clockOrientation: ClockOrientation.portraitUp,
    );
  }

  void _setByoyomi(ClockSide player, ClockConfig config) => _clock.setByoyomi(
    player.side,
    Duration(seconds: config.byoyomi),
    periods: config.totalPeriods,
  );

  /// Warns the active player when 10% of the time is left, unless there is a byoyomi: its periods
  /// have their own sound.
  void _checkLowTime() {
    final player = state.activeSide;
    if (player == null || _hasPlayedLowTimeSound[player]!) return;
    final config = state.options.configOf(player);
    if (config.hasByoyomi) return;
    if (state.clockOf(player).value.timeLeft <= config.startTime * 0.1) {
      ref.read(soundServiceProvider).play(Sound.lowTime);
      _hasPlayedLowTimeSound[player] = true;
    }
  }

  void _onFlagged() {
    _clock.stop();
    state = state.copyWith(
      flagged: _clock.activeSide == Side.sente ? ClockSide.bottom : ClockSide.top,
    );
  }

  /// Stops the clock, and flags the active side if it ran out of time before its tick could flag it
  /// (a late timer).
  ///
  /// [ShogiClock] flags only on its ticks, and here the local clock decides who lost on time.
  void _stopClock() {
    if (!_clock.isRunning) return;
    _clock.stop();
    final periods = _clock.totalPeriodsOf(_clock.activeSide);
    if (_clock.active.value.isOutOfTime(totalPeriods: periods)) {
      _onFlagged();
    }
  }

  void onTap(ClockSide player) {
    final started = state.activeSide != null;
    _stopClock();
    if (state.flagged != null) return;
    state = state.copyWith(
      activeSide: player.opposite,
      topMoves: player == ClockSide.top && started ? state.topMoves + 1 : state.topMoves,
      bottomMoves: player == ClockSide.bottom && started
          ? state.bottomMoves + 1
          : state.bottomMoves,
    );
    ref.read(soundServiceProvider).play(Sound.clockPress);
    if (started) {
      _clock.creditMove(
        player.side,
        increment: Duration(seconds: state.options.configOf(player).increment),
      );
    }
    _startActiveSide(player.opposite);
  }

  /// Sets both clocks to [clockConfig].
  void updateOptions(ClockConfig clockConfig) {
    state = state.copyWith(
      options: ClockOptions(top: clockConfig, bottom: clockConfig),
    );
    _resetClocks();
    ref.read(clockToolPreferencesProvider.notifier).setClockConfig(clockConfig);
  }

  /// Sets the clock of one [player], at any time of the game.
  void updateOptionsCustom(ClockConfig config, ClockSide player) {
    // During a game, the time that both clocks are reset to does not change.
    final newConfig = state.started
        ? config.copyWith(time: state.options.configOf(player).time)
        : config;
    if (!state.started) {
      final prefs = ref.read(clockToolPreferencesProvider.notifier);
      switch (player) {
        case .top:
          prefs.setTopClockConfig(config);
        case .bottom:
          prefs.setBottomClockConfig(config);
      }
    }
    state = state.copyWith(
      options: switch (player) {
        .top => state.options.copyWith(top: newConfig),
        .bottom => state.options.copyWith(bottom: newConfig),
      },
    );
    _setByoyomi(player, config);
    _clock.setClock(player.side, SideClock.start(config));
    _hasPlayedLowTimeSound[player] = false;
  }

  void reset() {
    _clock.stop();
    state = state.copyWith(
      activeSide: null,
      flagged: null,
      paused: false,
      topMoves: 0,
      bottomMoves: 0,
    );
    _resetClocks();
  }

  void _resetClocks() {
    for (final player in ClockSide.values) {
      final config = state.options.configOf(player);
      _setByoyomi(player, config);
      _clock.setClock(player.side, SideClock.start(config));
      _hasPlayedLowTimeSound[player] = false;
    }
  }

  void start(ClockSide player) {
    state = state.copyWith(activeSide: player.opposite);
    _startActiveSide(player.opposite);
  }

  void pause() {
    _stopClock();
    if (state.flagged != null) return;
    state = state.copyWith(paused: true);
  }

  void resume() {
    if (state.activeSide case final activeSide?) _startActiveSide(activeSide);
    state = state.copyWith(paused: false);
  }

  void toggleOrientation(ClockOrientation clockOrientation) {
    state = state.copyWith(clockOrientation: clockOrientation);
  }

  void _startActiveSide(ClockSide activeSide) {
    if (state.options.configOf(activeSide).isInfinite) return;
    _clock.startSide(activeSide.side);
  }
}

@freezed
sealed class const ClockOptions._() with _$ClockOptions {
  const factory({required ClockConfig top, required ClockConfig bottom}) = _ClockOptions;

  ClockConfig configOf(ClockSide player) => player == ClockSide.top ? top : bottom;
}

@freezed
sealed class const ClockState._() with _$ClockState {
  const factory({
    required ClockOptions options,
    required ValueListenable<SideClock> top,
    required ValueListenable<SideClock> bottom,
    ClockSide? activeSide,
    ClockSide? flagged,
    @Default(false) bool paused,
    @Default(0) int topMoves,
    @Default(0) int bottomMoves,
    required ClockOrientation clockOrientation,
  }) = _ClockState;

  bool get started => activeSide != null;

  /// Whether the clock of a player is ticking.
  bool get running => started && !paused && flagged == null;

  ValueListenable<SideClock> clockOf(ClockSide player) => player == ClockSide.top ? top : bottom;

  int getMovesCount(ClockSide player) => player == ClockSide.top ? topMoves : bottomMoves;

  bool isPlayersTurn(ClockSide player) => activeSide == player && flagged == null;

  bool isPlayersMoveAllowed(ClockSide player) => isPlayersTurn(player) && !paused;

  bool isActivePlayer(ClockSide player) => isPlayersTurn(player) && !paused;

  bool isFlagged(ClockSide player) => flagged == player;
}

enum ClockOrientation() {
  portraitUp,
  landscapeLeft,
  landscapeRight;

  ClockOrientation get toggle => switch (this) {
    portraitUp => landscapeLeft,
    landscapeLeft => landscapeRight,
    landscapeRight => portraitUp,
  };

  int get quarterTurns => switch (this) {
    portraitUp => 0,
    landscapeLeft => 1,
    landscapeRight => 3,
  };

  int get oppositeQuarterTurns => switch (this) {
    portraitUp => 2,
    landscapeLeft => 3,
    landscapeRight => 1,
  };

  bool get isPortrait => this == portraitUp;
}
