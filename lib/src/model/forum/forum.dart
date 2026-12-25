import 'package:dartshogi/dartshogi.dart' show Square;
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/json.dart';

part 'forum.freezed.dart';

/// The category of the topics about articles, whose slugs are the ids of the articles.
const kArticlesForumCategory = 'articles';

/// A position of minishogi with a checkmate in one move, found in the game [gameId].
///
/// The [hint] is the square of the piece to move.
typedef ForumCaptcha = ({String gameId, String sfen, Square? hint});

/// The checkmate of a [ForumCaptcha]: the squares the piece moves from and to.
typedef ForumCaptchaAnswer = ({String gameId, String move});

extension type const ForumPostId(String value) implements StringId;

/// The least number of characters the server accepts in a post, and in the name of a topic.
const kForumMinTextLength = 3;

/// The most characters the server accepts in the name of a topic.
const kForumMaxTopicNameLength = 100;

/// The reactions to a post, in the order they are shown.
enum ForumReaction(
  /// The name of the reaction on the server, and of its image.
  final String key,
) {
  plusOne('+1'),
  minusOne('-1'),
  laugh('laugh'),
  thinking('thinking'),
  heart('heart'),
  bigsby('bigsby');

  String get asset => 'assets/images/emoji/$key.png';
}

typedef ForumReactions = IMap<ForumReaction, ISet<UserId>>;

/// A page of a list, as the server sends it.
typedef ForumPage<T> = ({IList<T> results, int page, int nbPages, int nbResults});

ForumPage<T> forumPageFromPick<T>(RequiredPick pick, T Function(RequiredPick) mapper) => (
  results: pick('currentPageResults').asListOrThrow(mapper).toIList(),
  page: pick('currentPage').asIntOrThrow(),
  nbPages: pick('nbPages').asIntOrThrow(),
  nbResults: pick('nbResults').asIntOrThrow(),
);

@freezed
sealed class ForumCateg with _$ForumCateg {
  const factory({
    required String slug,
    required String name,
    required String desc,

    /// The team whose board it is.
    TeamId? team,
    ForumLastPost? lastPost,
  }) = _ForumCateg;

  factory fromPick(RequiredPick pick) {
    return ForumCateg(
      slug: pick('slug').asStringOrThrow(),
      name: pick('name').asStringOrThrow(),
      desc: pick('desc').asStringOrNull() ?? '',
      team: pick('team').letOrNull((it) => TeamId(it.asStringOrThrow())),
      lastPost: pick('lastPost').letOrNull(ForumLastPost.fromPick),
    );
  }
}

/// The last post of a topic, or of a category.
@freezed
sealed class ForumLastPost with _$ForumLastPost {
  const factory({
    required ForumPostId id,
    required int number,

    /// The page of the topic it is on.
    required int page,
    required DateTime createdAt,
    LightUser? user,

    /// The topic it is in, given for the last post of a category.
    String? topicName,
  }) = _ForumLastPost;

  factory fromPick(RequiredPick pick) {
    return ForumLastPost(
      id: ForumPostId(pick('id').asStringOrThrow()),
      number: pick('number').asIntOrThrow(),
      page: pick('page').asIntOrThrow(),
      createdAt: pick('createdAt').asDateTimeFromMillisecondsOrThrow(),
      user: pick('user').asLightUserOrNull(),
      topicName: pick('topicName').asStringOrNull(),
    );
  }
}

@freezed
sealed class ForumTopic with _$ForumTopic {
  const factory({
    required String id,
    required String slug,
    required String name,
    required int nbReplies,
    required bool closed,
    required bool sticky,

    /// Whether it is too old to be replied to.
    required bool archived,

    /// Who opened it.
    UserId? opId,
    ForumLastPost? lastPost,
  }) = _ForumTopic;

  factory fromPick(RequiredPick pick) {
    return ForumTopic(
      id: pick('id').asStringOrThrow(),
      slug: pick('slug').asStringOrThrow(),
      name: pick('name').asStringOrThrow(),
      nbReplies: pick('nbReplies').asIntOrThrow(),
      closed: pick('closed').asBoolOrFalse(),
      sticky: pick('sticky').asBoolOrFalse(),
      archived: pick('archived').asBoolOrFalse(),
      opId: pick('opId').asUserIdOrNull(),
      lastPost: pick('lastPost').letOrNull(ForumLastPost.fromPick),
    );
  }
}

@freezed
sealed class const ForumPost._() with _$ForumPost {
  const factory({
    required ForumPostId id,

    /// Its number in the topic, from 1. Numbers are missing where posts were deleted.
    required int number,
    LightUser? user,

    /// The name of the author, when it is not a [user].
    String? author,
    required String text,
    required DateTime createdAt,
    DateTime? updatedAt,

    /// Whether the author deleted their account: there is no text nor user left.
    required bool erased,

    /// Whether it was written as a moderator.
    required bool modIcon,
    required bool canEdit,
    required ForumReactions reactions,
  }) = _ForumPost;

  factory fromPick(RequiredPick pick) {
    return ForumPost(
      id: ForumPostId(pick('id').asStringOrThrow()),
      number: pick('number').asIntOrThrow(),
      user: pick('user').asLightUserOrNull(),
      author: pick('author').asStringOrNull(),
      text: pick('text').asStringOrNull() ?? '',
      createdAt: pick('createdAt').asDateTimeFromMillisecondsOrThrow(),
      updatedAt: pick('updatedAt').asDateTimeFromMillisecondsOrNull(),
      erased: pick('erased').asBoolOrFalse(),
      modIcon: pick('modIcon').asBoolOrFalse(),
      canEdit: pick('canEdit').asBoolOrFalse(),
      reactions: forumReactionsFromPick(pick('reactions')),
    );
  }

  /// This post with the reaction of [userId] added or removed.
  ForumPost withReaction(ForumReaction reaction, UserId userId, {required bool added}) {
    final users = reactions[reaction] ?? const ISet.empty();
    return copyWith(
      reactions: reactions.add(reaction, added ? users.add(userId) : users.remove(userId)),
    );
  }
}

/// Reads `{<key>: [userId]}`. Reactions that the app does not know are skipped.
ForumReactions forumReactionsFromPick(Pick pick) => IMap({
  for (final reaction in ForumReaction.values)
    if (pick(reaction.key).asListOrEmpty((it) => it.asUserIdOrThrow()) case final users
        when users.isNotEmpty)
      reaction: users.toISet(),
});

typedef ForumCategData = ({
  ForumCateg categ,
  bool canWrite,
  IList<ForumTopic> sticky,
  ForumPage<ForumTopic> topics,
});

typedef ForumTopicData = ({
  ForumCateg categ,
  ForumTopic topic,
  ForumPage<ForumPost> posts,
  bool canWrite,
  bool canReact,
});

/// A post found by a search.
@freezed
sealed class ForumSearchResult with _$ForumSearchResult {
  const factory({
    required ForumPost post,
    required String categSlug,
    required String categName,
    required String topicSlug,
    required String topicName,

    /// The page of the topic the post is on.
    required int page,
  }) = _ForumSearchResult;

  factory fromPick(RequiredPick pick) {
    return ForumSearchResult(
      post: pick('post').letOrThrow(ForumPost.fromPick),
      categSlug: pick('categ', 'slug').asStringOrThrow(),
      categName: pick('categ', 'name').asStringOrThrow(),
      topicSlug: pick('topic', 'slug').asStringOrThrow(),
      topicName: pick('topic', 'name').asStringOrThrow(),
      page: pick('page').asIntOrThrow(),
    );
  }
}
