import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/forum/forum_editor_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_topic_screen.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/forum/fake_forum_server.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import 'solve_captcha.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    FakeForumServer server, {
    int? page,
    int? postNumber,
    AuthUser? authUser = fakeAuthUser,
    Size surfaceSize = kTestSurfaceSize,
  }) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(
        tester,
        home: ForumTopicScreen(
          params: (categSlug: 'general', topicSlug: 'castles', page: page, postNumber: postNumber),
          title: 'Which castle?',
        ),
        authUser: authUser,
        surfaceSize: surfaceSize,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (_) => FakeHttpClientFactory(() => server.client),
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder text(String text) => find.text(text, findRichText: true);

  testWidgets('opens at a post, with all the others reachable', variant: kPlatformVariant, (
    tester,
  ) async {
    await open(tester, FakeForumServer(), page: 2, postNumber: 15);
    expect(text('Text of post 15').hitTestable(), findsOneWidget);
    expect(text('Text of post 14').hitTestable(), findsNothing);

    await tester.dragUntilVisible(
      text('Text of post 1').hitTestable(),
      find.byType(CustomScrollView),
      const Offset(0, 300),
      maxIteration: 100,
    );
    await tester.dragUntilVisible(
      text('Text of post 35').hitTestable(),
      find.byType(CustomScrollView),
      const Offset(0, -300),
      maxIteration: 100,
    );
  });

  testWidgets('opens at the last post without a void below it', (tester) async {
    await open(tester, FakeForumServer(nbPosts: 31), page: 4, postNumber: 31);
    expect(text('Text of post 31').hitTestable(), findsOneWidget);
    expect(text('Text of post 30').hitTestable(), findsOneWidget);
  });

  testWidgets('shows a button when a page cannot be loaded', (tester) async {
    final server = FakeForumServer();
    await open(tester, server);
    server.isDown = true;
    await tester.dragUntilVisible(
      find.text('Retry'),
      find.byType(CustomScrollView),
      const Offset(0, -300),
      maxIteration: 100,
    );
    await tester.ensureVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    server.isDown = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsNothing);
    expect(text('Text of post 11'), findsOneWidget);
  });

  testWidgets('marks edited and erased posts', (tester) async {
    await open(
      tester,
      FakeForumServer(
        nbPosts: 3,
        posts: {
          1: {'updatedAt': DateTime(2026, 12, 2).millisecondsSinceEpoch},
          2: {'user': null, 'author': 'Anonymous', 'text': '', 'erased': true},
        },
      ),
    );
    expect(find.textContaining('edited '), findsOneWidget);
    expect(find.text('<erased>'), findsOneWidget);
    expect(find.text('Anonymous'), findsNothing);
    // Nothing to answer to in an erased post.
    expect(find.byTooltip('Reply'), findsNWidgets(2));

    await tester.tap(find.text('Sora').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(UserOrProfileScreen), findsOneWidget);
  });

  testWidgets(
    'replies to a post, without losing the text when it is refused',
    variant: kPlatformVariant,
    (tester) async {
      final server = FakeForumServer(nbPosts: 12);
      await open(tester, server);
      await tester.tap(find.byTooltip('Reply').hitTestable().first);
      await tester.pumpAndSettle();

      final field = find.byType(TextField);
      expect(tester.widget<TextField>(field).controller!.text, '@Sora #1\n> Text of post 1\n\n');
      await tester.enterText(field, 'Mino, always');
      await tester.pumpAndSettle();
      server.refusal = http.Response('{"error": "You post too much"}', 403);
      await tester.tap(find.byIcon(Icons.send).hitTestable());
      await tester.pumpAndSettle();
      await solveCaptcha(tester);
      expect(find.text('You post too much'), findsOneWidget);
      expect(find.text('Mino, always'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.send).hitTestable());
      await tester.pumpAndSettle();
      await solveCaptcha(tester);
      expect(server.postedCaptcha, ('abcd1234', '2c2a'));
      expect(find.byType(ForumEditorScreen), findsNothing);
      expect(text('Mino, always').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('posts nothing until the captcha is solved', (tester) async {
    final server = FakeForumServer(nbPosts: 1);
    await open(tester, server);
    await tester.tap(find.byType(PlatformFloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mino');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Sente to checkmate in one move'), findsOneWidget);

    await playCaptchaMove(tester, '2c', '3c');
    expect(find.text('Not a checkmate'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Mino'), findsOneWidget);
    expect(server.requests.where((request) => request.startsWith('POST')), isEmpty);

    // Another try, wrong at first.
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    await playCaptchaMove(tester, '2c', '3c');
    await solveCaptcha(tester);
    expect(find.byType(ForumEditorScreen), findsNothing);
    expect(text('Mino').hitTestable(), findsOneWidget);
  });

  testWidgets('fits the captcha in the dialog of a narrow phone', (tester) async {
    await open(tester, FakeForumServer(nbPosts: 1), surfaceSize: const Size(320, 600));
    await tester.tap(find.byType(PlatformFloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mino');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    final dialog = tester.getRect(
      find.descendant(of: find.byType(Dialog), matching: find.byType(Material)).first,
    );
    final board = tester.getRect(
      find.descendant(of: find.byType(Dialog), matching: find.byType(Shogiboard)),
    );
    expect(board.left, greaterThanOrEqualTo(dialog.left + 16));
    expect(board.right, lessThanOrEqualTo(dialog.right - 16));
    expect(dialog.expandToInclude(board), dialog);
  });

  testWidgets('hides the other buttons while all the reactions are shown', (tester) async {
    await open(
      tester,
      FakeForumServer(
        nbPosts: 1,
        posts: const {
          1: {'canEdit': true},
        },
      ),
    );
    await tester.tap(find.byTooltip('React'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edit'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edit'), findsOneWidget);
  });

  testWidgets('asks before what was written is lost', (tester) async {
    await open(tester, FakeForumServer(nbPosts: 1));
    await tester.tap(find.byType(PlatformFloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mino');
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.text('Mino'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.byType(ForumEditorScreen), findsNothing);
  });

  testWidgets('edits a post', (tester) async {
    await open(
      tester,
      FakeForumServer(
        nbPosts: 3,
        posts: const {
          2: {'canEdit': true},
        },
      ),
    );
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Text of post 2'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Better');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    // Without a captcha, as on the site.
    expect(find.byType(Dialog), findsNothing);
    expect(text('Better'), findsOneWidget);
    expect(find.textContaining('edited '), findsOneWidget);
  });

  testWidgets('reacts with a reaction that nobody had', (tester) async {
    final server = FakeForumServer(nbPosts: 1);
    await open(tester, server);
    expect(find.byType(Image), findsNothing);
    await tester.tap(find.byTooltip('React'));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNWidgets(ForumReaction.values.length));
    await tester.tap(find.byTooltip('heart'));
    await tester.pumpAndSettle();
    expect(server.requests.last, 'POST /forum/post/post1/react/heart/true');
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  group('says why one cannot reply:', () {
    for (final (name, server, authUser, message) in [
      (
        'closed',
        FakeForumServer(nbPosts: 1, topic: const {'closed': true}),
        fakeAuthUser,
        'This topic is now closed.',
      ),
      (
        'archived',
        FakeForumServer(nbPosts: 1, topic: const {'archived': true}),
        fakeAuthUser,
        'This topic has been archived and can no longer be replied to.',
      ),
      (
        'too few games',
        FakeForumServer(nbPosts: 1, canWrite: false),
        fakeAuthUser,
        "You can't post in the forums yet. Play some games!",
      ),
      (
        'not in the team',
        FakeForumServer(
          nbPosts: 1,
          canWrite: false,
          canReact: false,
          categ: const {'team': 'club', 'name': 'Club'},
        ),
        fakeAuthUser,
        'Join the Club team, to post in this forum',
      ),
      (
        'signed out',
        FakeForumServer(nbPosts: 1, canWrite: false, canReact: false),
        null,
        'Sign in',
      ),
    ]) {
      testWidgets(name, (tester) async {
        await open(tester, server, authUser: authUser);
        expect(find.text(message), findsOneWidget);
        expect(find.byType(PlatformFloatingActionButton), findsNothing);
        expect(find.byTooltip('Reply'), findsNothing);
      });
    }
  });

  testWidgets('fits a narrow phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      tester,
      FakeForumServer(
        nbPosts: 2,
        posts: {
          1: {
            'user': {'id': 'x', 'name': 'AVeryLongUserNameIndeed12345', 'title': 'PRO'},
            'canEdit': true,
            'reactions': {
              for (final reaction in ForumReaction.values)
                reaction.key: [for (var i = 0; i < 12; i++) 'user$i'],
            },
          },
        },
      ),
      surfaceSize: const Size(320, 600),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('React').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('quotes a post without what it quotes itself, and not all of a long one', () {
    ForumPost post(String text) => ForumPost(
      id: const ForumPostId('a'),
      number: 7,
      user: const LightUser(id: UserId('sora'), name: 'Sora'),
      text: text,
      createdAt: DateTime(2026),
      erased: false,
      modIcon: false,
      canEdit: false,
      reactions: const IMap.empty(),
    );
    expect(forumQuote(post('> Before\nMino\n\nis best')), '@Sora #7\n> Mino\n>\n> is best\n\n');
    expect(forumQuote(post('あ' * 300)), '@Sora #7\n> ${'あ' * 200}…\n\n');
  });
}
