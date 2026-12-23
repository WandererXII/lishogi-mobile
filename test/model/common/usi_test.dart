import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';

void main() {
  test('UsiCharPair', () {
    // the first char is the origin and the second one the destination, counted from 1a
    expect(UsiCharPair.fromUsi('1a2a').toString(), '#\$');
    expect(UsiCharPair.fromUsi('1a1b').toString(), '#,');
    expect(UsiCharPair.fromUsi('7g7f').toString(), '_V');

    // promotions
    expect(UsiCharPair.fromUsi('8h2b+'), isNot(UsiCharPair.fromUsi('8h2b')));

    // drops
    expect(UsiCharPair.fromUsi('P*5e').a, 'K');
    expect(UsiCharPair.fromUsi('P*5e'), isNot(UsiCharPair.fromUsi('L*5e')));

    expect(() => UsiCharPair.fromUsi('e2e4'), throwsArgumentError);
    expect(() => UsiCharPair.fromStringId('abc'), throwsArgumentError);

    // disambiguation for duplicate variations
    const base = UsiCharPair('T', 'd');
    expect(UsiCharPair.disambiguated(base, 0), base);
    final disambiguated1 = UsiCharPair.disambiguated(base, 1);
    final disambiguated2 = UsiCharPair.disambiguated(base, 2);
    expect(disambiguated1 != base, true);
    expect(disambiguated2 != disambiguated1, true);
    expect(disambiguated1.basePair, base);
    expect(disambiguated2.basePair, base);
    expect(base.basePair, base);
    expect(disambiguated1.toString().length, 2);
    expect(disambiguated2.toString().length, 2);
  });

  group('UsiPath', () {
    test('UsiPath.size', () {
      expect(UsiPath.empty.size, 0);
      expect(const UsiPath('Td').size, 1);
      expect(const UsiPath('TdTe').size, 2);
    });

    test('UsiPath.head', () {
      expect(UsiPath.empty.head, null);
      expect(const UsiPath('Td').head, const UsiCharPair('T', 'd'));
      expect(const UsiPath('TdTe').head, const UsiCharPair('T', 'd'));
    });

    test('UsiPath.tail', () {
      expect(UsiPath.empty.tail, UsiPath.empty);
      expect(const UsiPath('Td').tail, UsiPath.empty);
      expect(const UsiPath('TdTe').tail, const UsiPath('Te'));
      expect(const UsiPath('TdTeTf').tail, const UsiPath('TeTf'));
    });

    test('UsiPath.penultimate', () {
      expect(UsiPath.empty.penultimate, UsiPath.empty);
      expect(const UsiPath('Td').penultimate, UsiPath.empty);
      expect(const UsiPath('TdTe').penultimate, const UsiPath('Td'));
    });

    test('UsiPath.last', () {
      expect(UsiPath.empty.last, null);
      expect(const UsiPath('Td').last, const UsiCharPair('T', 'd'));
      expect(const UsiPath('TdTe').last, const UsiCharPair('T', 'e'));
    });

    test('UsiPath.operator []', () {
      expect(const UsiPath('Td')[0], const UsiCharPair('T', 'd'));
      expect(const UsiPath('TdTe')[0], const UsiCharPair('T', 'd'));
      expect(const UsiPath('TdTe')[1], const UsiCharPair('T', 'e'));

      expect(() => UsiPath.empty[0], throwsAssertionError);
      expect(() => const UsiPath('TdTe')[2], throwsAssertionError);
      expect(() => const UsiPath('TdTe')[-1], throwsAssertionError);
    });

    test('UsiPath.stripPrefix', () {
      const path = UsiPath('AaBbCcDdEe');
      expect(path.stripPrefix(UsiPath.empty), path);
      expect(path.stripPrefix(const UsiPath('Aa')), const UsiPath('BbCcDdEe'));
      expect(path.stripPrefix(path), UsiPath.empty);

      expect(path.stripPrefix(const UsiPath('Nope')), path);
      expect(path.stripPrefix(const UsiPath('Bb')), path);
    });

    test('UsiPath.truncate', () {
      expect(UsiPath.empty.truncate(0), UsiPath.empty);
      expect(UsiPath.empty.truncate(123), UsiPath.empty);

      expect(const UsiPath('Td').truncate(1), const UsiPath('Td'));
      expect(const UsiPath('TdTe').truncate(1), const UsiPath('Td'));
      expect(const UsiPath('TdTe').truncate(2), const UsiPath('TdTe'));
      expect(const UsiPath('TdTeTf').truncate(2), const UsiPath('TdTe'));
      expect(const UsiPath('TdTeTf').truncate(3), const UsiPath('TdTeTf'));
      expect(const UsiPath('TdTeTf').truncate(4), const UsiPath('TdTeTf'));
    });

    test('UsiPath.contains', () {
      expect(UsiPath.empty.contains(UsiPath.empty), true);
      expect(const UsiPath('Td').contains(UsiPath.empty), true);
      expect(const UsiPath('Td').contains(const UsiPath('Td')), true);
      expect(const UsiPath('Td').contains(const UsiPath('Te')), false);
      expect(const UsiPath('TdTe').contains(const UsiPath('Td')), true);
      expect(const UsiPath('TdTe').contains(const UsiPath('Te')), false);
      expect(const UsiPath('TdTe').contains(const UsiPath('Tf')), false);
    });
  });
}
