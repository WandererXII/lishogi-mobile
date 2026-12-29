import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/settings/piece_set_screen.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../test_provider_scope.dart';

/// A sente lion with a gote pawn in front of it.
const _kLionSfen = '11k/12/12/12/12/12/5p6/5N6/12/12/12/K11 b - 1';

const _kPhone = Size(360, 800);

void main() {
  group('Lion moves', () {
    final position = positionFromSfen(_kLionSfen, rule: Rule.chushogi);
    Square squareOf(Role role) =>
        position.board.pieces.firstWhere((entry) => entry.$2.role == role).$1;
    final lion = squareOf(Role.lion);
    final pawn = squareOf(Role.pawn);
    final next = (position as Chushogi)
        .secondLionStepDests(lion, pawn)
        .squares
        .firstWhere((square) => square != lion);

    late List<MoveOrDrop> moves;
    late StateSetter rebuild;

    Widget layout(Position shown) => MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return GameLayout(
              orientation: Side.sente,
              boardParams: GameBoardParams.interactive(
                position: shown,
                playerSide: PlayerSide.sente,
                onMove: (move, {viaDragAndDrop}) => moves.add(move),
              ),
            );
          },
        ),
      ),
    );

    Future<void> pump(WidgetTester tester, [Position? shown]) async {
      moves = [];
      await tester.pumpWidget(
        await makeTestProviderScope(tester, child: layout(shown ?? position)),
      );
    }

    Future<void> tap(WidgetTester tester, Square square) async {
      final board = tester.widget<Shogiboard>(find.byType(Shogiboard));
      final geometry = board.geometry;
      final offset = geometry.squareOffset(square);
      await tester.tapAt(
        tester.getTopLeft(find.byKey(const ValueKey('board-container'))) +
            offset +
            Offset(geometry.squareWidth / 2, geometry.squareHeight / 2),
      );
      await tester.pump();
    }

    Pieces pieces(WidgetTester tester) =>
        tester.widget<Shogiboard>(find.byType(Shogiboard)).controller.pieces;

    testWidgets('plays both steps as one move', (tester) async {
      await pump(tester);
      await tap(tester, lion);
      await tap(tester, pawn);

      expect(moves, isEmpty);
      expect(pieces(tester)[pawn]?.role, Role.lion);
      expect(pieces(tester)[lion], isNull);

      await tap(tester, next);
      expect(moves, [NormalMove(from: lion, midStep: pawn, to: next)]);
    });

    testWidgets('ends after one step when the lion is tapped again', (tester) async {
      await pump(tester);
      await tap(tester, lion);
      await tap(tester, pawn);
      await tap(tester, pawn);

      expect(moves, [NormalMove(from: lion, to: pawn)]);
    });

    testWidgets('can capture and come back', (tester) async {
      await pump(tester);
      await tap(tester, lion);
      await tap(tester, pawn);
      await tap(tester, lion);

      expect(moves, [NormalMove(from: lion, midStep: pawn, to: lion)]);
    });

    testWidgets('shows the position again when the move is not played', (tester) async {
      await pump(tester);
      await tap(tester, lion);
      await tap(tester, pawn);
      await tap(tester, next);
      await tester.pumpAndSettle();

      expect(pieces(tester)[lion]?.role, Role.lion);
      expect(pieces(tester)[pawn]?.role, Role.pawn);
    });

    testWidgets('keeps the first step on rebuild and drops it on a new position', (tester) async {
      await pump(tester);
      await tap(tester, lion);
      await tap(tester, pawn);

      rebuild(() {});
      await tester.pump();
      expect(pieces(tester)[pawn]?.role, Role.lion);

      final other = positionFromSfen(
        '11k/12/12/12/12/12/5p6/5N6/12/12/12/1K10 b - 1',
        rule: Rule.chushogi,
      );
      final controller = tester.widget<Shogiboard>(find.byType(Shogiboard)).controller;
      controller.updatePosition(
        GameData(
          rule: Rule.chushogi,
          sfen: other.sfen,
          playerSide: PlayerSide.sente,
          sideToMove: Side.sente,
          validMoves: const {},
        ),
      );
      await tester.pumpAndSettle();

      expect(pieces(tester)[lion]?.role, Role.lion);
      expect(pieces(tester)[pawn]?.role, Role.pawn);
      expect(moves, isEmpty);
    });
  });

  group('Layouts of every rule', () {
    for (final rule in Rule.values) {
      test('$rule fits a phone', () {
        for (final (size, placement) in const [
          (_kPhone, HandsPlacement.aboveAndBelow),
          (Size(360, 420), HandsPlacement.aboveAndBelow),
          (Size(500, 340), HandsPlacement.beside),
        ]) {
          final layout = BoardLayout.fit(
            rule: rule,
            maxWidth: size.width,
            maxHeight: size.height,
            placement: placement,
          );
          expect(layout.size.width, inInclusiveRange(1, size.width + 0.001));
          expect(layout.size.height, inInclusiveRange(1, size.height + 0.001));
          expect(layout.opponentCompanionRect.width, greaterThanOrEqualTo(0));
          expect(layout.playerCompanionRect.width, greaterThanOrEqualTo(0));
          if (handRoles(rule).isEmpty) expect(layout.placement, HandsPlacement.none);
        }
      });

      for (final size in const [_kPhone, Size(800, 360), Size(360, 560)]) {
        testWidgets('$rule game and thumbnail build at $size', (tester) async {
          final app = await makeTestProviderScope(
            tester,
            surfaceSize: size,
            child: MaterialApp(
              home: Scaffold(
                body: GameLayout(
                  orientation: Side.sente,
                  boardParams: GameBoardParams.readonly(
                    position: positionFromSfen(initialSfenOf(rule), rule: rule),
                  ),
                  topTable: const Text('Top'),
                  bottomTable: const Text('Bottom'),
                ),
              ),
            ),
          );
          await tester.pumpWidget(app);
          expect(tester.takeException(), isNull);
          expect(find.byType(Shogiboard), findsOneWidget);
          expect(find.text('Top'), findsOneWidget);
        });
      }

      testWidgets('$rule empty board and thumbnail', (tester) async {
        final app = await makeTestProviderScope(
          tester,
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: GameLayout(
                      orientation: Side.sente,
                      boardParams: .empty(rule: rule),
                    ),
                  ),
                  BoardThumbnail(
                    width: 120,
                    rule: rule,
                    orientation: Side.sente,
                    sfen: emptySfen(rule),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpWidget(app);
        expect(tester.takeException(), isNull);
      });
    }

    for (final variant in Variant.values) {
      for (final size in const [_kPhone, Size(800, 360)]) {
        testWidgets('board editor of ${variant.name} builds at $size', (tester) async {
          final app = await makeTestProviderScopeApp(
            tester,
            surfaceSize: size,
            home: BoardEditorScreen(
              params: (initialVariant: variant, initialSfen: null, initialOrientation: null),
            ),
          );
          await tester.pumpWidget(app);
          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('piece-button-sente-king')), findsOneWidget);
        });
      }
    }
  });

  group('Board themes', () {
    test('dobutsu always has its own board', () {
      for (final theme in BoardTheme.values) {
        final prefs = BoardPrefs.defaults.copyWith(boardTheme: theme);
        for (final rule in Rule.values) {
          expect(
            prefs.toBoardSettings(rule: rule).colorScheme,
            rule == Rule.dobutsu ? ShogiboardColorScheme.dobutsuVariant : theme.colors,
          );
        }
      }
    });
  });

  group('Piece sets', () {
    test('are those of the rule', () {
      for (final rule in Rule.values) {
        expect(pieceSetsFor(rule), contains(BoardPrefs.defaults.pieceSetFor(rule)));
        expect(
          BoardPrefs.defaults.toBoardSettings(rule: rule).pieceAssets,
          pieceSetsFor(rule).first.assets,
        );
      }
    });

    test('have defaults when they are not saved', () {
      final json = BoardPrefs.defaults.toJson()
        ..remove('chushogiPieceSet')
        ..remove('kyotoshogiPieceSet');
      expect(BoardPrefs.fromJson(json), BoardPrefs.defaults);
    });

    testWidgets('are chosen for each kind of pieces', (tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const PieceSetScreen());
      await tester.pumpWidget(app);
      await tester.tap(find.text('Chushogi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ChushogiPieceSet.intl.label));
      // The loading indicator can spin while the images are read.
      await tester.pump();

      final container = ProviderScope.containerOf(tester.element(find.byType(PieceSetScreen)));
      final prefs = container.read(boardPreferencesProvider);
      expect(prefs.chushogiPieceSet, ChushogiPieceSet.intl);
      expect(prefs.pieceSet, BoardPrefs.defaults.pieceSet);
    });
  });
}
