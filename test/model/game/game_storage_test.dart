import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/game_storage.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

import '../../example_data.dart';
import '../../test_container.dart';

void main() {
  group('GameStorage', () {
    test('save and fetch data', () async {
      final container = await makeContainer();

      final storage = await container.read(gameStorageProvider.future);

      await storage.save(game);
      expect(storage.fetch(gameId: gameId), completion(equals(game)));
    });

    test('paginate games', () async {
      final container = await makeContainer();

      final storage = await container.read(gameStorageProvider.future);

      for (final game in games) {
        await storage.save(game);
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }

      const userId = UserId('senteId');
      final page1 = await storage.page(userId: userId, max: 10);
      expect(page1.length, 10);
      expect(page1.last.game.id, const GameId('game0090'));

      final page2 = await storage.page(userId: userId, max: 10, until: page1.last.lastModified);
      expect(page2.length, 10);
      expect(page2.last.game.id, const GameId('game0080'));
    });
  });
}

const gameId = GameId('g2bzFol8');
final game = ExportedGame(
  id: gameId,
  meta: GameMeta(
    createdAt: DateTime(2021, 1, 1),
    rated: true,
    perf: Perf.correspondence,
    variant: Variant.standard,
  ),
  source: GameSource.lobby,
  data: LightExportedGame(
    id: gameId,
    variant: Variant.standard,
    lastMoveAt: DateTime(2021, 1, 1),
    createdAt: DateTime(2021, 1, 1),
    perf: Perf.realTime,
    rated: true,
    status: GameStatus.started,
    sente: const Player(
      user: LightUser(id: UserId('senteId'), name: 'Sente'),
      rating: 1500,
    ),
    gote: const Player(
      user: LightUser(id: UserId('goteId'), name: 'Gote'),
      rating: 1500,
    ),
    clock: const ClockConfig(120, increment: 3),
  ),
  steps: makeSteps(kYaguraMoves),
  status: GameStatus.started,
  sente: const Player(
    user: LightUser(id: UserId('senteId'), name: 'Sente'),
    rating: 1500,
  ),
  gote: const Player(
    user: LightUser(id: UserId('goteId'), name: 'Gote'),
    rating: 1500,
  ),
  youAre: Side.sente,
);

final games = List.generate(100, (index) {
  final id = GameId('game${index.toString().padLeft(4, '0')}');
  return ExportedGame(
    id: id,
    meta: GameMeta(
      createdAt: DateTime(2021, 1, 1),
      rated: true,
      perf: Perf.correspondence,
      variant: Variant.standard,
    ),
    source: GameSource.lobby,
    data: LightExportedGame(
      id: id,
      variant: Variant.standard,
      lastMoveAt: DateTime(2021, 1, 1),
      createdAt: DateTime(2021, 1, 1),
      perf: Perf.realTime,
      rated: true,
      status: GameStatus.started,
      sente: const Player(
        user: LightUser(id: UserId('senteId'), name: 'Sente'),
        rating: 1500,
      ),
      gote: const Player(
        user: LightUser(id: UserId('goteId'), name: 'Gote'),
        rating: 1500,
      ),
      clock: const ClockConfig(120, increment: 3),
    ),
    steps: makeSteps(kYaguraMoves),
    status: GameStatus.started,
    sente: const Player(
      user: LightUser(id: UserId('senteId'), name: 'Sente'),
      rating: 1500,
    ),
    gote: const Player(
      user: LightUser(id: UserId('goteId'), name: 'Gote'),
      rating: 1500,
    ),
    youAre: Side.sente,
  );
});
