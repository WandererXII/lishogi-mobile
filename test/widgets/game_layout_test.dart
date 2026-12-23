import 'dart:convert';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/move_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../test_helpers.dart';
import '../test_provider_scope.dart';

void main() {
  testWidgets('board background size should match board size on all surfaces', (
    WidgetTester tester,
  ) async {
    for (final surface in kTestSurfaces) {
      final app = await makeTestProviderScope(
        key: ValueKey(surface),
        tester,
        child: MaterialApp(
          home: GameLayout(
            orientation: Side.sente,
            boardParams: GameBoardParams.readonly(position: Variant.standard.initialPosition),
            topTable: const Row(
              mainAxisSize: MainAxisSize.max,
              key: ValueKey('top_table'),
              children: [Text('Top table')],
            ),
            bottomTable: const Row(
              mainAxisSize: MainAxisSize.max,
              key: ValueKey('bottom_table'),
              children: [Text('Bottom table')],
            ),
          ),
        ),
        surfaceSize: surface,
      );
      await tester.pumpWidget(app);

      final backgroundSize = tester.getSize(find.byType(ShogiboardBackground));
      final boardSize = tester.getSize(find.byType(Shogiboard));

      expect(
        boardSize.aspectRatio,
        moreOrLessEquals(kSquareAspectRatio, epsilon: 0.01),
        reason: 'The squares are higher than wide on $surface',
      );

      expect(
        boardSize,
        backgroundSize,
        reason: 'Board size should match background size on $surface',
      );
    }
  }, variant: kPlatformVariant);

  testWidgets('Landscape board position', (WidgetTester tester) async {
    for (final boardPosition in LandscapeBoardPosition.values) {
      const tabletSurface = Size(1280, 800);
      final app = await makeTestProviderScope(
        key: ValueKey(boardPosition),
        tester,
        child: MaterialApp(
          home: GameLayout(
            orientation: Side.sente,
            boardParams: GameBoardParams.readonly(position: Variant.standard.initialPosition),
            moves: const ['P-7f', 'P-3d'],
            topTable: const Row(
              mainAxisSize: MainAxisSize.max,
              key: ValueKey('top_table'),
              children: [Text('Top table')],
            ),
            bottomTable: const Row(
              mainAxisSize: MainAxisSize.max,
              key: ValueKey('bottom_table'),
              children: [Text('Bottom table')],
            ),
          ),
        ),
        defaultPreferences: {
          PrefCategory.board.storageKey: jsonEncode(
            BoardPrefs.defaults.copyWith(landscapeBoardPosition: boardPosition).toJson(),
          ),
        },
        surfaceSize: tabletSurface,
      );
      await tester.pumpWidget(app);

      final boardTopLeft = tester.getTopLeft(find.byType(Shogiboard));
      final moveListTopLeft = tester.getTopLeft(find.byType(MoveList));

      expect(
        moveListTopLeft.dx,
        boardPosition == LandscapeBoardPosition.left
            ? greaterThan(boardTopLeft.dx)
            : lessThan(boardTopLeft.dx),
      );
    }
  }, variant: kPlatformVariant);

  testWidgets('board size and table side size should be harmonious on all surfaces', (
    WidgetTester tester,
  ) async {
    for (final surface in kTestSurfaces) {
      final app = await makeTestProviderScope(
        key: ValueKey(surface),
        tester,
        child: MaterialApp(
          home: GameLayout(
            orientation: Side.sente,
            boardParams: GameBoardParams.readonly(position: Variant.standard.initialPosition),
            topTable: const Row(
              mainAxisSize: MainAxisSize.max,
              key: ValueKey('top_table'),
              children: [Text('Top table')],
            ),
            bottomTable: const Row(
              mainAxisSize: MainAxisSize.max,
              key: ValueKey('bottom_table'),
              children: [Text('Bottom table')],
            ),
          ),
        ),
        surfaceSize: surface,
      );
      await tester.pumpWidget(app);

      final isPortrait = surface.aspectRatio < 1.0;
      final isTablet = surface.shortestSide > 600;
      final boardSize = tester.getSize(find.byType(Shogiboard));

      if (isPortrait) {
        final fullWidth = isTablet ? surface.width - 32.0 : surface.width;
        // On a short screen the tables are beside the hands.
        final isShortScreen = isShortVerticalScreen(tester.element(find.byType(GameLayout)));
        final availableHeight = surface.height - (isShortScreen ? 0.0 : 92.0);
        final hands = tester.widgetList<ShogiHand>(find.byType(ShogiHand));
        final handHeight = tester.getSize(find.byType(ShogiHand).first).height;
        final height = boardSize.height + 2 * (handHeight + kHandGap);

        expect(hands, hasLength(2));
        expect(
          height,
          lessThanOrEqualTo(availableHeight + 0.1),
          reason: 'The board and the hands should fit on $surface',
        );
        if (boardSize.width < fullWidth - 0.1) {
          expect(
            height,
            moreOrLessEquals(availableHeight, epsilon: 0.1),
            reason: 'A board narrower than the screen should take the height left on $surface',
          );
        } else {
          expect(boardSize.width, moreOrLessEquals(fullWidth, epsilon: 0.1));
        }
      } else {
        final topTableSize = tester.getSize(find.byKey(const ValueKey('top_table')));
        final bottomTableSize = tester.getSize(find.byKey(const ValueKey('bottom_table')));
        final hands = tester.widgetList<ShogiHand>(find.byType(ShogiHand));
        final availableHeight = surface.height - 32.0;
        final maxWidth = max(surface.width / kGoldenRatio, surface.width - kMinSideTableWidth);
        final handWidth = tester.getSize(find.byType(ShogiHand).first).width;
        final width = boardSize.width + 2 * (handWidth + kHandGap);
        final minSideWidth = surface.width - 32.0 - maxWidth - 16.0;

        expect(hands, hasLength(2));
        expect(boardSize.height, lessThanOrEqualTo(availableHeight + 0.1));
        expect(width, lessThanOrEqualTo(maxWidth + 0.1));
        if (boardSize.height < availableHeight - 0.1) {
          expect(
            width,
            moreOrLessEquals(maxWidth, epsilon: 0.1),
            reason: 'A board lower than the screen should take the width left on $surface',
          );
        }
        expect(
          bottomTableSize.width,
          greaterThanOrEqualTo(minSideWidth),
          reason: 'Bottom table width should be at least $minSideWidth on $surface',
        );
        expect(
          topTableSize.width,
          greaterThanOrEqualTo(minSideWidth),
          reason: 'Top table width should be at least $minSideWidth on $surface',
        );
      }
    }
  }, variant: kPlatformVariant);

  testWidgets('owned board becomes interactive when boardParams transitions from readonly', (
    WidgetTester tester,
  ) async {
    final paramsNotifier = ValueNotifier<GameBoardParams>(GameBoardParams.emptyBoard);
    addTearDown(paramsNotifier.dispose);
    final playedMoves = <MoveOrDrop>[];

    final app = await makeTestProviderScope(
      tester,
      child: MaterialApp(
        home: ValueListenableBuilder<GameBoardParams>(
          valueListenable: paramsNotifier,
          builder: (context, params, _) => GameLayout(orientation: Side.sente, boardParams: params),
        ),
      ),
    );
    await tester.pumpWidget(app);

    // Readonly boards are controller-backed but non-interactive (PlayerSide.none).
    expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isFalse);

    // Transition the same GameLayout to interactive params (triggers didUpdateWidget).
    paramsNotifier.value = GameBoardParams.interactive(
      position: Variant.standard.initialPosition,
      playerSide: PlayerSide.sente,
      onMove: (move, {viaDragAndDrop}) {
        playedMoves.add(move);
      },
    );
    await tester.pump();

    // The same board is now interactive.
    expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isTrue);

    // And user interaction reaches the onMove callback.
    await playMove(tester, '7g', '7f');
    expect(playedMoves, [NormalMove(from: Square.parse('7g')!, to: Square.parse('7f')!)]);
  }, variant: kPlatformVariant);

  testWidgets('a drop from the hand reaches the onMove callback', (WidgetTester tester) async {
    final playedMoves = <MoveOrDrop>[];
    final app = await makeTestProviderScope(
      tester,
      child: MaterialApp(
        home: GameLayout(
          orientation: Side.sente,
          boardParams: GameBoardParams.interactive(
            position: positionFromSfen('4k4/9/9/9/9/9/9/9/4K4 b G2p 1'),
            playerSide: PlayerSide.sente,
            onMove: (move, {viaDragAndDrop}) => playedMoves.add(move),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);

    // The pieces of the opponent cannot be dropped.
    await playDrop(tester, .gote, .pawn, '5e');
    expect(playedMoves, isEmpty);

    await playDrop(tester, .sente, .gold, '5e');
    expect(playedMoves, [DropMove(to: Square.parse('5e')!, role: Role.gold)]);
  }, variant: kPlatformVariant);

  testWidgets('readonly board animates to a new position and highlights the last move', (
    tester,
  ) async {
    final afterP7f = Variant.standard.initialPosition.playUnchecked(
      NormalMove(from: Square.parse('7g')!, to: Square.parse('7f')!),
    );
    final boardNotifier = ValueNotifier<({Position position, MoveOrDrop? lastMove})>((
      position: Variant.standard.initialPosition,
      lastMove: null,
    ));
    addTearDown(boardNotifier.dispose);

    final app = await makeTestProviderScope(
      tester,
      child: MaterialApp(
        home: ValueListenableBuilder<({Position position, MoveOrDrop? lastMove})>(
          valueListenable: boardNotifier,
          builder: (context, value, _) => GameLayout(
            orientation: Side.sente,
            boardParams: GameBoardParams.readonly(
              position: value.position,
              lastMove: value.lastMove,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);

    expect(
      boardHasPiece(tester, Square.parse('7g')!, const Piece(side: Side.sente, role: Role.pawn)),
      isTrue,
    );
    expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isFalse);

    // Advance the readonly board to the position after P-7f.
    boardNotifier.value = (
      position: afterP7f,
      lastMove: NormalMove(from: Square.parse('7g')!, to: Square.parse('7f')!),
    );
    await tester.pumpAndSettle();

    expect(
      boardHasPiece(tester, Square.parse('7f')!, const Piece(side: Side.sente, role: Role.pawn)),
      isTrue,
    );
    expect(getBoardPieces(tester).containsKey(Square.parse('7g')), isFalse);
    expect(
      getBoardLastMove(tester),
      NormalMove(from: Square.parse('7g')!, to: Square.parse('7f')!),
    );
    // It must remain non-interactive throughout.
    expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isFalse);
  });

  testWidgets('interactive board can be disabled via a metadata-only update (PlayerSide.none)', (
    tester,
  ) async {
    void noopOnMove(MoveOrDrop move, {bool? viaDragAndDrop}) {}

    final sideNotifier = ValueNotifier<PlayerSide>(PlayerSide.sente);
    addTearDown(sideNotifier.dispose);

    final app = await makeTestProviderScope(
      tester,
      child: MaterialApp(
        home: ValueListenableBuilder<PlayerSide>(
          valueListenable: sideNotifier,
          builder: (context, playerSide, _) => GameLayout(
            orientation: Side.sente,
            boardParams: GameBoardParams.interactive(
              position: Variant.standard.initialPosition,
              playerSide: playerSide,
              onMove: noopOnMove,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);

    expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isTrue);

    // Same position, only the playerSide changes (e.g. game over) — the board
    // should become non-interactive without a position change.
    sideNotifier.value = PlayerSide.none;
    await tester.pump();

    expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isFalse);
    expect(getBoardPieces(tester).length, 40);
  });

  testWidgets('controllerParams path renders the external controller and does not dispose it', (
    tester,
  ) async {
    final playedMoves = <MoveOrDrop>[];
    final controller = ShogiboardController(
      game: buildGameData(
        position: Variant.standard.initialPosition,
        playerSide: PlayerSide.sente,
        boardHighlights: true,
      ),
    );
    addTearDown(controller.dispose);

    final showBoard = ValueNotifier<bool>(true);
    addTearDown(showBoard.dispose);

    final app = await makeTestProviderScope(
      tester,
      child: MaterialApp(
        home: ValueListenableBuilder<bool>(
          valueListenable: showBoard,
          builder: (context, show, _) => show
              ? GameLayout(
                  orientation: Side.sente,
                  controllerParams: ControllerBoardParams(
                    controller: controller,
                    onMove: (move, {viaDragAndDrop}) => playedMoves.add(move),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpWidget(app);

    expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).interactive, isTrue);

    await playMove(tester, '7g', '7f');
    expect(playedMoves, [NormalMove(from: Square.parse('7g')!, to: Square.parse('7f')!)]);

    // Removing the GameLayout must not dispose the externally-owned controller.
    showBoard.value = false;
    await tester.pumpAndSettle();
    expect(
      () => controller.updatePosition(
        buildGameData(
          position: Variant.standard.initialPosition,
          playerSide: PlayerSide.sente,
          boardHighlights: true,
        ),
      ),
      returnsNormally,
    );
  });
}
