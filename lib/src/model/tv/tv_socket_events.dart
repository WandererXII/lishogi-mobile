import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';

part 'tv_socket_events.freezed.dart';

@freezed
sealed class SfenSocketEvent with _$SfenSocketEvent {
  const factory({required GameId id, required String sfen, required MoveOrDrop lastMove}) =
      _SfenSocketEvent;

  factory fromJson(Map<String, dynamic> json) {
    return _tvSfenEventFromPick(pick(json).required());
  }
}

SfenSocketEvent _tvSfenEventFromPick(RequiredPick pick) {
  return SfenSocketEvent(
    id: pick('id').asGameIdOrThrow(),
    sfen: pick('sfen').asStringOrThrow(),
    lastMove: pick('lm').asUsiMoveOrThrow(),
  );
}

@freezed
sealed class TvSelectEvent with _$TvSelectEvent {
  const factory({
    required TvChannel channel,
    required GameId id,
    required Side orientation,
    required ({String name, String? title, String? countryCode, int? rating}) player,
  }) = _TvSelectEvent;

  factory fromJson(Map<String, dynamic> json) {
    return _tvSelectEventFromPick(pick(json).required());
  }
}

TvSelectEvent _tvSelectEventFromPick(RequiredPick pick) {
  final side = pick('color').asSideOrThrow();
  return TvSelectEvent(
    channel: pick('channel').asTvChannelOrThrow(),
    id: pick('id').asGameIdOrThrow(),
    orientation: side,
    player: (
      // There is no player when neither of them has an account.
      name: pick('player', 'name').asStringOrNull() ?? '',
      title: pick('player', 'title').asStringOrNull(),
      // Not sent yet: docs/port/server-tickets/06.
      countryCode: pick('player', 'countryCode').asStringOrNull(),
      rating: pick('player', 'rating').asIntOrNull(),
    ),
  );
}
