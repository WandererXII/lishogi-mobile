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
      expect(
        layout.handSize.width,
        7 * 40,
        reason: 'the pieces in hand are as big as on the board',
      );
      expect(layout.size.height, lessThanOrEqualTo(700));
    });

    test('shrinks the board and the hands together when the height is limited', () {
      final layout = BoardLayout.fit(maxWidth: 360, maxHeight: 450, placement: .aboveAndBelow);

      expect(layout.boardWidth, lessThan(360));
      expect(layout.size.height, closeTo(450, 0.001));
      expect(layout.handSize.width, closeTo(layout.squareWidth * 7, 0.001));
    });

    test('the pieces in hand have the size of those on the board, for all variants', () {
      for (final rule in Rule.values) {
        for (final placement in [HandsPlacement.aboveAndBelow, HandsPlacement.beside]) {
          for (final maxSize in const [
            Size(360, 480),
            Size(360, 700),
            Size(780, 340),
            Size(800, 1100),
            Size(900, 700),
          ]) {
            for (final hasBorder in [true, false]) {
              final layout = BoardLayout.fit(
                rule: rule,
                maxWidth: maxSize.width,
                maxHeight: maxSize.height,
                placement: placement,
                hasBorder: hasBorder,
              );
              final reason = '$rule $placement $maxSize';
              final squareSize = layout.geometry(.sente).squareSize;

              expect(layout.size.width, lessThanOrEqualTo(maxSize.width + 0.001), reason: reason);
              expect(layout.size.height, lessThanOrEqualTo(maxSize.height + 0.001), reason: reason);
              for (final role in handRoles(rule)) {
                final rect = layout.handPieceRect(role, isPlayer: true);
                expect(rect.width, closeTo(squareSize.width, 0.001), reason: reason);
                expect(rect.height, closeTo(squareSize.height, 0.001), reason: reason);
                expect(rect.right, lessThanOrEqualTo(layout.size.width + 0.001), reason: reason);
                expect(rect.top, greaterThanOrEqualTo(-0.001), reason: reason);
              }
            }
          }
        }
      }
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
