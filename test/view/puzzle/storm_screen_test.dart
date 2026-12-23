import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/storm_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_history_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/storm_screen.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final client = MockClient((request) {
  if (request.url.path == '/storm') {
    return mockResponse('', 200);
  }
  return mockResponse('', 404);
});

void main() {
  group('StormScreen', () {
    // iOS skipped: the liquid glass app bar wraps each `GlassBarItem.custom` in an unlabelled
    // button (https://github.com/sdegenaar/liquid_glass_widgets/issues/432). Run it on iOS again
    // once that is fixed.
    testWidgets('meets accessibility guidelines', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('Load puzzle and play sente pieces', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Sente to play'), findsWidgets);
    }, variant: kPlatformVariant);

    testWidgets('Play one puzzle', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      // the last move of the opponent is shown and the puzzle can be played right away
      expect(getBoardLastMove(tester), MoveOrDrop.parse('3c5e'));
      expect(
        boardHasPiece(tester, Square.parse('7c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );

      await playMove(tester, '7c', '5c');

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(
        boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .dragon)),
        isTrue,
      );
      expect(
        boardHasPiece(tester, Square.parse('5b')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      await playDrop(tester, .sente, .silver, '4b');

      await tester.pump(const Duration(milliseconds: 500));

      // should have loaded next puzzle
      expect(
        boardHasPiece(tester, Square.parse('5g')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );
    }, variant: kPlatformVariant);

    testWidgets('plays a premove once the opponent has replied', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      await playMove(tester, '7c', '5c');

      // premove the last solution move while waiting for the opponent's reply
      await playDrop(tester, .sente, .silver, '4b');
      expect(boardHasPremove(tester, MoveOrDrop.parse('S*4b')!), isTrue);

      // the opponent drops a pawn on 5b, the predrop on 4b is played and solves the puzzle, so the next
      // one is loaded
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        boardHasPiece(tester, Square.parse('5g')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );
    }, variant: kPlatformVariant);

    testWidgets('shows end run result', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      await playMove(tester, '7c', '5c');

      await tester.pump(const Duration(milliseconds: 500));
      await playDrop(tester, .sente, .silver, '4b');

      await tester.pump(const Duration(milliseconds: 500));
      // should have loaded next puzzle
      expect(
        boardHasPiece(tester, Square.parse('5g')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );

      await tester.tap(find.text('End run'));
      // the result screen is pushed 200ms after the run ends
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('1 puzzles solved'), findsOneWidget);
      expect(find.byType(PuzzleHistoryPreview), findsOneWidget);
      expect(
        find.descendant(of: find.byType(PuzzleHistoryPreview), matching: find.text('900')),
        findsOneWidget,
      );
    }, variant: kPlatformVariant);

    testWidgets('saves a run signed by the server, whose last puzzle counts', (tester) async {
      final runs = <Map<String, String>>[];
      final channelFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      addTearDown(channelFactory.dispose);
      final route = Uri(path: kDefaultSocketRoute);
      channelFactory.outgoingMessages(route).listen((message) {
        final json = jsonDecode(message as String) as Map<String, dynamic>;
        if (json['t'] != 'sk1') return;
        // As lila-ws does: the signature, hidden with the pad of the client.
        final [key, pad] = (json['d'] as String).split('!');
        final signature = 'signed-$key';
        sendServerSocketMessages(route, [
          jsonEncode({
            't': 'sk1',
            'd': String.fromCharCodes([
              for (final (i, char) in signature.codeUnits.indexed) char ^ pad.codeUnitAt(i),
            ]),
          }),
        ]);
      });
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        authUser: fakeAuthUser,
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun.copyWith(key: 'k3y')),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
            (_) => channelFactory,
          ),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(
              MockClient((request) {
                if (request.url.path != '/storm') return mockResponse('', 404);
                runs.add(request.bodyFields);
                return mockResponse('{"saved":true,"newHigh":{"key":"week","prev":2}}', 200);
              }),
              ref,
            ),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 100));

      await playMove(tester, '7c', '5c');
      await tester.pump(kStormSignDelay);
      await playDrop(tester, .sente, .silver, '4b');
      await tester.pump(const Duration(milliseconds: 500));
      await playDrop(tester, .gote, .gold, '5h', orientation: .gote);
      await tester.pump(const Duration(milliseconds: 500));
      await playDrop(tester, .sente, .gold, '5b');
      // The result screen comes a moment after the end.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('3 puzzles solved'), findsOneWidget);
      expect(find.textContaining('not saved'), findsNothing);
      final run = runs.single;
      expect(run['signed'], 'signed-k3y');
      expect(run['score'], '3');
      expect(run['puzzles'], '3');
      expect(run['moves'], '4');
      // One for each move of the player.
      expect(run['combo'], '4');
    });

    testWidgets('says that a run ended before it was signed is not saved', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        authUser: fakeAuthUser,
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun.copyWith(key: 'k3y')),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) =>
                LichessClient(MockClient((request) => mockResponse('{"saved":false}', 200)), ref),
          ),
        },
      );
      await tester.pumpWidget(app);

      await playMove(tester, '7c', '5c');
      await tester.pump(const Duration(milliseconds: 500));
      await playDrop(tester, .sente, .silver, '4b');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('End run'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(
        find.text('This run was not saved: it ended before it could be verified.'),
        findsOneWidget,
      );
    });

    testWidgets('play wrong move', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, '7c', '6c');

      await tester.pump(const Duration(milliseconds: 500));
      expect(
        boardHasPiece(tester, Square.parse('5g')!, const Piece(side: .gote, role: .pawn)),
        isTrue,
      );
    });

    testWidgets('new run resets the clock', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      // wait 1 second for first move to be played
      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, '7c', '5c');
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('02:57'), findsOneWidget);

      await tester.tap(find.text('New run'));
      await tester.pumpAndSettle();

      expect(find.text('03:00'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('play again starts new run', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, '7c', '5c');
      await tester.pump(const Duration(milliseconds: 500));
      await playDrop(tester, .sente, .silver, '4b');
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('End run'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(find.text('Sente to play'), findsWidgets);
    });
  });
}

PuzzleStormResponse get mockStromRun => PuzzleStormResponse(
  puzzles: IList([
    LitePuzzle(
      id: const PuzzleId('5ech9'),
      sfen: 'r2gk2n1/7sl/2+R1pp1gp/lp4pp1/p1p1bP2P/1P1+n2PPL/P1P3N2/1BS1GS3/LN2K3G b SP2p 89',
      lastMove: MoveOrDrop.parse('3c5e'),
      solution: IList(const ['7c5c', 'P*5b', 'S*4b']),
      rating: 900,
    ),
    LitePuzzle(
      id: const PuzzleId('H73YL'),
      sfen: '4k4/9/9/9/9/9/4p4/9/4K4 w g 1',
      solution: IList(const ['G*5h']),
      rating: 920,
    ),
    LitePuzzle(
      id: const PuzzleId('qADto'),
      sfen: '4k4/9/4P4/9/9/9/9/9/4K4 b G 1',
      solution: IList(const ['G*5b']),
      rating: 920,
    ),
  ]),
  key: null,
  highscore: null,
  timestamp: DateTime.now(),
);
