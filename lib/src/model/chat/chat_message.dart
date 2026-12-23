import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'chat_message.freezed.dart';

typedef ChatData = ({IList<ChatMessage> lines, bool writeable});

ChatData chatDataFromPick(RequiredPick pick) {
  // Rounds only give the lines.
  final lines = pick.value is List ? pick : pick('lines');
  return (
    lines: lines.asListOrThrow((it) => ChatMessage.fromPick(it)).toIList(),
    writeable: pick.value is List || pick('writeable').asBoolOrTrue(),
  );
}

@freezed
sealed class const ChatMessage._() with _$ChatMessage {
  const factory({
    required String message,
    required String? username,

    /// The side of the player who wrote the message, in a game of anonymous players.
    Side? side,
    required bool troll,
    required bool deleted,
    String? title,
  }) = _ChatMessage;

  LightUser? get user => username != null
      ? LightUser(id: UserId.fromUserName(username!), name: username!, title: title)
      : null;

  factory fromJson(Map<String, dynamic> json) => ChatMessage.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) {
    return ChatMessage(
      message: pick('t').asStringOrThrow(),
      username: pick('u').asStringOrNull(),
      side: pick('c').asSideOrNull(),
      troll: pick('r').asBoolOrNull() ?? false,
      deleted: pick('d').asBoolOrNull() ?? false,
      title: pick('title').asStringOrNull(),
    );
  }

  /// Whether the server wrote the message, to tell what happens in a game.
  bool get isFromServer => username == 'lishogi';

  /// The text to translate of a message of the server, null if it is plain text.
  ServerMessage? get serverMessage => isFromServer ? ServerMessage.tryParse(message) : null;

  bool get isSpam => spamRegex.hasMatch(message) || followMeRegex.hasMatch(message);
}

/// A text of the server that the clients translate: `key:<key>:<side>:<handicap>[:<extra>]`.
///
/// The [key] is that of a translation of lishogi. The [side] is the subject of the text if it has
/// one.
class const ServerMessage({
  required final String key,
  final Side? side,
  final bool isHandicap = false,
  final String? extra,
}) {
  static ServerMessage? tryParse(String text) {
    if (!text.startsWith('key:')) return null;
    final parts = text.split(':');
    String? part(int index) =>
        index < parts.length && parts[index].isNotEmpty ? parts[index] : null;
    return ServerMessage(
      key: parts[1],
      side: pick(part(2)).asSideOrNull(),
      isHandicap: part(3) == 'true',
      extra: part(4),
    );
  }
}

final RegExp spamRegex = RegExp(
  [
    'xcamweb.com',
    '(^|[^i])shogi-bot',
    'shogi-cheat',
    'coolteenbitch',
    'letcafa.webcam',
    'tinyurl.com/',
    'wooga.info/',
    'bit.ly/',
    'wbt.link/',
    'eb.by/',
    '001.rs/',
    'shr.name/',
    'u.to/',
    '.3-a.net',
    '.ssl443.org',
    '.ns02.us',
    '.myftp.info',
    '.flinkup.com',
    '.serveusers.com',
    'badoogirls.com',
    'hide.su',
    'wyon.de',
    'sexdatingcz.club',
    'qps.ru',
    'tiny.cc/',
    'trasderk.blogspot.com',
    't.ly/',
    'shorturl.at/',
  ].map((url) => url.replaceAll('.', '\\.').replaceAll('/', '\\/')).join('|'),
);

final followMeRegex = RegExp('follow me|join my team', caseSensitive: false);
