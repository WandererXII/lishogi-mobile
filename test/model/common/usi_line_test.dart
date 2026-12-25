import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';

void main() {
  group('UsiLine.tryParseAnyVariant', () {
    test('finds the variant of a position by its board and pieces', () {
      for (final variant in [
        Variant.standard,
        Variant.minishogi,
        Variant.chushogi,
        Variant.kyotoshogi,
        Variant.dobutsu,
      ]) {
        final parsed = UsiLine.tryParseAnyVariant(variant.initialSfen);
        expect(parsed?.$1, variant);
        expect(parsed?.$2.position.sfen, variant.initialSfen);
      }
    });

    test('takes moves alone for a game of standard shogi', () {
      final (variant, line) = UsiLine.tryParseAnyVariant('7g7f 3c3d')!;
      expect(variant, Variant.standard);
      expect(line.moves, hasLength(2));
    });

    test('is null for a text that is not a game', () {
      expect(UsiLine.tryParseAnyVariant('hello'), isNull);
      expect(UsiLine.tryParseAnyVariant('5/5 b - 1'), isNull);
    });
  });
}
