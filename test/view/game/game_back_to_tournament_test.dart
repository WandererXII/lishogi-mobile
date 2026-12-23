import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/game/game_body.dart' show kGameEndDialogDelay;
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/game/round_example_data.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

// Reuse the tournament JSON fixtures. Imported with a prefix so the two `main`
// declarations don't clash.
import '../tournament/tournament_screen_test.dart' as tournament_fixtures;

const _gameId = GameFullId('qVChCOTcHSeW');
// The id baked into [tournament_fixtures.makeTournamentJson].
const _tournamentId = TournamentId('82QbxlJb');

/// The round of a rated game that is part of an ongoing arena tournament, viewed as sente.
///
/// A finished game makes the [GameResultDialog] appear on load, and the ongoing tournament makes its
/// "Back to tournament" button show.
String tournamentGameJson({required bool isFinished, TournamentFormat format = .arena}) =>
    makeRoundJson(
      _gameId.gameId,
      '7g7f 3c3d',
      senteUserName: 'Homer',
      goteUserName: 'Moe',
      youAre: Side.sente,
      source: 'arena',
      rated: true,
      status: isFinished ? .resign : .started,
      winner: isFinished ? Side.sente : null,
      clock: roundTestClock(
        const ClockConfig(180),
        running: !isFinished,
        sente: const Duration(seconds: 120),
        gote: const Duration(seconds: 90),
      ),
      tournament: TournamentMeta(
        id: _tournamentId,
        name: 'Test Arena',
        format: format,
        clock: (timeLeft: const Duration(hours: 1), at: DateTime.now()),
        berserkable: true,
      ),
    );

/// A [MockClient] that serves the game, and the tournament so the pushed/existing
/// [TournamentScreen] can load.
MockClient tournamentMockClient({
  bool isGameFinished = true,
  TournamentFormat format = .arena,
  List<String>? posts,
}) => MockClient((request) {
  if (request.method == 'POST') {
    posts?.add(request.url.path);
    return mockResponse('', 200);
  }
  if (request.url.path == '/$_gameId') {
    return mockResponse(tournamentGameJson(isFinished: isGameFinished, format: format), 200);
  }
  if (request.url.path == '/tournament/${_tournamentId.value}') {
    return mockResponse(
      tournament_fixtures.makeTournamentJson(
        standings: tournament_fixtures.makeTestPlayers(10),
        nbPlayers: 11,
      ),
      200,
    );
  }
  return mockResponse('', 404);
});

/// Lets the finished game load and pumps until the result dialog is shown.
Future<void> showResultDialog(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump(kFakeWebSocketConnectionLag);
  await tester.pump(kGameEndDialogDelay); // show the result dialog
}

void main() {
  for (final format in TournamentFormat.values) {
    final isArena = format == .arena;
    testWidgets('Can${isArena ? '' : 'not'} pause after a game of a tournament: ${format.name}', (
      tester,
    ) async {
      final posts = <String>[];
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(source: ExistingGameSource(_gameId)),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(tournamentMockClient(format: format, posts: posts), ref),
          ),
        },
      );
      await tester.pumpWidget(app);

      await showResultDialog(tester);

      expect(find.widgetWithText(FilledButton, 'Back to tournament'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'Pause');
      expect(button, isArena ? findsOneWidget : findsNothing);
      if (!isArena) return;

      await tester.tap(button);
      await tester.pump(); // start the push transition
      await tester.pump(const Duration(milliseconds: 400)); // complete it

      expect(posts, ['/tournament/${_tournamentId.value}/withdraw']);
      expect(find.byType(TournamentScreen), findsOneWidget);
    });
  }

  testWidgets('Back to tournament pushes a fresh tournament screen when opened from outside it', (
    tester,
  ) async {
    // The game is opened directly (e.g. from the home recent games list), so
    // there is no tournament screen below it in the navigation stack.
    final app = await makeTestProviderScopeApp(
      tester,
      home: const GameScreen(source: ExistingGameSource(_gameId)),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(tournamentMockClient(), ref),
        ),
      },
    );
    await tester.pumpWidget(app);

    await showResultDialog(tester);

    final backButton = find.widgetWithText(FilledButton, 'Back to tournament');
    expect(backButton, findsOneWidget);

    await tester.tap(backButton);
    await tester.pump(); // start the push transition
    await tester.pump(const Duration(milliseconds: 400)); // complete it

    // A tournament screen was pushed on top, and the game screen is retained
    // below it in the stack (it was not popped).
    expect(find.byType(TournamentScreen), findsOneWidget);
    expect(find.byType(GameScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('Back to tournament pops back to the existing tournament screen', (tester) async {
    // Simulate the normal flow: we are on the tournament screen, then the game
    // is pushed on top of it and we play it.
    final app = await makeTestProviderScopeApp(
      tester,
      home: const Scaffold(body: SizedBox.shrink()),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(tournamentMockClient(), ref),
        ),
      },
    );
    await tester.pumpWidget(app);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    // Push the tournament screen the way the app does (named route + id in the
    // route arguments), then the game on top of it.
    navigator.push(TournamentScreen.buildRoute(_tournamentId));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TournamentScreen), findsOneWidget);

    navigator.push(GameScreen.buildRoute(source: const ExistingGameSource(_gameId)));
    await tester.pump();

    await showResultDialog(tester);

    expect(find.byType(GameScreen), findsOneWidget);
    final backButton = find.widgetWithText(FilledButton, 'Back to tournament');
    expect(backButton, findsOneWidget);

    await tester.tap(backButton);
    await tester.pump(); // start the pop transition
    await tester.pump(const Duration(seconds: 1)); // let the popped route dispose

    // We popped back to the SAME tournament screen: the game is gone entirely
    // (not merely hidden), and no second tournament screen was pushed.
    expect(find.byType(GameScreen, skipOffstage: false), findsNothing);
    expect(find.byType(TournamentScreen), findsOneWidget);
  });

  testWidgets('Back to tournament from the game menu pops back to the existing tournament screen', (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const Scaffold(body: SizedBox.shrink()),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(tournamentMockClient(), ref),
        ),
      },
    );
    await tester.pumpWidget(app);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.push(TournamentScreen.buildRoute(_tournamentId));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    navigator.push(GameScreen.buildRoute(source: const ExistingGameSource(_gameId)));
    await tester.pump();

    await showResultDialog(tester);

    // Tapping the barrier dismisses the result dialog, which also has a back to tournament button.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.menu).hitTestable());
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Back to tournament').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GameScreen, skipOffstage: false), findsNothing);
    expect(find.byType(TournamentScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('Back to tournament from the game menu keeps an ongoing game below the tournament', (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const Scaffold(body: SizedBox.shrink()),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(tournamentMockClient(isGameFinished: false), ref),
        ),
      },
    );
    await tester.pumpWidget(app);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.push(TournamentScreen.buildRoute(_tournamentId));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    navigator.push(GameScreen.buildRoute(source: const ExistingGameSource(_gameId)));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(kFakeWebSocketConnectionLag);

    await tester.tap(find.byIcon(Icons.menu).hitTestable());
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Back to tournament').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // A tournament screen was pushed over the game, which stays in the stack to go back to.
    expect(find.byType(GameScreen, skipOffstage: false), findsOneWidget);
    expect(find.byType(TournamentScreen, skipOffstage: false), findsNWidgets(2));

    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GameScreen), findsOneWidget);
  });
}
