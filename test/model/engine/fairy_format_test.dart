import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/fairy_format.dart';

Position _position(Rule rule, [String? sfen]) =>
    parseSfen(rule, sfen ?? initialSfen(rule)).getOrThrow();

void main() {
  group('fairyPositionCommand', () {
    test('leaves the formats that are the same alone', () {
      for (final rule in [Rule.shogi, Rule.minishogi, Rule.checkshogi]) {
        final sfen = initialSfen(rule);
        expect(fairyPositionCommand(_position(rule), const []), 'position sfen $sfen');
        expect(
          fairyPositionCommand(_position(rule), const ['5e5d']),
          'position sfen $sfen moves 5e5d',
        );
      }
    });

    test('converts kyotoshogi', () {
      // The tokin becomes a lance, then a tokin again; the bishop becomes a silver.
      expect(
        fairyPositionCommand(_position(Rule.kyotoshogi), const ['5e5d+', '3a3b', '5d5c+']),
        'position sfen p+nks+l/5/5/5/+LSK+NP b - 1 moves 5e5d- 3a3b 5d5c+',
      );
      expect(
        fairyPositionCommand(_position(Rule.kyotoshogi, '4k/5/5/5/K4 b PGTSpgts 1'), const [
          'G*3c',
          'R*4c',
          'S*2c',
        ]),
        'position sfen 4k/5/5/5/K4 b LNSPlnsp 1 moves +N*3c +P*4c S*2c',
      );
    });

    test('converts dobutsu', () {
      expect(
        fairyPositionCommand(_position(Rule.dobutsu), const ['2c2b', '1a2b', 'P*2c']),
        'position sfen gle/1c1/1C1/ELG b - 1 moves 2c2b 1a2b C*2c',
      );
    });

    test('only gives the position of dobutsu once a king was left in check', () {
      // The pawn takes next to the king, which gote ignores, and it goes back out of check later.
      final position = _position(Rule.dobutsu);
      const moves = ['2c2b', '3a3b', '3d3c', '1a2b'];
      final last = moves.fold(
        position,
        (position, move) => position.playUnchecked(MoveOrDrop.parse(move)!),
      );
      expect(last.isCheck(last.turn.opposite), isFalse);
      expect(
        fairyPositionCommand(position, moves),
        'position sfen ${toFairySfen(Rule.dobutsu, makeSfen(last))}',
      );
    });
  });

  group('fromFairyMove', () {
    test('reads kyotoshogi', () {
      for (final (fairy, lishogi) in [
        ('+N*3b', 'G*3b'),
        ('N*3b', 'N*3b'),
        ('+L*3b', 'T*3b'),
        ('+S*3b', 'B*3b'),
        ('+P*3b', 'R*3b'),
        ('5e4d-', '5e4d+'),
        ('5e4d+', '5e4d+'),
        ('3e3d', '3e3d'),
        ('resign', 'resign'),
      ]) {
        expect(fromFairyMove(Rule.kyotoshogi, fairy), lishogi);
      }
    });

    test('reads dobutsu', () {
      for (final (fairy, lishogi) in [
        ('C*2b', 'P*2b'),
        ('G*2b', 'R*2b'),
        ('E*2b', 'B*2b'),
        ('2b2a+', '2b2a+'),
        ('resign', 'resign'),
      ]) {
        expect(fromFairyMove(Rule.dobutsu, fairy), lishogi);
      }
    });

    test('leaves the other variants alone', () {
      expect(fromFairyMove(Rule.shogi, 'G*3b'), 'G*3b');
      expect(fromFairyMove(Rule.shogi, '8h2b+'), '8h2b+');
    });
  });

  group('isFairyPosition', () {
    test('accepts the initial positions of the variants the engine knows', () {
      for (final rule in Rule.values) {
        expect(
          isFairyPosition(_position(rule)),
          rule != Rule.chushogi && rule != Rule.annanshogi,
          reason: rule.name,
        );
      }
    });

    test('refuses checkshogi after a check', () {
      expect(isFairyPosition(_position(Rule.checkshogi, '4k4/4R4/9/9/9/9/9/9/4K4 w - 1')), isFalse);
    });

    test('refuses what the engine cannot take in dobutsu', () {
      for (final (reason, sfen) in [
        ('a captured king', '3/3/3/1K1 w b 1'),
        ('the other king in check', '1k1/1P1/3/1K1 b - 1'),
        ('no safe move', 'r1P/b1k/1r1/1bK b p 1'),
        ('a king on the last rank', 'K2/3/k2/3 w - 1'),
      ]) {
        expect(isFairyPosition(_position(Rule.dobutsu, sfen)), isFalse, reason: reason);
      }
      // In check, but the king can take.
      expect(isFairyPosition(_position(Rule.dobutsu, '1k1/1P1/3/1K1 w - 1')), isTrue);
    });
  });
}
