import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';

void main() {
  EngineSpec specOf(String sfen, {StockfishLevel? level}) => engineSpecFor(
    variant: Variant.standard,
    initialPosition: positionFromSfen(sfen),
    level: level,
  );

  const yaneuraOu = YaneuraOuSpec();
  const fairy = StockfishSpec.fairy();
  final initialSfen = Variant.standard.initialPosition.sfen;

  group('engineSpecFor', () {
    test('YaneuraOu analyses standard shogi, handicaps included', () {
      expect(specOf(initialSfen), yaneuraOu);
      expect(specOf('lnsgkgsnl/9/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1'), yaneuraOu);
    });

    test('Fairy-Stockfish analyses the other variants', () {
      expect(
        engineSpecFor(
          variant: Variant.minishogi,
          initialPosition: Variant.minishogi.initialPosition,
        ),
        fairy,
      );
    });

    test('Fairy-Stockfish analyses positions with a king missing, or too many pieces', () {
      expect(specOf('4k4/9/4P4/9/9/9/9/9/9 b G 1'), fairy);
      expect(specOf('4k4/9/9/9/9/9/9/9/RRR1K4 b - 1'), fairy);
    });

    test('YaneuraOu plays from level 5 up', () {
      expect(
        {
          for (final level in StockfishLevel.values)
            if (specOf(initialSfen, level: level) == yaneuraOu) level.level,
        },
        {5, 6, 7, 8, 9, 10},
      );
      expect(engineOfLevel(4), fairy);
      expect(engineOfLevel(5), yaneuraOu);
    });
  });

  test('YaneuraOu has the limits lishogi gives it', () {
    expect(
      [
        for (final level in StockfishLevel.values)
          if (level.yaneuraOuLimit case (:final searchTime, :final depth))
            (searchTime.inMilliseconds, depth),
      ],
      [(300, 2), (400, 4), (500, 8), (1000, 13), (1500, 17), (2500, 22)],
    );
  });
}
