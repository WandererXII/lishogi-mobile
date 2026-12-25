import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/article/article_list_screen.dart';
import 'package:lichess_mobile/src/view/article/article_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_topic_screen.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

/// The requests about articles, such as `GET /article/recent/all?page=1`.
final _requests = <String>[];

String _page(String prefix, int count, {int? nextPage}) => jsonEncode({
  'paginator': {
    'currentPageResults': [
      for (var i = 1; i <= count; i++)
        {
          'id': '$prefix$i',
          'title': '$prefix article $i',
          'slug': '',
          'image': null,
          'publishedAt': 1600000001000,
          'author': i.isEven ? 'sora' : {'id': 'minori', 'name': 'Minori'},
        },
    ],
    'nextPage': nextPage,
  },
});

String _article({String lang = 'en', String author = 'minori'}) => jsonEncode({
  'id': 'abc',
  'author': {'id': author, 'name': author},
  'title': 'Title in $lang',
  'slug': '',
  'image': null,
  'intro': 'Intro in $lang',
  'body': 'Body in $lang',
  'lang': lang,
  'langs': ['en', 'de'],
  'categories': ['guides', 'culture'],
  'translator': lang == 'de' ? 'Tsubaki' : null,
  'likes': 10,
  'liked': false,
  'state': 'published',
  'publishedAt': 1600000001000,
});

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required http.Response Function(http.Request request) answer,
  bool isSignedIn = false,
  bool isKid = false,
}) async {
  _requests.clear();
  final app = await makeTestProviderScopeApp(
    tester,
    home: home,
    authUser: isSignedIn ? fakeAuthUser : null,
    overrides: {
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
        (ref) => FakeHttpClientFactory(
          () => MockClient((request) async {
            if (request.url.path == '/api/account') {
              return http.Response(
                jsonEncode({
                  'id': 'testuser',
                  'username': 'testUser',
                  'perfs': <String, Object>{},
                  'kid': isKid,
                }),
                200,
              );
            }
            if (!request.url.path.startsWith('/article')) return http.Response('', 404);
            _requests.add('${request.method} ${request.url.path}?${request.url.query}');
            return answer(request);
          }),
        ),
      ),
    },
  );
  await tester.pumpWidget(app);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('ArticleListScreen', () {
    testWidgets('loads the next page at the end of the list', variant: kPlatformVariant, (
      tester,
    ) async {
      await _pump(
        tester,
        const ArticleListScreen(),
        answer: (request) => http.Response(
          request.url.queryParameters['page'] == '1'
              ? _page('First', 10, nextPage: 2)
              : _page('Second', 3),
          200,
        ),
      );
      expect(find.text('First article 1'), findsOneWidget);
      expect(find.textContaining('Minori • '), findsWidgets);
      expect(_requests, ['GET /article/recent/all?page=1']);

      await tester.scrollUntilVisible(
        find.text('Second article 3'),
        400,
        scrollable: find
            .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .first,
      );
      expect(_requests, ['GET /article/recent/all?page=1', 'GET /article/recent/all?page=2']);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('filters by category, order and language', (tester) async {
      await _pump(
        tester,
        const ArticleListScreen(),
        answer: (request) => http.Response(_page('Some', 1), 200),
      );

      await tester.tap(find.text('Analysis'));
      await tester.pumpAndSettle();
      expect(_requests.last, 'GET /article/recent/all?category=analysis&page=1');

      await tester.tap(find.text('Recent articles'));
      await tester.pumpAndSettle();
      expect(find.text('Liked articles'), findsNothing);
      await tester.tap(find.text('Best articles'));
      await tester.pumpAndSettle();
      expect(_requests.last, 'GET /article/best/all?category=analysis&page=1');

      await tester.tap(find.text('Best articles'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('English'));
      await tester.pumpAndSettle();
      expect(_requests.last, 'GET /article/best/en?category=analysis&page=1');
    });

    testWidgets('has the liked articles of a signed in user, without categories', (tester) async {
      await _pump(
        tester,
        const ArticleListScreen(),
        isSignedIn: true,
        answer: (request) =>
            http.Response(_page('Some', request.url.path == '/article/likes' ? 0 : 1), 200),
      );

      await tester.tap(find.text('Recent articles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Liked articles'));
      await tester.pumpAndSettle();
      expect(_requests.last, 'GET /article/likes?page=1');
      expect(find.text('No articles yet'), findsOneWidget);
      expect(find.text('Analysis'), findsNothing);
    });

    testWidgets('has only the articles of an author', (tester) async {
      await _pump(
        tester,
        const ArticleListScreen(author: 'Minori'),
        answer: (request) => http.Response(_page('Some', 1), 200),
      );
      expect(_requests, ['GET /article/author/Minori?page=1']);
      expect(find.text('Articles written by Minori'), findsOneWidget);
      expect(find.byType(ContextMenuTitleButton), findsNothing);
      expect(find.text('Analysis'), findsNothing);
    });

    testWidgets('can be loaded again after an error', (tester) async {
      var isDown = true;
      await _pump(
        tester,
        const ArticleListScreen(),
        answer: (_) => isDown ? http.Response('', 500) : http.Response(_page('Some', 1), 200),
      );
      isDown = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Some article 1'), findsOneWidget);
    });
  });

  group('ArticleScreen', () {
    http.Response answer(http.Request request) => switch (request.url.path) {
      '/article/like/abc' => http.Response('', 500),
      '/article/discuss/abc' => http.Response('{"categ":"articles","topic":"abc"}', 200),
      '/article/abc/de' => http.Response(_article(lang: 'de'), 200),
      _ => http.Response(_article(), 200),
    };

    testWidgets('shows the article and changes its language', variant: kPlatformVariant, (
      tester,
    ) async {
      await _pump(tester, const ArticleScreen(id: 'abc'), answer: answer);

      expect(_requests, ['GET /article/abc?']);
      expect(find.text('Title in en'), findsOneWidget);
      expect(find.text('minori'), findsOneWidget);
      expect(find.text('Guides • Culture'), findsOneWidget);
      expect(find.text('Intro in en'), findsOneWidget);
      expect(find.text('Body in en', findRichText: true), findsOneWidget);
      expect(find.textContaining('Translator'), findsNothing);

      await tester.tap(find.text('Deutsch'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(_requests.last, 'GET /article/abc/de?');
      expect(find.text('Body in de', findRichText: true), findsOneWidget);
      expect(find.text('Translator: Tsubaki'), findsOneWidget);
    });

    testWidgets('shows the title while loading, and can be loaded again after an error', (
      tester,
    ) async {
      var isDown = true;
      await _pump(
        tester,
        const ArticleScreen(id: 'abc', lang: 'de', title: 'Known title'),
        answer: (request) => isDown ? http.Response('', 500) : answer(request),
      );
      expect(find.text('Known title'), findsOneWidget);

      isDown = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(_requests.last, 'GET /article/abc/de?');
      expect(find.text('Title in de'), findsOneWidget);
    });

    testWidgets('undoes a like that cannot be saved', (tester) async {
      await _pump(tester, const ArticleScreen(id: 'abc'), isSignedIn: true, answer: answer);

      await tester.ensureVisible(find.text('10'));
      await tester.tap(find.text('10'));
      await tester.pump(Duration.zero);
      expect(_requests.last, 'POST /article/like/abc?v=true');
      await tester.pumpAndSettle();
      expect(find.text('10'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_outline), findsOneWidget);
      expect(find.text('Failed to save your like'), findsOneWidget);
    });

    testWidgets('cannot be liked signed out, nor by its author', (tester) async {
      await _pump(tester, const ArticleScreen(id: 'abc'), answer: answer);
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      expect(_requests, ['GET /article/abc?']);

      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        const ArticleScreen(id: 'abc'),
        isSignedIn: true,
        answer: (_) => http.Response(_article(author: 'testuser'), 200),
      );
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      expect(_requests, ['GET /article/abc?']);
    });

    testWidgets('opens the discussion', (tester) async {
      await _pump(tester, const ArticleScreen(id: 'abc'), isSignedIn: true, answer: answer);

      await tester.tap(find.text('Discuss'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_requests.last, 'GET /article/discuss/abc?');
      expect(find.byType(ForumTopicScreen), findsOneWidget);
    });

    testWidgets('has no discussion in kid mode', (tester) async {
      await _pump(
        tester,
        const ArticleScreen(id: 'abc'),
        isSignedIn: true,
        isKid: true,
        answer: answer,
      );
      expect(find.text('10'), findsOneWidget);
      expect(find.text('Discuss'), findsNothing);
    });
  });
}
