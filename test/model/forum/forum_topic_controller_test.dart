import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_topic_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../test_container.dart';
import '../auth/fake_auth_storage.dart';
import 'fake_forum_server.dart';

void main() {
  Future<(ProviderContainer, ForumTopicParams)> open(
    FakeForumServer server, {
    int? page,
    int? postNumber,
  }) async {
    final container = await lichessClientContainer(server.client, authUser: fakeAuthUser);
    final params = (categSlug: 'general', topicSlug: 'castles', page: page, postNumber: postNumber);
    container.listen(forumTopicControllerProvider(params), (_, _) {});
    await container.read(forumTopicControllerProvider(params).future);
    return (container, params);
  }

  List<int> numbers(ForumTopicState state) => [
    for (final page in state.pages)
      for (final post in page.posts) post.number,
  ];

  List<int> range(int first, int last) => [for (var i = first; i <= last; i++) i];

  test('opens in the middle, then loads the pages before and after', () async {
    final (container, params) = await open(FakeForumServer(), page: 2, postNumber: 14);
    final provider = forumTopicControllerProvider(params);
    ForumTopicState state() => container.read(provider).requireValue;

    expect(numbers(state()), range(11, 20));
    expect(state().focusedNumber, 14);
    expect((state().previousPage, state().nextPage), (1, 3));

    await container.read(provider.notifier).loadPrevious();
    await container.read(provider.notifier).loadNext();
    await container.read(provider.notifier).loadNext();
    expect(numbers(state()), range(1, 35));
    expect(state().openedPosts.map((post) => post.number), range(11, 20));
    expect(state().earlierPosts.map((post) => post.number), range(1, 10));
    expect(state().laterPosts.map((post) => post.number), range(21, 35));
    expect((state().previousPage, state().nextPage), (null, null));
  });

  test('opens the last page with the one before', () async {
    final (container, params) = await open(FakeForumServer(nbPosts: 31), page: 4);
    final state = container.read(forumTopicControllerProvider(params)).requireValue;
    expect(numbers(state), range(21, 31));
    expect(state.focusedNumber, 31);
  });

  test('finds the page of a post, and the next post when it was deleted', () async {
    final server = FakeForumServer()..numbers.remove(23);
    final (container, params) = await open(server, postNumber: 23);
    final state = container.read(forumTopicControllerProvider(params)).requireValue;
    expect(state.focusedNumber, 24);
  });

  test('opens the last page when there is no such page', () async {
    final (container, params) = await open(FakeForumServer(), page: 99);
    expect(
      numbers(container.read(forumTopicControllerProvider(params)).requireValue),
      range(21, 35),
    );
  });

  test('does not show a post twice when others were deleted meanwhile', () async {
    final server = FakeForumServer();
    final (container, params) = await open(server, page: 3);
    server.numbers.remove(1);
    await container.read(forumTopicControllerProvider(params).notifier).loadPrevious();
    expect(
      numbers(container.read(forumTopicControllerProvider(params)).requireValue),
      range(12, 30),
    );
  });

  test('opens at the reply once it is posted', () async {
    final (container, params) = await open(FakeForumServer());
    final provider = forumTopicControllerProvider(params);
    await container.read(provider.notifier).reply('Mine', captcha: (gameId: 'g', move: '2c2a'));
    await pumpEventQueue();
    final state = container.read(provider).requireValue;
    expect(numbers(state), range(21, 36));
    expect(state.focusedNumber, 36);
    expect(state.openedPosts.last.text, 'Mine');
    expect(state.openingId, 1);
  });

  test('a refused reply changes nothing', () async {
    final server = FakeForumServer();
    final (container, params) = await open(server);
    final provider = forumTopicControllerProvider(params);
    final before = container.read(provider);
    server.refusal = http.Response('{"error": "No"}', 403);
    await expectLater(
      container.read(provider.notifier).reply('Mine', captcha: (gameId: 'g', move: '2c2a')),
      throwsA(isA<ServerException>()),
    );
    expect(container.read(provider), before);
  });

  test('a reaction shows at once, and goes away when it is refused', () async {
    final server = FakeForumServer();
    final (container, params) = await open(server);
    final provider = forumTopicControllerProvider(params);
    ForumReactions reactions() => container.read(provider).requireValue.openedPosts.first.reactions;
    const me = UserId('testuser');

    final accepted = container
        .read(provider.notifier)
        .toggleReaction(const ForumPostId('post1'), .heart);
    expect(reactions()[ForumReaction.heart], {me});
    await accepted;
    expect(reactions()[ForumReaction.heart], {const UserId('sora'), me});

    server.refusal = http.Response('', 500);
    final refused = container
        .read(provider.notifier)
        .toggleReaction(const ForumPostId('post1'), .heart);
    expect(reactions()[ForumReaction.heart], {const UserId('sora')});
    await expectLater(refused, throwsA(isA<ServerException>()));
    expect(reactions()[ForumReaction.heart], {const UserId('sora'), me});
  });
}
