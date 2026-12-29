import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'lobby_offer.freezed.dart';

/// What the user can do with a [LobbyOffer].
enum LobbyOfferAction() {
  cancel,
  join,
  unjoinable,
}

/// A game that a player offers in the lobby: a hook, which has a clock and lives as long as the
/// socket of its owner, or a correspondence seek.
@freezed
sealed class const LobbyOffer._() with _$LobbyOffer {
  const factory({
    required String id,

    /// The time control as lishogi writes it (`10|30`), null for a correspondence game.
    String? clock,

    /// Days per turn of a correspondence game, null when it has no limit.
    int? days,

    /// Null when the player is anonymous.
    LightUser? user,
    int? rating,
    @Default(false) bool provisional,
    required bool rated,
    required Variant variant,
    required Perf perf,

    /// The side of the player who offers the game, null when it is random.
    Side? side,

    /// The ratings that the player accepts.
    (int, int)? ratingRange,

    /// The initial position, when the game is played with a handicap.
    String? handicapSfen,

    /// Whether this is the hook of this socket: the server only tells its owner.
    @Default(false) bool isMyHook,
  }) = _LobbyOffer;

  /// Reads a hook, as sent on the lobby socket.
  factory fromHookJson(Map<String, dynamic> json) {
    final hook = pick(json).required();
    return LobbyOffer(
      id: hook('id').asStringOrThrow(),
      clock: hook('clock').asStringOrThrow(),
      user: _userOf(hook('u').asStringOrNull(), hook('cc').asStringOrNull()),
      rating: hook('rating').asIntOrNull(),
      provisional: hook('prov').asBoolOrFalse(),
      rated: hook('ra').asIntOrNull() == 1,
      variant: _variantOf(hook),
      perf: hook('perf').asPerfOrThrow(),
      side: hook('c').asSideOrNull(),
      ratingRange: _parseRange(hook('rr').asStringOrNull()),
      handicapSfen: hook('handicap').asStringOrNull(),
      isMyHook: hook('sri').asStringOrNull() != null,
    );
  }

  /// Reads a correspondence seek, as returned by `/lobby/seeks`.
  factory fromSeekJson(Map<String, dynamic> json) {
    final seek = pick(json).required();
    return LobbyOffer(
      id: seek('id').asStringOrThrow(),
      days: seek('days').asIntOrNull(),
      user: _userOf(seek('username').asStringOrThrow(), seek('cc').asStringOrNull()),
      rating: seek('rating').asIntOrThrow(),
      provisional: seek('provisional').asBoolOrFalse(),
      rated: seek('mode').asIntOrThrow() == 1,
      variant: _variantOf(seek),
      perf: seek('perf').asPerfOrThrow(),
      side: seek('color').asSideOrNull(),
      ratingRange: _parseRange(seek('rr').asStringOrNull()),
      handicapSfen: seek('handicap').asStringOrNull(),
    );
  }

  bool get isRealTime => clock != null;

  /// What the user signed in as [me], with the ratings of [account], can do with this offer.
  ///
  /// As the website tells it (`ui/lobby/src/hook-repo.ts` and `seek-repo.ts`).
  LobbyOfferAction actionFor(UserId? me, User? account) {
    if (isMyHook) return .cancel;
    // My hook from another device: the server does not pair a player with themselves, and only
    // cancels a hook for the socket that made it.
    if (user != null && user!.id == me) return isRealTime ? .unjoinable : .cancel;
    if (me == null && (user != null || !isRealTime)) return .unjoinable;
    return _accepts(account?.perfs[perf]?.rating) ? .join : .unjoinable;
  }

  /// Whether the server pairs [preset] with this offer at once, for the user signed in as [me], with
  /// the ratings of [account].
  ///
  /// It mirrors `Hook.compatibleWith` and `Seek.compatibleWith` of the server.
  bool isReadyFor(GameSeek preset, UserId? me, User? account) {
    final range = preset.ratingRange;
    return clock == preset.clock?.display &&
        days == preset.days &&
        variant == (preset.variant ?? Variant.standard) &&
        handicapSfen == null &&
        // The presets are for a random side, which is only paired with a random one.
        side == null &&
        rated == preset.rated &&
        (user != null) == (me != null) &&
        !isMyHook &&
        (user == null || user!.id != me) &&
        _accepts(account?.perfs[perf]?.rating) &&
        (range == null || rating == null || (rating! >= range.$1 && rating! <= range.$2));
  }

  bool _accepts(int? rating) {
    final range = ratingRange;
    return range == null || rating == null || (rating >= range.$1 && rating <= range.$2);
  }
}

LightUser? _userOf(String? name, String? countryCode) => name == null
    ? null
    : LightUser(id: UserId.fromUserName(name), name: name, countryCode: countryCode);

/// The variant is only given when it is not the standard one.
Variant _variantOf(RequiredPick pick) =>
    pick('variant').asVariantOrNull() ?? pick('perf').asPerfOrThrow().variant;

(int, int)? _parseRange(String? range) {
  final bounds = range?.split('-').map(int.tryParse).toList();
  return switch (bounds) {
    [final min?, final max?] => (min, max),
    _ => null,
  };
}
