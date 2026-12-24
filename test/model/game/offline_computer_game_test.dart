import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/offline_computer_game.dart';

final _gameJson = {
  'id': 'ocg_deadbeef',
  'meta': {
    'createdAt': '2026-08-01T12:00:00.000',
    'rated': false,
    'variant': 'standard',
    'perf': 'realTime',
  },
  'initialSfen': null,
  'status': 'started',
  'steps': '[{"sfen":"$kInitialSfen","rule":"shogi","usi":null}]',
  'playerSide': 'sente',
  'stockfishLevel': 'level7',
  'casual': true,
  'practiceMode': false,
};

OfflineComputerGame _saveAndLoad(OfflineComputerGame game) =>
    OfflineComputerGame.fromJson(jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>);

void main() {
  group('OfflineComputerGame', () {
    test('round-trips the level of the opponent', () {
      final game = OfflineComputerGame.fromJson({..._gameJson});
      expect(game.stockfishLevel, StockfishLevel.level7);
      expect(_saveAndLoad(game).stockfishLevel, StockfishLevel.level7);
    });

    test('round-trips a clock with byoyomi periods', () {
      const config = ClockConfig(600, byoyomi: 30, periods: 3);
      final game = OfflineComputerGame.fromJson({..._gameJson});
      final timed = game.copyWith(meta: game.meta.copyWith(clock: clockMetaOf(config)));
      final saved = _saveAndLoad(timed);
      expect(saved.clockConfig, config);
      expect(saved.clockConfig.periods, 3);
    });

    test('names the engine player after its engine and its level', () {
      expect(
        enginePlayerFor(StockfishLevel.level1, const StockfishSpec.fairy()).user?.name,
        'Fairy-Stockfish level 1',
      );
      expect(
        enginePlayerFor(StockfishLevel.level5, const YaneuraOuSpec()).user?.name,
        'YaneuraOu level 5',
      );
    });

    test('the human player sits on the chosen side', () {
      final game = OfflineComputerGame.fromJson({..._gameJson, 'playerSide': 'gote'});
      expect(game.youAre, Side.gote);
      expect(game.gote, game.humanPlayer);
      expect(game.sente, game.enginePlayer);
    });
  });
}
