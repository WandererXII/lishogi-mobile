import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'game_setup_preferences.freezed.dart';
part 'game_setup_preferences.g.dart';

final gameSetupPreferencesProvider = NotifierProvider<GameSetupPreferences, GameSetupPrefs>(
  GameSetupPreferences.new,
  name: 'GameSetupPreferencesProvider',
);

class GameSetupPreferences()
    extends Notifier<GameSetupPrefs>
    with SessionPreferencesStorage<GameSetupPrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.gameSetup;

  @override
  GameSetupPrefs defaults({LightUser? user}) => GameSetupPrefs.defaults;

  @override
  GameSetupPrefs fromJson(Map<String, dynamic> json) => GameSetupPrefs.fromJson(json);

  @override
  GameSetupPrefs build() {
    return fetch();
  }

  Future<void> setVariant(Variant variant) {
    return save(state.copyWith(variant: variant));
  }

  Future<void> setClockConfig(ClockConfig clockConfig) {
    return save(state.copyWith(clockConfig: clockConfig));
  }

  Future<void> setCustomRated(bool rated) {
    return save(state.copyWith(customRated: rated));
  }

  Future<void> setCustomRatingRange(int min, int max) {
    return save(state.copyWith(customRatingDelta: (min, max)));
  }

  Future<void> setCustomDaysPerTurn(int days) {
    return save(state.copyWith(customDaysPerTurn: days));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const GameSetupPrefs._() with _$GameSetupPrefs implements Serializable {
  const factory({
    @JsonKey(defaultValue: Variant.standard, unknownEnumValue: Variant.standard)
    @Default(Variant.standard)
    Variant variant,
    required ClockConfig clockConfig,
    required int customDaysPerTurn,
    required bool customRated,
    required (int, int) customRatingDelta,
  }) = _GameSetupPrefs;

  static const defaults = GameSetupPrefs(
    clockConfig: ClockConfig.defaultSetup,
    customRated: true,
    customRatingDelta: kDefaultRatingDelta,
    customDaysPerTurn: 3,
  );

  Perf get realTimePerf => Perf.of(variant, hasClock: true);

  Perf get correspondencePerf => Perf.of(variant, hasClock: false);

  /// Returns the real time rating range for the custom setup.
  ///
  /// Returns null if the rating delta is the default (no custom range).
  /// Returns null if the user doesn't have a rating for the custom setup perf.
  (int, int)? realTimeRatingRange(User user) {
    if (customRatingDelta == kDefaultRatingDelta) return null;
    final perf = user.perfs[realTimePerf];
    if (perf == null) return null;
    if (perf.provisional == true) return null;
    final min = math.max(kMinRating, perf.rating + customRatingDelta.$1);
    final max = perf.rating + customRatingDelta.$2;
    return (min, max);
  }

  /// Returns the correspondence rating range for the custom setup.
  ///
  /// Returns null if the rating delta is the default (no custom range).
  /// Returns null if the user doesn't have a rating for the correspondence perf.
  (int, int)? correspondenceRatingRange(User user) {
    if (customRatingDelta == kDefaultRatingDelta) return null;
    final perf = user.perfs[correspondencePerf];
    if (perf == null) return null;
    if (perf.provisional == true) return null;
    final min = math.max(kMinRating, perf.rating + customRatingDelta.$1);
    final max = perf.rating + customRatingDelta.$2;
    return (min, max);
  }

  factory fromJson(Map<String, dynamic> json) {
    try {
      final prefs = _$GameSetupPrefsFromJson(json);
      return prefs.copyWith(clockConfig: prefs.clockConfig.forSetup());
    } catch (_) {
      return defaults;
    }
  }
}

/// The lowest rating a player can have.
const kMinRating = 400;

const kDefaultRatingDelta = (-500, 500);

const kSubtractingRatingRange = [-500, -450, -400, -350, -300, -250, -200, -150, -100, -50, 0];

const kAddingRatingRange = [0, 50, 100, 150, 200, 250, 300, 350, 400, 450, 500];

const kAvailableDaysPerTurn = [1, 2, 3, 5, 7, 10, 14];
