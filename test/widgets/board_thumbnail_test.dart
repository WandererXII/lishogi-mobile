import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:lichess_mobile/src/widgets/board_preview.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../test_provider_scope.dart';

// Both sides have many pieces in hand.
const _sfen = 'lnsgkgsnl/9/9/9/9/9/9/9/LNSGKGSNL b RB9Prb9p 1';

void main() {
  Rect handRect(WidgetTester tester, Side side) => tester.getRect(
    find.byWidgetPredicate((widget) => widget is StaticShogiHand && widget.side == side),
  );

  for (final orientation in Side.values) {
    for (final placement in [HandsPlacement.aboveAndBelow, HandsPlacement.beside]) {
      testWidgets('hands $placement, seen by $orientation', (tester) async {
        await tester.pumpWidget(
          await makeTestProviderScopeApp(
            tester,
            home: Scaffold(
              body: Align(
                alignment: .topLeft,
                child: BoardThumbnail(
                  width: 160,
                  orientation: orientation,
                  sfen: _sfen,
                  handsPlacement: placement,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final thumbnail = tester.getRect(find.byType(BoardThumbnail));
        final board = tester.getRect(find.byType(StaticShogiboard));
        final opponent = handRect(tester, orientation.opposite);
        final player = handRect(tester, orientation);

        expect(thumbnail.width, moreOrLessEquals(160));
        expect(board.width / board.height, moreOrLessEquals(kSquareAspectRatio));
        for (final hand in [opponent, player]) {
          expect(thumbnail.inflate(0.01).expandToInclude(hand), thumbnail.inflate(0.01));
          expect(hand.deflate(0.01).overlaps(board), isFalse);
        }
        expect(opponent.topLeft, offsetMoreOrLessEquals(thumbnail.topLeft));
        expect(player.bottomRight, offsetMoreOrLessEquals(thumbnail.bottomRight));
        if (placement == .beside) {
          expect(opponent.right, lessThan(board.left));
          expect(player.left, greaterThan(board.right));
        } else {
          expect(opponent.bottom, lessThan(board.top));
          expect(player.top, greaterThan(board.bottom));
        }
      });
    }
  }

  testWidgets('a preview has the hands on the sides of its board', (tester) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ListView(
            children: const [
              SmallBoardPreview(orientation: .sente, sfen: _sfen, description: Text('description')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final board = tester.getRect(find.byType(StaticShogiboard));
    expect(handRect(tester, .gote).right, lessThan(board.left));
    expect(handRect(tester, .sente).left, greaterThan(board.right));
    expect(
      tester.getRect(find.text('description')).left,
      greaterThan(handRect(tester, .sente).right),
    );
  });
}
