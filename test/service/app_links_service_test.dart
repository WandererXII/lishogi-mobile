import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/account/ongoing_game.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/model/user/user_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/article/article_list_screen.dart';
import 'package:lichess_mobile/src/view/article/article_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_categ_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_topic_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/study/study_screen.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/view/user/user_screen.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../example_data.dart';
import '../model/auth/fake_auth_storage.dart';
import '../model/game/round_example_data.dart';
import '../model/puzzle/example_data.dart';
import '../model/puzzle/mock_server_responses.dart';
import '../network/fake_http_client_factory.dart';
import '../network/fake_websocket_channel.dart';
import '../test_provider_scope.dart';

// Response for a puzzle cached by the widget, with a different id than the daily.
final _mockStalePuzzleJson = makePuzzleBatchJson([makePuzzle(const PuzzleId('stal1'))]);

/// Answers the requests for the round at [path] with [round].
Override _roundHttpOverride(
  String path,
  String round, {
  Map<String, String> otherResponses = const {},
}) {
  return httpClientFactoryProvider.overrideWith((ref) {
    return FakeHttpClientFactory(
      () => MockClient((request) async {
        final body = request.url.path == path ? round : otherResponses[request.url.path];
        return body != null
            ? http.Response(body, 200, headers: {'content-type': 'application/json'})
            : http.Response('', 404);
      }),
    );
  });
}

class MockAppLinks() extends Mock implements AppLinks;

class MockGameRepository() extends Mock implements GameRepository;

class MockChallengeRepository() extends Mock implements ChallengeRepository;

class MockUserRepository() extends Mock implements UserRepository;

class MockAccountRepository() extends Mock implements AccountRepository;

class const _DailyPuzzleLinkTestWidget({final String? puzzleId}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(appLinksServiceProvider).handleDailyPuzzleLink(context, puzzleId);
      },
      child: const Text('test daily link'),
    );
  }
}

class const _TestWidget({required final Uri uri}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(appLinksServiceProvider).start();
        await ref.read(appLinksServiceProvider).handleAppLink(context, uri);
      },
      child: const Text('test link'),
    );
  }
}

/// Starts the [AppLinksService] when mounted, as the real app does at launch.
class const _ColdStartLauncher() extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ColdStartLauncher> createState() => _ColdStartLauncherState();
}

class _ColdStartLauncherState() extends ConsumerState<_ColdStartLauncher> {
  @override
  void initState() {
    super.initState();
    ref.read(appLinksServiceProvider).start();
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.shrink());
}

Future<void> triggerAppLink(
  WidgetTester tester,
  Uri appLinkUri, {
  Map<ProviderOrFamily, Override>? overrides,
  AuthUser? authUser,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    overrides: overrides,
    authUser: authUser,
    home: Scaffold(body: _TestWidget(uri: appLinkUri)),
  );
  await tester.pumpWidget(app);
  await tester.tap(find.text('test link'));
}

Future<void> triggerDailyPuzzleLink(
  WidgetTester tester,
  String? puzzleId, {
  Map<ProviderOrFamily, Override>? overrides,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    overrides: overrides,
    home: _DailyPuzzleLinkTestWidget(puzzleId: puzzleId),
  );
  await tester.pumpWidget(app);
  await tester.tap(find.text('test daily link'));
}

class const _LinkifyTestWidget({required final String url}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(appLinksServiceProvider).onLinkifyOpen(context, UrlElement(url));
      },
      child: const Text('test linkify'),
    );
  }
}

Future<void> triggerLinkifyOpen(WidgetTester tester, String url) async {
  final app = await makeTestProviderScopeApp(
    tester,
    home: Scaffold(body: _LinkifyTestWidget(url: url)),
  );
  await tester.pumpWidget(app);
  await tester.tap(find.text('test linkify'));
}

void main() {
  group('handleDailyPuzzleLink', () {
    // Builds an httpClientFactoryProvider override whose mock client routes
    // puzzle API endpoints to controlled responses.
    Override puzzleHttpOverride({bool failStaleFetch = false}) {
      return httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(
          () => MockClient((request) async {
            if (request.url.path == '/api/puzzle/daily') {
              return http.Response(mockDailyPuzzleResponse, 200);
            }
            if (request.url.path == '/training/mobile/stal1') {
              if (failStaleFetch) return http.Response('Server error', 500);
              return http.Response(_mockStalePuzzleJson, 200);
            }
            return http.Response('', 200);
          }),
        );
      });
    }

    testWidgets("no puzzle id: opens today's daily puzzle", (tester) async {
      await triggerDailyPuzzleLink(
        tester,
        null,
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('0XqV2'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', true),
      );
    });

    testWidgets('puzzle id matches daily: opens daily puzzle without extra fetch', (tester) async {
      // PuzzleRepository.fetch() does not set isDailyPuzzle, so if puzzleProvider
      // were called (wrongly) the assertion on isDailyPuzzle: true would fail.
      await triggerDailyPuzzleLink(
        tester,
        '0XqV2', // same id as the daily puzzle
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('0XqV2'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', true),
      );
    });

    testWidgets('puzzle id differs from daily: opens specific puzzle not flagged as daily', (
      tester,
    ) async {
      await triggerDailyPuzzleLink(
        tester,
        'stal1',
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('stal1'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', isNot(true)),
      );
    });

    testWidgets('puzzle id differs from daily and fetch fails: falls back to daily puzzle', (
      tester,
    ) async {
      await triggerDailyPuzzleLink(
        tester,
        'stal1',
        overrides: {httpClientFactoryProvider: puzzleHttpOverride(failStaleFetch: true)},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('0XqV2'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', true),
      );
    });

    testWidgets('replaces existing PuzzleScreen instead of stacking a duplicate', (tester) async {
      AppLinksService? capturedService;
      BuildContext? capturedContext;

      final app = await makeTestProviderScopeApp(
        tester,
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
        home: Consumer(
          builder: (context, ref, _) {
            capturedService = ref.read(appLinksServiceProvider);
            capturedContext = context;
            return ElevatedButton(
              onPressed: () async {
                await ref.read(appLinksServiceProvider).handleDailyPuzzleLink(context, null);
              },
              child: const Text('go to puzzle'),
            );
          },
        ),
      );
      await tester.pumpWidget(app);

      // First tap: pushes PuzzleScreen.
      await tester.tap(find.text('go to puzzle'));
      await tester.pumpAndSettle();
      expect(find.byType(PuzzleScreen), findsOneWidget);

      // Second call from the home context (still mounted below PuzzleScreen):
      // should replace rather than push. Fire-and-forget: the push future only
      // resolves when the route is popped, so we drive it via pumpAndSettle.
      unawaited(capturedService!.handleDailyPuzzleLink(capturedContext!, null));
      await tester.pumpAndSettle();

      // Pressing back must return to the home widget — no extra PuzzleScreen in the stack.
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('go to puzzle'), findsOneWidget);
      expect(find.byType(PuzzleScreen), findsNothing);
    });
  });

  group('resolveAppLinkUri', () {
    testWidgets('Nothing happens for an empty path', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait for any navigation to complete
      expect(find.text('test link'), findsOneWidget); // Still on the same screen
    });

    testWidgets('resolves /study/{id} to StudyScreen route', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/study/p9uY0321');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait study screen to load
      expect(
        tester.widget(find.byType(StudyScreen)),
        isA<StudyScreen>()
            .having((s) => s.options.id, 'id', 'p9uY0321')
            .having((s) => s.options.initialChapter, 'initialChapter', isNull),
      );
    });

    testWidgets('resolves /study/{id}/{chapter} to StudyScreen route with initial chapter', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lishogi.org/study/p9uY0321/abcd1234');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait study screen to load
      expect(
        tester.widget(find.byType(StudyScreen)),
        isA<StudyScreen>()
            .having((s) => s.options.id, 'id', 'p9uY0321')
            .having((s) => s.options.initialChapter, 'initialChapter', 'abcd1234'),
      );
    });

    for (final (path, screen) in [
      ('/article', ArticleListScreen),
      ('/article/author/sora', ArticleListScreen),
      ('/article/mockArt1', ArticleScreen),
      ('/article/mockArt1/en/a-slug', ArticleScreen),
      ('/forum', ForumScreen),
      ('/forum/game-analysis', ForumCategoryScreen),
      ('/forum/game-analysis/a-topic?page=3#25', ForumTopicScreen),
    ]) {
      testWidgets('resolves $path to $screen', (WidgetTester tester) async {
        await triggerAppLink(tester, Uri.parse('https://lishogi.org$path'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(screen), findsOneWidget);
      });
    }

    for (final path in ['/article/new', '/article/edit/mockArt1/en', '/forum/game-analysis/form']) {
      testWidgets('leaves $path to the website', (WidgetTester tester) async {
        await triggerAppLink(tester, Uri.parse('https://lishogi.org$path'));
        await tester.pumpAndSettle();
        expect(find.text('test link'), findsOneWidget);
      });
    }

    testWidgets('resolves /forum/redirect/post/{id} to the topic of the post', (
      WidgetTester tester,
    ) async {
      await triggerAppLink(
        tester,
        Uri.parse('https://lishogi.org/forum/redirect/post/abcd1234'),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient((request) async {
                if (request.url.path == '/forum/redirect/post/abcd1234') {
                  return http.Response(
                    '{"categ":"game-analysis","topic":"a-topic","page":3,"number":25}',
                    200,
                  );
                }
                return http.Response('', 404);
              }),
            );
          }),
        },
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<ForumTopicScreen>(find.byType(ForumTopicScreen)).params, (
        categSlug: 'game-analysis',
        topicSlug: 'a-topic',
        page: 3,
        postNumber: 25,
      ));
    });

    testWidgets('resolves /training/{id} to PuzzleScreen route', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/training/61044');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait puzzle screen to load
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzleId, 'id', '61044')
            .having((s) => s.openCasual, 'openCasual', true),
      );
    });

    testWidgets('resolves bare /training to PuzzleScreen with the mix angle', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lishogi.org/training');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait puzzle screen to load
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzleId, 'id', isNull)
            .having((s) => s.angle, 'angle', PuzzleThemeKey.mix),
      );
    });

    testWidgets('resolves /analysis to a standalone AnalysisScreen', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/analysis');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait analysis screen to load
      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>().having(
          (s) => s.options,
          'options',
          const AnalysisOptions.standalone(variant: Variant.standard),
        ),
      );
    });

    testWidgets('does not take /analysis/sente for the analysis board', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lishogi.org/analysis/sente');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(find.byType(AnalysisScreen), findsNothing);
    });

    testWidgets('resolves bare /editor to BoardEditorScreen with default position', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lishogi.org/editor');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>()
            .having((s) => s.params?.initialSfen, 'initialSfen', isNull)
            .having((s) => s.params?.initialOrientation, 'orientation', Side.sente),
      );
    });

    testWidgets('resolves trailing-slash /editor/ to BoardEditorScreen with default position', (
      WidgetTester tester,
    ) async {
      // /editor/ parses to an empty trailing path segment, so the reconstructed SFEN is
      // empty: it must fall back to the default position rather than fail validation.
      final uri = Uri.parse('https://lishogi.org/editor/?color=gote');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(find.textContaining('Invalid SFEN'), findsNothing);
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>()
            .having((s) => s.params?.initialSfen, 'initialSfen', isNull)
            .having((s) => s.params?.initialOrientation, 'orientation', Side.gote),
      );
    });

    testWidgets('resolves /editor/{sfen} reconstructing the SFEN from path segments', (
      WidgetTester tester,
    ) async {
      // Ranks are split by '/' and metadata spaces are encoded as '_'.
      final uri = Uri.parse(
        'https://lishogi.org/editor/r2gk2n1/7sl/4ppbgp/lpR3pp1/p1p2P2P/1P1+n2PPL/P1P3N2/1BS1GS3/LN2K3G_b_SP2p_87',
      );
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>()
            .having(
              (s) => s.params?.initialSfen,
              'initialSfen',
              'r2gk2n1/7sl/4ppbgp/lpR3pp1/p1p2P2P/1P1+n2PPL/P1P3N2/1BS1GS3/LN2K3G b SP2p 87',
            )
            .having((s) => s.params?.initialOrientation, 'orientation', Side.sente),
      );
    });

    testWidgets('resolves /editor/{sfen}?color=gote with gote orientation', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse(
        'https://lishogi.org/editor/l1g1k2n1/1s4rsl/4ppbgp/1ppp2pp1/p4P2P/1P2+n1PP1/P1P3NGL/SB1G5/LNR1K1S2_w_2p_64?color=gote',
      );
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>().having(
          (s) => s.params?.initialOrientation,
          'orientation',
          Side.gote,
        ),
      );
    });

    testWidgets(
      'shows error snackbar but still opens editor with default position for invalid SFEN',
      (WidgetTester tester) async {
        final uri = Uri.parse('https://lishogi.org/editor/not-a-valid-sfen');
        await triggerAppLink(tester, uri);
        await tester.pumpAndSettle();
        expect(find.textContaining('Invalid SFEN'), findsOneWidget);
        expect(
          tester.widget(find.byType(BoardEditorScreen)),
          isA<BoardEditorScreen>().having((s) => s.params?.initialSfen, 'initialSfen', isNull),
        );
      },
    );

    testWidgets('resolves /tournament/{id} to TournamentScreen route', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/tournament/61044');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait tournament screen to load
      expect(
        tester.widget(find.byType(TournamentScreen)),
        isA<TournamentScreen>()
            .having((s) => s.id, 'id', '61044')
            .having((s) => s.initialPlayerId, 'initialPlayerId', isNull),
      );
    });

    testWidgets(
      'resolves /tournament/{id}?player={name} to TournamentScreen with initialPlayerId',
      (WidgetTester tester) async {
        final uri = Uri.parse('https://lishogi.org/tournament/spring26?player=realcyberbird');
        await triggerAppLink(tester, uri);
        await tester.pumpAndSettle();
        expect(
          tester.widget(find.byType(TournamentScreen)),
          isA<TournamentScreen>()
              .having((s) => s.id, 'id', 'spring26')
              .having((s) => s.initialPlayerId, 'initialPlayerId', const UserId('realcyberbird')),
        );
      },
    );

    final finishedGame = generateExportedGames(count: 1).first.copyWith(status: GameStatus.draw);

    testWidgets('resolves /game/gameid link for finished game', (WidgetTester tester) async {
      // lishogi.org/game/gameid -> Opens analysis at the first move
      final uri = Uri.parse('https://lishogi.org/game/${finishedGame.id.value}');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.initialMoveCursor, 'move number', 0),
      );
    });

    testWidgets('resolves /game/gameid link for finished game with ply fragment', (
      WidgetTester tester,
    ) async {
      // lishogi.org/game/gameid#20 -> Opens analysis at move 20
      final uri = Uri.parse('https://lishogi.org/game/${finishedGame.id.value}#20');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.initialMoveCursor, 'move number', 20),
      );
    });

    testWidgets('the ply of a link counts from 1 in a handicap game', (tester) async {
      final start = positionFromSfen(
        'lnsgkgsnl/7b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
      );
      final game = finishedGame.copyWith(steps: IList([GameStep(position: start)]));
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(game.id)).thenAnswer((_) async => game);

      await triggerAppLink(
        tester,
        Uri.parse('https://lishogi.org/${game.id.value}#3'),
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<AnalysisScreen>(find.byType(AnalysisScreen)).options.initialMoveCursor,
        2,
      );
    });

    testWidgets('resolves /game/gameid/gote finished game link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/game/${finishedGame.id.value}/gote');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.orientation, 'player color', Side.gote),
      );
    });

    testWidgets('resolves legacy /gameid link for finished game with ply fragment', (
      WidgetTester tester,
    ) async {
      // lishogi.org/gameid#20 -> Opens analysis at move 20
      final uri = Uri.parse('https://lishogi.org/${finishedGame.id.value}#20');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.initialMoveCursor, 'move number', 20)
            .having((s) => s.options.orientation, 'player color', Side.sente),
      );
    });

    testWidgets('resolves legacy /gameid/gote finished game link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/${finishedGame.id.value}/gote');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.orientation, 'player color', Side.gote),
      );
    });

    testWidgets('does not take /training/{color} for a legacy game link', (
      WidgetTester tester,
    ) async {
      // "training" is a valid game id, and "sente" a valid puzzle id
      final uri = Uri.parse('https://lishogi.org/training/sente');
      final mockGameRepository = MockGameRepository();

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for puzzle screen to load

      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>().having((s) => s.puzzleId, 'id', 'sente'),
      );
      verifyNever(() => mockGameRepository.getGame(const GameId('training')));
    });

    testWidgets('does not take a path that is not 8 characters for a legacy game link', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lishogi.org/about');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();

      expect(find.text('test link'), findsOneWidget); // Still on the same screen
      expect(tester.takeException(), isNull);
    });

    testWidgets('resolves /game/gameid link for imported game to analysis', (
      WidgetTester tester,
    ) async {
      final mockGameRepository = MockGameRepository();
      final importedGame = generateExportedGames(count: 1).first.copyWith(
        status: GameStatus.started,
        source: GameSource.import,
        gote: const Player(),
        sente: const Player(),
      );
      when(() => mockGameRepository.getGame(importedGame.id)).thenAnswer((_) async => importedGame);

      final uri = Uri.parse('https://lishogi.org/game/${importedGame.id.value}');

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>().having((s) => s.options.gameId, 'id', importedGame.id.value),
      );
      expect(find.byType(TvScreen), findsNothing);
    });

    testWidgets('resolves /game/gameid link for ongoing game', (WidgetTester tester) async {
      final mockGameRepository = MockGameRepository();
      final ongoingGame = generateExportedGames(count: 1).first.copyWith(
        status: GameStatus.started,
        gote: const Player(
          user: LightUser(id: UserId('goteId'), name: 'Gote'),
        ),
        sente: const Player(
          user: LightUser(id: UserId('senteId'), name: 'Sente'),
        ),
      );
      when(() => mockGameRepository.watchRound(ongoingGame.id, Side.sente)).thenAnswer(
        (_) async => RoundData.fromJson(
          jsonDecode(
            makeRoundJson(
              ongoingGame.id,
              '',
              senteUserName: ongoingGame.sente.user!.name,
              goteUserName: ongoingGame.gote.user!.name,
            ),
          ) as Map<String, dynamic>,
        ),
      );
      when(() => mockGameRepository.getGame(ongoingGame.id)).thenAnswer((_) async => ongoingGame);

      final uri = Uri.parse('https://lishogi.org/game/${ongoingGame.id.value}');

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );

      // First frame mounts the game controller (which opens the game socket),
      // the lag pump lets it connect.
      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);

      await tester.pumpAndSettle(); // Wait for TV screen to load

      expect(
        tester.widget(find.byType(TvScreen)),
        isA<TvScreen>().having((s) => s.initialGame?.$1, 'id', ongoingGame.id),
      );
    });

    testWidgets('resolves /game/gameid link to GameScreen for ongoing game when user is playing', (
      WidgetTester tester,
    ) async {
      final mockGameRepository = MockGameRepository();
      final mockAccountRepository = MockAccountRepository();
      const gameFullId = GameFullId('game0000aaaa');
      final ongoingGame = generateExportedGames(count: 1).first.copyWith(
        status: GameStatus.started,
        sente: Player(
          user: LightUser(id: fakeAuthUser.user.id, name: fakeAuthUser.user.name),
        ),
        gote: const Player(
          user: LightUser(id: UserId('opponent'), name: 'Opponent'),
        ),
      );
      when(() => mockGameRepository.getRound(gameFullId)).thenAnswer(
        (_) async => RoundData.fromJson(
          jsonDecode(
            makeRoundJson(
              ongoingGame.id,
              '',
              senteUserName: fakeAuthUser.user.name,
              goteUserName: 'Opponent',
              youAre: Side.sente,
            ),
          ) as Map<String, dynamic>,
        ),
      );
      when(() => mockGameRepository.getGame(ongoingGame.id)).thenAnswer((_) async => ongoingGame);
      when(() => mockAccountRepository.getOngoingGames(nb: 3)).thenAnswer(
        (_) async => [
          OngoingGame(
            id: ongoingGame.id,
            fullId: gameFullId,
            orientation: Side.sente,
            sfen: kInitialSfen,
            perf: Perf.realTime,
            variant: Variant.standard,
            isMyTurn: true,
          ),
        ].lock,
      );

      final uri = Uri.parse('https://lishogi.org/game/${ongoingGame.id.value}');

      await triggerAppLink(
        tester,
        uri,
        authUser: fakeAuthUser,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
          accountRepositoryProvider: accountRepositoryProvider.overrideWith(
            (_) => mockAccountRepository,
          ),
        },
      );

      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);

      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        tester.widget(find.byType(GameScreen)),
        isA<GameScreen>().having((s) => s.source, 'source', const ExistingGameSource(gameFullId)),
      );
      expect(find.byType(TvScreen), findsNothing);
    });

    testWidgets('replaces existing screen instead of stacking a duplicate', (tester) async {
      AppLinksService? capturedService;
      BuildContext? capturedContext;

      final uri = Uri.parse('https://lishogi.org/training/61044');

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, ref, _) {
            capturedService = ref.read(appLinksServiceProvider);
            capturedContext = context;
            return ElevatedButton(
              onPressed: () async {
                await ref.read(appLinksServiceProvider).handleAppLink(context, uri);
              },
              child: const Text('go to puzzle'),
            );
          },
        ),
      );
      await tester.pumpWidget(app);

      // First tap: pushes PuzzleScreen.
      await tester.tap(find.text('go to puzzle'));
      await tester.pumpAndSettle();
      expect(find.byType(PuzzleScreen), findsOneWidget);

      // Second call from the home context (still mounted below PuzzleScreen):
      // should replace rather than push. Fire-and-forget: the push future only
      // resolves when the route is popped, so we drive it via pumpAndSettle.
      unawaited(capturedService!.handleAppLink(capturedContext!, uri));
      await tester.pumpAndSettle();

      // Pressing back must return to the home widget — no extra PuzzleScreen in the stack.
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('go to puzzle'), findsOneWidget);
      expect(find.byType(PuzzleScreen), findsNothing);
    });

    testWidgets('goes back from an article to the one that had the link', (tester) async {
      await triggerAppLink(tester, Uri.parse('https://lishogi.org/article/first'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final context = tester.element(find.byType(ArticleScreen));
      unawaited(
        ProviderScope.containerOf(context)
            .read(appLinksServiceProvider)
            .handleAppLink(context, Uri.parse('https://lishogi.org/article/second')),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<ArticleScreen>(find.byType(ArticleScreen)).id, 'second');
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<ArticleScreen>(find.byType(ArticleScreen)).id, 'first');
    });

    testWidgets('resolves /game/challengeId link for open challenge', (WidgetTester tester) async {
      const challenge = Challenge(
        id: ChallengeId('abcdefgh'),
        challenger: (
          user: LightUser(id: UserId('thibault'), name: 'Thibault'),
          rating: 3000,
          provisionalRating: null,
          lagRating: null,
        ),
        status: ChallengeStatus.created,
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: ClockConfig(300, increment: 30),
        rated: true,
        sideChoice: SideChoice.sente,
      );
      final uri = Uri.parse('https://lishogi.org/game/${challenge.id.value}');
      final mockChallengeRepository = MockChallengeRepository();
      when(() => mockChallengeRepository.show(challenge.id)).thenAnswer((_) async => challenge);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          challengeRepositoryProvider: challengeRepositoryProvider.overrideWith(
            (_) => mockChallengeRepository,
          ),
        },
      );
      await tester.pumpAndSettle(); // Wait for challenge screen to load

      expect(find.text('Thibault challenges you: ☖ Gote • Rated • 5+30'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      // challenges from link cannot be declined
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('does not resolve legacy /challengeId link', (WidgetTester tester) async {
      const challengeId = ChallengeId('abcdefgh');
      final uri = Uri.parse('https://lishogi.org/${challengeId.value}');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(const GameId('abcdefgh')))
          .thenThrow(Exception('Not found'));
      final mockChallengeRepository = MockChallengeRepository();

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
          challengeRepositoryProvider: challengeRepositoryProvider.overrideWith(
            (_) => mockChallengeRepository,
          ),
        },
      );
      await tester.pumpAndSettle();

      verify(() => mockGameRepository.getGame(const GameId('abcdefgh'))).called(1);
      verifyNever(() => mockChallengeRepository.show(challengeId));
      expect(find.text('test link'), findsOneWidget); // Still on the same screen
    });

    testWidgets('resolves /@/user link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/@/thibault');
      final mockUserRepository = MockUserRepository();
      when(() => mockUserRepository.getUser(const UserId('thibault'))).thenAnswer(
        (_) async => const User(id: UserId('thibault'), username: 'Thibault', perfs: IMap.empty()),
      );

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          userRepositoryProvider: userRepositoryProvider.overrideWith((_) => mockUserRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for user screen to load

      expect(
        tester.widget(find.byType(UserScreen)),
        isA<UserScreen>().having((s) => s.user.id, 'user id', const UserId('thibault')),
      );
    });

    testWidgets('resolves /@/user/tv link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/@/thibault/tv');
      final mockUserRepository = MockUserRepository();
      when(() => mockUserRepository.getUser(const UserId('thibault'))).thenAnswer(
        (_) async => const User(id: UserId('thibault'), username: 'Thibault', perfs: IMap.empty()),
      );
      final testGame = generateExportedGames(count: 1).first;
      when(() => mockUserRepository.getCurrentGame(const UserId('thibault')))
          .thenAnswer((_) async => testGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          httpClientFactoryProvider: _roundHttpOverride(
            '/${testGame.id.value}/sente',
            makeRoundJson(
              testGame.id,
              '',
              senteUserName: testGame.sente.user?.name ?? 'Sente',
              goteUserName: testGame.gote.user?.name ?? 'Gote',
            ),
          ),
          userRepositoryProvider: userRepositoryProvider.overrideWith((_) => mockUserRepository),
        },
      );

      // Wait a frame for the async getCurrentGame lookup to complete, then a
      // frame for the game controller to mount and open the game socket.
      await tester.pump();
      await tester.pump();

      await tester.pumpAndSettle(); // Wait for tv screen to load

      expect(
        tester.widget(find.byType(TvScreen)),
        isA<TvScreen>().having((s) => s.user?.id, 'user id', const UserId('thibault')),
      );
    });

    testWidgets('Shows error snackbar for invalid user', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/@/hikaru');
      final mockUserRepository = MockUserRepository();
      when(() => mockUserRepository.getUser(const UserId('hikaru')))
          .thenThrow(Exception('User not found'));

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          userRepositoryProvider: userRepositoryProvider.overrideWith((_) => mockUserRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for snackbar to show

      expect(find.byType(UserScreen), findsNothing);

      expect(find.text('Cannot find user hikaru'), findsOneWidget);
    });

    testWidgets('Shows tv screen for /tv/<channel> link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/tv/standard');
      await triggerAppLink(
        tester,
        uri,
        overrides: {
          httpClientFactoryProvider: _roundHttpOverride(
            '/v3pIFdTz/sente',
            makeRoundJson(
              const GameId('v3pIFdTz'),
              '',
              senteUserName: 'sentePlayer',
              goteUserName: 'gotePlayer',
            ),
            otherResponses: const {
              '/api/tv/channels': '{"standard": {"color": "sente", "gameId": "v3pIFdTz", "rating": 2615, "user": {"id": "senteplayer", "name": "sentePlayer"}}}',
            },
          ),
        },
      );
      // First frame resolves the channel and mounts the game controller, which
      // opens the game socket; the lag pump lets it connect.
      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);
      await tester.pumpAndSettle(); // Wait for TV screen to load

      expect(
        tester.widget(find.byType(TvScreen)),
        isA<TvScreen>().having((s) => s.channel, 'channel', TvChannel.standard),
      );
    });

    testWidgets('does not resolve /tv link without a channel', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/tv');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(find.byType(TvScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not resolve /tv/<invalid> link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lishogi.org/tv/not-a-real-channel');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();

      expect(find.byType(TvScreen), findsNothing);
      expect(find.text('Invalid TV channel: not-a-real-channel'), findsOneWidget);
    });
  });

  group('onLinkifyOpen', () {
    testWidgets('routes a relative url to the in-app screen', (WidgetTester tester) async {
      await triggerLinkifyOpen(tester, '/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsOneWidget);
    });

    testWidgets('routes a first-party url to the in-app screen', (WidgetTester tester) async {
      await triggerLinkifyOpen(tester, 'https://$kLichessHost/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsOneWidget);
    });

    testWidgets('does not treat a host prefixed with the lishogi host as first-party', (
      WidgetTester tester,
    ) async {
      await triggerLinkifyOpen(tester, 'https://$kLichessHost.evil.com/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not treat userinfo disguising an attacker host as first-party', (
      WidgetTester tester,
    ) async {
      await triggerLinkifyOpen(tester, 'https://$kLichessHost@evil.com/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('start (deep link subscription)', () {
    testWidgets('a cold-start link is handled exactly once', (tester) async {
      // An invalid-SFEN editor link shows a snackbar, and snackbars queue rather
      // than dedup, so a double-handled link surfaces as a duplicate.
      final coldStartUri = Uri.parse('https://lishogi.org/editor/not-a-valid-sfen');
      final navigatorKey = GlobalKey<NavigatorState>();

      final mockAppLinks = MockAppLinks();
      // The stream emits the cold-start link as its first (and only) event.
      when(() => mockAppLinks.uriLinkStream).thenAnswer((_) => Stream.value(coldStartUri));
      // getInitialLink() also returns it, so handling it too would duplicate.
      when(() => mockAppLinks.getInitialLink()).thenAnswer((_) async => coldStartUri);

      final app = await makeTestProviderScope(
        tester,
        overrides: {
          currentNavigatorKeyProvider: currentNavigatorKeyProvider.overrideWithValue(navigatorKey),
          appLinksServiceProvider: appLinksServiceProvider.overrideWith((ref) {
            final service = AppLinksService(ref, appLinks: mockAppLinks);
            ref.onDispose(service.dispose);
            return service;
          }),
        },
        child: MaterialApp(
          navigatorKey: navigatorKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const _ColdStartLauncher(),
        ),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsOneWidget);
      expect(find.textContaining('Invalid SFEN'), findsOneWidget);
      verifyNever(() => mockAppLinks.getInitialLink());

      // Dismiss the current snackbar; a duplicate would surface behind it.
      tester
          .firstState<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
      expect(find.textContaining('Invalid SFEN'), findsNothing);
    });
  });
}
