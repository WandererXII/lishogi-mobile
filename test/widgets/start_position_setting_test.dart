import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/widgets/start_position_setting.dart';

void main() {
  group('isValidStartPosition', () {
    test('accepts the usual position and handicaps', () {
      for (final sfen in [
        null,
        kInitialSfen,
        'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
      ]) {
        expect(isValidStartPosition(sfen, variant: Variant.standard), isTrue, reason: sfen);
        expect(
          isValidStartPosition(sfen, variant: Variant.standard, againstEngine: true),
          isTrue,
          reason: sfen,
        );
      }
    });

    test('refuses a position without kings, or in which the game is over', () {
      for (final sfen in ['', kEmptySfen, '4k4/4G4/4P4/9/9/9/9/9/4K4 w - 2']) {
        expect(isValidStartPosition(sfen, variant: Variant.standard), isFalse, reason: sfen);
      }
    });

    test('refuses the engine more pieces than there are in a game', () {
      const sfen = '4k4/9/9/9/9/9/9/9/4K4 b 3R 1';
      expect(isValidStartPosition(sfen, variant: Variant.standard), isTrue);
      expect(isValidStartPosition(sfen, variant: Variant.standard, againstEngine: true), isFalse);
    });

    test('reads the position by the rules of the variant', () {
      for (final variant in Variant.values) {
        final sfen = variant.initialSfen;
        expect(isValidStartPosition(sfen, variant: variant), isTrue, reason: variant.name);
        expect(
          isValidStartPosition(sfen, variant: variant, againstEngine: true),
          variant.hasEngine,
          reason: variant.name,
        );
      }
      expect(
        isValidStartPosition(Variant.minishogi.initialSfen, variant: Variant.standard),
        isFalse,
      );
    });
  });
}
