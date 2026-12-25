import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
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

  Future<void> setVariant(Variant variant) {
    return save(state.copyWith(variant: variant));
  }

  Future<void> setClockConfig(ClockConfig clockConfig) {
    return save(state.copyWith(clockConfig: clockConfig));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const OverTheBoardPrefs._() with _$OverTheBoardPrefs implements Serializable {
  static const _defaultClockConfig = ClockConfig(300, byoyomi: 10);

  const factory({
    @JsonKey(defaultValue: Variant.standard, unknownEnumValue: Variant.standard)
    @Default(Variant.standard)
    Variant variant,
    @Default(OverTheBoardPrefs._defaultClockConfig) ClockConfig clockConfig,
  }) = _OverTheBoardPrefs;

  static const defaults = OverTheBoardPrefs(clockConfig: _defaultClockConfig);

  factory fromJson(Map<String, dynamic> json) {
    try {
      final prefs = _$OverTheBoardPrefsFromJson(json);
      return prefs.copyWith(clockConfig: prefs.clockConfig.forSetup(fallback: _defaultClockConfig));
    } catch (e) {
      return defaults;
    }
  }
}
