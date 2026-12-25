import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'challenge_preferences.freezed.dart';
part 'challenge_preferences.g.dart';

final challengePreferencesProvider = NotifierProvider<ChallengePreferences, ChallengePrefs>(
  ChallengePreferences.new,
  name: 'ChallengePreferencesProvider',
);

class ChallengePreferences()
    extends Notifier<ChallengePrefs>
    with SessionPreferencesStorage<ChallengePrefs> {
  @override
  @protected
  PrefCategory get prefCategory => PrefCategory.challenge;

  @override
  ChallengePrefs defaults({LightUser? user}) => ChallengePrefs.defaults;

  @override
  ChallengePrefs fromJson(Map<String, dynamic> json) => ChallengePrefs.fromJson(json);

  @override
  ChallengePrefs build() {
    return fetch();
  }

  Future<void> setVariant(Variant variant) {
    return save(state.copyWith(variant: variant));
  }

  Future<void> setTimeControl(ChallengeTimeControlType timeControl) {
    return save(state.copyWith(timeControl: timeControl));
  }

  Future<void> setClock(ClockConfig clock) {
    return save(state.copyWith(clock: clock));
  }

  Future<void> setDays(int days) {
    return save(state.copyWith(days: days));
  }

  Future<void> setSideChoice(SideChoice sideChoice) {
    return save(state.copyWith(sideChoice: sideChoice));
  }

  Future<void> setRated(bool rated) {
    return save(state.copyWith(rated: rated));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const ChallengePrefs._() with _$ChallengePrefs implements Serializable {
  const factory({
    @JsonKey(defaultValue: Variant.standard, unknownEnumValue: Variant.standard)
    @Default(Variant.standard)
    Variant variant,
    required ChallengeTimeControlType timeControl,
    required ClockConfig clock,
    required int days,
    required bool rated,
    required SideChoice sideChoice,
  }) = _ChallengePrefs;

  static const defaults = ChallengePrefs(
    timeControl: ChallengeTimeControlType.clock,
    clock: ClockConfig.defaultSetup,
    days: 3,
    rated: true,
    sideChoice: SideChoice.random,
  );

  /// Whether a challenge with these settings can be rated.
  ///
  /// A game that starts from another position, a handicap included, cannot, nor can a game without a
  /// time control or with a clock that [ClockConfig.allowsRated] rejects.
  bool isRatedAllowed({required bool fromPosition}) =>
      !fromPosition &&
      switch (timeControl) {
        .unlimited => false,
        .correspondence => true,
        .clock => clock.allowsRated,
      };

  /// The request of a challenge with these settings.
  ///
  /// [variant] replaces the one of the settings, for a position that comes with its own.
  ChallengeRequest makeRequest(
    User? challengingUser,
    LightUser? destUser, {
    Variant? variant,
    String? initialSfen,
  }) {
    return ChallengeRequest(
      destUser: destUser,
      variant: variant ?? this.variant,
      timeControl: timeControl,
      clock: timeControl == ChallengeTimeControlType.clock ? clock : null,
      days: timeControl == ChallengeTimeControlType.correspondence ? days : null,
      // Anonymous users cannot create rated challenges.
      rated: challengingUser != null && isRatedAllowed(fromPosition: initialSfen != null) && rated,
      sideChoice: sideChoice,
      initialSfen: initialSfen,
    );
  }

  factory fromJson(Map<String, dynamic> json) {
    try {
      final prefs = _$ChallengePrefsFromJson(json);
      return prefs.copyWith(
        // The app no longer offers challenges without a time control.
        timeControl: prefs.timeControl == .unlimited ? .clock : prefs.timeControl,
        clock: prefs.clock.forSetup(),
      );
    } catch (_) {
      return ChallengePrefs.defaults;
    }
  }
}
