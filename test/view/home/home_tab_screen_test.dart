import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/app.dart';
import 'package:lichess_mobile/src/model/account/home_widgets.dart';
import 'package:lichess_mobile/src/model/auth/auth_repository.dart';
import 'package:lichess_mobile/src/model/game/game_storage.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/view/account/profile_screen.dart';
import 'package:lichess_mobile/src/view/game/game_list_tile.dart';
import 'package:lichess_mobile/src/view/home/games_carousel.dart';
import 'package:lichess_mobile/src/view/home/home_shortcuts.dart';
import 'package:lichess_mobile/src/view/home/home_tab_screen.dart';
import 'package:lichess_mobile/src/view/lobby/lobby_presets.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/server_outage_display.dart';
import 'package:material_ui/material_ui.dart';

import '../../binding.dart';
import '../../example_data.dart';
import '../../mock_server_responses.dart';
import '../../model/auth/fake_app_auth.dart';
import '../../model/auth/fake_auth_storage.dart';
import '../../model/challenge/challenge_repository_test.dart';
import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../network/server_down_client.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('Home online', () {
    testWidgets('shows Play button', (tester) async {
      final app = await makeTestProviderScope(tester, child: const Application());
      await tester.pumpWidget(app);

      // wait for connectivity
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump();

      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('shows challenge button if has challenges', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/challenge') {
                  return mockResponse(challengesList, 200);
                }
                if (request.url.path == '/tournament/featured') {
                  return mockResponse('{"featured":[]}', 200);
                }
                return mockResponse('', 200);
              }),
            ),
          ),
        },
      );
      await tester.pumpWidget(app);

      // wait for connectivity
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump();

      // wait for challenge list to load
      await tester.pump();

      expect(
        tester
            .widget<SemanticIconButton>(
              find.ancestor(
                of: find.byIcon(LichessIcons.challenge),
                matching: find.byType(SemanticIconButton),
              ),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('no authUser, no stored game: shows welcome screen ', (tester) async {
      final app = await makeTestProviderScope(tester, child: const Application());
      await tester.pumpWidget(app);
      // wait for connectivity
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('libre, no-ads, open source shogi server.', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('About Lishogi...'), findsOneWidget);
    });

    testWidgets('authUser, no played game: do not show welcome screen', (tester) async {
      int nbUserGamesRequests = 0;
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/games/user/testuser') {
          nbUserGamesRequests++;
          return mockResponse('', 200);
        }
        if (request.url.path == '/tournament/featured') {
          return mockResponse('{"featured":[]}', 200);
        }
        return mockResponse('', 200);
      });
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(() => mockClient),
          ),
        },
      );
      await tester.pumpWidget(app);
      // wait for connectivity
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();

      expect(nbUserGamesRequests, 1);
      expect(find.text('Sign in'), findsNothing);
      expect(find.text('About Lishogi...'), findsNothing);
    });

    testWidgets('no authUser, with stored games: shows list of recent games', (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/tournament/featured') {
          return mockResponse('{"featured":[]}', 200);
        }
        return mockResponse('', 200);
      });
      final app = await makeTestProviderScope(
        tester,
        // Tall enough for what is below the presets.
        surfaceSize: const Size(390, 1600),
        child: const Application(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(() => mockClient),
          ),
        },
      );
      await tester.pumpWidget(app);

      final container = ProviderScope.containerOf(tester.element(find.byType(Application)));
      final storage = await container.read(gameStorageProvider.future);
      final games = generateExportedGames(count: 3);
      for (final game in games) {
        await storage.save(game);
      }

      // wait for connectivity
      await tester.pumpAndSettle();

      expect(find.text('About Lishogi...'), findsNothing);
      expect(find.text('Recent games'), findsOneWidget);
      expect(find.byType(GameListTile), findsNWidgets(3));
      expect(find.text('Anonymous'), findsNWidgets(3));
    });

    testWidgets('authUser, with played games: shows recent games', (tester) async {
      int nbUserGamesRequests = 0;
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/games/user/testuser') {
          nbUserGamesRequests++;
          return mockResponse(mockUserRecentGameResponse('testUser'), 200);
        }
        if (request.url.path == '/tournament/featured') {
          return mockResponse('{"featured":[]}', 200);
        }
        return mockResponse('', 200);
      });
      final app = await makeTestProviderScope(
        tester,
        // Tall enough for what is below the presets.
        surfaceSize: const Size(390, 1600),
        child: const Application(),
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(() => mockClient),
          ),
        },
      );
      await tester.pumpWidget(app);
      // wait for connectivity
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();

      expect(nbUserGamesRequests, 1);
      expect(find.text('About Lishogi...'), findsNothing);
      expect(find.text('Recent games'), findsOneWidget);
      expect(find.byType(GameListTile), findsNWidgets(3));
      expect(find.text('MightyNanook'), findsOneWidget);
    });

    testWidgets('shows ongoing games if any', (tester) async {
      int nbOngoingGamesRequests = 0;
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/account/playing') {
          nbOngoingGamesRequests++;
          return mockResponse(mockAccountOngoingGamesResponse(), 200);
        }
        if (request.url.path == '/tournament/featured') {
          return mockResponse('{"featured":[]}', 200);
        }
        return mockResponse('', 200);
      });
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(() => mockClient),
          ),
        },
      );
      await tester.pumpWidget(app);
      // wait for connectivity
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();

      expect(nbOngoingGamesRequests, 1);
      expect(find.text('About Lishogi...'), findsNothing);
      expect(find.text('Recent games'), findsNothing);
      expect(find.text('1 game in play'), findsOneWidget);
      expect(find.byType(OngoingGameCarouselItem), findsOneWidget);
    });

    group('home widgets edit mode', () {
      testWidgets('featured tournaments are listed with the reason when there are none to show', (
        tester,
      ) async {
        final mockClient = MockClient((request) {
          if (request.url.path == '/tournament/featured') {
            return mockResponse('{"featured":[]}', 200);
          }
          return mockResponse('', 200);
        });
        final app = await makeTestProviderScope(
          tester,
          // Tall enough for what is below the presets.
          surfaceSize: const Size(390, 1600),
          child: const Application(),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (ref) => FakeHttpClientFactory(() => mockClient),
            ),
          },
        );
        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Customize'));
        await tester.pumpAndSettle(); // wait for settings screen to open

        expect(find.widgetWithText(PlatformAppBar, 'Home widgets'), findsOneWidget);
        expect(find.widgetWithText(CheckboxListTile, 'Open tournaments'), findsOneWidget);
        expect(find.text('No open tournament right now'), findsOneWidget);

        await tester.tap(find.widgetWithText(TextButton, 'OK'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(PlatformAppBar, 'Home widgets'), findsNothing);
      });

      testWidgets('featured tournaments are listed without a reason when there are some to show', (
        tester,
      ) async {
        final mockClient = MockClient((request) {
          if (request.url.path == '/tournament/featured') {
            return mockResponse(mockFeaturedTournamentsResponse, 200);
          }
          return mockResponse('', 200);
        });
        final app = await makeTestProviderScope(
          tester,
          // Tall enough for what is below the presets.
          surfaceSize: const Size(390, 1600),
          child: const Application(),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (ref) => FakeHttpClientFactory(() => mockClient),
            ),
          },
        );
        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Customize'));
        await tester.pumpAndSettle(); // wait for settings screen to open

        expect(find.widgetWithText(PlatformAppBar, 'Home widgets'), findsOneWidget);
        expect(find.widgetWithText(CheckboxListTile, 'Open tournaments'), findsOneWidget);
        expect(find.text('No open tournament right now'), findsNothing);
      });

      testWidgets('hides a widget from the home screen', (tester) async {
        final app = await makeTestProviderScope(
          tester,
          child: const Application(),
          surfaceSize: const Size(390, 1800),
        );
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();
        expect(find.byType(OfflinePlayShortcuts), findsOneWidget);

        await tester.tap(find.text('Customize'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(CheckboxListTile, 'Play offline'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'OK'));
        await tester.pumpAndSettle();

        expect(find.byType(OfflinePlayShortcuts), findsNothing);
        expect(find.byType(TrainingShortcuts), findsOneWidget);
      });

      testWidgets('what works offline is shown there even if it is hidden', (tester) async {
        final app = await makeOfflineTestProviderScope(tester, child: const Application());
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Customize'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(CheckboxListTile, 'Play offline'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'OK'));
        await tester.pumpAndSettle();

        expect(find.byType(OfflinePlayShortcuts), findsOneWidget);
      });

      testWidgets('lists all the widgets offline', (tester) async {
        final app = await makeOfflineTestProviderScope(
          tester,
          child: const Application(),
          surfaceSize: const Size(390, 1200),
        );
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Customize'));
        await tester.pumpAndSettle();

        expect(find.byType(CheckboxListTile), findsNWidgets(HomeEditableWidget.shown.length));
        // The presets and the tournaments.
        expect(find.text('Needs an internet connection'), findsNWidgets(2));
        // The ratings and the friends.
        expect(find.text('Sign in to see it'), findsNWidgets(2));
      });
    });
  });

  group('Home offline', () {
    testWidgets('welcome screen: shows what works offline, not the links to the site', (
      tester,
    ) async {
      final app = await makeOfflineTestProviderScope(tester, child: const Application());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsNothing);
      expect(find.text('About Lishogi...'), findsNothing);
      expect(find.byType(OfflinePlayShortcuts), findsOneWidget);
      expect(find.byType(TrainingShortcuts), findsOneWidget);
      expect(find.text('None saved'), findsOneWidget);
    });

    testWidgets('shortcuts are one below the other with a large text', (tester) async {
      for (final (textScale, isRow) in [(1.0, true), (2.0, false)]) {
        final app = await makeTestProviderScopeApp(
          tester,
          surfaceSize: const Size(360, 1200),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: const Scaffold(
                body: SingleChildScrollView(child: TrainingShortcuts(hasServer: true)),
              ),
            ),
          ),
        );
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        final basics = tester.getRect(find.text('Shogi basics'));
        final coordinates = tester.getRect(find.text('Coordinates'));
        expect(coordinates.top, isRow ? basics.top : greaterThan(basics.bottom));
      }
    });

    testWidgets('a server that stops answering hides the lobby until it is back', (tester) async {
      var isServerUp = true;
      FakeWebSocketChannel? channel;
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) async {
                if (request.url.host == lichessUri('/').host && !isServerUp) {
                  throw const SocketException('Connection refused');
                }
                return http.Response('', 200);
              }),
            ),
          ),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
            FakeWebSocketChannelFactory(
              (route) => isServerUp
                  ? channel = FakeWebSocketChannel(route)
                  : throw const SocketException('Connection refused'),
            ),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LobbyPresets), findsOneWidget);
      expect(find.text('Server unavailable'), findsNothing);

      isServerUp = false;
      channel!.breakFromServer();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(LobbyPresets), findsNothing);
      expect(find.text('Server unavailable'), findsOneWidget);

      isServerUp = true;
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
      expect(find.byType(LobbyPresets), findsOneWidget);
      expect(find.text('Server unavailable'), findsNothing);
    });

    testWidgets('an offer stays in the lobby as long as its socket works', (tester) async {
      var isServerUp = true;
      final sent = <Object?>[];
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) async {
                if (request.url.host == lichessUri('/').host && !isServerUp) {
                  throw const SocketException('Connection reset');
                }
                return http.Response('', 200);
              }),
            ),
          ),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
            FakeWebSocketChannelFactory((route) {
              final channel = FakeWebSocketChannel(route);
              channel.sentMessagesExceptPing.listen(sent.add);
              return channel;
            }),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      sendServerSocketMessages(LobbyController.socketUri, [
        '{"t":"had","d":{"id":"myhook00","sri":"test-sri","clock":"5|0","perf":"realTime"}}',
      ]);
      await tester.pumpAndSettle();

      isServerUp = false;
      final container = ProviderScope.containerOf(tester.element(find.byType(Application)));
      container.read(lichessClientProvider).get(Uri(path: '/api/account')).ignore();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Server unavailable'), findsOneWidget);

      isServerUp = true;
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
      expect(find.text('Server unavailable'), findsNothing);
      expect(sent, isNot(contains('{"t":"cancel"}')));
      expect(container.read(lobbyControllerProvider).myHook, isNotNull);
      expect(find.text('Your game offer was cancelled'), findsNothing);
    });

    testWidgets('all the tabs tell that the device is offline, and the lobby is hidden', (
      tester,
    ) async {
      final app = await makeOfflineTestProviderScope(tester, child: const Application());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Presets'), findsNothing);
      expect(find.text('Lobby'), findsNothing);
      expect(find.byType(LobbyPresets), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text('Offline'), findsOneWidget);

      await tester.tap(find.text('Tools'));
      await tester.pumpAndSettle();
      expect(find.text('Offline'), findsOneWidget);
    });

    testWidgets('no authUser, with stored games: shows list of recent games', (tester) async {
      final app = await makeOfflineTestProviderScope(tester, child: const Application());
      await tester.pumpWidget(app);

      final container = ProviderScope.containerOf(tester.element(find.byType(Application)));
      final storage = await container.read(gameStorageProvider.future);
      final games = generateExportedGames(count: 3);
      for (final game in games) {
        await storage.save(game);
      }

      // wait for connectivity
      await tester.pumpAndSettle();

      expect(find.text('About Lishogi...'), findsNothing);
      expect(find.text('Recent games'), findsOneWidget);
      expect(find.byType(GameListTile), findsNWidgets(3));
      expect(find.text('Anonymous'), findsNWidgets(3));
    });

    testWidgets('authUser, with stored games: shows list of recent games', (tester) async {
      final app = await makeOfflineTestProviderScope(
        tester,
        child: const Application(),
        authUser: fakeAuthUser,
      );
      await tester.pumpWidget(app);

      final container = ProviderScope.containerOf(tester.element(find.byType(Application)));
      final storage = await container.read(gameStorageProvider.future);
      final games = generateExportedGames(count: 3, username: 'testUser');
      for (final game in games) {
        await storage.save(game);
      }

      // wait for connectivity
      await tester.pumpAndSettle();

      expect(find.text('About Lishogi...'), findsNothing);
      expect(find.text('Recent games'), findsOneWidget);
      expect(find.byType(GameListTile), findsNWidgets(3));
    });

    group('home customization tip', () {
      const customizeTip =
          "Tip: You can add more widgets to the Home Screen or remove those you don't need!";
      testWidgets('shown when logged out', (tester) async {
        final app = await makeTestProviderScope(tester, child: const Application());

        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump();

        expect(find.text(customizeTip), findsOneWidget);
      });

      testWidgets('shown when logged in', (tester) async {
        final app = await makeTestProviderScope(
          tester,
          child: const Application(),
          authUser: fakeAuthUser,
        );

        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump();

        expect(find.text(customizeTip), findsOneWidget);
      });

      testWidgets('Can be dismissed via button', (tester) async {
        final app = await makeTestProviderScope(tester, child: const Application());

        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump();

        expect(find.text(customizeTip), findsOneWidget);
        await tester.tap(find.text('Dismiss'));
        await tester.pumpAndSettle(); // wait for tip widget to be removed
        expect(find.text(customizeTip), findsNothing);
      });

      testWidgets('Not shown if already dismissed', (tester) async {
        final app = await makeTestProviderScope(tester, child: const Application());

        testBinding.sharedPreferences.setBool('app_hide_home_widget_customization_tip', true);

        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump();

        expect(find.text(customizeTip), findsNothing);
      });

      testWidgets('Can be dismissed via going to settings', (tester) async {
        final app = await makeTestProviderScope(tester, child: const Application());

        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump();

        expect(find.text(customizeTip), findsOneWidget);

        await tester.tap(find.text('Customize'));
        await tester.pumpAndSettle(); // wait for settings screen to open

        expect(find.widgetWithText(PlatformAppBar, 'Home widgets'), findsOneWidget);

        await tester.tap(find.widgetWithText(TextButton, 'OK'));
        await tester.pumpAndSettle(); // wait for home screen to re-appear

        // we're back on home
        expect(find.byType(AppBarLichessTitle), findsOneWidget);

        expect(find.text(customizeTip), findsNothing);
      });

      testWidgets('Not shown when > $kColdAppStartsHideCustomizationTipThreshold app starts', (
        tester,
      ) async {
        final app = await makeTestProviderScope(tester, child: const Application());

        testBinding.numAppStarts = kColdAppStartsHideCustomizationTipThreshold + 1;

        await tester.pumpWidget(app);

        // wait for connectivity
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump();

        expect(find.text(customizeTip), findsNothing);
      });
    });
  });

  group('Server offline', () {
    testWidgets('offline-capable widgets are kept, server-backed ones are replaced', (
      tester,
    ) async {
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        authUser: fakeAuthUser,
        // Tall surface so the whole list is laid out and nothing is missed
        // simply for being below the fold.
        surfaceSize: const Size(390, 1600),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => serverDownClient());
          }),
        },
      );
      await tester.pumpWidget(app);

      final container = ProviderScope.containerOf(tester.element(find.byType(Application)));
      final storage = await container.read(gameStorageProvider.future);
      for (final game in generateExportedGames(count: 3, username: 'testUser')) {
        await storage.save(game);
      }

      await tester.pumpAndSettle();

      // The outage message replaces the widgets that need the server...
      expect(find.byType(ServerOutageDisplay), findsOneWidget);
      expect(find.byType(LobbyPresets), findsNothing);
      expect(find.byType(AccountPerfCards), findsNothing);

      // ...but the locally stored games are still listed below it.
      expect(find.text('Recent games'), findsOneWidget);
      expect(find.byType(GameListTile), findsNWidgets(3));
    });

    testWidgets('a 502 shows the outage message', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => serverDownClient(statusCode: 502));
          }),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.textContaining('Lishogi is down'), findsOneWidget);
      expect(find.textContaining('scheduled maintenance'), findsNothing);
    });

    testWidgets('a 503 shows the maintenance message', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => serverDownClient(statusCode: 503));
          }),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.textContaining('scheduled maintenance'), findsOneWidget);
      expect(find.textContaining('Lishogi is down'), findsNothing);
    });
  });

  group('Sign in error handling', () {
    testWidgets('shows an error snackbar when sign-in fails', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        overrides: {
          appAuthProvider: appAuthProvider.overrideWith(
            (ref) => FakeFlutterAppAuth((request) async => throw Exception('authorization failed')),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsOneWidget);

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong.'), findsOneWidget);
    });

    testWidgets('does not show a snackbar when the user cancels sign-in', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        overrides: {
          appAuthProvider: appAuthProvider.overrideWith(
            (ref) => FakeFlutterAppAuth((request) async => throw userCancelled()),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsOneWidget);

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong.'), findsNothing);
    });
  });

  testWidgets('the title is the logo and the name of the site', (tester) async {
    final app = await makeTestProviderScope(
      tester,
      child: const Application(),
      authUser: fakeAuthUser,
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(PlatformAppBar, 'lishogi.org'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(PlatformAppBar),
        matching: find.textContaining('lishogi.org', findRichText: true),
      ),
      findsOneWidget,
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));
}
