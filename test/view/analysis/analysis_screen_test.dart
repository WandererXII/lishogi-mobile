import 'dart:async';
import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_player_widget.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/analysis/tree_view.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/view/engine/engine_lines.dart';
import 'package:lichess_mobile/src/view/offline_computer/offline_computer_game_screen.dart';
import 'package:lichess_mobile/src/view/over_the_board/over_the_board_screen.dart';
import 'package:lichess_mobile/src/view/tools/tools_tab_screen.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/move_times_chart.dart';
import 'package:lichess_mobile/src/widgets/move_tree.dart';
import 'package:lichess_mobile/src/widgets/variations_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/engine/fake_engine.dart';
import '../../model/game/round_example_data.dart';
import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import '../../tree_helpers.dart';
import '../engine/test_engine_app.dart';

void main() {
  final usiMoves = (jsonDecode(analysedGameResponse) as Map<String, dynamic>)['moves'] as String;

  tearDown(() {
    clearSavedStandaloneAnalysis();
  });

  group('Analysis Screen', () {
    testWidgets('displays correct move and position', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: AnalysisScreen(
          options: AnalysisOptions.line(
            id: const StringId('standalone'),
            orientation: Side.sente,
            usiLine: usiMoves,
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester).length, 37);
      final currentMove = find.textContaining('S*42');
      expect(currentMove, findsOneWidget);
      expect(
        tester
            .widget<InlineMove>(find.ancestor(of: currentMove, matching: find.byType(InlineMove)))
            .isCurrentMove,
        isTrue,
      );
    });

    testWidgets('the bottom bar floats over the tab view on iOS only', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: AnalysisScreen(
          options: AnalysisOptions.line(
            id: const StringId('standalone'),
            orientation: Side.sente,
            usiLine: usiMoves,
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final bottomInset = expectBottomBarOverTabView(tester);
      // The moves scroll under the bar.
      expect(
        tester
            .widget<SingleChildScrollView>(
              find.descendant(
                of: find.byType(TabBarView),
                matching: find.byType(SingleChildScrollView),
              ),
            )
            .padding,
        EdgeInsets.only(bottom: bottomInset),
      );
    }, variant: kPlatformVariant);

    group('board size toggle', () {
      AnalysisScreen makeScreen() => AnalysisScreen(
        options: AnalysisOptions.line(
          id: const StringId('standalone'),
          orientation: Side.sente,
          usiLine: usiMoves,
          isComputerAnalysisAllowed: false,
          variant: Variant.standard,
        ),
      );

      Future<void> toggleFromMenu(WidgetTester tester, String label) async {
        await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.menu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      testWidgets('switches between the full size board and the small board', (tester) async {
        final app = await makeTestProviderScopeApp(tester, home: makeScreen());
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        // A phone opens with the full size board.
        final fullBoardSize = tester.getSize(find.byType(Shogiboard)).width;

        await toggleFromMenu(tester, 'Small board');
        expect(
          tester.getSize(find.byType(Shogiboard)).width,
          moreOrLessEquals(fullBoardSize * kSmallBoardScale),
        );

        await toggleFromMenu(tester, 'Large board');
        expect(tester.getSize(find.byType(Shogiboard)).width, moreOrLessEquals(fullBoardSize));
      }, variant: kPlatformVariant);

      testWidgets('is not shown in landscape', (tester) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: makeScreen(),
          surfaceSize: kTestSurfaceSize.flipped,
        );
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        expect(find.byType(Shogiboard), findsOneWidget);
        await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.menu));
        await tester.pumpAndSettle();
        expect(find.text('Flip board'), findsOneWidget);
        expect(find.text('Small board'), findsNothing);
      }, variant: kPlatformVariant);
    });

    testWidgets('move backwards and forward', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: AnalysisScreen(
          options: AnalysisOptions.line(
            id: const StringId('standalone'),
            orientation: Side.sente,
            usiLine: usiMoves,
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);

      // cannot go forward
      expect(tester.widget<BottomBarButton>(find.byKey(const Key('goto-next'))).onTap, isNull);
      final mate = find.image(const AssetImage('assets/images/board-glyphs/mate.webp'));
      expect(mate, findsOneWidget);

      // can go back
      expect(
        tester.widget<BottomBarButton>(find.byKey(const Key('goto-previous'))).onTap,
        isNotNull,
      );

      // goto previous move
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle();

      final currentMove = find.textContaining('P*52');
      expect(mate, findsNothing);
      expect(currentMove, findsOneWidget);
      expect(
        tester
            .widget<InlineMove>(find.ancestor(of: currentMove, matching: find.byType(InlineMove)))
            .isCurrentMove,
        isTrue,
      );

      await tester.tap(find.byKey(const Key('goto-next')));
      await tester.pumpAndSettle();
      expect(mate, findsOneWidget);
    });
    testWidgets('keeps the name of an anonymous player on one line', (tester) async {
      const gameId = GameId('xze7RH66');
      final game = {
        ...jsonDecode(analysedGameResponse) as Map<String, dynamic>,
        'players': {'sente': <String, dynamic>{}, 'gote': <String, dynamic>{}},
      };
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.archivedGame(orientation: Side.sente, gameId: gameId),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/game/export/$gameId') {
                  return mockResponse(jsonEncode(game), 200);
                }
                return mockResponse('', 404);
              }),
            );
          }),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final names = find.descendant(
        of: find.byType(AnalysisPlayerWidget),
        matching: find.text('Anonymous'),
      );
      expect(names, findsNWidgets(2));
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.descendant(of: names, matching: find.byType(RichText)),
      )) {
        final lineHeight = paragraph.getFullHeightForCaret(const TextPosition(offset: 0));
        expect(paragraph.size.height, lessThan(1.5 * lineHeight));
        // Scaled down rather than cut.
        expect(paragraph.didExceedMaxLines, isFalse);
      }
    });

    testWidgets('has one menu, with an icon for each item and the ways to share', (tester) async {
      const gameId = GameId('xze7RH66');
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.archivedGame(orientation: Side.sente, gameId: gameId),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient((request) {
                return request.url.path == '/game/export/$gameId'
                    ? mockResponse(analysedGameResponse, 200)
                    : mockResponse('', 404);
              }),
            );
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(findByTooltip('Menu'), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      await tester.tap(findByTooltip('Menu'));
      await tester.pumpAndSettle();

      final items = find.descendant(of: find.byType(Dialog), matching: find.byType(InkWell));
      expect(
        find.descendant(of: items, matching: find.byType(Icon)),
        findsNWidgets(items.evaluate().length),
      );
      // Bookmark, share and settings are last, as in the menu of a game.
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
      expect(
        find.descendant(of: items.last, matching: find.byIcon(Icons.settings_outlined)),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byIcon(Icons.share_outlined));
      await tester.tap(find.byIcon(Icons.share_outlined));
      await tester.pumpAndSettle();
      expect(find.text('CSA'), findsOneWidget);
      expect(find.byIcon(Icons.gif_box_outlined), findsOneWidget);
      expect(find.byIcon(Icons.link), findsOneWidget);
    });

    testWidgets('displays the clocks of a handicap game of the server', (tester) async {
      const gameId = GameId('xze7RH66');
      final game = {
        ...jsonDecode(analysedGameResponse) as Map<String, dynamic>..remove('analysis'),
        'initialSfen': 'lnsgkgsnl/7b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
        'moves': '3c3d 7g7f 8c8d',
        'clock': {'initial': 300, 'increment': 0, 'byoyomi': 30, 'periods': 1, 'totalTime': 300},
        'clocks': [29900, 29800, 29500],
      };
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.archivedGame(orientation: Side.sente, gameId: gameId),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient((request) {
                return request.url.path == '/game/export/$gameId'
                    ? mockResponse(jsonEncode(game), 200)
                    : mockResponse('', 404);
              }),
            );
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('goto-next')));
        await tester.pumpAndSettle();
      }
      // The last of the moves is the second one of gote.
      expect(find.text('04:55'), findsOneWidget);
      expect(find.text('04:58'), findsOneWidget);

      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle();
      expect(find.text('04:59'), findsOneWidget);
      expect(find.text('04:58'), findsOneWidget);
    });

    testWidgets('displays the clocks of a game played with a time control', (tester) async {
      const clocks = IListConst([
        Duration(minutes: 4, seconds: 59),
        Duration(minutes: 4, seconds: 58),
        Duration(minutes: 4, seconds: 55),
        Duration(minutes: 4, seconds: 48),
      ]);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.line(
            id: StringId('otb_test'),
            orientation: Side.sente,
            usiLine: 'startpos moves 7g7f 3c3d 2g2f 8c8d',
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
            clocks: clocks,
            clockConfig: ClockConfig(300, byoyomi: 30),
          ),
        ),
      );

      await tester.pumpWidget(app);

      // The last move is gote's, so gote shows the clock of that move and sente the one it
      // still had after its own last move.
      expect(find.text('04:48'), findsOneWidget);
      expect(find.text('04:55'), findsOneWidget);

      // Stepping back a move moves both clocks back with it.
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle();
      expect(find.text('04:55'), findsOneWidget);
      expect(find.text('04:58'), findsOneWidget);

      // Before the first move both sides have all their time.
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('goto-previous')));
        await tester.pumpAndSettle();
      }
      expect(find.text('05:00'), findsNWidgets(2));
    });

    testWidgets('offers a move times chart for a game played with a time control', (tester) async {
      const clocks = IListConst([
        Duration(minutes: 5, seconds: 1),
        Duration(minutes: 5, seconds: 2),
        Duration(minutes: 4, seconds: 55),
        Duration(minutes: 4, seconds: 50),
      ]);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.line(
            id: StringId('otb_test'),
            orientation: Side.sente,
            usiLine: 'startpos moves 7g7f 3c3d 2g2f 8c8d',
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
            clocks: clocks,
            clockConfig: ClockConfig(300, increment: 3),
          ),
        ),
      );

      await tester.pumpWidget(app);

      expect(find.byIcon(AnalysisTab.moveTimes.icon), findsOneWidget);
      await tester.tap(find.byIcon(AnalysisTab.moveTimes.icon));
      await tester.pumpAndSettle();

      final chart = tester.widget<MoveTimesChart>(find.byType(MoveTimesChart));
      expect(chart.params.clocks, clocks);
      // Each side's first move is free; after that the increment is part of what was spent.
      expect(chart.params.moveTimes, const [
        Duration.zero,
        Duration.zero,
        Duration(seconds: 9),
        Duration(seconds: 15),
      ]);
    });

    testWidgets('offers no move times chart for a game played without a clock', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: AnalysisScreen(
          options: AnalysisOptions.line(
            id: const StringId('standalone'),
            orientation: Side.sente,
            usiLine: usiMoves,
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);

      expect(find.byIcon(AnalysisTab.moveTimes.icon), findsNothing);
    });

    testWidgets('offers no move times chart for a line played with byoyomi', (tester) async {
      // The time spent in byoyomi cannot be known from the time left.
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.line(
            id: StringId('otb_test'),
            orientation: Side.sente,
            usiLine: 'startpos moves 7g7f 3c3d',
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
            clocks: IListConst([Duration(minutes: 5), Duration(minutes: 5)]),
            clockConfig: ClockConfig(300, byoyomi: 30),
          ),
        ),
      );

      await tester.pumpWidget(app);

      expect(find.byIcon(AnalysisTab.moveTimes.icon), findsNothing);
    });

    testWidgets('plays promotions and drops', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.line(
            id: StringId('drops'),
            orientation: Side.sente,
            usiLine: 'startpos moves 7g7f 3c3d',
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );
      await tester.pumpWidget(app);

      await playMove(tester, '8h', '2b');
      await choosePromotion(tester, '2b', promote: true);
      expect(
        boardHasPiece(tester, Square.parse('2b')!, const Piece(side: .sente, role: .horse)),
        isTrue,
      );
      expect(find.textContaining('Bx22+'), findsOneWidget);

      await playMove(tester, '3a', '2b');
      await playDrop(tester, .sente, .bishop, '4e');
      expect(
        boardHasPiece(tester, Square.parse('4e')!, const Piece(side: .sente, role: .bishop)),
        isTrue,
      );
      expect(find.textContaining('B*45'), findsOneWidget);

      // The hand of gote is played too, for it is their turn.
      await playDrop(tester, .gote, .bishop, '5d');
      expect(find.textContaining('B*54'), findsOneWidget);
    });

    testWidgets('writes the moves in the preferred notation', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.line(
            id: StringId('notation'),
            orientation: Side.sente,
            usiLine: 'startpos moves 7g7f 3c3d 8h2b+ 3a2b',
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );
      await tester.pumpWidget(app);
      await ProviderScope.containerOf(tester.element(find.byType(AnalysisScreen)))
          .read(accountPreferencesProvider.notifier)
          .setNotation(MoveNotation.japanese);
      await tester.pumpAndSettle();

      for (final move in ['７六歩', '３四歩', '２二角成', '同　銀']) {
        expect(find.textContaining(move), findsOneWidget);
      }
    });

    testWidgets('Variations bar displays variations and can be tapped', (tester) async {
      const options = AnalysisOptions.line(
        id: StringId('test-id'),
        usiLine: 'startpos',
        orientation: Side.sente,
        variant: Variant.standard,
        isComputerAnalysisAllowed: false,
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(options: options),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      // Gote has two responses to 7g7f.
      await playTree(tester, options, '7g7f 3c3d ( 8c8d )');
      controllerOf(tester, options).userJump(UsiPath.empty);
      await tester.pumpAndSettle(kFastReplayDebounceDelay);

      // The bar should not be visible when at the root (the root only has 1 child)
      // So P-34 should only be visible in the notation but not in the variations bar
      expect(find.text('P-34'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-76')),
        findsNothing,
      );

      // go next to play 7g7f
      await tester.tap(find.byKey(const Key('goto-next')));
      await tester.pump();

      // The variations bar should now display both P-34 and P-84
      expect(find.byType(VariationsBar), findsOneWidget);
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-34')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-84')),
        findsOneWidget,
      );

      // Tap the P-84 variation in the VariationsBar
      await tester.tap(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-84')),
      );
      await tester.pump();

      // Verify that the tree successfully jumped to 8c8d
      expect(boardHasPiece(tester, Square.parse('8d')!, gotePawn), isTrue);
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pump();
      // The variations bar should now display both P-34 and P-84 again
      expect(find.byType(VariationsBar), findsOneWidget);
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-34')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-84')),
        findsOneWidget,
      );
      //pressing next should play the mainline move 3c3d, not 8c8d
      await tester.tap(find.byKey(const Key('goto-next')));
      await tester.pump();
      expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);
    });

    testWidgets('Continue against computer', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.line(
            id: StringId('standalone'),
            orientation: Side.sente,
            usiLine: 'startpos',
            isComputerAnalysisAllowed: true,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);

      await tester.tap(find.bySemanticsLabel('Menu'));
      await tester.pumpAndSettle(); // wait for menu to open
      await tester.tap(find.text('Continue from here'));
      await tester.pumpAndSettle(); // wait for dialog to open

      await tester.tap(find.text('Play with the computer'));
      await tester.pumpAndSettle(); // wait for play menu to open
      expect(find.byType(OfflineComputerGameScreen), findsOneWidget);
    });

    testWidgets('Continue OTB', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.line(
            id: StringId('standalone'),
            orientation: Side.sente,
            usiLine: 'startpos',
            isComputerAnalysisAllowed: true,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);

      await tester.tap(find.bySemanticsLabel('Menu'));
      await tester.pumpAndSettle(); // wait for menu to open
      await tester.tap(find.text('Continue from here'));
      await tester.pumpAndSettle(); // wait for dialog to open

      await tester.tap(find.text('Over the board'));
      await tester.pumpAndSettle(); // wait for play menu to open
      expect(find.byType(OverTheBoardScreen), findsOneWidget);
    });
  });

  group('Analysis Tree View', () {
    Future<void> buildTree(
      WidgetTester tester,
      String tree,
      GameTreeDisplayMode displayMode, {
      AnalysisOptions? options,
      MockClient? mockClient,
    }) async {
      final app = await makeTestProviderScopeApp(
        tester,
        defaultPreferences: {
          PrefCategory.analysis.storageKey: jsonEncode(
            AnalysisPrefs.defaults
                .copyWith(inlineNotation: displayMode == GameTreeDisplayMode.inlineNotation)
                .toJson(),
          ),
          PrefCategory.engineEvaluation.storageKey: jsonEncode(
            EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
          ),
        },
        home: AnalysisScreen(options: options ?? _lineOptions),
        overrides: {
          if (mockClient != null)
            lichessClientProvider: lichessClientProvider.overrideWith((ref) {
              return LichessClient(mockClient, ref);
            }),
        },
      );

      await tester.pumpWidget(app);
      if (options == null) {
        await tester.pump();
        await playTree(tester, _lineOptions, tree);
        await tester.pumpAndSettle(kFastReplayDebounceDelay);
      }
    }

    Text parentText(WidgetTester tester, String move) {
      return tester.widget<Text>(find.ancestor(of: find.text(move), matching: find.byType(Text)));
    }

    void expectSameLine(WidgetTester tester, Iterable<String> moves) {
      final line = parentText(tester, moves.first);

      for (final move in moves.skip(1)) {
        final moveText = find.text(move);
        expect(moveText, findsOneWidget);
        expect(parentText(tester, move), line);
      }
    }

    void expectDifferentLines(WidgetTester tester, List<String> moves) {
      for (int i = 0; i < moves.length; i++) {
        for (int j = i + 1; j < moves.length; j++) {
          expect(parentText(tester, moves[i]), isNot(parentText(tester, moves[j])));
        }
      }
    }

    group('GameTreeDisplayMode.inlineNotation', () {
      testWidgets('inline notation displays short sideline as inline', (tester) async {
        await buildTree(tester, '7g7f 3c3d ( 8c8d 2g2f ) 6g6f', GameTreeDisplayMode.inlineNotation);

        final mainline = find.ancestor(of: find.text('1. P-76'), matching: find.byType(Text));
        expect(mainline, findsOneWidget);

        expectSameLine(tester, ['1. P-76', '2. P-34', '2. P-84', '3. P-26', '3. P-66']);
      });

      testWidgets('inline notation displays long sideline on its own line', (tester) async {
        await buildTree(
          tester,
          '7g7f 3c3d ( 8c8d 2g2f 4c4d 2f2e 4a3b 7i6h 7a6b ) 6g6f',
          GameTreeDisplayMode.inlineNotation,
        );

        expectSameLine(tester, ['1. P-76', '2. P-34']);
        expectSameLine(tester, [
          '2. P-84',
          '3. P-26',
          '4. P-44',
          '5. P-25',
          '6. G-32',
          '7. S-68',
          '8. S-62',
        ]);
        expectSameLine(tester, ['3. P-66']);

        expectDifferentLines(tester, ['1. P-76', '2. P-84', '3. P-66']);
      });

      testWidgets('inline notation displays sideline with branching on its own line', (
        tester,
      ) async {
        await buildTree(
          tester,
          '7g7f 3c3d ( 8c8d 2g2f ( 9g9f ) )',
          GameTreeDisplayMode.inlineNotation,
        );

        expectSameLine(tester, ['1. P-76', '2. P-34']);

        // 2nd branch is rendered inline again
        expectSameLine(tester, ['2. P-84', '3. P-26', '3. P-96']);

        expectDifferentLines(tester, ['1. P-76', '2. P-84']);
      });

      testWidgets('multiple sidelines', (tester) async {
        await buildTree(
          tester,
          '7g7f 3c3d ( 8c8d 2g2f ) ( 5c5d 4g4f ) 6g6f 4c4d ( 1c1d )',
          GameTreeDisplayMode.inlineNotation,
        );

        expectSameLine(tester, ['1. P-76', '2. P-34']);
        expectSameLine(tester, ['2. P-84', '3. P-26']);
        expectSameLine(tester, ['2. P-54', '3. P-46']);
        expectSameLine(tester, ['3. P-66', '4. P-44', '4. P-14']);

        expectDifferentLines(tester, ['1. P-76', '2. P-84', '2. P-54', '3. P-66']);
      });

      testWidgets('collapses and expands variations', (tester) async {
        await buildTree(
          tester,
          '7g7f 3c3d ( 8c8d 2g2f ( 9g9f 4c4d ( 1c1d 1g1f ) ( 5c5d ) ) )',
          GameTreeDisplayMode.inlineNotation,
        );

        void expectExpanded() {
          expectSameLine(tester, ['1. P-76', '2. P-34']);
          expectSameLine(tester, ['2. P-84']);
          expectSameLine(tester, ['3. P-26']);
          expectSameLine(tester, ['3. P-96']);
          expectSameLine(tester, ['4. P-44']);
          expectSameLine(tester, ['4. P-14', '5. P-16']);
          expectSameLine(tester, ['4. P-54']);
          expectDifferentLines(tester, ['3. P-96', '4. P-44', '4. P-14', '4. P-54']);
        }

        expectExpanded();
        expect(find.byIcon(Icons.add_box), findsNothing);

        await tester.longPress(find.text('5. P-16'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Collapse variations'));

        // need to wait for current move change debounce delay
        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        expect(find.byIcon(Icons.add_box), findsOneWidget);
        expectSameLine(tester, ['3. P-96']);
        expect(find.text('4. P-44'), findsNothing);
        expect(find.text('4. P-14'), findsNothing);
        expect(find.text('5. P-16'), findsNothing);
        expect(find.text('4. P-54'), findsNothing);

        await tester.tap(find.byIcon(Icons.add_box));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.add_box), findsNothing);
        expectExpanded();
      });

      testWidgets('Expanding one line does not expand the following one (regression test)', (
        tester,
      ) async {
        /// Will be rendered as:
        /// -------------------
        /// 1. P-76 2. P-34
        /// |- 2. P-84 3. P-26 (3. P-16)
        /// 3. P-66
        /// |- 3. P-96 4. P-44 (4. P-14)
        /// -------------------
        await buildTree(
          tester,
          '7g7f 3c3d ( 8c8d 2g2f ( 1g1f ) ) 6g6f ( 9g9f 4c4d ( 1c1d ) )',
          GameTreeDisplayMode.inlineNotation,
        );

        expect(find.byIcon(Icons.add_box), findsNothing);

        // Collapse both lines
        await tester.longPress(find.text('2. P-84'));
        await tester.pumpAndSettle(); // wait for context menu to appear
        await tester.tap(find.text('Collapse variations'));

        // wait for dialog to close and tree to refresh
        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        await tester.longPress(find.text('3. P-96'));
        await tester.pumpAndSettle(); // wait for context menu to appear
        await tester.tap(find.text('Collapse variations'));

        // wait for dialog to close and tree to refresh
        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        // In this state, there used to be a bug where expanding the first line would
        // also expand the second line.
        expect(find.byIcon(Icons.add_box), findsNWidgets(2));
        await tester.tap(find.byIcon(Icons.add_box).first);

        // need to wait for current move change debounce delay
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.add_box), findsOneWidget);

        // Second sideline should still be collapsed
        expect(find.text('3. P-96'), findsNothing);
      });

      testWidgets('subtrees not part of the current mainline part are cached', (tester) async {
        await buildTree(
          tester,
          '7g7f 3c3d ( 8c8d 2g2f ) ( 5c5d 4g4f ) 6g6f 4c4d ( 1c1d )',
          GameTreeDisplayMode.inlineNotation,
        );

        // will be rendered as:
        // -------------------
        // 1. P-76 2. P-34              <-- first mainline part
        // |- 2. P-84 3. P-26
        // |- 2. P-54 3. P-46
        // 3. P-66 4. P-44 (4. P-14)    <-- second mainline part
        //         ^
        //         |
        //         current move

        final firstMainlinePart = parentText(tester, '1. P-76');
        final secondMainlinePart = parentText(tester, '3. P-66');

        expect(
          tester
              .widgetList<InlineMove>(
                find.ancestor(of: find.textContaining('P-44'), matching: find.byType(InlineMove)),
              )
              .last
              .isCurrentMove,
          isTrue,
        );

        await tester.tap(find.byKey(const Key('goto-previous')));
        // need to wait for current move change debounce delay
        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        expect(
          tester
              .widgetList<InlineMove>(
                find.ancestor(of: find.textContaining('P-66'), matching: find.byType(InlineMove)),
              )
              .last
              .isCurrentMove,
          isTrue,
        );

        // first mainline part has not changed since the current move is
        // not part of it
        expect(identical(firstMainlinePart, parentText(tester, '1. P-76')), isTrue);

        final secondMainlinePartOnMoveP66 = parentText(tester, '3. P-66');

        // second mainline part has changed since the current move is part of it
        expect(secondMainlinePart, isNot(secondMainlinePartOnMoveP66));

        await tester.tap(find.byKey(const Key('goto-previous')));
        // need to wait for current move change debounce delay
        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        expect(
          tester
              .widgetList<InlineMove>(
                find.ancestor(of: find.textContaining('P-34'), matching: find.byType(InlineMove)),
              )
              .first
              .isCurrentMove,
          isTrue,
        );

        final firstMainlinePartOnMoveP34 = parentText(tester, '1. P-76');
        final secondMainlinePartOnMoveP34 = parentText(tester, '3. P-66');

        // first mainline part has changed since the current move is part of it
        expect(firstMainlinePart, isNot(firstMainlinePartOnMoveP34));

        // second mainline part has changed since the current move is not part of it
        // anymore
        expect(secondMainlinePartOnMoveP66, isNot(secondMainlinePartOnMoveP34));

        await tester.tap(find.byKey(const Key('goto-previous')));
        // need to wait for current move change debounce delay
        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        expect(
          tester
              .firstWidget<InlineMove>(
                find.ancestor(of: find.textContaining('P-76'), matching: find.byType(InlineMove)),
              )
              .isCurrentMove,
          isTrue,
        );

        final firstMainlinePartOnMoveP76 = parentText(tester, '1. P-76');
        final secondMainlinePartOnMoveP76 = parentText(tester, '3. P-66');

        // first mainline part has changed since the current move is part of it
        expect(firstMainlinePartOnMoveP76, isNot(firstMainlinePartOnMoveP34));

        // second mainline part has not changed since the current move is not part of it
        expect(identical(secondMainlinePartOnMoveP34, secondMainlinePartOnMoveP76), isTrue);
      });

      testWidgets(
        'Select first move of sideline if mainline part has only one move (regression test)',
        (tester) async {
          /// Will be rendered as:
          /// -------------------
          /// 1. P-76
          /// |- 1. P-26
          /// |- 1. P-56
          /// -------------------
          await buildTree(tester, '7g7f ( 2g2f ) ( 5g5f )', GameTreeDisplayMode.inlineNotation);

          await tester.tap(find.text('1. P-26'));
          // need to wait for current move change debounce delay
          await tester.pumpAndSettle(const Duration(milliseconds: 200));

          final mainlineBeforeTap = parentText(tester, '1. P-76');

          await tester.tap(find.text('1. P-56'));
          // need to wait for current move change debounce delay
          await tester.pumpAndSettle(const Duration(milliseconds: 200));

          final mainlineAfterTap = parentText(tester, '1. P-76');

          // There was a bug where the subtree would not be rebuilt here
          expect(mainlineBeforeTap, isNot(mainlineAfterTap));
        },
      );
    });

    group('Copy line', () {
      /// Records every text the app writes to the clipboard.
      List<String> captureClipboard({Future<void>? response}) {
        final copied = <String>[];
        final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final arguments = methodCall.arguments as Map<Object?, Object?>;
            copied.add(arguments['text']! as String);
            if (response != null) await response;
          }
          return null;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
        return copied;
      }

      const tree = '7g7f 3c3d ( 8c8d 2g2f ( 1g1f ) ) 6g6f 4c4d ( 1c1d ) 7i6h';

      for (final displayMode in GameTreeDisplayMode.values) {
        // The numbers are apart from the moves in the columns.
        final secondMove = displayMode == GameTreeDisplayMode.twoColumn ? 'P-34' : '2. P-34';

        group(displayMode.name, () {
          testWidgets('copies the main line without the sidelines branching off it', (
            tester,
          ) async {
            final copied = captureClipboard();
            await buildTree(tester, tree, displayMode);

            await tester.longPress(find.text(secondMove));
            await tester.pumpAndSettle();

            expect(find.text('Copy variation (USI)'), findsNothing);
            await tester.tap(find.text('Copy main line (USI)'));
            await tester.pumpAndSettle();

            expect(copied, ['startpos moves 7g7f 3c3d 6g6f 4c4d 7i6h']);
            expect(
              find.descendant(of: find.byType(SnackBar), matching: find.text('Moves copied.')),
              findsOneWidget,
            );
          });

          testWidgets('copies a variation from the initial position', (tester) async {
            final copied = captureClipboard();
            await buildTree(tester, tree, displayMode);

            await tester.longPress(find.text('2. P-84'));
            await tester.pumpAndSettle();

            expect(find.text('Copy main line (USI)'), findsNothing);
            await tester.tap(find.text('Copy variation (USI)'));
            await tester.pumpAndSettle();

            expect(copied, ['startpos moves 7g7f 8c8d 2g2f']);
          });

          testWidgets('confirms copying after the move menu has closed', (tester) async {
            final response = Completer<void>();
            final copied = captureClipboard(response: response.future);
            await buildTree(tester, tree, displayMode);

            await tester.longPress(find.text(secondMove));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Copy main line (USI)'));
            await tester.pumpAndSettle();

            expect(find.byType(BottomSheet), findsNothing);
            expect(copied, ['startpos moves 7g7f 3c3d 6g6f 4c4d 7i6h']);
            expect(find.text('Moves copied.'), findsNothing);

            response.complete();
            await tester.pumpAndSettle();

            expect(
              find.descendant(of: find.byType(SnackBar), matching: find.text('Moves copied.')),
              findsOneWidget,
            );
          });
        });
      }
    });

    group('GameTreeDisplayMode.twoColumn', () {
      Row parentRow(WidgetTester tester, String move) {
        return tester.firstWidget<Row>(
          find.ancestor(of: find.text(move), matching: find.byType(Row)),
        );
      }

      testWidgets('two column view does NOT display short sideline on its own line', (
        tester,
      ) async {
        await buildTree(tester, '7g7f ( 2g2f 5c5d ) 3c3d', GameTreeDisplayMode.twoColumn);

        expect(parentRow(tester, 'P-76'), isNot(parentRow(tester, 'P-34')));
      });

      testWidgets('two column view adds "..." if mainline part starts with gote move', (
        tester,
      ) async {
        await buildTree(tester, '7g7f ( 2g2f 5c5d ) 3c3d 6g6f 4c4d', GameTreeDisplayMode.twoColumn);

        // Test that it's rendered like this:
        /// 1. P-76     ...
        /// |- 1. P-26 2. P-54
        /// ...         2. P-34
        /// 3. P-66     4. P-44
        ///
        /// ... and not like this:
        /// 1. P-76     ...
        /// |- 1. P-26 2. P-54
        /// 2. P-34
        /// 3. P-66     4. P-44

        expect(find.text('...'), findsNWidgets(2));
      });
    });

    testWidgets('Displays conditional premove lines saved on server', (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/$kGameFullId') {
          return mockResponse(
            makeCorrespondenceGameJson('7g7f 3c3d', youAre: Side.sente, forecast: ['2g2f 8c8d']),
            200,
          );
        }
        return mockResponse('', 404);
      });

      await buildTree(
        tester,
        '',
        GameTreeDisplayMode.inlineNotation,
        options: const AnalysisOptions.activeCorrespondenceGame(
          orientation: Side.sente,
          gameFullId: kGameFullId,
        ),
        mockClient: mockClient,
      );

      // Wait for correspondence game to be loaded
      await tester.pumpAndSettle();

      expectSameLine(tester, ['1. P-76', '2. P-34', '3. P-26', '4. P-84']);
    });

    testWidgets('Regaining focus refreshes correspondence moves', (tester) async {
      var liveGameMoves = '7g7f 3c3d';
      final mockClient = MockClient((request) {
        if (request.url.path == '/$kGameFullId') {
          return mockResponse(makeCorrespondenceGameJson(liveGameMoves, youAre: Side.gote), 200);
        }
        return mockResponse('', 404);
      });

      await buildTree(
        tester,
        '',
        GameTreeDisplayMode.inlineNotation,
        options: const AnalysisOptions.activeCorrespondenceGame(
          orientation: Side.sente,
          gameFullId: kGameFullId,
        ),
        mockClient: mockClient,
      );

      await tester.pumpAndSettle();

      // This will be added to the mainline
      await playMove(tester, '6g', '6f');
      await playMove(tester, '4c', '4d');

      expectSameLine(tester, ['1. P-76', '2. P-34', '3. P-66', '4. P-44']);

      // The full sequence: the app installs [AppLifecycleListener]s, which assert on a transition
      // the platform cannot make.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);

      liveGameMoves = '7g7f 3c3d 2g2f 8c8d';

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

      // Wait for API call to refresh game and tree to be updated
      await tester.pumpAndSettle();

      // 2g2f 8c8d should have been added and promoted to mainline
      expectSameLine(tester, ['1. P-76', '2. P-34', '3. P-26', '4. P-84']);

      // This is now a sideline
      expectSameLine(tester, ['3. P-66', '4. P-44']);
    });
  });

  // more engine evaluation test files are to be found in /test/view/engine/
  group('Engine evaluation:', () {
    group('in move tree', () {
      testWidgets('evals are displayed', (tester) async {
        await makeEngineTestApp(tester, isCloudEvalEnabled: false);
        await playMove(tester, '7g', '7f');
        expect(find.byType(InlineMove), findsOne);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.widgetWithText(InlineMove, '+0.2'), findsOne);
        await playMove(tester, '3c', '3d');
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.widgetWithText(InlineMove, '+0.2'), findsNWidgets(2));
      });

      testWidgets(
        'computer variations are displayed in the move tree when server analysis is enabled',
        (tester) async {
          await makeEngineTestApp(tester, gameId: const GameId('xze7RH66'));

          expect(find.byType(CircularProgressIndicator), findsOne);
          // wait for the game to be loaded
          await tester.pump(const Duration(milliseconds: 50));

          expect(find.text('Mistake. Best move was R-48'), findsOne);
          expect(find.text('13. R-48'), findsOne);
        },
      );

      testWidgets(
        'computer variations are not displayed in the move tree when server analysis is disabled',
        (tester) async {
          await makeEngineTestApp(
            tester,
            isServerAnalysisEnabled: false,
            gameId: const GameId('xze7RH66'),
          );

          expect(find.byType(CircularProgressIndicator), findsOne);
          // wait for the game to be loaded
          await tester.pump(const Duration(milliseconds: 50));

          expect(find.text('Mistake. Best move was R-48'), findsNothing);
          expect(find.text('13. R-48'), findsNothing);
        },
      );

      testWidgets('eval is updated in move tree when it corresponds to current path', (
        tester,
      ) async {
        await makeEngineTestApp(tester, isCloudEvalEnabled: false);

        // Make a move (7g7f)
        await playMove(tester, '7g', '7f');
        expect(find.byType(InlineMove), findsOne);

        // Before any eval is emitted, no eval should be displayed
        expect(find.widgetWithText(InlineMove, '+0.2'), findsNothing);

        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);

        expect(find.widgetWithText(InlineMove, '+0.2'), findsOne);
      });

      testWidgets('different positions show different evals in move tree', (tester) async {
        final engine = AnalysisTestEngine();
        await makeEngineTestApp(tester, isCloudEvalEnabled: false, engine: engine);

        await playMove(tester, '7g', '7f');
        await tester.pump(kRequestEvalDebounceDelay);

        // check engine is started
        expect(engine.isRunning, isTrue);

        engine.emitNextDepth();
        await tester.pump(kEngineEvalEmissionThrottleDelay);

        expect(engine.requestedPositions.length, 1);

        // should see depth 6
        expect(find.widgetWithText(EngineButton, '6'), findsOne);

        // 7g7f should show +0.2 (ply 1 -> cp 20)
        expect(find.widgetWithText(InlineMove, '+0.2'), findsOne);

        await playMove(tester, '3c', '3d');
        expect(find.byType(InlineMove), findsNWidgets(2));

        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);

        expect(engine.requestedPositions.length, 2);

        engine.emitDepthRange(toDepth: 10);
        await tester.pump(kEngineEvalEmissionThrottleDelay);

        expect(find.widgetWithText(EngineButton, '10'), findsOne);

        // After 3c3d, position has ply=2, so cp=30 which displays as +0.3
        expect(find.widgetWithText(InlineMove, '+0.2'), findsOne);
        expect(find.widgetWithText(InlineMove, '+0.3'), findsOne);
      });
    });

    group('Engine analysis on move navigation', () {
      testWidgets('evaluation is debounced when jumping quickly between moves', (tester) async {
        final engine = AnalysisTestEngine();
        await makeEngineTestApp(tester, isCloudEvalEnabled: false, engine: engine);

        // Make several moves
        await playMove(tester, '7g', '7f');
        await playMove(tester, '3c', '3d');
        await playMove(tester, '2g', '2f');
        await playMove(tester, '8c', '8d');

        // Wait for initial eval request
        await tester.pump(kRequestEvalDebounceDelay);

        // Clear the tracking to start fresh for navigation test
        engine.resetTracking();

        // Rapidly navigate through moves (faster than debounce delay of 250ms)
        await tester.tap(find.byKey(const Key('goto-previous')));
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.byKey(const Key('goto-previous')));
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.byKey(const Key('goto-previous')));
        await tester.pump(const Duration(milliseconds: 50));

        // Due to debouncing, no eval requests should have been sent yet
        expect(engine.requestedPositions, isEmpty);

        // Wait for the debounce delay to elapse
        await tester.pump(kRequestEvalDebounceDelay);

        // Only ONE eval request should have been sent (for the final position)
        expect(engine.requestedPositions.length, 1);

        // Verify it's for the correct position (after 7g7f)
        expect(engine.requestedPositions.first, contains('/2P6/PP1PPPPPP/'));

        // Emit eval for this position
        engine.emitNextDepth();
        await tester.pump();

        // Eval should be displayed (depth 6) with arrow
        expect(find.widgetWithText(EngineButton, '$kMinEngineDepth'), findsOne);
        expect(find.widgetWithText(InlineMove, '+0.2'), findsOne);
        expect(find.byType(BoardShapeWidget), findsOne);
      });
    });

    group('Engine lines', () {
      testWidgets('are displayed if enabled', (tester) async {
        await makeEngineTestApp(tester, showEngineLines: true);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(Engineline), findsOne);
        expect(
          find.widgetWithText(Engineline, '1. P-76 2. P-34 3. P-26 4. P-84 5. P-25 6. P-85'),
          findsOne,
        );
      });

      testWidgets('are not displayed if computer analysis is not allowed', (tester) async {
        await makeEngineTestApp(tester, isComputerAnalysisAllowed: false);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(Engineline), findsNothing);
      });

      testWidgets('are not displayed if computer analysis is not enabled (on an analysed game)', (
        tester,
      ) async {
        await makeEngineTestApp(
          tester,
          gameId: const GameId('xze7RH66'),
          isServerAnalysisEnabled: false,
          isEngineEnabled: false,
        );
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(Engineline), findsNothing);
      });

      testWidgets('are not displayed if engine is disabled by user preferences', (tester) async {
        await makeEngineTestApp(tester, isEngineEnabled: false);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(Engineline), findsNothing);
      });

      testWidgets('are not displayed if they are disabled by user preferences', (tester) async {
        await makeEngineTestApp(tester, numEvalLines: 0);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(Engineline), findsNothing);
      });
    });

    group('Engine gauge', () {
      testWidgets('is not displayed if computer analysis is not allowed', (tester) async {
        await makeEngineTestApp(tester, isComputerAnalysisAllowed: false);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(EngineGauge), findsNothing);
      });

      testWidgets('is not displayed if computer analysis is not enabled (on an analysed game)', (
        tester,
      ) async {
        await makeEngineTestApp(
          tester,
          isServerAnalysisEnabled: false,
          isEngineEnabled: false,
          gameId: const GameId('xze7RH66'),
        );
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(EngineGauge), findsNothing);
      });

      testWidgets('is not displayed if engine is disabled by user preferences', (tester) async {
        await makeEngineTestApp(tester, isEngineEnabled: false);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(EngineGauge), findsNothing);
      });

      testWidgets('is displayed if engine is available', (tester) async {
        await makeEngineTestApp(tester);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(EngineGauge), findsOne);
        expect(find.widgetWithText(EngineGauge, '+0.2'), findsOne);
      });

      testWidgets('is displayed on an analysed game, even if engine eval is disabled', (
        tester,
      ) async {
        await makeEngineTestApp(tester, isEngineEnabled: false, gameId: const GameId('xze7RH66'));

        expect(find.byType(CircularProgressIndicator), findsOne);
        // wait for the game to be loaded
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.byType(EngineGauge), findsOne);
        expect(find.widgetWithText(EngineGauge, '#'), findsOne);
      });
    });

    group('Engine best move arrow', () {
      testWidgets('is not displayed if best move arrow is disabled', (tester) async {
        await makeEngineTestApp(tester, showBestMoveArrow: false);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(BoardShapeWidget), findsNothing);
      });

      testWidgets('is not displayed if computer analysis is not allowed', (tester) async {
        await makeEngineTestApp(tester, isComputerAnalysisAllowed: false);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(BoardShapeWidget), findsNothing);
      });

      testWidgets('is not displayed if engine is disabled by user preferences', (tester) async {
        await makeEngineTestApp(tester, isEngineEnabled: false);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(BoardShapeWidget), findsNothing);
      });

      testWidgets('is displayed if engine is available', (tester) async {
        await makeEngineTestApp(tester);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(BoardShapeWidget), findsOne);
      });

      testWidgets('is displayed even when number of engine lines is set to 0', (tester) async {
        await makeEngineTestApp(tester, numEvalLines: 0);
        // ensure that the eval is displayed and pending eval throttle time is over
        await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.byType(BoardShapeWidget), findsOne);
      });
    });

    group('show threat button', () {
      testWidgets('is visible when engine is available and position is normal', (tester) async {
        await makeEngineTestApp(tester, usiMoves: '7g7f 3c3d');

        await tester.tap(find.bySemanticsLabel('Menu'));
        await tester.pumpAndSettle();

        expect(find.text('Show threat'), findsOneWidget);
      });

      testWidgets('is hidden when king is in check', (tester) async {
        await makeEngineTestApp(
          tester,
          // Ends with a check by the bishop of sente
          usiMoves: '7g7f 3c3d 8h3c+',
        );

        await tester.tap(find.bySemanticsLabel('Menu'));
        await tester.pumpAndSettle();

        expect(find.text('Show threat'), findsNothing);
      });

      testWidgets('is hidden when position is checkmate', (tester) async {
        await makeEngineTestApp(
          tester,
          usiMoves: usiMoves, // ends with checkmate
        );

        await tester.tap(find.bySemanticsLabel('Menu'));
        await tester.pumpAndSettle();

        expect(find.text('Show threat'), findsNothing);
      });

      testWidgets('is hidden when the opponent would have no legal move', (tester) async {
        await makeEngineTestApp(tester, sfen: '8k/6G2/7G1/9/9/9/9/9/4K4 b - 1');

        await tester.tap(find.bySemanticsLabel('Menu'));
        await tester.pumpAndSettle();

        expect(find.text('Show threat'), findsNothing);
      });

      testWidgets('is visible when the opponent could only drop a piece', (tester) async {
        await makeEngineTestApp(tester, sfen: '8k/6G2/7G1/9/9/9/9/9/4K4 b p 1');

        await tester.tap(find.bySemanticsLabel('Menu'));
        await tester.pumpAndSettle();

        expect(find.text('Show threat'), findsOneWidget);
      });

      testWidgets('is visible when only the side to move has no legal move', (tester) async {
        await makeEngineTestApp(tester, sfen: '8k/6G2/7G1/9/9/9/9/9/4K4 w - 1');

        await tester.tap(find.bySemanticsLabel('Menu'));
        await tester.pumpAndSettle();

        expect(find.text('Show threat'), findsOneWidget);
      });
    });
  });

  testWidgets('saves and restores root and path when navigating away and back', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const ToolsTabScreen(),
      defaultPreferences: {
        PrefCategory.engineEvaluation.storageKey: jsonEncode(
          EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
        ),
      },
    );

    await tester.pumpWidget(app);

    await tester.tap(find.text('Analysis board'));
    await tester.pumpAndSettle();

    // Make some moves
    await playMove(tester, '7g', '7f');
    await playMove(tester, '3c', '3d');
    await playMove(tester, '2g', '2f');

    // Verify we made the moves
    expect(find.textContaining('P-76'), findsOneWidget);
    expect(find.textContaining('P-34'), findsOneWidget);
    expect(find.textContaining('P-26'), findsOneWidget);

    // go back a move
    await tester.tap(find.byKey(const Key('goto-previous')));
    await tester.pump();

    expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
    expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);
    expect(boardHasPiece(tester, Square.parse('2f')!, sentePawn), isFalse);

    // Navigate back to More tab
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify we're back at More tab
    expect(find.text('Tools'), findsOneWidget);

    // Navigate to board analysis again
    await tester.tap(find.text('Analysis board'));
    await tester.pumpAndSettle();

    // Verify moves are still present and session was restored
    expect(find.textContaining('P-76'), findsOneWidget);
    expect(find.textContaining('P-34'), findsOneWidget);
    expect(find.textContaining('P-26'), findsOneWidget);

    // Verify board state is correct
    expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
    expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);
    expect(boardHasPiece(tester, Square.parse('2f')!, sentePawn), isFalse);
  });
  testWidgets('Clear moves clears standalone analysis', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const ToolsTabScreen(),
      defaultPreferences: {
        PrefCategory.engineEvaluation.storageKey: jsonEncode(
          EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
        ),
      },
    );

    await tester.pumpWidget(app);

    // Open analysis board
    await tester.tap(find.text('Analysis board'));
    await tester.pumpAndSettle();

    // Make some moves
    await playMove(tester, '7g', '7f');
    await playMove(tester, '3c', '3d');
    await playMove(tester, '2g', '2f');

    // Verify we made the moves
    expect(find.textContaining('P-26'), findsOneWidget);
    expect(boardHasPiece(tester, Square.parse('2f')!, sentePawn), isTrue);

    //open menu
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();

    await tester.tap(find.text('Clear moves'));
    await tester.pump();

    //verify moves are cleared
    expect(find.textContaining('P-76'), findsNothing);
    expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isFalse);

    // Navigate back to More tab
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify we're back at More tab
    expect(find.text('Tools'), findsOneWidget);

    // Navigate to board analysis again
    await tester.tap(find.text('Analysis board'));
    await tester.pumpAndSettle();

    // Verify moves are no longer present and analysis was cleared
    expect(find.textContaining('P-76'), findsNothing);
    expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isFalse);
  });

  testWidgets('The variant can be changed, and a position without an engine can be reused', (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const ToolsTabScreen(),
      defaultPreferences: {
        PrefCategory.engineEvaluation.storageKey: jsonEncode(
          EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.tap(find.text('Analysis board'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Variant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chushogi'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Shogiboard>(find.byType(Shogiboard)).controller.sfen,
      Variant.chushogi.initialSfen,
    );

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Board editor'), findsOneWidget);
    await tester.tap(find.text('Continue from here'));
    await tester.pumpAndSettle();
    expect(find.text('Over the board'), findsOneWidget);
    expect(find.text('Play with the computer'), findsNothing);
  });

  testWidgets('Opening a position from board editor overwrites saved standalone analysis', (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const ToolsTabScreen(),
      defaultPreferences: {
        PrefCategory.engineEvaluation.storageKey: jsonEncode(
          EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
        ),
      },
    );

    await tester.pumpWidget(app);

    // Open analysis board
    await tester.tap(find.text('Analysis board'));
    await tester.pumpAndSettle();

    // Make some moves
    await playMove(tester, '7g', '7f');
    await playMove(tester, '3c', '3d');
    await playMove(tester, '2g', '2f');

    // Verify we made the moves
    expect(find.textContaining('P-26'), findsOneWidget);
    expect(boardHasPiece(tester, Square.parse('2f')!, sentePawn), isTrue);

    // Navigate back to More tab
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify we're back at More tab
    expect(find.text('Tools'), findsOneWidget);

    // Navigate to board editor
    await tester.tap(find.text('Board editor'));
    await tester.pumpAndSettle();

    //make moves that result in a different position than the previous analysis
    await dragEditorPiece(tester, '6g', '6f');
    await dragEditorPiece(tester, '4c', '4d');

    //Open analysis from editor
    expect(findByTooltip('Analysis board'), findsOneWidget);
    await tester.tap(findByTooltip('Analysis board'));
    await tester.pumpAndSettle();

    // Verify board state is correct and previous analysis was overwritten
    expect(boardHasPiece(tester, Square.parse('6f')!, sentePawn), isTrue);
    expect(boardHasPiece(tester, Square.parse('4d')!, gotePawn), isTrue);
    expect(boardHasPiece(tester, Square.parse('2f')!, sentePawn), isFalse);
  });

  group('conditional premoves', () {
    testWidgets('no conditional premove tab for standalone analysis', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: AnalysisScreen(
          options: AnalysisOptions.line(
            id: const StringId('standalone'),
            orientation: Side.sente,
            usiLine: usiMoves,
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);

      expect(find.byType(AnalysisTreeView), findsOneWidget);

      // Should not display the conditional premoves tab.
      expect(find.bySemanticsLabel(RegExp('Conditional premoves')), findsNothing);
    });

    Future<void> switchToPremoveTab(WidgetTester tester) async {
      // Wait for analysis tabs to be rendered if necessary
      await tester.pump();

      await tester.tap(find.bySemanticsLabel(RegExp('Conditional premoves')));

      // Wait for premove tab to open
      await tester.pumpAndSettle();
    }

    void expectPremoveLineAddable(WidgetTester tester) {
      expect(find.text('Play a variation to create conditional premoves'), findsNothing);
      expect(find.text('Add current variation'), findsOneWidget);
    }

    void expectNoPremoveLineAddable(WidgetTester tester) {
      expect(find.text('Play a variation to create conditional premoves'), findsOneWidget);
      expect(find.text('Add current variation'), findsNothing);
    }

    final rookPawnForecast = makeForecastLine('7g7f 3c3d');
    final centerPawnForecast = makeForecastLine('5g5f 5c5d');

    testWidgets("Can add and remove premove lines on opponent's turn", (tester) async {
      Set<List<Map<String, dynamic>>>? lastForecastJsonRequest;

      final mockClient = MockClient((request) {
        if (request.url.path == '/${kGameFullId.gameId}/forecasts' && request.method == 'POST') {
          lastForecastJsonRequest = (jsonDecode(request.body) as List<dynamic>)
              .map(
                (steps) => (steps as List<dynamic>)
                    .map((step) => step as Map<String, dynamic>)
                    .toList(growable: false),
              )
              .toSet();
          return mockResponse('', 200);
        } else if (request.url.path == '/$kGameFullId') {
          return mockResponse(
            makeCorrespondenceGameJson('', forecast: ['7g7f 3c3d'], youAre: Side.gote),
            200,
          );
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.activeCorrespondenceGame(
            orientation: Side.sente,
            gameFullId: kGameFullId,
          ),
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );

      await tester.pumpWidget(app);

      await switchToPremoveTab(tester);

      // Should display the initial premove line stored on the server
      expect(find.text('1. P-76 2. P-34'), findsOneWidget);

      expectNoPremoveLineAddable(tester);

      // We are gote, so this is not a valid premove line yet
      await playMove(tester, '5g', '5f');
      expectNoPremoveLineAddable(tester);

      // Now this should be addable as a premove line
      await playMove(tester, '5c', '5d');
      expectPremoveLineAddable(tester);

      await tester.tap(find.text('Add current variation'));

      // Wait for network request to be sent and UI to be updated
      await tester.pumpAndSettle();

      expect(find.text('1. P-76 2. P-34'), findsOneWidget);
      expect(find.text('1. P-56 2. P-54'), findsOneWidget);

      // We've added the line, so should not display the "add" button anymore
      expectNoPremoveLineAddable(tester);

      expect(lastForecastJsonRequest, {centerPawnForecast, rookPawnForecast});

      expect(find.byIcon(CupertinoIcons.delete), findsNWidgets(2));

      // Newly added forecast appear at the top (to ensure they are visible),
      // so tapping the first one should delete the one that was just added
      await tester.tap(find.byIcon(CupertinoIcons.delete).first);

      expect(lastForecastJsonRequest, {rookPawnForecast});

      // Wait for network request to be sent and UI to be updated
      await tester.pumpAndSettle();

      expect(find.byIcon(CupertinoIcons.delete), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.delete));

      expect(lastForecastJsonRequest, isEmpty);
    });

    testWidgets('A move that the server refuses is not shown as played', (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/$kGameFullId') {
          return mockResponse(makeCorrespondenceGameJson('', youAre: Side.sente), 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.activeCorrespondenceGame(
            orientation: Side.sente,
            gameFullId: kGameFullId,
          ),
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );
      await tester.pumpWidget(app);
      await switchToPremoveTab(tester);

      final events = <UiEvent>[];
      final container = ProviderScope.containerOf(tester.element(find.byType(AnalysisScreen)));
      container.read(uiEventBusProvider).stream.listen(events.add);

      await playMove(tester, '7g', '7f');
      await tester.tap(find.text('Add current variation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play P-76'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(events, [isA<ShowErrorEvent>()]);
      expect(find.text('Play P-76'), findsOneWidget);
    });

    testWidgets('Can add premove lines on our turn', (tester) async {
      String? playedMoveUsi;
      Set<List<Map<String, dynamic>>>? lastForecastJsonRequest;

      final mockClient = MockClient((request) {
        if (request.url.path.startsWith('/${kGameFullId.gameId}/forecasts/') &&
            request.method == 'POST') {
          lastForecastJsonRequest = (jsonDecode(request.body) as List<dynamic>)
              .map(
                (steps) => (steps as List<dynamic>)
                    .map((step) => step as Map<String, dynamic>)
                    .toList(growable: false),
              )
              .toSet();
          playedMoveUsi = request.url.pathSegments.last;
          return mockResponse('', 200);
        } else if (request.url.path == '/$kGameFullId') {
          return mockResponse(makeCorrespondenceGameJson('', youAre: Side.sente), 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.activeCorrespondenceGame(
            orientation: Side.sente,
            gameFullId: kGameFullId,
          ),
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );

      await tester.pumpWidget(app);

      await switchToPremoveTab(tester);

      expectNoPremoveLineAddable(tester);

      await playMove(tester, '7g', '7f');
      expectPremoveLineAddable(tester);

      await tester.tap(find.text('Add current variation'));
      // Wait for variation to be saved and "play move" button to appear
      await tester.pumpAndSettle();

      expect(find.text('Play P-76'), findsOneWidget);
      expect(find.text('No conditional premoves'), findsOneWidget);

      await playMove(tester, '3c', '3d');
      // Can't add a premove line here yet, we haven't played a response to 3c3d yet
      expectNoPremoveLineAddable(tester);

      await playMove(tester, '2g', '2f');
      expectPremoveLineAddable(tester);

      // Save the variation (7g7f 3c3d 2g2f) - Since it's our turn, this will NOT post a API request
      await tester.tap(find.text('Add current variation'));
      // Wait for variation to be saved and "play move" button to appear
      await tester.pumpAndSettle();

      expect(playedMoveUsi, isNull);
      expect(lastForecastJsonRequest, isNull);

      expect(find.text('Play P-76'), findsOneWidget);
      expect(find.text('and save 1 premove line'), findsOneWidget);

      // Go back to starting position
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle(); // Wait for board to update
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle(); // Wait for board to update
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle(); // Wait for board to update

      // Save another premove line
      await playMove(tester, '5g', '5f');
      await playMove(tester, '5c', '5d');
      await playMove(tester, '2g', '2f');

      await tester.tap(find.text('Add current variation'));
      // Wait for variation to be saved and "play move" button to appear
      await tester.pumpAndSettle();

      // Should still not post anything until we actually play our first move
      expect(playedMoveUsi, isNull);
      expect(lastForecastJsonRequest, isNull);

      // Go back to 5g5f
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle(); // Wait for board to update
      await tester.tap(find.byKey(const Key('goto-previous')));
      await tester.pumpAndSettle(); // Wait for board to update

      await playMove(tester, '8c', '8d');
      await playMove(tester, '2g', '2f');

      await tester.tap(find.text('Add current variation'));
      // Wait for varation to be saved and "play move" button text to be updated
      await tester.pumpAndSettle();

      expect(find.text('Play P-56'), findsOneWidget);
      expect(find.text('and save 2 premove lines'), findsOneWidget);

      // Now play 5g5f, which should save (5c5d 2g2f) and (8c8d 2g2f) as premove lines
      await tester.tap(find.text('Play P-56'));

      // wait for confirm dialog to appear
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));

      expect(playedMoveUsi, '5g5f');
      expect(lastForecastJsonRequest, {
        makeForecastLine('5g5f 5c5d 2g2f').skip(1).toList(),
        makeForecastLine('5g5f 8c8d 2g2f').skip(1).toList(),
      });
    });

    testWidgets('Tapping a premove line jumps to its final position', (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/$kGameFullId') {
          return mockResponse(
            makeCorrespondenceGameJson('', youAre: Side.gote, forecast: ['7g7f 3c3d']),
            200,
          );
        }
        return mockResponse('', 404);
      });
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.activeCorrespondenceGame(
            orientation: Side.sente,
            gameFullId: kGameFullId,
          ),
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );

      await tester.pumpWidget(app);

      await switchToPremoveTab(tester);

      // Should be in starting position
      expect(boardHasPiece(tester, Square.parse('7g')!, sentePawn), isTrue);
      expect(boardHasPiece(tester, Square.parse('3c')!, gotePawn), isTrue);

      await tester.tap(find.text('1. P-76 2. P-34'));

      // Wait for board to update
      await tester.pumpAndSettle();

      // Should switch to the final position of the premove line (7g7f 3c3d)
      expect(boardHasPiece(tester, Square.parse('7g')!, sentePawn), isFalse);
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
      expect(boardHasPiece(tester, Square.parse('3c')!, gotePawn), isFalse);
      expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);
    });

    testWidgets('New move by opponent updates premove lines', (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/$kGameFullId') {
          return mockResponse(
            makeCorrespondenceGameJson(
              '',
              youAre: Side.gote,
              forecast: ['7g7f 3c3d 2g2f 8c8d', '7g7f 3c3d 6g6f 4c4d', '5g5f 5c5d 2g2f 8c8d'],
            ),
            200,
          );
        }
        return mockResponse('', 404);
      });
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(
          options: AnalysisOptions.activeCorrespondenceGame(
            orientation: Side.sente,
            gameFullId: kGameFullId,
          ),
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );

      await tester.pumpWidget(app);

      await switchToPremoveTab(tester);

      expect(find.text('1. P-76 2. P-34 3. P-26 4. P-84'), findsOneWidget);
      expect(find.text('1. P-76 2. P-34 3. P-66 4. P-44'), findsOneWidget);
      expect(find.text('1. P-56 2. P-54 3. P-26 4. P-84'), findsOneWidget);

      // Opponent plays 7g7f
      sendServerSocketMessages(AnalysisController.socketUri, [makeSfenEvent('7g7f')]);
      // Wait for socket message to arrive and board to update
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.parse('7g')!, sentePawn), isFalse);
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);

      // We've premoved 3c3d, so the server will play this move for us
      sendServerSocketMessages(AnalysisController.socketUri, [makeSfenEvent('7g7f 3c3d')]);
      // Wait for socket message to arrive and board to update
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.parse('3c')!, gotePawn), isFalse);
      expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);

      // Only lines that started with 7g7f 3c3d should be kept
      expect(find.text('3. P-26 4. P-84'), findsOneWidget);
      expect(find.text('3. P-66 4. P-44'), findsOneWidget);

      // The line that started with 5g5f should have been discarded
      expect(find.byIcon(CupertinoIcons.delete), findsNWidgets(2));
    });

    testWidgets('Loads the moves that were missed when the next one comes', (tester) async {
      String moves = '';
      final mockClient = MockClient((request) {
        if (request.url.path == '/$kGameFullId') {
          return mockResponse(makeCorrespondenceGameJson(moves, youAre: Side.gote), 200);
        }
        return mockResponse('', 404);
      });
      const options = AnalysisOptions.activeCorrespondenceGame(
        orientation: Side.sente,
        gameFullId: kGameFullId,
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisScreen(options: options),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );

      await tester.pumpWidget(app);
      await switchToPremoveTab(tester);

      // The events of the first two moves are lost, and the third would be legal in the position shown.
      moves = '7g7f 3c3d 2g2f';
      sendServerSocketMessages(AnalysisController.socketUri, [makeSfenEvent(moves)]);
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);
      expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);
      expect(boardHasPiece(tester, Square.parse('2f')!, sentePawn), isTrue);
    });
  });
}

const sentePawn = Piece(side: Side.sente, role: Role.pawn);
const gotePawn = Piece(side: Side.gote, role: Role.pawn);

const _lineOptions = AnalysisOptions.line(
  id: StringId('standalone'),
  orientation: Side.sente,
  usiLine: 'startpos',
  isComputerAnalysisAllowed: false,
  variant: Variant.standard,
);

AnalysisController controllerOf(WidgetTester tester, AnalysisOptions options) =>
    ProviderScope.containerOf(tester.element(find.byType(AnalysisScreen)))
        .read(analysisControllerProvider(options).notifier);

/// Plays all the moves of [tree], as [treeFromText] reads them, then goes to the end of the main
/// line.
Future<void> playTree(WidgetTester tester, AnalysisOptions options, String tree) async {
  final controller = controllerOf(tester, options);
  final root = treeFromText(tree);
  void playChildren(Node node, UsiPath path) {
    for (final child in node.children) {
      controller.userJump(path);
      controller.onUserMove(child.playedMove.move);
    }
    for (final child in node.children) {
      playChildren(child, path + child.id);
    }
  }

  playChildren(root, UsiPath.empty);
  controller.userJump(root.mainlinePath);
}

const kGameFullId = GameFullId('qVChCOTc1234');

/// A line of conditional premoves, as the server knows it.
List<Map<String, dynamic>> makeForecastLine(String moves) => [
  for (final node in treeFromText(moves).mainline)
    {'ply': node.position.ply, 'usi': node.playedMove.usi, 'sfen': node.position.sfen},
];

/// The round of a correspondence game with these [moves].
///
/// The lines of [forecast] follow the last move.
String makeCorrespondenceGameJson(
  String moves, {
  required Side youAre,
  List<String> forecast = const [],
}) {
  final ply = moves.isEmpty ? 0 : moves.split(' ').length;
  return makeRoundJson(
    kGameFullId.gameId,
    moves,
    senteUserName: 'Thibault',
    goteUserName: 'Veloce',
    youAre: youAre,
    clock: null,
    correspondenceClock: (
      sente: const Duration(days: 3),
      gote: const Duration(days: 3),
      daysPerTurn: 3,
    ),
    round: {
      'forecast': {
        'steps': [for (final line in forecast) makeForecastLine('$moves $line').skip(ply).toList()],
      },
    },
  );
}

/// The event sent to those who watch the game, after the last of its [moves].
String makeSfenEvent(String moves) {
  final node = treeFromText(moves).mainline.last;
  return jsonEncode({
    't': 'sfen',
    'd': {'id': kGameFullId.gameId.value, 'lm': node.playedMove.usi, 'sfen': node.position.sfen},
  });
}
