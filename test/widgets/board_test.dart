import 'dart:convert';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../test_provider_scope.dart';

void main() {
  test('the highlights of the hands can be told from a dark and from a light screen', () {
    for (final color in [
      ShogiboardColorScheme.wood.selected.solidColor!,
      ShogiboardColorScheme.wood.validPremoves,
      ShapeColor.green.color,
    ]) {
      for (final background in [const Color(0xff141311), const Color(0xfffff8f3)]) {
        final shown = Color.alphaBlend(handHighlightColor(color), background).computeLuminance();
        final behind = background.computeLuminance();
        final contrast = (max(shown, behind) + 0.05) / (min(shown, behind) + 0.05);
        expect(contrast, greaterThan(1.5), reason: '$color on $background');
      }
    }
  });

  group('Two-finger zoom', () {
    late List<String> moves;

    Future<void> pumpBoard(WidgetTester tester, Variant variant, {TwoFingerZoom? zoom}) async {
      moves = [];
      final app = await makeTestProviderScope(
        tester,
        defaultPreferences: {
          if (zoom != null)
            PrefCategory.board.storageKey: jsonEncode(
              BoardPrefs.defaults.copyWith(twoFingerZoom: zoom).toJson(),
            ),
        },
        child: MaterialApp(
          home: Scaffold(
            body: GameLayout(
              orientation: Side.sente,
              boardParams: GameBoardParams.interactive(
                position: variant.initialPosition,
                playerSide: PlayerSide.sente,
                onMove: (move, {viaDragAndDrop}) => moves.add(move.usi),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);
    }

    ShogiboardController controller(WidgetTester tester) =>
        tester.widget<Shogiboard>(find.byType(Shogiboard)).controller;

    Offset at(WidgetTester tester, String square) {
      final board = tester.widget<Shogiboard>(find.byType(Shogiboard));
      final geometry = board.geometry;
      return tester.getTopLeft(find.byType(Shogiboard)) +
          Offset(geometry.borderWidth, geometry.borderWidth) +
          geometry.squareRect(Square.parse(square)!).center;
    }

    Future<void> pinch(WidgetTester tester) async {
      final center = tester.getCenter(find.byType(Shogiboard));
      final a = await tester.startGesture(center - const Offset(30, 0), pointer: 11);
      final b = await tester.startGesture(center + const Offset(30, 0), pointer: 12);
      await a.moveBy(const Offset(-30, 0));
      await b.moveBy(const Offset(30, 0));
      await a.up();
      await b.up();
      await tester.pump();
    }

    for (final (zoom, variant, isEnabled) in [
      (null, Variant.chushogi, true),
      (null, Variant.standard, false),
      (TwoFingerZoom.all, Variant.standard, true),
      (TwoFingerZoom.disabled, Variant.chushogi, false),
    ]) {
      testWidgets('is ${isEnabled ? 'on' : 'off'} in ${variant.name} with $zoom', (tester) async {
        await pumpBoard(tester, variant, zoom: zoom);
        await pinch(tester);
        expect(controller(tester).zoom.value.isZoomed, isEnabled);
        expect(moves, isEmpty);
      }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
    }

    testWidgets('only a board that can be zoomed waits for the release of a tap', (tester) async {
      for (final zoom in [TwoFingerZoom.chushogi, TwoFingerZoom.all]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpBoard(tester, Variant.standard, zoom: zoom);
        await tester.tapAt(at(tester, '7g'));
        final gesture = await tester.startGesture(at(tester, '7f'));
        expect(moves, zoom == TwoFingerZoom.all ? isEmpty : ['7g7f']);
        await gesture.up();
        expect(moves, ['7g7f']);
      }
    });
  });

  group('iOS back swipe', () {
    Future<void> pushBoardScreen(
      WidgetTester tester,
      GameBoardParams boardParams, {
      double sideMargin = 0,
    }) async {
      final app = await makeTestProviderScope(
        tester,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                buildScreenRoute<void>(
                  screen: Scaffold(
                    body: Padding(
                      padding: EdgeInsets.symmetric(horizontal: sideMargin),
                      child: GameLayout(
                        orientation: Side.sente,
                        boardParams: boardParams,
                        topTable: const SizedBox(height: 100, child: Text('Top table')),
                        bottomTable: const SizedBox(height: 100, child: Text('Bottom table')),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Shogiboard), findsOneWidget);
    }

    final interactiveParams = GameBoardParams.interactive(
      position: Variant.standard.initialPosition,
      playerSide: PlayerSide.sente,
      onMove: (_, {viaDragAndDrop}) {},
    );
    final readonlyParams = GameBoardParams.readonly(position: Variant.standard.initialPosition);

    testWidgets('does not pop the screen when the drag starts on an interactive board', (
      tester,
    ) async {
      await pushBoardScreen(tester, interactiveParams);

      final boardRect = tester.getRect(find.byType(Shogiboard));
      await tester.dragFrom(Offset(boardRect.left + 5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsOneWidget);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts on a non-interactive board', (tester) async {
      await pushBoardScreen(tester, readonlyParams);

      final boardRect = tester.getRect(find.byType(Shogiboard));
      await tester.dragFrom(Offset(boardRect.left + 5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts outside of the board', (tester) async {
      await pushBoardScreen(tester, interactiveParams);

      // The hands belong to the board.
      final handsTop = tester
          .widgetList<ShogiHand>(find.byType(ShogiHand))
          .map((hand) => tester.getRect(find.byWidget(hand)).top)
          .reduce(min);
      await tester.dragFrom(Offset(5, handsTop - 20), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('does not pop the screen when the drag starts beside an interactive board', (
      tester,
    ) async {
      await pushBoardScreen(tester, interactiveParams, sideMargin: 12);

      final boardRect = tester.getRect(find.byType(Shogiboard));
      expect(boardRect.left, greaterThanOrEqualTo(12));
      await tester.dragFrom(Offset(5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsOneWidget);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts beside a non-interactive board', (
      tester,
    ) async {
      await pushBoardScreen(tester, readonlyParams, sideMargin: 12);

      final boardRect = tester.getRect(find.byType(Shogiboard));
      await tester.dragFrom(Offset(5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts beside an inset board, above it', (
      tester,
    ) async {
      await pushBoardScreen(tester, interactiveParams, sideMargin: 12);

      // The hands belong to the board.
      final handsTop = tester
          .widgetList<ShogiHand>(find.byType(ShogiHand))
          .map((hand) => tester.getRect(find.byWidget(hand)).top)
          .reduce(min);
      await tester.dragFrom(Offset(5, handsTop - 20), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  });
}
