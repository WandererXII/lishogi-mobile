import 'package:dartshogi/dartshogi.dart' show Square;
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A provider for [ForumRepository].
final forumRepositoryProvider = Provider<ForumRepository>((Ref ref) {
  return ForumRepository(ref.watch(lichessClientProvider));
}, name: 'ForumRepositoryProvider');

/// The categories of the forum, with the boards of the teams of the user.
final forumCategsProvider = FutureProvider.autoDispose<IList<ForumCateg>>((Ref ref) {
  ref.watch(authControllerProvider.select((authUser) => authUser?.user.id));
  return ref.watch(forumRepositoryProvider).getCategs();
}, name: 'ForumCategsProvider');

/// What the server says of a [error] of the forum, already translated, or null if it says nothing.
String? forumErrorMessage(Object error) => switch (error) {
  ServerException(jsonError: {'error': final String message}) => message,
  _ => null,
};

class ForumRepository(final Client client) {
  static const _headers = {'Accept': 'application/json'};

  Future<IList<ForumCateg>> getCategs() => client.readJson(
    Uri(path: '/forum'),
    headers: _headers,
    mapper: (json) => pick(json, 'categs').asListOrThrow(ForumCateg.fromPick).toIList(),
  );

  Future<ForumCategData> getCateg(String categSlug, {int page = 1}) => client.readJson(
    Uri(path: '/forum/$categSlug', queryParameters: {'page': '$page'}),
    headers: _headers,
    mapper: (json) => (
      categ: pick(json, 'categ').letOrThrow(ForumCateg.fromPick),
      canWrite: pick(json, 'canWrite').asBoolOrFalse(),
      sticky: pick(json, 'sticky').asListOrEmpty(ForumTopic.fromPick).toIList(),
      topics: pick(json, 'topics').letOrThrow((it) => forumPageFromPick(it, ForumTopic.fromPick)),
    ),
  );

  Future<ForumTopicData> getTopic(String categSlug, String topicSlug, {int page = 1}) =>
      client.readJson(
        Uri(path: '/forum/$categSlug/$topicSlug', queryParameters: {'page': '$page'}),
        headers: _headers,
        mapper: (json) => (
          categ: pick(json, 'categ').letOrThrow(ForumCateg.fromPick),
          topic: pick(json, 'topic').letOrThrow(ForumTopic.fromPick),
          posts: pick(json, 'posts').letOrThrow((it) => forumPageFromPick(it, ForumPost.fromPick)),
          canWrite: pick(json, 'canWrite').asBoolOrFalse(),
          canReact: pick(json, 'canReact').asBoolOrFalse(),
        ),
      );

  /// Where a post is, of which only the id is known.
  Future<({String categSlug, String topicSlug, int page, int number})> locatePost(ForumPostId id) =>
      client.readJson(
        Uri(path: '/forum/redirect/post/$id'),
        headers: _headers,
        mapper: (json) => (
          categSlug: pick(json, 'categ').asStringOrThrow(),
          topicSlug: pick(json, 'topic').asStringOrThrow(),
          page: pick(json, 'page').asIntOrThrow(),
          number: pick(json, 'number').asIntOrThrow(),
        ),
      );

  Future<ForumPage<ForumSearchResult>> search(String text, {int page = 1}) => client.readJson(
    Uri(path: '/forum/search', queryParameters: {'text': text, 'page': '$page'}),
    headers: _headers,
    mapper: (json) =>
        pick(json, 'posts').letOrThrow((it) => forumPageFromPick(it, ForumSearchResult.fromPick)),
  );

  /// A checkmate to find before posting, the captcha of the site.
  Future<ForumCaptcha> getCaptcha() => client.readJson(
    Uri(path: '/captcha'),
    headers: _headers,
    mapper: (json) => (
      gameId: pick(json, 'gameId').asStringOrThrow(),
      sfen: pick(json, 'sfen').asStringOrThrow(),
      hint: Square.parse(pick(json, 'hint').asStringOrNull() ?? ''),
    ),
  );

  /// Whether the server accepts the answer.
  Future<bool> checkCaptcha(ForumCaptchaAnswer answer) async {
    final body = await client.read(
      Uri(path: '/captcha/${answer.gameId}', queryParameters: {'solution': answer.move}),
    );
    return body.trim() == '1';
  }

  /// Opens a topic and returns its slug.
  Future<String> createTopic(
    String categSlug, {
    required String name,
    required String text,
    required ForumCaptchaAnswer captcha,
  }) => client.postReadJson(
    Uri(path: '/forum/$categSlug/new'),
    headers: _headers,
    body: {
      'name': name,
      'post.text': text,
      'post.gameId': captcha.gameId,
      'post.move': captcha.move,
    },
    mapper: (json) => pick(json, 'topic').asStringOrThrow(),
  );

  Future<({ForumPost post, int page})> reply(
    String categSlug,
    String topicSlug, {
    required String text,
    required ForumCaptchaAnswer captcha,
  }) => client.postReadJson(
    Uri(path: '/forum/$categSlug/$topicSlug/new'),
    headers: _headers,
    body: {'text': text, 'gameId': captcha.gameId, 'move': captcha.move},
    mapper: (json) => (
      post: pick(json, 'post').letOrThrow(ForumPost.fromPick),
      page: pick(json, 'page').asIntOrThrow(),
    ),
  );

  Future<ForumPost> editPost(ForumPostId id, {required String text}) => client.postReadJson(
    Uri(path: '/forum/post/$id'),
    headers: _headers,
    body: {'changes': text},
    mapper: (json) => pick(json, 'post').letOrThrow(ForumPost.fromPick),
  );

  /// Adds or removes a reaction, and returns all those of the post.
  Future<ForumReactions> react(ForumPostId id, ForumReaction reaction, {required bool added}) =>
      client.postReadJson(
        Uri(path: '/forum/post/$id/react/${reaction.key}/$added'),
        headers: _headers,
        mapper: (json) => forumReactionsFromPick(pick(json, 'reactions')),
      );
}
