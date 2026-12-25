import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  Future<ForumRepository> makeRepository(MockClient client) async {
    final container = await lichessClientContainer(client);
    return await container.read(forumRepositoryProvider);
  }

  test('reads the categories', () async {
    final repository = await makeRepository(
      MockClient((request) {
        expect(request.url.path, '/forum');
        expect(request.headers['Accept'], 'application/json');
        return mockResponse('''
{"categs": [
  {"slug": "general", "name": "General", "desc": "All of it", "nbTopics": 2, "nbPosts": 9,
   "lastPost": {"id": "abcdefgh", "number": 12, "page": 2, "createdAt": 1798144483960,
     "user": {"id": "sora", "name": "Sora"}, "topicSlug": "castles", "topicName": "Castles"}},
  {"slug": "team-club", "name": "Club", "desc": "", "team": "club", "nbTopics": 0, "nbPosts": 0}
]}''', 200);
      }),
    );
    final categs = await repository.getCategs();
    expect(categs, [
      ForumCateg(
        slug: 'general',
        name: 'General',
        desc: 'All of it',
        lastPost: ForumLastPost(
          id: const ForumPostId('abcdefgh'),
          number: 12,
          page: 2,
          createdAt: DateTime.fromMillisecondsSinceEpoch(1798144483960),
          user: const LightUser(id: UserId('sora'), name: 'Sora'),
          topicName: 'Castles',
        ),
      ),
      const ForumCateg(slug: 'team-club', name: 'Club', desc: '', team: TeamId('club')),
    ]);
  });

  test('reads the posts of a topic', () async {
    final repository = await makeRepository(
      MockClient((request) {
        expect(request.url.toString(), 'https://lishogi.org/forum/general/castles?page=2');
        return mockResponse('''
{"categ": {"slug": "general", "name": "General", "desc": ""},
 "topic": {"id": "t", "slug": "castles", "name": "Castles", "nbReplies": 11, "archived": true,
   "opId": "sora"},
 "posts": {"currentPage": 2, "maxPerPage": 10, "nbResults": 12, "previousPage": 1,
   "nextPage": null, "nbPages": 2, "currentPageResults": [
   {"id": "a", "number": 11, "user": {"id": "sora", "name": "Sora"}, "text": "Mino",
    "createdAt": 1798144483960, "updatedAt": 1798144483970, "canEdit": true,
    "reactions": {"+1": ["hayato", "botan"], "party": ["botan"], "bigsby": []}},
   {"id": "b", "number": 13, "author": "Anonymous", "text": "", "erased": true,
    "createdAt": 1798144483980}]},
 "canWrite": false, "canReact": true}''', 200);
      }),
    );
    final data = await repository.getTopic('general', 'castles', page: 2);
    expect(data.topic.archived, isTrue);
    expect(data.topic.closed, isFalse);
    expect(data.canWrite, isFalse);
    expect(data.canReact, isTrue);
    expect((data.posts.page, data.posts.nbPages, data.posts.nbResults), (2, 2, 12));
    final [first, second] = data.posts.results.unlock;
    expect(first.canEdit, isTrue);
    expect(first.updatedAt, isNotNull);
    expect(
      first.reactions,
      {
        ForumReaction.plusOne: {const UserId('hayato'), const UserId('botan')}.lock,
      }.lock,
    );
    expect(second.erased, isTrue);
    expect(second.user, isNull);
  });

  test('sends a topic, a change and a reaction as the server reads them', () async {
    final sent = <String, Map<String, String>>{};
    final repository = await makeRepository(
      MockClient((request) {
        sent[request.url.path] = request.body.isEmpty ? {} : request.bodyFields;
        return mockResponse(switch (request.url.path) {
          '/forum/general/new' => '{"categ": "general", "topic": "my-castle"}',
          '/forum/post/a' =>
            '{"post": {"id": "a", "number": 1, "text": "New", "createdAt": 1798144483960}}',
          _ => '{"reactions": {}}',
        }, 200);
      }),
    );
    expect(
      await repository.createTopic(
        'general',
        name: 'My castle',
        text: 'Look',
        captcha: (gameId: 'g', move: '2c2a'),
      ),
      'my-castle',
    );
    expect((await repository.editPost(const ForumPostId('a'), text: 'New')).text, 'New');
    await repository.react(const ForumPostId('a'), .plusOne, added: true);
    expect(sent, {
      '/forum/general/new': {
        'name': 'My castle',
        'post.text': 'Look',
        'post.gameId': 'g',
        'post.move': '2c2a',
      },
      '/forum/post/a': {'changes': 'New'},
      '/forum/post/a/react/+1/true': <String, String>{},
    });
  });

  test('gives the message of the server when a post is refused', () async {
    Future<Object> refused(http.Response response) async {
      final repository = await makeRepository(MockClient((_) async => response));
      try {
        await repository.reply(
          'general',
          'castles',
          text: 'Hello',
          captcha: (gameId: 'g', move: '2c2a'),
        );
      } catch (e) {
        return e;
      }
      fail('Not refused');
    }

    expect(
      forumErrorMessage(await refused(http.Response('{"error": "Too many posts"}', 429))),
      'Too many posts',
    );
    expect(forumErrorMessage(await refused(http.Response('<html>', 400))), isNull);
  });
}
