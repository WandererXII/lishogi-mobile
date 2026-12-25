import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

void main() {
  final initial = Variant.standard.initialPosition;

  Position play(Position from, String usis) =>
      usis.split(' ').fold(from, (position, usi) => position.playMove(.parse(usi)!).$1);

  group('playMove', () {
    test('tells whether the move takes a piece', () {
      final position = play(initial, '7g7f 3c3d');
      final (after, capture) = position.playMove(.parse('8h2b+')!);
      expect(capture.isCapture, isTrue);
      expect(capture.isCheck, isFalse);
      expect(after.hands.sente.countOf(Role.bishop), 1);

      expect(position.playMove(.parse('2g2f')!).$2.isCapture, isFalse);
    });

    test('tells whether the move gives check, drops included', () {
      final position = play(initial, '7g7f 3c3d 8h2b+ 3a2b 6i7h 5c5d');
      expect(position.playMove(.parse('B*3c')!).$2.isCheck, isTrue);
      expect(position.playMove(.parse('B*5e')!).$2, PlayedMove(.parse('B*5e')!));
    });
  });

  test('the ply is even when sente is to move', () {
    expect(initial.ply, 0);
    expect(play(initial, '7g7f').ply, 1);
    // gote begins handicap games
    final handicap = positionFromSfen(
      'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
    );
    expect(handicap.ply, 1);
    expect(play(handicap, '3c3d').ply, 2);
  });

  group('canChoosePromotion', () {
    final position = positionFromSfen('4k4/P8/9/2S6/9/9/9/9/4K4 b G 1');

    test('for a piece that enters the promotion zone', () {
      expect(position.canChoosePromotion(.new(from: .parse('7d')!, to: .parse('7c')!)), isTrue);
    });

    test('not outside of the zone', () {
      expect(position.canChoosePromotion(.new(from: .parse('7d')!, to: .parse('8e')!)), isFalse);
    });

    test('not when the piece could not move any more, as it has to promote', () {
      expect(position.canChoosePromotion(.new(from: .parse('9b')!, to: .parse('9a')!)), isFalse);
    });

    test('not when it is already promoted', () {
      expect(
        position.canChoosePromotion(.new(from: .parse('7d')!, to: .parse('7c')!, promotion: true)),
        isFalse,
      );
    });
  });

  test('checkmate', () {
    // a gold dropped in front of the king, protected by a pawn
    final position = positionFromSfen('4k4/9/4P4/9/9/9/9/9/4K4 b G 1');
    expect(position.isCheckmate, isFalse);
    expect(play(position, 'G*5b').isCheckmate, isTrue);
  });

  test('reads positions', () {
    expect(positionFromSfen(kInitialSfen).sfen, kInitialSfen);
    expect(() => positionFromSfen('nonsense'), throwsA(anything));
    expect(tryPositionFromSfen('nonsense'), isNull);
    // valid, but nobody can play it
    expect(tryPositionFromSfen(kEmptySfen), isNotNull);
    expect(tryPositionFromSfen(kEmptySfen, strict: true), isNull);
  });

  test('names the handicaps', () {
    expect(
      handicapName('lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1'),
      'Lance',
    );
    expect(handicapName(kInitialSfen), isNull);
  });

  test('reads sides, moves and variants of payloads', () {
    expect(pick('sente').asSideOrThrow(), Side.sente);
    expect(pick('gote').asSideOrNull(), Side.gote);
    expect(pick('white').asSideOrNull(), isNull);
    expect(pick('P*5e').asUsiMoveOrNull(), DropMove(to: .parse('5e')!, role: .pawn));
    expect(pick('7g7f').asUsiMoveOrThrow(), NormalMove(from: .parse('7g')!, to: .parse('7f')!));
    expect(pick('e2e4').asUsiMoveOrNull(), isNull);
    expect(pick('minishogi').asVariantOrNull(), Variant.minishogi);
    expect(pick({'key': 'standard'}).asVariantOrNull(), Variant.standard);
    expect(pick('crazyhouse').asVariantOrNull(), isNull);
  });

  test('legalMoves has the drops of both sides of a piece in kyotoshogi', () {
    final position = positionFromSfen('2k2/5/5/5/2K2 b T 1', rule: Rule.kyotoshogi);
    final drops = position.legalMoves.whereType<DropMove>().toList();
    expect(drops.map((move) => move.role).toSet(), {Role.tokin, Role.lance});
    expect(drops, hasLength(2 * 23));
    expect(drops.every(position.isLegal), isTrue);
  });
}
