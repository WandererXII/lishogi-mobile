import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'leaderboard.freezed.dart';

typedef Top1Leaderboard = IMap<Perf, LeaderboardUser>;

/// The best players of each perf.
typedef Leaderboard = IMap<Perf, IList<LeaderboardUser>>;

@freezed
sealed class const LeaderboardUser._() with _$LeaderboardUser {
  const factory({
    required UserId id,
    required String username,
    @Default(false) bool isPatron,
    String? title,
    String? countryCode,
    bool? online,
    required int rating,
    required int progress,
  }) = _LeaderboardUser;

  LightUser get lightUser =>
      LightUser(id: id, name: username, title: title, countryCode: countryCode, isPatron: isPatron);
}
