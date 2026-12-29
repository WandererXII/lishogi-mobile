import 'dart:math' as math;

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/lobby/game_setup_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'game_seek.freezed.dart';
part 'game_seek.g.dart';

/// How far from the rating of the user the opponents of a preset can be: the default of the website.
const _kPresetRatingDelta = 250;

/// A seek is a request to play a game with a specific time control, variant,
/// and rating range.
@Freezed(fromJson: true, toJson: true)
sealed class const GameSeek._() with _$GameSeek {
  @Assert(
    'ratingDelta == null || ratingRange == null',
    'Rating delta and rating range cannot be used together',
  )
  @Assert('clock != null || days != null', 'Either clock or days must be set')
  const factory({
    ClockConfig? clock,
    int? days,
    required bool rated,
    Variant? variant,

    /// Rating range
    (int, int)? ratingRange,

    /// Rating delta to apply to the user's current rating.
    (int, int)? ratingDelta,
  }) = _GameSeek;

  /// The seek of a preset of the lobby, with a [clock] or by correspondence with [days] per turn.
  ///
  /// As the website makes it (`setupFromPreset` in `ui/lobby/src/xhr.ts`): rated when signed in as
  /// [me], for opponents around the rating of [account], even when it is provisional.
  factory preset({ClockConfig? clock, int? days, AuthUser? me, User? account}) {
    final rating = account?.perfs[Perf.of(Variant.standard, hasClock: clock != null)]?.rating;
    return GameSeek(
      clock: clock,
      days: days,
      rated: me != null,
      ratingRange: rating != null
          ? (math.max(kMinRating, rating - _kPresetRatingDelta), rating + _kPresetRatingDelta)
          : null,
    );
  }

  /// The days per turn of the correspondence presets of the lobby.
  static const presetDays = [3, 5];

  /// Construct a game seek from saved [GameSetupPrefs], using all the custom params.
  factory custom(GameSetupPrefs setup, User? account) {
    return GameSeek(
      clock: setup.clockConfig,
      rated: account != null && setup.customRated && setup.clockConfig.allowsRated,
      variant: setup.variant,
      ratingRange: account != null ? setup.realTimeRatingRange(account) : null,
    );
  }

  /// Construct a correspondence seek from saved [GameSetupPrefs].
  factory correspondence(GameSetupPrefs setup, User? account) {
    return GameSeek(
      days: setup.customDaysPerTurn,
      rated: account != null && setup.customRated,
      variant: setup.variant,
      ratingRange: account != null ? setup.correspondenceRatingRange(account) : null,
    );
  }

  /// Construct a game seek from a playable game to find a new opponent, using
  /// the same time control, variant and rated status.
  factory newOpponentFromGame(PlayableGame game, GameSetupPrefs setup) {
    return GameSeek(
      clock: game.meta.clock?.config,
      days: game.meta.daysPerTurn,
      rated: game.meta.rated,
      variant: game.meta.variant,
      ratingDelta: game.source == GameSource.lobby ? setup.customRatingDelta : null,
    );
  }

  /// Returns a copy of this seek with the rating range set to the user's
  /// current rating +/- the rating delta.
  GameSeek withRatingRangeOf(User user) {
    if (ratingDelta == null) return this;
    final userPerf = user.perfs[perf];
    if (userPerf == null) return this;
    if (userPerf.provisional == true) return this;
    final min = math.max(kMinRating, userPerf.rating + ratingDelta!.$1);
    final max = userPerf.rating + ratingDelta!.$2;
    final range = (min, max);
    return copyWith(ratingRange: range, ratingDelta: null);
  }

  Perf get perf => Perf.of(variant ?? Variant.standard, hasClock: clock != null);

  /// The fields of the lobby form of the server, which wants all of them whatever the time mode.
  Map<String, String> get requestBody {
    final clock = this.clock ?? const ClockConfig(600);
    return {
      'variant': (variant ?? Variant.standard).id.toString(),
      'timeMode': this.clock != null ? '1' : '2',
      'time': (clock.time / 60).toString(),
      'increment': clock.increment.toString(),
      'byoyomi': clock.byoyomi.toString(),
      // At least 1, as the website sends without byoyomi: the server only pairs identical clocks.
      'periods': math.max(1, clock.totalPeriods).toString(),
      'days': (days ?? 2).toString(),
      'mode': rated ? '1' : '0',
      if (ratingRange != null) 'ratingRange': '${ratingRange!.$1}-${ratingRange!.$2}',
      'color': 'random',
    };
  }

  factory fromJson(Map<String, dynamic> json) => _$GameSeekFromJson(json);
}

@Freezed(fromJson: true, toJson: true)
sealed class const RecentGameSeekPrefs._() with _$RecentGameSeekPrefs implements Serializable {
  const factory({required IList<GameSeek> seeks}) = _RecentGameSeekPrefs;

  factory fromJson(Map<String, dynamic> json) {
    final prefs = _$RecentGameSeekPrefsFromJson(json);
    // Former versions of the app could create games with an increment.
    return prefs.copyWith(
      seeks: prefs.seeks.removeWhere((seek) => (seek.clock?.increment ?? 0) > 0),
    );
  }

  static const empty = RecentGameSeekPrefs(seeks: IListConst([]));

  RecentGameSeekPrefs copyWithAdded(GameSeek newRequest) {
    final updated = [newRequest, ...seeks.where((r) => r != newRequest)];
    return copyWith(seeks: IList(updated.take(3).toList()));
  }
}

/// A provider that manages recent game seeks preferences.
final recentGameSeekProvider = NotifierProvider<RecentGameSeek, RecentGameSeekPrefs>(
  RecentGameSeek.new,
  name: 'RecentGameSeekProvider',
);

class RecentGameSeek()
    extends Notifier<RecentGameSeekPrefs>
    with PreferencesStorage<RecentGameSeekPrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.gameSeeks;

  @override
  RecentGameSeekPrefs fromJson(Map<String, dynamic> json) {
    return RecentGameSeekPrefs.fromJson(json);
  }

  @override
  @protected
  RecentGameSeekPrefs get defaults => RecentGameSeekPrefs.empty;

  @override
  RecentGameSeekPrefs build() {
    return fetch();
  }

  Future<void> addSeek(GameSeek seek) async {
    final updated = state.copyWithAdded(seek);
    await save(updated);
  }

  Future<void> clearRequests() async {
    await LichessBinding.instance.sharedPreferences.remove(prefCategory.storageKey);
    if (!ref.mounted) return;
    state = RecentGameSeekPrefs.empty;
  }
}
