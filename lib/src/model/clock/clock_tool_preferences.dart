import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'clock_tool_preferences.freezed.dart';
part 'clock_tool_preferences.g.dart';

final clockToolPreferencesProvider = NotifierProvider<ClockToolPreferences, ClockToolPrefs>(
  ClockToolPreferences.new,
  name: 'ClockToolPreferencesProvider',
);

class ClockToolPreferences()
    extends Notifier<ClockToolPrefs>
    with SessionPreferencesStorage<ClockToolPrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.clockTool;

  @override
  ClockToolPrefs defaults({LightUser? user}) => ClockToolPrefs.defaults;

  @override
  ClockToolPrefs fromJson(Map<String, dynamic> json) => ClockToolPrefs.fromJson(json);

  @override
  ClockToolPrefs build() {
    return fetch();
  }

  /// Sets both clocks to the same [clockConfig] and remembers it as the last
  /// global choice (used to seed the global clock settings modal).
  Future<void> setClockConfig(ClockConfig clockConfig) {
    return save(
      state.copyWith(
        clockConfig: clockConfig,
        topClockConfig: clockConfig,
        bottomClockConfig: clockConfig,
      ),
    );
  }

  Future<void> setTopClockConfig(ClockConfig clockConfig) {
    return save(state.copyWith(topClockConfig: clockConfig));
  }

  Future<void> setBottomClockConfig(ClockConfig clockConfig) {
    return save(state.copyWith(bottomClockConfig: clockConfig));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const ClockToolPrefs._() with _$ClockToolPrefs implements Serializable {
  const factory({
    /// The last time control chosen from the global settings modal (which sets
    /// both clocks at once). Used to seed that modal's sliders, so that editing a
    /// single clock does not change what the global modal shows.
    required ClockConfig clockConfig,
    required ClockConfig topClockConfig,
    required ClockConfig bottomClockConfig,
  }) = _ClockToolPrefs;

  static const defaults = ClockToolPrefs(
    clockConfig: ClockConfig.defaultSetup,
    topClockConfig: ClockConfig.defaultSetup,
    bottomClockConfig: ClockConfig.defaultSetup,
  );

  factory fromJson(Map<String, dynamic> json) {
    try {
      final prefs = _$ClockToolPrefsFromJson(json);
      return prefs.copyWith(
        clockConfig: prefs.clockConfig.forSetup(keepIncrement: true),
        topClockConfig: prefs.topClockConfig.forSetup(keepIncrement: true),
        bottomClockConfig: prefs.bottomClockConfig.forSetup(keepIncrement: true),
      );
    } catch (_) {
      return defaults;
    }
  }
}
