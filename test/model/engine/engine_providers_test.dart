import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_providers.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';

import '../../test_container.dart';
import 'fake_engine.dart';

void main() {
  group('engineProvider', () {
    test('disposes an engine whose last watcher left while it was still starting', () async {
      // Long enough that the subscription can be closed while the engine is still starting, which
      // is the whole scenario: leaving the analysis screen before the engine has answered.
      fakeEngine = FakeEngine(startDelay: const Duration(milliseconds: 50));
      final container = await makeContainer();
      addTearDown(container.dispose);

      final subscription = container.listen<AsyncValue<Engine>>(
        engineProvider(const StockfishSpec.fairy()),
        (_, _) {},
      );

      // Nobody is waiting any more, and the engine has not started yet.
      subscription.close();
      expect(fakeEngine.isRunning, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      await pumpEventQueue();

      // The engine did start — the create was already in flight and nothing cancels it — so it
      // must have been quit. An engine left running here holds its native slot for the rest of the
      // process's life, and every later engine is refused.
      expect(fakeEngine.startCount, 1);
      expect(fakeEngine.quitCount, 1);
      expect(fakeEngine.isRunning, isFalse);
    });

    test('keeps the engine alive for the dispose window, then disposes it', () async {
      fakeEngine = FakeEngine();
      final container = await makeContainer();
      addTearDown(container.dispose);

      final subscription = container.listen<AsyncValue<Engine>>(
        engineProvider(const StockfishSpec.fairy()),
        (_, _) {},
      );
      await container.read(engineProvider(const StockfishSpec.fairy()).future);
      subscription.close();

      await pumpEventQueue();
      expect(fakeEngine.isRunning, isTrue, reason: 'the dispose window has not passed yet');

      await Future<void>.delayed(kEngineDisposeDelay + const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(fakeEngine.quitCount, 1);
      expect(fakeEngine.isRunning, isFalse);
    });

    test('the dispose window is idle time, not a lifetime', () async {
      fakeEngine = FakeEngine();
      final container = await makeContainer();
      addTearDown(container.dispose);

      final subscription = container.listen<AsyncValue<Engine>>(
        engineProvider(const StockfishSpec.fairy()),
        (_, _) {},
      );
      await container.read(engineProvider(const StockfishSpec.fairy()).future);

      // Watched for longer than the window: a timer started when the engine was built would have
      // fired by now, and the engine would be quit the moment its last watcher went away.
      await Future<void>.delayed(kEngineDisposeDelay + const Duration(milliseconds: 50));
      subscription.close();
      await pumpEventQueue();
      expect(
        fakeEngine.isRunning,
        isTrue,
        reason: 'the window starts when the last watcher leaves',
      );

      await Future<void>.delayed(kEngineDisposeDelay + const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(fakeEngine.quitCount, 1);
      expect(fakeEngine.isRunning, isFalse);
    });

    test('a watcher that comes back inside the dispose window gets the same engine', () async {
      fakeEngine = FakeEngine();
      final container = await makeContainer();
      addTearDown(container.dispose);

      final subscription = container.listen<AsyncValue<Engine>>(
        engineProvider(const StockfishSpec.fairy()),
        (_, _) {},
      );
      final engine = await container.read(engineProvider(const StockfishSpec.fairy()).future);
      subscription.close();
      await pumpEventQueue();

      final other = container.listen<AsyncValue<Engine>>(
        engineProvider(const StockfishSpec.fairy()),
        (_, _) {},
      );
      addTearDown(other.close);
      expect(
        await container.read(engineProvider(const StockfishSpec.fairy()).future),
        same(engine),
      );

      // Watched again, it outlives the window of its first watcher.
      await Future<void>.delayed(kEngineDisposeDelay + const Duration(milliseconds: 50));
      expect(fakeEngine.startCount, 1);
      expect(fakeEngine.quitCount, 0);
    });
  });
}
