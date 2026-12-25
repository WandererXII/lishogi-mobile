import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/forum/forum_categ_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_topic_screen.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/forum/fake_forum_server.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import 'solve_captcha.dart';

Map<String, Object?> _lastPost(int number, {int page = 1}) => {
  'id': 'last$number',
  'number': number,
  'page': page,
  'createdAt': DateTime(2026, 12).millisecondsSinceEpoch,
  'user': {'id': 'sora', 'name': 'Sora'},
};

Map<String, Object?> _topic(int i, {bool sticky = false}) => {
  'id': 'topic$i',
  'slug': 'topic-$i',
  'name': 'Topic $i',
  'nbReplies': 100 + i,
  if (sticky) 'sticky': true,
  'lastPost': _lastPost(100 + i, page: 11),
};

Map<String, Object?> _page(List<Object?> results, {int page = 1, int nbPages = 1}) => {
  'currentPage': page,
  'maxPerPage': 10,
  'currentPageResults': results,
  'nbResults': 25,
  'previousPage': null,
  'nextPage': null,
  'nbPages': nbPages,
};

void main() {
  final requests = <http.Request>[];
  var canWrite = true;

  Object? answer(http.Request request) {
    final page = int.parse(request.url.queryParameters['page'] ?? '1');
    return switch ((request.method, request.url.path)) {
      ('GET', '/forum') => {
        'categs': [
          {
            'slug': 'general',
            'name': 'General',
            'desc': 'All of shogi',
            'lastPost': {..._lastPost(3), 'topicSlug': 'topic-1', 'topicName': 'Topic 1'},
          },
          {'slug': 'articles', 'name': 'Articles', 'desc': 'About articles'},
          {'slug': 'team-club', 'name': 'Club', 'desc': 'Of the club', 'team': 'club'},
        ],
      },
      ('GET', '/forum/general') => {
        'categ': {'slug': 'general', 'name': 'General', 'desc': 'All of shogi'},
        'canWrite': canWrite,
        'sticky': [if (page == 1) _topic(99, sticky: true)],
        'topics': _page(
          [for (var i = page * 10 - 9; i <= (page * 10).clamp(0, 25); i++) _topic(i)],
          page: page,
          nbPages: 3,
        ),
      },
      ('GET', '/forum/search') => {
        'posts': _page([
          {
            'post': {
              'id': 'found',
              'number': 23,
              'user': {'id': 'sora', 'name': 'Sora'},
              'text': 'The high Mino',
              'createdAt': 0,
            },
            'categ': {'slug': 'general', 'name': 'General'},
            'topic': {'slug': 'topic-1', 'name': 'Topic 1'},
            'page': 3,
          },
        ]),
      },
      ('POST', '/forum/general/new') => {'categ': 'general', 'topic': 'my-castle'},
      _ => null,
    };
  }

  setUp(() {
    requests.clear();
    canWrite = true;
  });

  Future<void> open(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(
        tester,
        home: screen,
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (_) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (captchaAnswer(request) case final answer?) return Future.value(answer);
                requests.add(request);
                final json = answer(request);
                return json == null ? mockResponse('', 404) : mockResponse(jsonEncode(json), 200);
              }),
            ),
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
  }

  ForumTopicScreen topicScreen(WidgetTester tester) =>
      tester.widget<ForumTopicScreen>(find.byType(ForumTopicScreen));

  testWidgets('lists the categories, then the boards of the teams', variant: kPlatformVariant, (
    tester,
  ) async {
    await open(tester, const ForumScreen());
    expect(find.text('All of shogi'), findsOneWidget);
    expect(find.text('Articles'), findsNothing);
    expect(find.textContaining('Topic 1'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Your team boards')).dy,
      greaterThan(tester.getTopLeft(find.text('General')).dy),
    );
    await tester.tap(find.text('General'));
    await tester.pumpAndSettle();
    expect(find.byType(ForumCategoryScreen), findsOneWidget);
  });

  testWidgets('searches when the text is submitted, and opens the post', (tester) async {
    await open(tester, const ForumScreen());
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'mino');
    await tester.pumpAndSettle();
    expect(requests.where((request) => request.url.path == '/forum/search'), isEmpty);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(requests.last.url.queryParameters, {'text': 'mino', 'page': '1'});
    expect(find.text('25 forum posts'), findsOneWidget);

    await tester.tap(find.text('The high Mino'));
    await tester.pumpAndSettle();
    final params = topicScreen(tester).params;
    expect((params.topicSlug, params.page, params.postNumber), ('topic-1', 3, 23));
  });

  testWidgets('lists all the topics, the sticky ones first', (tester) async {
    await open(tester, const ForumCategoryScreen(categSlug: 'general'));
    expect(
      tester.getTopLeft(find.textContaining('Topic 99', findRichText: true)).dy,
      lessThan(tester.getTopLeft(find.text('Topic 1', findRichText: true)).dy),
    );
    expect(find.text('Replies: 101'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Topic 25', findRichText: true),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(
      [
        for (final request in requests)
          if (request.url.path == '/forum/general') request.url.queryParameters['page'],
      ],
      ['1', '2', '3'],
    );
  });

  testWidgets('opens a topic at its start, or at its last post', (tester) async {
    await open(tester, const ForumCategoryScreen(categSlug: 'general'));
    await tester.tap(find.text('Topic 1', findRichText: true));
    await tester.pumpAndSettle();
    expect((topicScreen(tester).params.page, topicScreen(tester).params.postNumber), (null, null));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(RegExp('^Last post')).at(1));
    await tester.pumpAndSettle();
    expect((topicScreen(tester).params.page, topicScreen(tester).params.postNumber), (11, 101));
  });

  testWidgets('opens a new topic', (tester) async {
    await open(tester, const ForumCategoryScreen(categSlug: 'general'));
    await tester.tap(find.byType(PlatformFloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Subject'), 'My castle');
    await tester.pump();
    // Not without a message.
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send)).onPressed, null);
    await tester.enterText(find.widgetWithText(TextField, 'Message'), 'Look at it');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    await solveCaptcha(tester);
    final sent = requests.singleWhere((request) => request.method == 'POST');
    expect(sent.bodyFields, {
      'name': 'My castle',
      'post.text': 'Look at it',
      'post.gameId': 'abcd1234',
      'post.move': '2c2a',
    });
    expect(topicScreen(tester).params.topicSlug, 'my-castle');
  });

  testWidgets('has no button for who cannot write', (tester) async {
    canWrite = false;
    await open(tester, const ForumCategoryScreen(categSlug: 'general'));
    expect(find.byType(PlatformFloatingActionButton), findsNothing);
  });
}
