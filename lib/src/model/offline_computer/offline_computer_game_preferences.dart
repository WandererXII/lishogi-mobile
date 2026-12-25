import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/offline_computer_game.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'offline_computer_game_preferences.freezed.dart';
part 'offline_computer_game_preferences.g.dart';

final offlineComputerGamePreferencesProvider =
    NotifierProvider<OfflineComputerGamePreferences, OfflineComputerGamePrefs>(
      OfflineComputerGamePreferences.new,
      name: 'OfflineComputerGamePreferencesProvider',
    );

class OfflineComputerGamePreferences()
    extends Notifier<OfflineComputerGamePrefs>
    with PreferencesStorage<OfflineComputerGamePrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.offlineComputerGame;

  @override
  OfflineComputerGamePrefs get defaults => OfflineComputerGamePrefs.defaults;

  @override
  OfflineComputerGamePrefs fromJson(Map<String, dynamic> json) =>
      OfflineComputerGamePrefs.fromJson(json);

  @override
  OfflineComputerGamePrefs build() {
    return fetch();
  }

  Future<void> setStockfishLevel(StockfishLevel level) {
    return save(state.copyWith(stockfishLevel: level));
  }

  Future<void> setSideChoice(SideChoice sideChoice) {
    return save(state.copyWith(sideChoice: sideChoice));
  }

  Future<void> setCasual(bool casual) {
    return save(state.copyWith(casual: casual));
  }

  Future<void> setPracticeMode(bool practiceMode) {
    return save(state.copyWith(practiceMode: practiceMode));
  }

  Future<void> setVariant(Variant variant) {
    return save(state.copyWith(variant: variant));
  }

  Future<void> setClockConfig(ClockConfig clockConfig) {
    return save(state.copyWith(clockConfig: clockConfig));
  }

  Future<void> toggleHideBestMove() {
    return save(state.copyWith(hideBestMove: !state.hideBestMove));
  }

  Future<void> toggleHideEvaluation() {
    return save(state.copyWith(hideEvaluation: !state.hideEvaluation));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const OfflineComputerGamePrefs._()
    with _$OfflineComputerGamePrefs
    implements Serializable {
  const factory({
    @JsonKey(defaultValue: Variant.standard, unknownEnumValue: Variant.standard)
    @Default(Variant.standard)
    Variant variant,
    required StockfishLevel stockfishLevel,
    required SideChoice sideChoice,
    @Default(true) bool casual,
    @Default(false) bool practiceMode,
    @Default(ClockConfig.defaultSetup) ClockConfig clockConfig,
    @Default(false) bool hideBestMove,
    @Default(false) bool hideEvaluation,
  }) = _OfflineComputerGamePrefs;

  static const defaults = OfflineComputerGamePrefs(
    stockfishLevel: StockfishLevel.defaultLevel,
    sideChoice: SideChoice.random,
    casual: true,
    practiceMode: false,
    clockConfig: ClockConfig.defaultSetup,
    hideBestMove: false,
    hideEvaluation: false,
  );

  factory fromJson(Map<String, dynamic> json) {
    try {
      final prefs = _$OfflineComputerGamePrefsFromJson(json);
      return prefs.copyWith(clockConfig: prefs.clockConfig.forSetup());
    } catch (_) {
      return defaults;
    }
  }
}
