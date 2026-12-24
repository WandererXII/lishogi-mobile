import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/board_editor/board_editor_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/offline_computer/offline_computer_game_screen.dart';
import 'package:lichess_mobile/src/view/over_the_board/over_the_board_screen.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/engine/fake_engine.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('Board Editor', () {
    testWidgets('Displays initial SFEN on start', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      final editor = tester.widget<ShogiboardEditor>(find.byType(ShogiboardEditor));
      expect(editor.pieces, _boardOf(kInitialSfen));
      expect(editor.orientation, Side.sente);
      expect(editor.pointerMode, EditorPointerMode.drag);

      // Legal position, so allowed to open analysis board
      expect(
        tester.widget<BottomBarButton>(find.byKey(const Key('analysis-board-button'))).onTap,
        isNotNull,
      );
    });

    testWidgets('Flip board', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      await tester.tap(find.byKey(const Key('flip-button')));
      await tester.pump();

      expect(tester.widget<ShogiboardEditor>(find.byType(ShogiboardEditor)).orientation, Side.gote);
    });

    testWidgets('Chooses the side to play and a handicap', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);
      Future<void> choose(String label) async {
        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        // Closes the sheet.
        await tester.tapAt(const Offset(200, 10));
        await tester.pumpAndSettle();
      }

      await choose('Gote to play');
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1');

      await choose('Lance');
      expect(_sfen(tester), 'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1');
    });

    testWidgets('Can drag pieces to new squares', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      // Two legal moves by sente
      await dragEditorPiece(tester, '7g', '7f');
      await dragEditorPiece(tester, '2g', '2f');

      // Illegal move by gote
      await dragEditorPiece(tester, '9a', '9d');

      // The gold of sente captures their own silver
      await dragEditorPiece(tester, '6i', '7i');

      expect(_sfen(tester), '1nsgkgsnl/1r5b1/ppppppppp/l8/9/2P4P1/PP1PPPP1P/1B5R1/LNG1KGSNL b - 1');
    });

    testWidgets('Drags the pieces of the player at the bottom on a flipped board', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      await tester.tap(find.byKey(const Key('flip-button')));
      await tester.pump();
      await dragEditorPiece(tester, '3c', '3d', orientation: Side.gote);

      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1');
    });

    testWidgets('Opens the analysis board with the position', (tester) async {
      fakeEngine = FakeEngine();
      addTearDown(() => fakeEngine = FakeEngine());
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      // Sente gave their bishop.
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tapSquare(tester, '8h');
      await tester.tap(find.byKey(const Key('drag-button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('hand-button-gote-bishop')));
      await tester.pump();

      const sfen = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/7R1/LNSGKGSNL b b 1';
      expect(_sfen(tester), sfen);

      await tester.tap(find.byKey(const Key('analysis-board-button')));
      await tester.pumpAndSettle();

      expect(find.byType(AnalysisScreen), findsOneWidget);
      expect(getBoardPieces(tester), _boardOf(sfen));
      expect(fakeEngine.spec, const StockfishSpec.fairy());
      expect(fakeEngine.position?.sfen, sfen);
    });

    testWidgets('illegal position cannot be analyzed', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      // The gold of sente checks the king of gote, who is not to move => illegal position
      await dragEditorPiece(tester, '6i', '5b');

      expect(
        tester.widget<BottomBarButton>(find.byKey(const Key('analysis-board-button'))).onTap,
        isNull,
      );
    });

    testWidgets('Delete pieces via bin button', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();

      await tapSquare(tester, '5g');
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPP1PPPP/1B5R1/LNSGKGSNL b - 1');

      // Change back to drag mode -> tapping has no effect anymore
      await tester.tap(find.byKey(const Key('drag-button')));
      await tester.pump();
      await tapSquare(tester, '4g');
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPP1PPPP/1B5R1/LNSGKGSNL b - 1');

      // Now remove all of gote's pawns
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await panFromTo(tester, '9c', '1c');
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/9/9/9/9/PPPP1PPPP/1B5R1/LNSGKGSNL b - 1');
    });

    testWidgets('Clear board removes all pieces', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);
      await tester.tap(find.byKey(const Key('hand-button-sente-gold')));
      await tester.pump();

      await tester.tap(find.bySemanticsLabel('Menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clear board'));
      await tester.pumpAndSettle();

      final editor = tester.widget<ShogiboardEditor>(find.byType(ShogiboardEditor));
      expect(editor.pieces, isEmpty);
      expect(_sfen(tester), kEmptySfen);
    });

    testWidgets('Delete pieces with tapping square again', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      await tester.tap(find.byKey(const Key('piece-button-sente-dragon')));
      await tester.pump();

      await tapSquare(tester, '5g');
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPP+RPPPP/1B5R1/LNSGKGSNL b - 1');

      // Touching a square that already has the piece empties it.
      await tapSquare(tester, '5g');
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPP1PPPP/1B5R1/LNSGKGSNL b - 1');
    });

    testWidgets('Add pieces via tap and pan', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      await tester.tap(find.byKey(const Key('piece-button-sente-gold')));
      await panFromTo(tester, '9i', '9a');

      // The pieces of the other side are behind the side button.
      expect(find.byKey(const Key('piece-button-gote-rook')), findsNothing);
      await tester.tap(find.byKey(const Key('side-button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('piece-button-gote-rook')));
      await tapSquare(tester, '1i');
      await tapSquare(tester, '1f');

      expect(_sfen(tester), 'Gnsgkgsnl/Gr5b1/Gpppppppp/G8/G8/G7r/GPPPPPPPP/GB5R1/GNSGKGSNr b - 1');
    });

    testWidgets('Puts pieces in hand and takes them away', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      // Touching the place of a piece in the hand
      await tester.tap(find.byKey(const Key('hand-button-sente-pawn')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('hand-button-sente-pawn')));
      await tester.pump();
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b 2P 1');

      // Dragging a promoted piece to the hand: it loses its promotion.
      final horse = tester.getCenter(find.byKey(const Key('piece-button-sente-horse')));
      await tester.dragFrom(
        horse,
        tester.getCenter(find.byKey(const Key('hand-button-gote-pawn'))) - horse,
      );
      await tester.pump();
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b 2Pb 1');

      // Dragging a piece from the hand to the board
      final pawn = tester.getCenter(find.byKey(const Key('hand-button-sente-pawn')));
      await tester.dragFrom(pawn, editorSquareOffset(tester, '5e') - pawn);
      await tester.pump();
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/4P4/9/PPPPPPPPP/1B5R1/LNSGKGSNL b Pb 1');

      // Touching it in delete mode
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('hand-button-gote-bishop')));
      await tester.pump();
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/4P4/9/PPPPPPPPP/1B5R1/LNSGKGSNL b P 1');
    });

    testWidgets('Drag pieces onto the board', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      // Start by pressing bin button, dragging a piece should override this
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();

      final pieceButtonOffset = tester.getCenter(find.byKey(const Key('piece-button-sente-pawn')));
      for (final square in ['6f', '6i']) {
        await tester.dragFrom(
          pieceButtonOffset,
          editorSquareOffset(tester, square) - pieceButtonOffset,
        );
      }
      await tester.pump();

      expect(
        tester.widget<ShogiboardEditor>(find.byType(ShogiboardEditor)).pointerMode,
        EditorPointerMode.drag,
      );
      expect(_sfen(tester), 'lnsgkgsnl/1r5b1/ppppppppp/9/9/3P5/PPPPPPPPP/1B5R1/LNSPKGSNL b - 1');
    });

    testWidgets('Continue against computer', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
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
      final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
      await tester.pumpWidget(app);

      await tester.tap(find.bySemanticsLabel('Menu'));
      await tester.pumpAndSettle(); // wait for menu to open
      await tester.tap(find.text('Continue from here'));
      await tester.pumpAndSettle(); // wait for dialog to open

      await tester.tap(find.text('Over the board'));
      await tester.pumpAndSettle(); // wait for over the board menu to open
      expect(find.byType(OverTheBoardScreen), findsOneWidget);
    });
  });

  group('Load position', () {
    group('SFEN input dialog', () {
      Future<void> openSfenDialog(WidgetTester tester) async {
        await tester.tap(find.bySemanticsLabel('Menu'));
        await tester.pump();
        await tester.tap(find.text('Load position'));
        await tester.pumpAndSettle();
      }

      tearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      testWidgets('Pasting valid SFEN loads position and closes dialog', (tester) async {
        // The bishops were exchanged.
        const sfen = 'lnsgkg1nl/1r5s1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/7R1/LNSGKGSNL b Bb 5';
        mockClipboard(sfen);

        final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
        await tester.pumpWidget(app);

        await openSfenDialog(tester);

        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(find.byIcon(Icons.paste));
        await tester.pumpAndSettle();

        // Dialog is gone, board editor is still on screen
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(BoardEditorScreen), findsOneWidget);

        // Board reflects the new position
        expect(
          tester.widget<ShogiboardEditor>(find.byType(ShogiboardEditor)).pieces,
          _boardOf(sfen),
        );
        expect(_sfen(tester), sfen);
      });

      testWidgets('Pasting SFEN with gote to move correctly sets side to play', (tester) async {
        const sfen = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL w - 2';
        mockClipboard(sfen);

        final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
        await tester.pumpWidget(app);

        await openSfenDialog(tester);

        await tester.tap(find.byIcon(Icons.paste));
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(tester.element(find.byType(BoardEditorScreen)));
        final state = container.read(boardEditorControllerProvider(null));
        expect(state.sideToPlay, Side.gote);
      });

      testWidgets('Pasting invalid SFEN closes dialog and shows snackbar', (tester) async {
        mockClipboard('not a valid sfen');

        final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
        await tester.pumpWidget(app);

        await openSfenDialog(tester);

        await tester.tap(find.byIcon(Icons.paste));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Invalid SFEN'), findsOneWidget);
      });

      testWidgets('Pasting a SFEN whose position is illegal sets up the board', (tester) async {
        // Gote is in check while it is Sente's turn, so the position is
        // illegal, but the board can still be built
        const sfen = '4k4/4G4/9/9/9/9/9/9/4K4 b - 1';
        mockClipboard(sfen);

        final app = await makeTestProviderScopeApp(tester, home: const BoardEditorScreen());
        await tester.pumpWidget(app);

        await openSfenDialog(tester);

        await tester.tap(find.byIcon(Icons.paste));
        await tester.pumpAndSettle();

        expect(find.text('Invalid SFEN'), findsNothing);
        final container = ProviderScope.containerOf(tester.element(find.byType(BoardEditorScreen)));
        expect(container.read(boardEditorControllerProvider(null)).sfen, sfen);

        // The position is not playable, so it still cannot be analyzed
        expect(
          tester.widget<BottomBarButton>(find.byKey(const Key('analysis-board-button'))).onTap,
          isNull,
        );
      });
    });
  });
}

Map<Square, Piece> _boardOf(String sfen) => {
  for (final (square, piece) in positionFromSfen(sfen).board.pieces) square: piece,
};

/// The position on the board and in the hands of the editor.
String _sfen(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ShogiboardEditor)))
        .read(boardEditorControllerProvider(null))
        .sfen;

Future<void> panFromTo(WidgetTester tester, String from, String to) async {
  final fromOffset = editorSquareOffset(tester, from);

  await tester.timedDragFrom(
    fromOffset,
    editorSquareOffset(tester, to) - fromOffset,
    const Duration(seconds: 1),
  );
  await tester.pumpAndSettle();
}

Future<void> tapSquare(WidgetTester tester, String square) async {
  await tester.tapAt(editorSquareOffset(tester, square));
  await tester.pumpAndSettle();
}
