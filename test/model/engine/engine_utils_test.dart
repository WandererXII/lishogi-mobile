import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';

LocalEval _localEval({required int depth, bool threatMode = false}) => LocalEval(
  position: Variant.standard.initialPosition,
  depth: depth,
  nodes: 1000,
  pvs: const IListConst([]),
  millis: 1000,
  searchTime: const Duration(seconds: 1),
  threatMode: threatMode,
);

void main() {
  group('threatModePosition', () {
    test('gives the turn to the other side, and keeps the hands', () {
      const sfen = 'lnsgkgsnl/1r7/pppppp1pp/6p2/9/2P6/PP1PPPPPP/7R1/LNSGKGSNL w Bb 5';
      final threat = threatModePosition(positionFromSfen(sfen));

      expect(threat.turn, Side.sente);
      expect(threat.sfen, sfen.replaceFirst(' w ', ' b '));
      expect(threat.isLegal(MoveOrDrop.parse('B*5e')!), isTrue);
    });
  });

  group('engineName', () {
    test('is the one of the engine, not the one of lishogi', () {
      expect(Variant.standard.engineName, 'shogi');
      expect(Variant.minishogi.engineName, 'minishogi');
    });
  });

  group('isSearchable', () {
    test('accepts games, handicaps and tsume', () {
      for (final sfen in [
        kInitialSfen,
        // Handicap of a rook, a bishop and two lances
        '1nsgkgsn1/9/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
        // Promoted pieces, and all the rest in the hands
        '4k4/9/9/4+P4/4+N4/9/9/9/4K4 b 2R2B4G4S3N4L17P 1',
        // Tsume: sente has no king
        '4k4/9/4P4/9/9/9/9/9/9 b 2G2r2b2g4s4n4l17p 1',
      ]) {
        expect(positionFromSfen(sfen).isSearchable, isTrue, reason: sfen);
      }
    });

    test('counts the pieces of each variant', () {
      for (final (rule, sfen, isSearchable) in [
        (Rule.minishogi, 'rbsgk/4p/5/P4/KGSBR b - 1', true),
        (Rule.minishogi, '4k/5/5/5/K4 b 2R2B2S2G2P 1', true),
        (Rule.minishogi, '4k/5/5/5/K4 b 3P 1', false),
        (Rule.kyotoshogi, '4k/5/5/5/K4 b 2P2G2T2S 1', true),
        // A rook is the other side of a pawn.
        (Rule.kyotoshogi, '4k/R4/5/5/K4 b PGTSpgts 1', false),
        (Rule.dobutsu, '1k1/3/3/1K1 b RBPrbp 1', true),
        (Rule.dobutsu, '1k1/3/+P2/1K1 b Pp 1', false),
        (Rule.chushogi, initialSfen(Rule.chushogi), false),
        (Rule.annanshogi, initialSfen(Rule.annanshogi), false),
      ]) {
        expect(positionFromSfen(sfen, rule: rule).isSearchable, isSearchable, reason: sfen);
      }
    });

    test('refuses positions the engine cannot take', () {
      for (final (reason, sfen) in [
        ('no king', '9/4r4/9/9/9/9/9/4R4/9 b G 1'),
        ('two kings of a side', '4k4/9/9/9/9/9/4K4/9/4K4 b G 1'),
        ('two pawns on a file', '4k4/9/9/4P4/9/4P4/9/9/4K4 b G 1'),
        ('pawn that cannot move', 'P3k4/9/9/9/9/9/9/9/4K4 b G 1'),
        ('three rooks', '4k4/9/9/9/9/9/9/9/4K4 b 2Rr 1'),
        ('a promoted rook too many', '4k4/9/9/9/8+R/9/9/9/4K4 b 2R 1'),
        ('nineteen pawns', '4k4/9/9/9/9/9/4P4/9/4K4 b 18P 1'),
      ]) {
        expect(positionFromSfen(sfen).isSearchable, isFalse, reason: reason);
      }
    });
  });

  group('pickBestEval', () {
    const serverEval = ExternalEval(cp: 12, mate: null);

    test('prefers the threat the user asked to see', () {
      final threat = _localEval(depth: 5, threatMode: true);
      expect(
        pickBestEval(localEval: threat, savedEval: _localEval(depth: 30), serverEval: serverEval),
        threat,
      );
    });

    test('prefers the better of the saved and the running evaluation', () {
      final shallow = _localEval(depth: 10);
      final deep = _localEval(depth: 20);
      expect(pickBestEval(localEval: deep, savedEval: shallow, serverEval: null), deep);
      expect(pickBestEval(localEval: shallow, savedEval: deep, serverEval: null), deep);
    });

    test('shows the evaluation of the server until there is a local one', () {
      expect(pickBestEval(localEval: null, savedEval: null, serverEval: serverEval), serverEval);
      final local = _localEval(depth: 1);
      expect(pickBestEval(localEval: local, savedEval: null, serverEval: serverEval), local);
    });
  });
}
