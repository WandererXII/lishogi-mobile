import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:shogiground/shogiground.dart';

void main() {
  group('BoardLayout.fit', () {
    test('takes the whole width of a portrait screen that is high enough', () {
      final layout = BoardLayout.fit(maxWidth: 360, maxHeight: 700, placement: .aboveAndBelow);

      expect(layout.boardWidth, 360);
      expect(layout.squareWidth, 40);
      expect(layout.handSquareWidth, 40, reason: 'the pieces in hand are as big as on the board');
      expect(layout.size.height, lessThanOrEqualTo(700));
    });

    test('shrinks the hands before the board when the height is limited', () {
      final full = BoardLayout.fit(maxWidth: 360, maxHeight: 700, placement: .aboveAndBelow);
      final layout = BoardLayout.fit(
        maxWidth: 360,
        maxHeight: full.size.height - 6,
        placement: .aboveAndBelow,
      );

      expect(layout.boardWidth, 360);
      expect(layout.handSquareWidth, lessThan(40));
      expect(layout.size.height, closeTo(full.size.height - 6, 0.001));
    });

    test('shrinks the board when the hands cannot be smaller', () {
      final layout = BoardLayout.fit(maxWidth: 360, maxHeight: 450, placement: .aboveAndBelow);

      expect(layout.boardWidth, lessThan(360));
      expect(layout.handSquareWidth, greaterThanOrEqualTo(34));
      expect(layout.size.height, closeTo(450, 0.001));
    });

    test('keeps the hands beside the board within the space of a landscape screen', () {
      for (final maxSize in const [Size(800, 360), Size(500, 700)]) {
        final layout = BoardLayout.fit(
          maxWidth: maxSize.width,
          maxHeight: maxSize.height,
          placement: .beside,
        );

        expect(layout.size.width, lessThanOrEqualTo(maxSize.width + 0.001));
        expect(layout.size.height, lessThanOrEqualTo(maxSize.height + 0.001));
        expect(layout.handSize.height, lessThanOrEqualTo(layout.boardHeight + 0.001));
        expect(layout.opponentHandRect.overlaps(layout.boardRect), isFalse);
        expect(layout.playerHandRect.overlaps(layout.boardRect), isFalse);
      }
    });

    testWidgets('has the size of a board with a border', (tester) async {
      for (final (maxSize, placement) in const [
        (Size(360, 700), HandsPlacement.aboveAndBelow),
        (Size(360, 450), HandsPlacement.aboveAndBelow),
        (Size(780, 340), HandsPlacement.beside),
        (Size(360, 390), HandsPlacement.none),
      ]) {
        final layout = BoardLayout.fit(
          maxWidth: maxSize.width,
          maxHeight: maxSize.height,
          placement: placement,
          hasBorder: true,
        );
        await tester.pumpWidget(
          Center(
            child: StaticShogiboard(
              width: layout.boardWidth,
              orientation: .sente,
              sfen: kInitialSfen,
              settings: const StaticShogiboardSettings(enableBorder: true),
            ),
          ),
        );
        final board = tester.getSize(find.byType(StaticShogiboard));

        expect(board.width, moreOrLessEquals(layout.boardWidth));
        expect(board.height, moreOrLessEquals(layout.boardHeight));
        expect(layout.size.width, lessThanOrEqualTo(maxSize.width + 0.001));
        expect(layout.size.height, lessThanOrEqualTo(maxSize.height + 0.001));
        expect(layout.boardWidth, moreOrLessEquals(layout.squareWidth * (9 + 2 * kBorderRatio)));
      }
    });

    test('keeps no room for hands in a variant without drops', () {
      final layout = BoardLayout.fit(
        maxWidth: 360,
        maxHeight: 700,
        placement: .aboveAndBelow,
        rule: Rule.chushogi,
      );

      expect(layout.placement, HandsPlacement.none);
      expect(layout.size, layout.boardSize);
    });
  });

  test('handPieceRect puts the strongest pieces on the right in portrait', () {
    final layout = BoardLayout.fit(maxWidth: 360, maxHeight: 700, placement: .aboveAndBelow);
    final rook = layout.handPieceRect(.rook, isPlayer: true);
    final pawn = layout.handPieceRect(.pawn, isPlayer: true);

    expect(rook.left, greaterThan(pawn.left));
    expect(layout.playerHandRect.right, closeTo(rook.right, 0.001));
    expect(layout.playerHandRect.left, closeTo(pawn.left, 0.001));
  });
}
