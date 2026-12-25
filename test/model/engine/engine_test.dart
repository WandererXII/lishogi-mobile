import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';

import 'fake_transport.dart';

SearchRequest makeRequest({
  Variant variant = Variant.standard,
  IList<UsiMove> moves = const IListConst([]),
  IMap<String, String> options = const IMapConst({}),
  Duration searchTime = const Duration(seconds: 1),
  String? sfenOverride,
  int multiPv = 1,
  int threads = 1,
  Object game = 'test-game',
  IList<UsiMove>? searchMoves,
}) => SearchRequest(
  initialPosition: variant.initialPosition,
  moves: moves,
  variant: variant,
  limit: SearchLimit.movetime(searchTime),
  sfenOverride: sfenOverride,
  searchMoves: searchMoves,
  multiPv: multiPv,
  threads: threads,
  options: options,
  game: game,
);

/// Runs [engine] up to the point where it has issued the commands for [request].
Future<Search> startSearch(Engine engine, FakeTransport transport, SearchRequest request) async {
  final search = engine.search(request);
  await pumpEventQueue();
  transport.emit('readyok');
  await pumpEventQueue();
  return search;
}

void main() {
  group('Engine', () {
    test('picks up the name and the option defaults from the handshake it missed', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      await pumpEventQueue();

      expect(engine.name.value, 'Fairy-Stockfish 14');
      addTearDown(engine.dispose);
    });

    test('is asked to speak USI, once, as soon as it is there', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest());
      expect(transport.usiHandshakeCount, 1);
      // The options it declared before go by the names of another protocol.
      expect(transport.commands.join(' '), isNot(contains('UCI_')));
      expect(transport.commands.join(' '), isNot(contains('name Skill Level')));
    });

    test('a search is announced with a ready handshake and issued on readyok', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      engine.search(makeRequest());
      await pumpEventQueue();

      // A fresh engine has never been told what it is playing, and `usinewgame` goes in front of
      // the handshake: clearing the hash takes the engine a moment, and `readyok` is how it says
      // it is done.
      expect(transport.takeCommands(), ['usinewgame', 'isready']);
      expect(engine.isSearching.value, isFalse);

      transport.emit('readyok');
      await pumpEventQueue();

      expect(transport.commands, [
        'setoption name USI_Variant value shogi',
        'position sfen ${Variant.standard.initialPosition.sfen}',
        'go movetime 1000',
      ]);
      expect(engine.isSearching.value, isTrue);
    });

    test('speaks the format of the engine in the variants where it is another one', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final search = await startSearch(
        engine,
        transport,
        makeRequest(
          variant: Variant.dobutsu,
          moves: const IListConst(['2c2b', '1a2b']),
          searchMoves: const IListConst(['P*2c', '3d3c']),
        ),
      );
      expect(transport.commands.sublist(transport.commands.length - 3), [
        'setoption name USI_Variant value dobutsu',
        'position sfen gle/1c1/1C1/ELG b - 1 moves 2c2b 1a2b',
        'go movetime 1000 searchmoves C*2c 3d3c',
      ]);

      final infos = <UsiInfo>[];
      search.infos.listen(infos.add);
      transport.emit('info depth 8 nodes 10 time 1 score cp 5 pv C*2c 2b2c');
      transport.emit('bestmove C*2c');
      expect(await search.bestMove, 'P*2c');
      expect(infos.single.pv, ['P*2c', '2b2c']);
    });

    test('converts the position of the threat', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(
        engine,
        transport,
        makeRequest(variant: Variant.kyotoshogi, sfenOverride: 'pgkst/5/5/5/TSKGP w - 1'),
      );
      expect(transport.commands, contains('position sfen p+nks+l/5/5/5/+LSK+NP w - 1'));
    });

    test('defines checkshogi once, before it is chosen', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest(variant: Variant.checkshogi));
      final definition = transport.commands.indexOf('load <<EOF');
      expect(transport.commands.sublist(definition, definition + 5), [
        'load <<EOF',
        '[checkshogi:shogi]',
        'checkCounting = true',
        'EOF',
        'setoption name USI_Variant value checkshogi',
      ]);

      transport.emit('bestmove 7g7f');
      await pumpEventQueue();
      await startSearch(engine, transport, makeRequest());
      transport.emit('bestmove 7g7f');
      await pumpEventQueue();
      transport.takeCommands();
      await startSearch(engine, transport, makeRequest(variant: Variant.checkshogi));
      expect(transport.commands, contains('setoption name USI_Variant value checkshogi'));
      expect(transport.commands, isNot(contains('load <<EOF')));
    });

    test('refuses the positions of a variant that the engine cannot take', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();
      transport.takeCommands();

      for (final request in [
        makeRequest(variant: Variant.chushogi),
        makeRequest(variant: Variant.annanshogi),
        // Gote leaves the king in check.
        makeRequest(variant: Variant.dobutsu, moves: const IListConst(['2c2b', '3a3b'])),
      ]) {
        expect(await engine.search(request).bestMove, isNull);
      }
      expect(transport.commands, isEmpty);
    });

    test('options already at their declared value are not sent again', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest());
      transport.takeCommands();

      transport.emit('bestmove 7g7f');
      await pumpEventQueue();
      await startSearch(engine, transport, makeRequest());

      // Threads, USI_Hash and USI_MultiPV are all at their defaults, and USI_Variant has not changed
      // since the first search, so only the position and the search itself are sent.
      expect(transport.takeCommands(), [
        'isready',
        'position sfen ${Variant.standard.initialPosition.sfen}',
        'go movetime 1000',
      ]);
    });

    test('a search for another game is announced as one, and only its first is', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest());
      transport.emit('bestmove 7g7f');
      await pumpEventQueue();
      transport.takeCommands();

      // The engine is not fresh any more: what says that the table it has built up is for another
      // game is that this search names a different one.
      await startSearch(engine, transport, makeRequest(game: 'another-game'));
      expect(transport.takeCommands(), containsAllInOrder(<String>['usinewgame', 'isready']));

      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      // Still that game: the table it is filling is the one this search wants.
      await startSearch(engine, transport, makeRequest(game: 'another-game'));
      expect(transport.takeCommands(), isNot(contains('usinewgame')));
    });

    test('an option a search does not name is put back to its declared default', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(
        engine,
        transport,
        makeRequest(options: const IMapConst({'Skill_Level': '3'})),
      );
      expect(transport.takeCommands(), contains('setoption name Skill_Level value 3'));

      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      // The next search says nothing about Skill_Level, so it must not inherit a deliberately
      // weakened engine.
      await startSearch(engine, transport, makeRequest());
      expect(transport.takeCommands(), contains('setoption name Skill_Level value 20'));
    });

    test('an option is reset even when the engine declared no defaults', () async {
      // A handshake with no `option` lines is what the plugin's own fakes produce, and what an
      // engine that answers `usiok` without listing its options would look like.
      final transport = FakeTransport(optionDeclarations: const []);
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(
        engine,
        transport,
        makeRequest(options: const IMapConst({'Skill_Level': '-8'})),
      );
      expect(transport.takeCommands(), contains('setoption name Skill_Level value -8'));

      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest());
      expect(transport.takeCommands(), contains('setoption name Skill_Level value 20'));
    });

    test('the engine is given the variant with the first search, and only then', () async {
      final transport = FakeTransport(
        optionDeclarations: const [
          'option name USI_Variant type combo default shogi var chess var shogi',
        ],
      );
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest(variant: Variant.standard));
      expect(
        transport.takeCommands(),
        containsAllInOrder(<String>[
          'usinewgame',
          'isready',
          'setoption name USI_Variant value shogi',
          'position sfen ${Variant.standard.initialPosition.sfen}',
        ]),
      );
      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest(variant: Variant.standard));
      expect(transport.takeCommands().join(' '), isNot(contains('USI_Variant')));
      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      // The engine rebuilds its rules, and must not hold a position set up under the old ones.
      await startSearch(engine, transport, makeRequest(variant: Variant.minishogi));
      expect(
        transport.takeCommands(),
        containsAllInOrder(<String>['setoption name USI_Variant value minishogi', 'usinewgame']),
      );
    });

    test('the hash is the one the engine was created with, and is never re-sent', () async {
      // The table belongs to the engine, not to the search: `setoption name USI_Hash` frees it and
      // allocates and zeroes a new one on the thread running the USI loop, which is where an engine
      // stops being able to read `quit`. The opponent and the evaluator of an offline game can be
      // literally the same engine, so a per-search size would rebuild it on every hand-off.
      final transport = FakeTransport();
      final engine = Engine(transport, hashSizeInMb: 96);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest());
      expect(transport.takeCommands(), contains('setoption name USI_Hash value 96'));
      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      // Every later search runs on the table already allocated, whoever asked for it.
      await startSearch(engine, transport, makeRequest(multiPv: 3));
      expect(transport.takeCommands().join(' '), isNot(contains('USI_Hash')));
    });

    test('threads are set before the hash', () async {
      // `setoption name Threads` reallocates and zeroes the table at whatever `USI_Hash` currently is
      // (`Engine::resize_threads` -> `set_tt_size(options["USI_Hash"])`). This way round costs one
      // zeroing of the 16MB default plus one of the real size; reversed, it costs two of the real
      // size on every engine that starts.
      final transport = FakeTransport();
      final engine = Engine(transport, hashSizeInMb: 96);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest(threads: 2));

      final commands = transport.takeCommands();
      final threads = commands.indexWhere((c) => c.startsWith('setoption name Threads'));
      final hash = commands.indexWhere((c) => c.startsWith('setoption name USI_Hash'));
      expect(threads, greaterThanOrEqualTo(0));
      expect(hash, greaterThan(threads));
    });

    test("an option the engine did not declare is not sent on the engine's behalf", () async {
      final transport = FakeTransport(
        optionDeclarations: const [
          'option name USI_Variant type combo default shogi var chess var shogi',
        ],
      );
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(engine, transport, makeRequest());

      final commands = transport.takeCommands().join(' ');
      expect(commands, isNot(contains('USI_Hash')));
      // The ones it did declare still go out.
      expect(commands, contains('setoption name USI_Variant value shogi'));
    });

    test('an option the caller named is sent even when the engine did not declare it', () async {
      // A caller that names an option meant it; only the engine's own guesses at the vocabulary are
      // dropped.
      final transport = FakeTransport(
        optionDeclarations: const [
          'option name USI_Variant type combo default shogi var chess var shogi',
        ],
      );
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(
        engine,
        transport,
        makeRequest(options: const IMapConst({'Skill_Level': '3'})),
      );
      expect(transport.takeCommands(), contains('setoption name Skill_Level value 3'));

      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      // And it is still put back afterwards, from the fallback defaults, since the engine never
      // declared one to put it back to.
      await startSearch(engine, transport, makeRequest());
      expect(transport.takeCommands(), contains('setoption name Skill_Level value 20'));
    });

    test('a search of a doctored SFEN is sent without the moves that led to it', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      const sfen = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 2';
      await startSearch(
        engine,
        transport,
        makeRequest(moves: const IListConst(['7g7f']), sfenOverride: sfen),
      );

      expect(transport.takeCommands(), contains('position sfen $sfen'));
    });

    test('info lines are parsed and delivered to the running search', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final search = await startSearch(engine, transport, makeRequest());
      final infos = <UsiInfo>[];
      search.infos.listen(infos.add);

      transport.emit(
        'info depth 18 seldepth 24 multipv 1 score cp 31 nodes 12345 nps 359000 time 240 '
        'pv 7g7f 3c3d 2g2f',
      );
      transport.emit('info depth 19 multipv 1 score mate -3 nodes 22345 time 300 pv 7g7f');
      await pumpEventQueue();

      expect(infos, hasLength(2));
      expect(infos.first.depth, 18);
      expect(infos.first.nodes, 12345);
      expect(infos.first.cp, 31);
      expect(infos.first.mate, isNull);
      expect(infos.first.elapsed, const Duration(milliseconds: 240));
      expect(infos.first.pv, const IListConst(['7g7f', '3c3d', '2g2f']));
      expect(infos.last.mate, -3);
      expect(infos.last.cp, isNull);
    });

    test('bounds are reported rather than swallowed', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final search = await startSearch(engine, transport, makeRequest());
      final infos = <UsiInfo>[];
      search.infos.listen(infos.add);

      transport.emit('info depth 9 multipv 1 score cp 20 lowerbound nodes 1 time 1 pv 7g7f');
      await pumpEventQueue();

      expect(infos.single.isLowerBound, isTrue);
      expect(infos.single.isUpperBound, isFalse);
    });

    test('a search completes with the engine bestmove', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final search = await startSearch(engine, transport, makeRequest());
      transport.emit('bestmove 3i4h ponder 7a6b');
      await pumpEventQueue();

      expect(await search.bestMove, '3i4h');
      expect(engine.isSearching.value, isFalse);
    });

    test('a dropped piece and a promotion are moves like the others', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final search = await startSearch(engine, transport, makeRequest());
      final infos = <UsiInfo>[];
      search.infos.listen(infos.add);
      transport.emit('info depth 9 multipv 1 score cp 20 nodes 1 time 1 pv 8h2b+ 3a2b B*4e');
      transport.emit('bestmove B*4e');
      await pumpEventQueue();

      expect(infos.single.pv, const IListConst(['8h2b+', '3a2b', 'B*4e']));
      expect(await search.bestMove, 'B*4e');
    });

    test('an engine that resigns or claims the win has no best move', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      for (final answer in ['resign', 'win']) {
        final search = await startSearch(engine, transport, makeRequest());
        transport.emit('bestmove $answer');
        await pumpEventQueue();
        expect(await search.bestMove, isNull, reason: answer);
      }
    });

    test('a search can be limited in time and depth, and to some moves', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(
        engine,
        transport,
        SearchRequest(
          initialPosition: Variant.standard.initialPosition,
          moves: const IListConst([]),
          variant: Variant.standard,
          limit: const SearchLimit.movetime(Duration(milliseconds: 300), depth: 5),
          searchMoves: const IListConst(['7g7f', '2g2f']),
          game: 'game',
        ),
      );

      expect(transport.commands, contains('go movetime 300 depth 5 searchmoves 7g7f 2g2f'));
    });

    test('a position the engine cannot take never reaches it', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();
      transport.takeCommands();

      final search = engine.search(
        SearchRequest(
          initialPosition: positionFromSfen('4k4/9/9/9/9/9/9/9/4K4 b 9R 1'),
          moves: const IListConst([]),
          variant: Variant.standard,
          limit: const SearchLimit.infinite(),
          game: 'game',
        ),
      );

      expect(await search.bestMove, isNull);
      expect(transport.commands, isEmpty);
    });

    test('a new search stops the running one and starts once it has answered', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final first = await startSearch(engine, transport, makeRequest());
      transport.takeCommands();

      final second = engine.search(makeRequest(moves: const IListConst(['7g7f'])));
      await pumpEventQueue();

      expect(transport.takeCommands(), ['stop', 'isready']);

      // The engine has not answered yet, so the new search has not started either.
      transport.emit('readyok');
      await pumpEventQueue();
      expect(transport.commands, isEmpty);

      transport.emit('bestmove 7g7f');
      await pumpEventQueue();

      expect(await first.bestMove, '7g7f');
      expect(transport.takeCommands(), [
        'position sfen ${Variant.standard.initialPosition.sfen} moves 7g7f',
        'go movetime 1000',
      ]);
      expect(engine.isSearching.value, isTrue);
      expect(second, isNotNull);
    });

    test('a search superseded before it started is answered with nothing', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final superseded = engine.search(makeRequest());
      engine.search(makeRequest(moves: const IListConst(['2g2f'])));
      await pumpEventQueue();

      expect(await superseded.bestMove, isNull);
    });

    test('an engine that dies releases the searches waiting on it', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      final search = await startSearch(engine, transport, makeRequest());

      transport.die(
        const EngineFailure(kind: EngineFailureKind.runtime, message: 'boom', engine: 'variant'),
      );
      await pumpEventQueue();

      expect(await search.bestMove, isNull);
      expect(engine.isSearching.value, isFalse);
      final failure = await engine.death;
      expect(failure?.kind, EngineFailureKind.runtime);
      // The engine knows what it was searching, which the transport underneath it does not.
      expect(failure?.variant, Variant.standard);
    });

    test('a search asked for on a dead engine is refused rather than left pending', () async {
      final transport = FakeTransport();
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      transport.die();
      await pumpEventQueue();

      final search = engine.search(makeRequest());
      expect(await search.bestMove, isNull);
    });
  });

  group('YaneuraOu', () {
    final position = 'position sfen ${Variant.standard.initialPosition.sfen}';
    late FakeTransport transport;
    late Engine engine;

    setUp(() async {
      transport = FakeTransport(
        spec: const YaneuraOuSpec(),
        optionDeclarations: kFakeYaneuraOuOptionDeclarations,
        startOptions: const IMapConst({'EvalDir': '/eval', 'Threads': '1', 'USI_Hash': '16'}),
      );
      engine = Engine(transport, hashSizeInMb: 64);
      addTearDown(engine.dispose);
      await pumpEventQueue();
    });

    test('has its table set before `isready`, and keeps its start options', () async {
      engine.search(makeRequest(multiPv: 2));
      expect(transport.takeCommands(), [
        'setoption name USI_Hash value 64',
        'setoption name MultiPV value 2',
        'usinewgame',
        'isready',
      ]);

      transport.emit('readyok');
      await pumpEventQueue();
      expect(transport.takeCommands(), [position, 'go movetime 1000']);
    });

    test('keeps its table from one search of a game to the next', () async {
      await startSearch(engine, transport, makeRequest());
      transport.emit('bestmove 7g7f ponder 3c3d');
      await pumpEventQueue();
      transport.takeCommands();

      engine.search(makeRequest(moves: const IListConst(['7g7f'])));
      expect(transport.takeCommands(), ['$position moves 7g7f', 'go movetime 1000']);
    });

    test('reloads for another game, once the running search has answered', () async {
      final first = await startSearch(engine, transport, makeRequest());
      transport.takeCommands();

      engine.search(makeRequest(game: 'other-game'));
      expect(transport.takeCommands(), ['stop']);

      transport.emit('bestmove 7g7f');
      expect(await first.bestMove, '7g7f');
      await pumpEventQueue();
      expect(transport.takeCommands(), ['usinewgame', 'isready']);

      transport.emit('readyok');
      await pumpEventQueue();
      expect(transport.takeCommands(), [position, 'go movetime 1000']);
    });

    test('a search stopped while the engine reloads never starts', () async {
      final stopped = engine.search(makeRequest());
      stopped.stop();
      expect(await stopped.bestMove, isNull);
      final last = engine.search(makeRequest(moves: const IListConst(['7g7f'])));
      transport.takeCommands();

      transport.emit('readyok');
      await pumpEventQueue();
      expect(transport.takeCommands(), ['$position moves 7g7f', 'go movetime 1000']);
      transport.emit('bestmove 3c3d');
      expect(await last.bestMove, '3c3d');
    });

    test('has the words that end a line dropped', () async {
      final search = await startSearch(engine, transport, makeRequest());
      final infos = <UsiInfo>[];
      search.infos.listen(infos.add);
      transport.emit('info depth 8 score cp 10 nodes 5 time 1 pv 7g7f 3c3d rep_draw');
      await pumpEventQueue();
      expect(infos.single.pv, ['7g7f', '3c3d']);
    });
  });

  // The `option` declarations of the `usi` handshake are what option hygiene puts an option back
  // to, so the parser has to read what real engines actually print. The lines below are copied
  // from Fairy-Stockfish handshakes, or cover what the USI grammar allows.
  //
  // The grammar is:
  //   option name <name…> type <type> [default <value…>] [min <x>] [max <x>] [var <x>]…
  // A value can hold spaces, so it runs to the next `min`, `max` or `var` keyword, or to the end
  // of the line.
  group('Engine option declarations', () {
    test('a spin default stops before min and max', () async {
      expect(
        await declaredDefaultOf('Skill_Level', const [
          'option name Skill_Level type spin default 20 min 0 max 20',
        ]),
        '20',
      );
    });

    test('a negative spin default is read whole', () async {
      // The minus sign must not be taken for the start of another token.
      expect(
        await declaredDefaultOf('TaskWorkers', const [
          'option name TaskWorkers type spin default -1 min -1 max 128',
        ]),
        '-1',
      );
    });

    test('a combo default stops before the var list', () async {
      expect(
        await declaredDefaultOf('ScoreType', const [
          'option name ScoreType type combo default WDL_mu var centipawn var Q var W-L var WDL_mu',
        ]),
        'WDL_mu',
      );
    });

    test('a check default is read as its literal', () async {
      expect(
        await declaredDefaultOf('Syzygy50MoveRule', const [
          'option name Syzygy50MoveRule type check default true',
        ]),
        'true',
      );
    });

    test('a string default is read whole, spaces and all', () async {
      // A file name may hold spaces; Stockfish reads a `setoption` value the same way, joining
      // its tokens with single spaces, so this round-trips.
      expect(
        await declaredDefaultOf('EvalFile', const [
          'option name EvalFile type string default nn-1c0000000000.nnue',
        ]),
        'nn-1c0000000000.nnue',
      );
      expect(
        await declaredDefaultOf('Debug Log File', const [
          'option name Debug Log File type string default my engine log.txt',
        ]),
        'my engine log.txt',
      );
    });

    test('<empty> and a blank string default both mean the empty value', () async {
      // Stockfish prints `<empty>` for an empty string option, and some engines print nothing at
      // all after `default`. Fairy-Stockfish goes the other way and takes `<empty>` as a value meaning
      // none, so the empty string we send back is the same thing to it.
      expect(
        await declaredDefaultOf('SyzygyPath', const [
          'option name SyzygyPath type string default <empty>',
        ]),
        '',
      );
      expect(
        await declaredDefaultOf('LogFile', const ['option name LogFile type string default ']),
        '',
      );
      expect(
        await declaredDefaultOf('BackendOptions', const [
          'option name BackendOptions type string default',
        ]),
        '',
      );
    });

    test('a default declared after min and max is still found', () async {
      // The spec fixes no order for the keywords after `type`, only that each value runs to the
      // next one.
      expect(
        await declaredDefaultOf('Weird', const [
          'option name Weird type spin min 1 max 10 default 5',
        ]),
        '5',
      );
    });

    test('a name is taken up to the type keyword, however many words it holds', () async {
      expect(
        await declaredDefaultOf('Use NNUE', const ['option name Use NNUE type check default true']),
        'true',
      );
    });

    test('padding between the tokens is not part of the name or the value', () async {
      expect(
        await declaredDefaultOf('Skill_Level', const [
          '  option   name  Skill   Level  type spin  default  20  min 0 max 20',
        ]),
        '20',
      );
    });

    test('the last declaration of an option wins', () async {
      expect(
        await declaredDefaultOf('Skill_Level', const [
          'option name Skill_Level type spin default 20 min 0 max 20',
          'option name Skill_Level type spin default 12 min 0 max 20',
        ]),
        '12',
      );
    });

    test('a button is not an option to be put back', () async {
      // `Clear_Hash` is a button: setting it is what presses it, and pressing it wipes the
      // transposition table. It has no default, and must never be reset like a value option.
      final transport = FakeTransport(
        optionDeclarations: const [
          'option name Clear_Hash type button',
          'option name Skill_Level type spin default 20 min 0 max 20',
        ],
      );
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(
        engine,
        transport,
        makeRequest(options: const IMapConst({'Clear_Hash': 'now', 'Skill_Level': '3'})),
      );
      transport.emit('bestmove 7g7f');
      await pumpEventQueue();
      transport.takeCommands();

      // The search that follows names neither, but only the value option is put back.
      await startSearch(engine, transport, makeRequest());
      final commands = transport.takeCommands();
      expect(commands, contains('setoption name Skill_Level value 20'));
      expect(commands.join(' '), isNot(contains('Clear_Hash')));
    });

    test('a declaration that is not one is ignored, and does not stop the others', () async {
      final transport = FakeTransport(
        optionDeclarations: const [
          'option',
          'option name',
          'option name type spin default 1',
          'option Skill_Level type spin default 20',
          'option name Skill_Level type spin default 20 min 0 max 20',
        ],
      );
      final engine = Engine(transport);
      addTearDown(engine.dispose);
      await pumpEventQueue();

      await startSearch(
        engine,
        transport,
        makeRequest(options: const IMapConst({'Skill_Level': '3'})),
      );
      transport.emit('bestmove 7g7f');
      await pumpEventQueue();
      transport.takeCommands();

      await startSearch(engine, transport, makeRequest());
      expect(transport.takeCommands(), contains('setoption name Skill_Level value 20'));
    });
  });
}

/// The value an engine that declared [declarations] puts [name] back to, once a search has moved
/// it off its default.
///
/// This is the only way the parsed declarations are observable from outside: option hygiene sends
/// an option the current search does not name back to the default the engine declared for it.
Future<String?> declaredDefaultOf(
  String name,
  List<String> declarations, {
  String set = 'something else',
}) async {
  final transport = FakeTransport(optionDeclarations: declarations);
  final engine = Engine(transport);
  await pumpEventQueue();

  await startSearch(engine, transport, makeRequest(options: IMap({name: set})));
  transport.emit('bestmove 7g7f');
  await pumpEventQueue();
  transport.takeCommands();

  await startSearch(engine, transport, makeRequest());
  final prefix = 'setoption name $name value ';
  final reset = transport.takeCommands().where((command) => command.startsWith(prefix)).lastOrNull;
  await engine.dispose();
  return reset?.substring(prefix.length);
}
