import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_opponent.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';

import '../../test_container.dart';
import 'fake_engine.dart';

/// The game every test that is not about game identity plays.
const kTestGame = 'test-game';

/// The opponent for [level], kept alive for the duration of the test.
EngineOpponent readOpponent(
  ProviderContainer container, [
  StockfishLevel level = StockfishLevel.level3,
  EngineSpec engine = const StockfishSpec.fairy(),
]) {
  final provider = engineOpponentProvider((level: level, engine: engine));
  container.listen(provider, (_, _) {});
  return container.read(provider);
}

/// The position [moves] lead to from the initial one.
Position positionAfter(List<UsiMove> moves) => moves.fold(
  Variant.standard.initialPosition,
  (position, move) => position.playUnchecked(MoveOrDrop.parse(move)!),
);

void main() {
  group('StockfishOpponent', () {
    test('plays a move', () async {
      fakeEngine = LegalMoveEngine();
      final container = await makeContainer();
      final opponent = readOpponent(container);

      final move = await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(Variant.standard.initialPosition.isLegal(move), isTrue);
    });

    test('plays the weakest levels on Fairy-Stockfish', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();

      await readOpponent(container, StockfishLevel.level1).findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(engine.spec, const StockfishSpec.fairy());
      // Only Fairy-Stockfish has the negative skill levels the weakest opponents need.
      expect(engine.options['Skill_Level'], '-9');
    });

    test('turns the level into skill, search time and depth', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();

      await readOpponent(container, StockfishLevel.level8).findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(engine.options['Skill_Level'], '15');
      expect(engine.options['USI_MultiPV'] ?? '1', '1');
      expect(engine.commands, contains('go movetime 1000 depth 13'));
    });

    test('gives YaneuraOu its own limits, and no skill', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();

      await readOpponent(container, StockfishLevel.level6, const YaneuraOuSpec()).findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(engine.spec, const YaneuraOuSpec());
      expect(engine.options, isNot(contains('Skill_Level')));
      expect(engine.commands, contains('go movetime 400 depth 4'));
    });

    test('plays on Fairy-Stockfish when YaneuraOu does not start', () async {
      final engine = FakeEngine(brokenEngine: const YaneuraOuSpec());
      fakeEngine = engine;
      final container = await makeContainer(
        overrides: {yaneuraOuAvailabilityProvider: availableYaneuraOu},
      );

      final move = await readOpponent(container, StockfishLevel.level6, const YaneuraOuSpec())
          .findMove(
            initialPosition: Variant.standard.initialPosition,
            moves: const IListConst([]),
            position: Variant.standard.initialPosition,
            variant: Variant.standard,
            game: kTestGame,
          );

      expect(Variant.standard.initialPosition.isLegal(move), isTrue);
      expect(engine.spec, const StockfishSpec.fairy());
      expect(engine.options['Skill_Level'], '9');
      expect(engine.commands, contains('go movetime 400 depth 5'));
      expect(container.read(yaneuraOuAvailabilityProvider), isFalse);
    });

    test('starts another engine if the first died while it had nothing to do', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();
      final opponent = readOpponent(container, StockfishLevel.level6, const YaneuraOuSpec());
      Future<MoveOrDrop> findMove() => opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      await findMove();
      engine.kill(
        const EngineFailure(
          kind: EngineFailureKind.runtime,
          message: 'killed',
          engine: 'yaneuraou',
        ),
      );
      await pumpEventQueue();

      expect(Variant.standard.initialPosition.isLegal(await findMove()), isTrue);
      expect(engine.startCount, 2);
      expect(engine.spec, const YaneuraOuSpec());
    });

    test('asks for the same options as the evaluator, which shares its engine', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();
      final budget = container.read(engineBudgetProvider);

      await readOpponent(container).findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      // A `Threads` the two roles disagree about tears the thread pool down and rebuilds it —
      // clearing the transposition table with it — on every hand-off.
      expect(engine.options['Threads'] ?? '1', budget.offlineThreads.toString());
      // The table is the engine's own, settled when it was created.
      expect(engine.options['USI_Hash'], budget.engineHash.toString());
    });

    test('an illegal answer is asked again, with the legal moves to choose from', () async {
      final engine = AnsweringEngine(['5i5a', '3c3d']);
      fakeEngine = engine;
      final container = await makeContainer();

      final position = positionAfter(const ['7g7f']);
      final move = await readOpponent(container).findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst(['7g7f']),
        position: position,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(move.usi, '3c3d');
      expect(
        engine.commands.where((command) => command.startsWith('position')).last,
        'position sfen ${position.sfen}',
      );
      final go = engine.commands.where((command) => command.startsWith('go')).last;
      expect(go, startsWith('go movetime 150 depth 5 searchmoves '));
      expect(
        go.split(' searchmoves ').last.split(' ').toSet(),
        position.legalMoves.map((move) => move.usi).toSet(),
      );
    });

    test('takes a king of dobutsu left in check without asking the engine', () async {
      final engine = AnsweringEngine([]);
      fakeEngine = engine;
      final container = await makeContainer();

      const moves = ['2c2b', '3a3b'];
      final position = moves.fold(
        Variant.dobutsu.initialPosition,
        (position, move) => position.playUnchecked(MoveOrDrop.parse(move)!),
      );
      final move = await readOpponent(container).findMove(
        initialPosition: Variant.dobutsu.initialPosition,
        moves: const IListConst(moves),
        position: position,
        variant: Variant.dobutsu,
        game: kTestGame,
      );

      expect(move.usi, startsWith('2b2a'));
      expect(engine.commands.where((command) => command.startsWith('go')), isEmpty);
    });

    test('an engine that resigns a game that is not over is asked again', () async {
      fakeEngine = AnsweringEngine(['resign', '7g7f']);
      final container = await makeContainer();

      final move = await readOpponent(container).findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(move.usi, '7g7f');
    });

    test('an engine that insists on an illegal move fails the search', () async {
      fakeEngine = AnsweringEngine(['P*5e', 'P*5e']);
      final container = await makeContainer();

      await expectLater(
        readOpponent(container).findMove(
          initialPosition: Variant.standard.initialPosition,
          moves: const IListConst([]),
          position: Variant.standard.initialPosition,
          variant: Variant.standard,
          game: kTestGame,
        ),
        throwsA(isA<MoveNotFound>().having((e) => e.answer, 'answer', 'P*5e')),
      );
    });

    test('an engine that dies is replaced by another one to answer', () async {
      var writes = 0;
      final engine = FatalWriteEngine(
        // Only the first engine chokes.
        fails: (command) => command.startsWith('go') && writes++ == 0,
      );
      fakeEngine = engine;
      final container = await makeContainer();

      final move = await readOpponent(container).findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(move.usi, '7g7f');
      expect(engine.startCount, 2);
    });

    test('tells the engine when a game starts', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();
      final opponent = readOpponent(container);

      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );
      expect(engine.commands, contains('usinewgame'));

      engine.commands.clear();
      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst(['7g7f', '3c3d']),
        position: positionAfter(const ['7g7f', '3c3d']),
        variant: Variant.standard,
        game: kTestGame,
      );
      expect(
        engine.commands,
        isNot(contains('usinewgame')),
        reason: 'a move that is not the first belongs to the game already in progress',
      );
    });

    test('a game the engine has not searched is announced, whatever it is doing', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();
      final opponent = readOpponent(container);

      // The player moved first, so the opponent's first move of the game is not the game's first.
      // The engine it plays on is shared, and may have been searching something else a moment ago.
      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst(['7g7f']),
        position: positionAfter(const ['7g7f']),
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(engine.commands, contains('usinewgame'));
    });

    test('another game at the same level tells the engine, mid-game or not', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();
      final opponent = readOpponent(container);

      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      engine.commands.clear();
      // Another game at the same level is the same opponent on the same engine, and the player
      // has the first move of it — so nothing but its identity says it is not the game before.
      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst(['2g2f']),
        position: positionAfter(const ['2g2f']),
        variant: Variant.standard,
        game: 'another-game',
      );

      expect(engine.commands, contains('usinewgame'));
    });

    test('a takeback to the starting position is not a new game', () async {
      final engine = FakeEngine();
      fakeEngine = engine;
      final container = await makeContainer();
      final opponent = readOpponent(container);

      // The opponent plays sente: it moves at the starting position, and a takeback puts
      // it right back there.
      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );
      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst(['7g7f', '3c3d']),
        position: positionAfter(const ['7g7f', '3c3d']),
        variant: Variant.standard,
        game: kTestGame,
      );

      engine.commands.clear();
      await opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      expect(
        engine.commands,
        isNot(contains('usinewgame')),
        reason: 'the table the game has built up is worth keeping',
      );
    });

    test('a superseded search is cancelled rather than left waiting', () async {
      fakeEngine = ThrottleTestEngine();
      final container = await makeContainer();
      final opponent = readOpponent(container);

      final first = opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst([]),
        position: Variant.standard.initialPosition,
        variant: Variant.standard,
        game: kTestGame,
      );

      // Let the first search reach the engine before replacing it.
      await pumpEventQueue();

      final second = opponent.findMove(
        initialPosition: Variant.standard.initialPosition,
        moves: const IListConst(['7g7f']),
        position: positionAfter(const ['7g7f']),
        variant: Variant.standard,
        game: kTestGame,
      );

      await expectLater(first, throwsA(isA<MoveSearchCancelled>()));

      // The engine answers the search it was told to stop, and only then starts the one that
      // replaced it.
      (fakeEngine as ThrottleTestEngine).emitBestMove();
      await pumpEventQueue();
      fakeEngine.emit('bestmove 3c3d');
      expect((await second).usi, '3c3d');
    });

    test('an engine that will not start fails the search', () async {
      fakeEngine = ThrowingStartEngine();
      final container = await makeContainer();
      final opponent = readOpponent(container);

      await expectLater(
        opponent.findMove(
          initialPosition: Variant.standard.initialPosition,
          moves: const IListConst([]),
          position: Variant.standard.initialPosition,
          variant: Variant.standard,
          game: kTestGame,
        ),
        throwsA(anything),
      );
    });

    test('a broken command stream fails the search instead of hanging', () async {
      fakeEngine = FatalWriteEngine();
      final container = await makeContainer();
      final opponent = readOpponent(container);

      // The engine will never answer a search whose commands never reached it, and findMove has no
      // timeout of its own, so its caller has to be failed explicitly.
      await expectLater(
        opponent.findMove(
          initialPosition: Variant.standard.initialPosition,
          moves: const IListConst([]),
          position: Variant.standard.initialPosition,
          variant: Variant.standard,
          game: kTestGame,
        ),
        throwsA(isA<MoveNotFound>()),
      );
    });
  });
}
