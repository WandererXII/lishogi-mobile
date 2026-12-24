import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_factory.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';

import 'fake_engine.dart';

/// A minimal search, for checking which engine answers it.
SearchRequest makeRequest() => SearchRequest(
  initialPosition: Variant.standard.initialPosition,
  moves: const IListConst([]),
  variant: Variant.standard,
  limit: const SearchLimit.movetime(Duration(seconds: 1)),
  game: 'test',
);

/// A factory that starts [engine] instead of a real one.
EngineFactory factoryFor(FakeEngine engine) => EngineFactory(connect: engine.connect);

void main() {
  group('EngineFactory', () {
    test('starts an engine that answers its handshake', () async {
      final engine = FakeEngine();
      final factory = factoryFor(engine);

      final started = await factory.create(const StockfishSpec.fairy());
      addTearDown(started.dispose);
      await pumpEventQueue();

      expect(started.spec, const StockfishSpec.fairy());
      expect(started.name.value, 'Fairy-Stockfish 14');
    });

    test('a create waits for the engine it replaces to finish exiting', () async {
      final engine = FakeEngine(quitDelay: const Duration(milliseconds: 50));
      final factory = factoryFor(engine);

      final first = await factory.create(const StockfishSpec.fairy());

      // Let go of it without waiting: this is what a provider being disposed looks like.
      unawaited(first.dispose());

      final second = await factory.create(const StockfishSpec.fairy());
      addTearDown(second.dispose);

      // The native library only frees the slot once the engine has actually exited, so the second
      // create must not have started before the first quit finished.
      expect(engine.quitCount, 1);
      expect(engine.startCount, 2);
      expect(engine.maxConcurrentOps, 1);
      expect(first.isDisposed, isTrue);
    });

    test('two live engines on one slot are a programming error, not a restart', () async {
      final factory = factoryFor(FakeEngine());

      final live = await factory.create(const StockfishSpec.fairy());
      addTearDown(live.dispose);

      await expectLater(
        factory.create(const StockfishSpec.fairy()),
        throwsA(
          isA<EngineCreationException>().having(
            (e) => e.failure.error,
            'error',
            isA<AssertionError>(),
          ),
        ),
      );
    });

    test('an engine the plugin refuses to start is reported as a start failure', () async {
      final factory = factoryFor(ThrowingStartEngine());

      await expectLater(
        factory.create(const StockfishSpec.fairy()),
        throwsA(
          isA<EngineCreationException>().having(
            (e) => e.failure.kind,
            'kind',
            EngineFailureKind.start,
          ),
        ),
      );
    });

    test('an engine that reports a failure instead of readiness is a start failure', () async {
      final factory = factoryFor(ErrorEngine());

      await expectLater(
        factory.create(const StockfishSpec.fairy()),
        throwsA(
          isA<EngineCreationException>().having(
            (e) => e.failure.kind,
            'kind',
            EngineFailureKind.start,
          ),
        ),
      );
    });

    test('a create that never returns is reported as stuck', () {
      final factory = factoryFor(StuckEngine());

      fakeAsync((async) {
        Object? error;
        factory
            .create(const StockfishSpec.fairy())
            .then<void>((_) {}, onError: (Object e) => error = e);

        async.elapse(kEngineCreateTimeout - const Duration(seconds: 1));
        expect(error, isNull, reason: 'the engine is still starting, and may yet succeed');

        async.elapse(const Duration(seconds: 2));

        expect(error, isA<EngineCreationException>());
        expect((error! as EngineCreationException).failure.kind, EngineFailureKind.stuck);
        expect((error! as EngineCreationException).failure.isUnrecoverable, isTrue);
      });
    });

    test('an engine that arrives after its create gave up is disposed', () {
      // The engine starts, but not before the create waiting for it has timed out.
      final engine = FakeEngine(startDelay: kEngineCreateTimeout + const Duration(seconds: 5));
      final factory = factoryFor(engine);

      fakeAsync((async) {
        Object? error;
        factory
            .create(const StockfishSpec.fairy())
            .then<void>((_) {}, onError: (Object e) => error = e);

        async.elapse(kEngineCreateTimeout + const Duration(seconds: 1));
        expect(error, isA<EngineCreationException>());

        // A future cannot be cancelled, so the create runs on and the engine still arrives. It
        // has no owner and nobody will ever quit it, so it must be quit here: a native slot an
        // abandoned engine holds is not free again until the app restarts.
        async.elapse(const Duration(seconds: 10));

        expect(engine.startCount, 1);
        expect(engine.quitCount, 1);
        expect(engine.isRunning, isFalse);
      });
    });

    test('a second create on one slot never runs beside the first', () async {
      final engine = FakeEngine(startDelay: const Duration(milliseconds: 50));
      final factory = factoryFor(engine);

      final firstRequest = factory.create(const StockfishSpec.fairy());

      // Listened to straight away: this one is expected to fail, and an error nobody is waiting
      // for yet would surface as an unhandled async error instead.
      Object? secondError;
      final secondRequest = factory
          .create(const StockfishSpec.fairy())
          .then<Engine?>(
            (engine) => engine,
            onError: (Object e) {
              secondError = e;
              return null;
            },
          );

      final first = await firstRequest;
      addTearDown(first.dispose);

      expect(await secondRequest, isNull, reason: 'one slot cannot host two engines');
      expect(secondError, isA<EngineCreationException>());

      // The native library hosts one engine per slot, so it must never be asked to start a second
      // one while the first is still starting.
      expect(engine.startCount, 1);
      expect(engine.maxConcurrentOps, 1);
    });

    test('an engine that replaces another one has its own output', () async {
      // An engine that answers nothing by itself, so that every line below is put on a session on
      // purpose.
      final engine = ThrottleTestEngine();
      final factory = factoryFor(engine);

      final first = await factory.create(const StockfishSpec.fairy());
      final firstSearch = first.search(makeRequest());
      await first.dispose();
      expect(await firstSearch.bestMove, isNull);

      final second = await factory.create(const StockfishSpec.fairy());
      addTearDown(second.dispose);
      final secondSearch = second.search(makeRequest());
      await pumpEventQueue();
      engine.sessions.single.emit('bestmove 2g2f');

      expect(await secondSearch.bestMove, '2g2f');
    });
  });
}
