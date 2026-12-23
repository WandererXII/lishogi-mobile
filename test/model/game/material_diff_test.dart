import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/material_diff.dart';

void main() {
  group('materialAdvantage', () {
    int advantage(String sfen) => materialAdvantage(positionFromSfen(sfen), Side.sente);

    test('is zero at the start of a game', () {
      expect(advantage(kInitialSfen), 0);
    });

    test('is the lead of one side and the deficit of the other', () {
      // Gote gave a rook and a bishop as handicap.
      final position = positionFromSfen(
        'lnsgkgsnl/9/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
      );
      expect(materialAdvantage(position, Side.sente), 18);
      expect(materialAdvantage(position, Side.gote), -18);
    });

    test('counts the pieces in hand', () {
      expect(advantage('4k4/9/9/9/9/9/9/9/4K4 b RG2Pbs 1'), 10 + 6 + 2 - 8 - 5);
    });

    test('counts what a piece is worth once promoted', () {
      expect(advantage('4k4/9/9/9/9/9/9/9/4K4 b - 1'), 0);
      expect(advantage('4k4/9/9/+P+L+N+S+B+R3/9/9/9/9/4K4 b - 1'), 7 + 6 + 6 + 6 + 10 + 12);
    });
  });
}
