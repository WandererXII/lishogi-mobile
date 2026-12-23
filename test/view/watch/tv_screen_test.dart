import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../example_data.dart';
import '../../model/game/round_example_data.dart';
import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  const gameId = GameId('qVChCOTc');
  final tvSocketUri = Uri(path: '/watch/$gameId/sente/v6');

  /// The data of a game between Peter and Steven, for a spectator.
  String roundJson(String moves, {int socketVersion = 0, GameStatus status = .started}) =>
      makeRoundJson(
        gameId,
        moves,
        senteUserName: 'Peter',
        goteUserName: 'Steven',
        socketVersion: socketVersion,
        status: status,
      );

  /// Overrides the HTTP client with one that gives the response of [responses] for a path.
  Override serverOverride(Map<String, FutureOr<String> Function()> responses) =>
      httpClientFactoryProvider.overrideWith(
        (_) => FakeHttpClientFactory(
          () => MockClient((request) async {
            final response = responses[request.url.path];
            return response != null
                ? await mockResponse(await response(), 200)
                : await mockResponse('', 404);
          }),
        ),
      );

  /// Waits for the response of the server, then for the socket to be connected.
  Future<void> waitForGame(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(kFakeWebSocketConnectionLag);
    await tester.pump();
  }

  Future<void> goToBackgroundAndBack(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
  }

  const firstPawnMove =
      '{"t": "usi", "v": 1, "d": {"ply": 1, "usi": "7g7f", "sfen": "lnsgkgsnl/1r5b1/ppppppppp/9/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL w - 2", "clock": {"sente": 180, "gote": 180, "sPer": 0, "gPer": 0}}}';
  const sentePawn = Piece(side: .sente, role: .pawn);
  const gotePawn = Piece(side: .gote, role: .pawn);

  group('TvScreen (readonly GameLayout board)', () {
    Future<void> openGame(
      WidgetTester tester, [
      Map<String, FutureOr<String> Function()> responses = const {},
    ]) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TvScreen(channel: TvChannel.standard, initialGame: (gameId, Side.sente)),
        overrides: {
          httpClientFactoryProvider: serverOverride({
            '/$gameId/sente': () => roundJson(''),
            '/api/tv/channels': () => _channelsJson(gameId, side: Side.sente),
            ...responses,
          }),
        },
      );
      await tester.pumpWidget(app);
    }

    testWidgets('loads the game and displays a non-interactive board', (tester) async {
      await openGame(tester);

      // While loading, an empty board is shown.
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester), isEmpty);

      await waitForGame(tester);

      // The full position is displayed once the game loads.
      expect(getBoardPieces(tester).length, 40);
      expect(find.text('Peter'), findsOneWidget);
      expect(find.text('Steven'), findsOneWidget);

      // The TV board is a spectator board: it must not be interactive.
      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isFalse);
    });

    testWidgets('updates the board when a move event is received', (tester) async {
      await openGame(tester);
      await waitForGame(tester);

      expect(boardHasPiece(tester, Square.parse('7g')!, sentePawn), isTrue);

      sendServerSocketMessages(tvSocketUri, [firstPawnMove]);
      await tester.pump();
      await tester.pump();

      // The board advances to the new position and stays non-interactive.
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
      expect(getBoardPieces(tester).containsKey(Square.parse('7g')), isFalse);
      expect(getBoardLastMove(tester), MoveOrDrop.parse('7g7f'));
      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isFalse);
    });

    testWidgets('shows the byoyomi periods the players have left', (tester) async {
      await openGame(tester, {
        '/$gameId/sente': () => makeRoundJson(
          gameId,
          '7g7f 3c3d',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          clock: roundTestClock(
            const ClockConfig(60, byoyomi: 30, periods: 3),
            sente: const Duration(seconds: 1),
          ),
        ),
      });
      await waitForGame(tester);

      Clock clockAt(Alignment alignment) {
        final clocks = tester.widgetList<Clock>(find.byType(Clock)).toList();
        expect(clocks, hasLength(2));
        return alignment == .topCenter ? clocks.first : clocks.last;
      }

      expect(clockAt(.topCenter).periodsLeft, 3);
      expect(clockAt(.bottomCenter).periodsLeft, 3);

      // Sente used a period before moving.
      sendServerSocketMessages(tvSocketUri, [
        '{"t": "usi", "v": 1, "d": {"ply": 3, "usi": "2g2f", "sfen": "lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2P4P1/PP1PPPP1P/1B5R1/LNSGKGSNL w - 4", "clock": {"sente": 30, "gote": 60, "sPer": 2, "gPer": 0}}}',
      ]);
      await tester.pump();
      await tester.pump();

      expect(clockAt(.topCenter).periodsLeft, 3);
      expect(clockAt(.bottomCenter).periodsLeft, 1);
    });

    testWidgets('navigates to the previous move with the bottom bar', (tester) async {
      await openGame(tester);
      await waitForGame(tester);

      sendServerSocketMessages(tvSocketUri, [firstPawnMove]);
      await tester.pump();
      await tester.pump();
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);

      // Step back one move via the bottom bar.
      await tester.tap(find.byKey(const ValueKey('goto-previous')));
      await tester.pump();

      // The board shows the position before the move again.
      expect(boardHasPiece(tester, Square.parse('7g')!, sentePawn), isTrue);
      expect(getBoardPieces(tester).containsKey(Square.parse('7f')), isFalse);
      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isFalse);
    });

    testWidgets('fetches the game again when the socket cannot catch up after a reconnect', (
      tester,
    ) async {
      var round = roundJson('');
      await openGame(tester, {'/$gameId/sente': () => round});
      await waitForGame(tester);
      expect(boardHasPiece(tester, Square.parse('7g')!, sentePawn), isTrue);

      // The socket was down while two moves were played.
      round = roundJson('7g7f 3c3d', socketVersion: 2);
      sendServerSocketMessages(tvSocketUri, ['{"t": "resync"}']);
      await waitForGame(tester);
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
      expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);

      // The next move follows the version of that data, with no gap.
      sendServerSocketMessages(tvSocketUri, [
        '{"t": "usi", "v": 3, "d": {"ply": 3, "usi": "2g2f", "sfen": "lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2P4P1/PP1PPPP1P/1B5R1/LNSGKGSNL w - 4", "clock": {"sente": 180, "gote": 180, "sPer": 0, "gPer": 0}}}',
      ]);
      await tester.pump();
      await tester.pump();
      expect(boardHasPiece(tester, Square.parse('2f')!, sentePawn), isTrue);
    });

    testWidgets('channel TV moves on when the game ended while the socket was down', (
      tester,
    ) async {
      const nextGameId = GameId('nextGame');
      var round = roundJson('');
      await openGame(tester, {
        '/$gameId/sente': () => round,
        '/$nextGameId/gote': () =>
            makeRoundJson(nextGameId, '', senteUserName: 'Alice', goteUserName: 'Bob'),
        '/api/tv/channels': () => _channelsJson(nextGameId),
      });
      await waitForGame(tester);
      expect(find.text('Peter'), findsOneWidget);

      // The game ended during the outage, and the `tvSelect` that moved the channel on was lost.
      round = roundJson('7g7f 3c3d', socketVersion: 2, status: .resign);
      sendServerSocketMessages(tvSocketUri, ['{"t": "resync"}']);
      await waitForGame(tester);
      await waitForGame(tester);
      expect(find.text('Peter'), findsNothing);
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('channel TV tries again while the channel still features the ended game', (
      tester,
    ) async {
      const nextGameId = GameId('nextGame');
      var lookups = 0;
      var round = roundJson('');
      await openGame(tester, {
        '/$gameId/sente': () => round,
        '/$nextGameId/gote': () =>
            makeRoundJson(nextGameId, '', senteUserName: 'Alice', goteUserName: 'Bob'),
        '/api/tv/channels': () {
          lookups++;
          return lookups == 1 ? _channelsJson(gameId, side: Side.sente) : _channelsJson(nextGameId);
        },
      });
      await waitForGame(tester);

      round = roundJson('7g7f 3c3d', socketVersion: 2, status: .resign);
      sendServerSocketMessages(tvSocketUri, ['{"t": "resync"}']);
      await waitForGame(tester);
      expect(lookups, 1);
      expect(find.text('Peter'), findsOneWidget, reason: 'the channel still features the game');

      await tester.pump(const Duration(seconds: 3));
      expect(lookups, 2);
      await waitForGame(tester);
      expect(find.text('Alice'), findsOneWidget);

      // The new game's controller does not look any further.
      await tester.pump(const Duration(seconds: 10));
      expect(lookups, 2);
    });

    testWidgets('asks the socket for the moves played since the game was fetched', (tester) async {
      Uri? watchUri;
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const TvScreen(channel: TvChannel.standard, initialGame: (gameId, Side.sente)),
          overrides: {
            httpClientFactoryProvider: serverOverride({
              '/$gameId/sente': () => roundJson('7g7f 3c3d', socketVersion: 2),
            }),
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
              (_) => FakeWebSocketChannelFactory((uri) {
                if (uri.path == tvSocketUri.path) watchUri = uri;
                return createDefaultFakeWebSocketChannel(uri);
              }),
            ),
          },
        ),
      );
      await waitForGame(tester);

      expect(watchUri?.queryParameters['v'], '2');
    });

    testWidgets('loads when the app went to the background and back before the game came', (
      tester,
    ) async {
      final gate = Completer<void>();
      await openGame(tester, {
        '/$gameId/sente': () async {
          await gate.future;
          return roundJson('');
        },
      });
      await tester.pump(const Duration(milliseconds: 10));

      await goToBackgroundAndBack(tester);
      expect(getBoardPieces(tester), isEmpty);

      gate.complete();
      await waitForGame(tester);
      expect(find.text('Peter'), findsOneWidget);
      expect(getBoardPieces(tester).length, 40);
    });

    testWidgets('recovers from a failed first load when the app comes back to the foreground', (
      tester,
    ) async {
      // The game cannot be read at first.
      var round = '{}';
      await openGame(tester, {'/$gameId/sente': () => round});
      await waitForGame(tester);
      expect(getBoardPieces(tester), isEmpty);

      round = roundJson('');
      await goToBackgroundAndBack(tester);
      await waitForGame(tester);
      expect(find.text('Peter'), findsOneWidget);
      expect(getBoardPieces(tester).length, 40);
    });

    testWidgets('loads when the app went to the background and back while reloading', (
      tester,
    ) async {
      final gate = Completer<void>();
      var fetches = 0;
      await openGame(tester, {
        '/$gameId/sente': () async {
          fetches++;
          if (fetches == 1) return roundJson('');
          // The reload that the background interrupted answers last, with a game that is late.
          if (fetches == 2) {
            await gate.future;
            return roundJson('');
          }
          return roundJson('7g7f', socketVersion: 1);
        },
      });
      await waitForGame(tester);
      expect(getBoardPieces(tester).length, 40);

      sendServerSocketMessages(tvSocketUri, ['{"t": "resync"}']);
      await tester.pump();
      expect(fetches, 2);

      // The app goes to the background before the game comes.
      await goToBackgroundAndBack(tester);
      await waitForGame(tester);
      gate.complete();
      await waitForGame(tester);
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
    });

    testWidgets('drops a build that the app coming back to the foreground replaced', (
      tester,
    ) async {
      final games = generateExportedGames(count: 1, username: 'shogifan');
      final game = games[0];
      final user = LightUser(id: UserId.fromUserName('shogifan'), name: 'ShogiFan');
      final watchUri = Uri(path: '/watch/${game.id}/${game.youAre!.name}/v6');
      var moves = '';
      // Holds user TV in [initChat], which reads the database, after its game came.
      final databaseGate = Completer<void>();
      var connections = 0;

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: TvScreen(user: user, initialGame: (game.id, game.youAre!)),
          overrides: {
            databaseProvider: databaseProvider.overrideWith((ref) async {
              await databaseGate.future;
              final db = await openAppDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
              ref.onDispose(db.close);
              return db;
            }),
            httpClientFactoryProvider: serverOverride({
              '/${game.id}/${game.youAre!.name}': () => makeRoundJson(
                game.id,
                moves,
                senteUserName: 'Peter',
                goteUserName: 'Steven',
                socketVersion: moves.isEmpty ? 0 : 1,
              ),
              '/api/user/shogifan/current-game': () => _currentGameJson(game),
            }),
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
              (_) => FakeWebSocketChannelFactory((uri) {
                if (uri.path == watchUri.path) connections++;
                return createDefaultFakeWebSocketChannel(uri);
              }),
            ),
          },
        ),
      );
      await waitForGame(tester);
      expect(connections, 0);

      // The build that replaces the first one gets the game as it is now.
      moves = '7g7f';
      await goToBackgroundAndBack(tester);
      await waitForGame(tester);

      databaseGate.complete();
      await tester.pump();
      await tester.pump();
      await waitForGame(tester);
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
      expect(connections, 1, reason: 'the replaced build must not connect to the socket');
    });

    testWidgets('user TV advances when the watched player starts a new game', (tester) async {
      final user = LightUser(id: UserId.fromUserName('shogifan'), name: 'ShogiFan');
      final games = generateExportedGames(count: 2, username: 'shogifan');
      Uri? userTvWatch;

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: TvScreen(user: user, initialGame: (games[0].id, Side.sente)),
          overrides: {
            httpClientFactoryProvider: serverOverride({
              for (final game in games)
                for (final side in Side.values)
                  '/${game.id}/${side.name}': () => makeRoundJson(
                    game.id,
                    '',
                    senteUserName: game.sente.user!.name,
                    goteUserName: game.gote.user!.name,
                    orientation: side,
                  ),
              '/api/user/shogifan/current-game': () => _currentGameJson(games[1]),
            }),
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
              (_) => FakeWebSocketChannelFactory((uri) {
                if (uri.queryParameters.containsKey('userTv')) {
                  userTvWatch = Uri(path: uri.path);
                }
                return createDefaultFakeWebSocketChannel(uri);
              }),
            ),
          },
        ),
      );
      // load first game, opponent is called "Gote"
      await waitForGame(tester);
      expect(find.text('Gote'), findsOneWidget);
      expect(
        userTvWatch,
        isNotNull,
        reason: 'The user TV socket should have been opened when loading the first game.',
      );
      // server sends a resync event, which should trigger a request to the current-game endpoint and load the new game
      sendServerSocketMessages(userTvWatch!, ['{"t": "resync"}']);
      await tester.pump();
      await waitForGame(tester);
      await waitForGame(tester);
      // new game is loaded and opponent is called "Sente"
      expect(find.text('Gote'), findsNothing);
      expect(find.text('Sente'), findsOneWidget);
    });
  });
}

String _currentGameJson(ExportedGame game) {
  final sente = game.sente.user!;
  final gote = game.gote.user!;
  return '''
{"id":"${game.id.value}","rated":true,"source":"lobby","variant":"standard","perf":"realTime","createdAt":0,"lastMoveAt":0,"status":"started","players":{"sente":{"user":{"name":"${sente.name}","id":"${sente.id}"},"rating":1500},"gote":{"user":{"name":"${gote.name}","id":"${gote.id}"},"rating":1500}},"moves":"","clock":{"initial":120,"increment":3,"byoyomi":0,"periods":1,"totalTime":160},"lastSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1"}
''';
}

String _channelsJson(GameId id, {Side side = Side.gote}) =>
    '{"standard": {"color": "${side.name}", "gameId": "${id.value}", "rating": 2500, '
    '"user": {"id": "bob", "name": "Bob"}}}';
