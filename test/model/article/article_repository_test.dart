import 'dart:async';
import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/article/article.dart';
import 'package:lichess_mobile/src/model/article/article_controller.dart';
import 'package:lichess_mobile/src/model/article/article_list_paginator.dart';
import 'package:lichess_mobile/src/model/article/article_repository.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

const _minori = LightUser(id: UserId('minori'), name: 'Minori', title: 'PRO');

String _page(List<String> ids, {int? nextPage}) => jsonEncode({
  'paginator': {
    'currentPageResults': [
      for (final id in ids)
        {'id': id, 'title': 'Title $id', 'slug': id, 'image': null, 'author': 'minori'},
    ],
    'nextPage': nextPage,
  },
});

String _article({int likes = 10, bool liked = false, Map<String, Object?> more = const {}}) =>
    jsonEncode({
      'id': 'abc',
      'author': {'id': 'minori', 'name': 'Minori', 'title': 'PRO'},
      'title': 'A title',
      'slug': 'a-title',
      'image': 'https://lishogi.org/image/a.png',
      'intro': 'An intro',
      'body': 'A *body*',
      'langs': ['de', 'en'],
      'categories': ['guides', 'brand-new', 'culture'],
      'likes': likes,
      'liked': liked,
      'state': 'published',
      'createdAt': 1600000000000,
      'updatedAt': 1600000002000,
      'publishedAt': 1600000001000,
      ...more,
    });

void main() {
  group('ArticleRepository', () {
    test('reads a list as the server should send it', () async {
      final container = await lichessClientContainer(
        MockClient((request) async {
          expect(request.url.path, '/article/best/ja');
          expect(request.url.queryParameters, {'category': 'guides', 'page': '2'});
          expect(request.headers['accept-language'], startsWith('en'));
          return http.Response(
            jsonEncode({
              'paginator': {
                'currentPageResults': [
                  {
                    'id': 'abc',
                    'title': 'A title',
                    'slug': 'a-title',
                    'image': 'https://lishogi.org/image/a.png',
                    'publishedAt': 1600000001000,
                    'author': {'id': 'minori', 'name': 'Minori', 'title': 'PRO'},
                    'langs': ['en'],
                    'categories': ['guides'],
                  },
                ],
                'nextPage': 3,
              },
            }),
            200,
          );
        }),
      );

      final list = await container
          .read(articleRepositoryProvider)
          .getBest(lang: 'ja', category: .guides, page: 2);

      expect(list.nextPage, 3);
      expect(list.articles, [
        ArticlePreview(
          id: 'abc',
          title: 'A title',
          image: 'https://lishogi.org/image/a.png',
          publishedAt: DateTime.fromMillisecondsSinceEpoch(1600000001000),
          author: _minori,
        ),
      ]);
    });

    test('reads a list as the server sends it now', () async {
      final container = await lichessClientContainer(
        MockClient(
          (_) => mockResponse(
            jsonEncode({
              'paginator': {
                'currentPageResults': [
                  // The key of an image in the storage of the server, and the id of a user.
                  {
                    'id': 'abc',
                    'title': 'A title',
                    'slug': 'a-title',
                    'image': 'article:abc:x81',
                    'publishedAt': 1600000001000,
                    'author': 'minori',
                  },
                  {'id': 'def', 'title': 'A draft', 'slug': 'a-draft'},
                ],
                'nextPage': null,
              },
            }),
            200,
          ),
        ),
      );

      final list = await container.read(articleRepositoryProvider).getRecent();

      expect(list.nextPage, null);
      expect(list.articles, [
        ArticlePreview(
          id: 'abc',
          title: 'A title',
          publishedAt: DateTime.fromMillisecondsSinceEpoch(1600000001000),
          author: const LightUser(id: UserId('minori'), name: 'minori'),
        ),
        const ArticlePreview(id: 'def', title: 'A draft'),
      ]);
    });

    test('reads an article', () async {
      final container = await lichessClientContainer(
        MockClient((request) {
          expect(request.url.path, '/article/abc');
          return mockResponse(_article(), 200);
        }),
      );

      expect(
        await container.read(articleRepositoryProvider).getArticle('abc'),
        Article(
          id: 'abc',
          title: 'A title',
          image: 'https://lishogi.org/image/a.png',
          intro: 'An intro',
          body: 'A *body*',
          // The server did not tell which one it is: that of the app.
          lang: 'en',
          langs: const IListConst(['de', 'en']),
          author: _minori,
          // An unknown category is left out.
          categories: const IListConst([.guides, .culture]),
          likes: 10,
          liked: false,
          isPublished: true,
          date: DateTime.fromMillisecondsSinceEpoch(1600000001000),
        ),
      );
    });

    test('knows the language of an article', () async {
      var body = _article(more: {'lang': 'de'});
      final container = await lichessClientContainer(
        MockClient((request) => mockResponse(body, 200)),
      );
      final repository = container.read(articleRepositoryProvider);

      expect((await repository.getArticle('abc')).lang, 'de');
      body = _article();
      expect((await repository.getArticle('abc', lang: 'de')).lang, 'de');

      expect(resolveArticleLang(['ja', 'en'], 'ja'), 'ja');
      expect(resolveArticleLang(['ja', 'en'], 'de'), 'en');
      expect(resolveArticleLang(['ja'], 'de'), 'ja');
    });

    test('likes an article and finds its discussion', () async {
      final requests = <String>[];
      final container = await lichessClientContainer(
        MockClient((request) {
          requests.add('${request.method} ${request.url.path}?${request.url.query}');
          return mockResponse(
            request.method == 'POST' ? '11' : '{"categ":"articles","topic":"abc-2"}',
            200,
          );
        }),
      );
      final repository = container.read(articleRepositoryProvider);

      expect(await repository.like('abc', liked: true), 11);
      expect(await repository.getDiscussion('abc'), (categSlug: 'articles', topicSlug: 'abc-2'));
      expect(requests, ['POST /article/like/abc?v=true', 'GET /article/discuss/abc?']);
    });

    test('not on your own article, nor when signed out', () {
      const article = Article(
        id: 'abc',
        title: '',
        intro: '',
        body: '',
        lang: 'en',
        langs: IListConst([]),
        author: _minori,
        categories: IListConst([]),
        likes: 0,
        liked: false,
        isPublished: true,
      );
      expect(article.isLikeableBy(const UserId('kaede')), true);
      expect(article.isLikeableBy(const UserId('minori')), false);
      expect(article.isLikeableBy(null), false);
      expect(article.copyWith(isPublished: false).isLikeableBy(const UserId('kaede')), false);
    });
  });

  group('ArticleListPaginatorNotifier', () {
    test('adds the pages, without an article that moved to the next one', () async {
      final container = await lichessClientContainer(
        MockClient((request) {
          expect(request.url.path, '/article/author/Minori');
          return request.url.queryParameters['page'] == '1'
              ? mockResponse(_page(['a', 'b'], nextPage: 2), 200)
              : mockResponse(_page(['b', 'c']), 200);
        }),
      );
      final provider = articleListPaginatorProvider(const AuthorArticles('Minori'));
      container.listen(provider, (_, _) {});

      expect((await container.read(provider.future)).nextPage, 2);
      await container.read(provider.notifier).next();

      final list = container.read(provider).requireValue;
      expect(list.articles.map((article) => article.id), ['a', 'b', 'c']);
      expect(list.nextPage, null);
    });

    test('keeps the list when the next page fails', () async {
      final container = await lichessClientContainer(
        MockClient(
          (request) => request.url.queryParameters['page'] == '1'
              ? mockResponse(_page(['a'], nextPage: 2), 200)
              : mockResponse('', 500),
        ),
      );
      final provider = articleListPaginatorProvider(const LikedArticles());
      container.listen(provider, (_, _) {});

      await container.read(provider.future);
      await expectLater(container.read(provider.notifier).next(), throwsA(isA<ServerException>()));
      expect(container.read(provider).requireValue.articles, hasLength(1));
      expect(container.read(provider).requireValue.nextPage, 2);
    });
  });

  group('ArticleController', () {
    const params = (id: 'abc', lang: null);

    Future<(ProviderContainer, List<String>, List<Completer<http.Response>>)> open() async {
      final likes = <String>[];
      final answers = <Completer<http.Response>>[];
      final container = await lichessClientContainer(
        MockClient((request) {
          if (request.method == 'GET') return mockResponse(_article(), 200);
          likes.add(request.url.queryParameters['v']!);
          answers.add(Completer());
          return answers.last.future;
        }),
      );
      container.listen(articleControllerProvider(params), (_, _) {});
      await container.read(articleControllerProvider(params).future);
      return (container, likes, answers);
    }

    (bool, int) likeOf(ProviderContainer container) {
      final article = container.read(articleControllerProvider(params)).requireValue;
      return (article.liked, article.likes);
    }

    test('likes at once, then takes the count of the server', () async {
      final (container, _, answers) = await open();
      final done = container.read(articleControllerProvider(params).notifier).toggleLike();
      expect(likeOf(container), (true, 11));

      await pumpEventQueue();
      answers.single.complete(http.Response('14', 200));
      await done;
      expect(likeOf(container), (true, 14));
    });

    test('undoes a like that fails', () async {
      final (container, _, answers) = await open();
      final done = container.read(articleControllerProvider(params).notifier).toggleLike();
      final expectation = expectLater(done, throwsA(isA<ServerException>()));

      await pumpEventQueue();
      answers.single.complete(http.Response('', 500));
      await expectation;
      expect(likeOf(container), (false, 10));
    });

    test('saves the last choice when tapped again while saving', () async {
      final (container, likes, answers) = await open();
      final controller = container.read(articleControllerProvider(params).notifier);
      final done = controller.toggleLike();
      await pumpEventQueue();
      await controller.toggleLike();
      expect(likeOf(container), (false, 10));

      answers.first.complete(http.Response('11', 200));
      await pumpEventQueue();
      answers.last.complete(http.Response('10', 200));
      await done;
      expect(likes, ['true', 'false']);
      expect(likeOf(container), (false, 10));
    });
  });
}
