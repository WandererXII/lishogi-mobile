import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/local_game_clock.dart';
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

  Future<void> setTimeControlType(TimeControlType type) {
    return save(state.copyWith(timeControlType: type));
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

  Future<void> toggleBlindfoldMode() {
    return save(state.copyWith(blindfoldMode: !state.blindfoldMode));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const OfflineComputerGamePrefs._()
    with _$OfflineComputerGamePrefs
    implements Serializable {
  /// The time control a game falls back to when the player asks for a clock without having picked
  /// one yet.
  static const defaultClockConfig = ClockConfig(300, byoyomi: 10);

  const factory({
    required StockfishLevel stockfishLevel,
    required SideChoice sideChoice,
    @Default(true) bool casual,
    @Default(false) bool practiceMode,
    @Default(TimeControlType.unlimited) TimeControlType timeControlType,
    @Default(ClockConfig.infinite()) ClockConfig clockConfig,
    @Default(false) bool hideBestMove,
    @Default(false) bool hideEvaluation,
    @Default(false) bool blindfoldMode,
  }) = _OfflineComputerGamePrefs;

  static const defaults = OfflineComputerGamePrefs(
    stockfishLevel: StockfishLevel.defaultLevel,
    sideChoice: SideChoice.random,
    casual: true,
    practiceMode: false,
    timeControlType: TimeControlType.unlimited,
    clockConfig: ClockConfig.infinite(),
    hideBestMove: false,
    hideEvaluation: false,
    blindfoldMode: false,
  );

  factory fromJson(Map<String, dynamic> json) {
    try {
      return _$OfflineComputerGamePrefsFromJson(json);
    } catch (_) {
      return defaults;
    }
  }
}
