import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/local_game_clock.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'over_the_board_preferences.freezed.dart';
part 'over_the_board_preferences.g.dart';

final overTheBoardPreferencesProvider =
    NotifierProvider<OverTheBoardPreferencesNotifier, OverTheBoardPrefs>(
      OverTheBoardPreferencesNotifier.new,
      name: 'OverTheBoardPreferencesProvider',
    );

class OverTheBoardPreferencesNotifier()
    extends Notifier<OverTheBoardPrefs>
    with PreferencesStorage<OverTheBoardPrefs> {
  @override
  @protected
  PrefCategory get prefCategory => PrefCategory.overTheBoard;

  @override
  @protected
  OverTheBoardPrefs get defaults => OverTheBoardPrefs.defaults;

  @override
  OverTheBoardPrefs fromJson(Map<String, dynamic> json) => OverTheBoardPrefs.fromJson(json);

  @override
  OverTheBoardPrefs build() {
    return fetch();
  }

  Future<void> toggleFlipPiecesAfterMove() {
    return save(state.copyWith(flipPiecesAfterMove: !state.flipPiecesAfterMove));
  }

  Future<void> setTimeControlType(TimeControlType type) {
    return save(state.copyWith(timeControlType: type));
  }

  Future<void> setClockConfig(ClockConfig clockConfig) {
    return save(state.copyWith(clockConfig: clockConfig));
  }

  Future<void> toggleBlindfoldMode() {
    return save(state.copyWith(blindfoldMode: !state.blindfoldMode));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const OverTheBoardPrefs._() with _$OverTheBoardPrefs implements Serializable {
  static const _defaultClockConfig = ClockConfig(300, byoyomi: 10);

  const factory({
    required bool flipPiecesAfterMove,
    @Default(TimeControlType.unlimited) TimeControlType timeControlType,
    @Default(OverTheBoardPrefs._defaultClockConfig) ClockConfig clockConfig,
    @Default(false) bool blindfoldMode,
  }) = _OverTheBoardPrefs;

  static const defaults = OverTheBoardPrefs(
    flipPiecesAfterMove: false,
    timeControlType: TimeControlType.unlimited,
    clockConfig: _defaultClockConfig,
    blindfoldMode: false,
  );

  factory fromJson(Map<String, dynamic> json) {
    try {
      return _$OverTheBoardPrefsFromJson(json);
    } catch (e) {
      return defaults;
    }
  }
}
