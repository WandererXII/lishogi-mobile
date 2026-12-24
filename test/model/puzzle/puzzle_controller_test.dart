import 'dart:io';
import 'dart:math' show max;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_queue_filler.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';
import '../auth/fake_auth_storage.dart';
import 'example_data.dart';

final _userId = fakeAuthUser.user.id;

void main() {
  group('PuzzleQueueFiller.changeDifficulty', () {
    test('does not start the offline queue fill while resetBatch is in flight', () async {
      // Regression test: `resetBatch` saves a batch built from a snapshot taken
      // before its own request and does not merge, so a fill running
      // concurrently would have its writes overwritten, and would then stop
      // early on its "the queue did not grow" check, leaving the offline queue
      // below the configured count.
      int nbBatchReq = 0;
      int inFlight = 0;
      int maxInFlight = 0;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/training/mobile/mix') {
          // the rating probe made on controller build asks for nb=0
          if (request.url.queryParameters['nb'] == '0') {
            return await mockResponse(_emptyBatch, 200);
          }
          nbBatchReq++;
          inFlight++;
          maxInFlight = max(maxInFlight, inFlight);
          // keep the request in flight long enough for an overlapping fill to
          // start before the response is stored
          await Future<void>.delayed(const Duration(milliseconds: 20));
          inFlight--;
          return await mockResponse(_batchOf2, 200);
        }
        return await mockResponse('', 404);
      });

      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );
      final storage = await container.read(puzzleBatchStorageProvider.future);

      final ctrlProvider = puzzleControllerProvider(_initialContext);
      // keep the autoDispose controller alive for the duration of the test
      final sub = container.listen(ctrlProvider, (_, _) {});
      addTearDown(sub.close);

      await container
          .read(puzzleQueueFillerProvider.notifier)
          .changeDifficulty(PuzzleDifficulty.harder, userId: _userId);
      await _waitForFill(container);

      expect(maxInFlight, equals(1), reason: 'the fill must not overlap the resetBatch request');
      expect(nbBatchReq, equals(2), reason: 'one reset request, then one fill request');

      // The reset batch survived the fill: the two puzzles of the new difficulty
      // are still queued, and the fill did not restore any of the pre-reset ones.
      final data = await storage.fetch(userId: _userId);
      expect(
        data?.unsolved.map((p) => p.puzzle.id).toList(),
        equals(const [PuzzleId('20yWT'), PuzzleId('7H5EV')]),
      );
    });

    test('is a no-op for the fill when the user is anonymous', () async {
      int nbBatchReq = 0;
      final mockClient = MockClient((request) {
        if (request.url.path == '/training/mobile/mix') {
          nbBatchReq++;
          return mockResponse(_batchOf2, 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeContainer(
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );

      final ctrlProvider = puzzleControllerProvider(_initialContext.copyWith(userId: null));
      final sub = container.listen(ctrlProvider, (_, _) {});
      addTearDown(sub.close);

      await container
          .read(puzzleQueueFillerProvider.notifier)
          .changeDifficulty(PuzzleDifficulty.harder, userId: null);
      await _waitForFill(container);

      expect(nbBatchReq, equals(1), reason: 'only the resetBatch request, no fill');
      expect(container.read(puzzleQueueFillerProvider), isFalse);
    });
  });

  group('A puzzle', () {
    for (final (name, move) in [('good', _goodMove), ('wrong', _badMove)]) {
      test('can be left during a $name move', () async {
        final (container, close) = await _startPuzzle();
        final result = container.read(_offlineProvider.notifier).onUserMove(move);
        close();
        await container.pump();
        expect(container.read(_offlineProvider.exists), isFalse);
        await result;
      });

      test('that follows a $name move does not get what comes after it', () async {
        final (container, _) = await _startPuzzle();
        final controller = container.read(_offlineProvider.notifier);
        final result = controller.onUserMove(move);
        controller.onLoadPuzzle(
          PuzzleContext(puzzle: puzzle, angle: PuzzleThemeKey.mix, userId: null),
        );
        final loaded = container.read(_offlineProvider);
        await result;

        final state = container.read(_offlineProvider);
        expect(state.puzzle, puzzle);
        expect(state.currentPath, loaded.currentPath);
        expect(state.sfen, puzzle.puzzle.initialSfen);
        expect(state.canGoNext, isFalse);
        expect(state.result, isNull);
        expect(state.nextContext, isNull);
      });
    }

    test('gives the hint of the move to find, until a move is played', () async {
      final (container, _) = await _startPuzzle();
      final controller = container.read(_offlineProvider.notifier);
      PuzzleState state() => container.read(_offlineProvider);

      controller.toggleHint();
      expect(state().hint, _goodMove);
      expect(state().hintShown, isTrue);
      controller.toggleHint();
      expect(state().hint, isNull);
      controller.toggleHint();

      final result = controller.onUserMove(_goodMove);
      expect(state().hint, isNull);
      // The next move of the solution is that of the opponent.
      controller.toggleHint();
      expect(state().hint, isNull);
      await result;

      controller.toggleHint();
      expect(state().hint, MoveOrDrop.parse('S*4b'));
    });

    test('gives no hint while a wrong move is on the board', () async {
      final (container, _) = await _startPuzzle();
      final controller = container.read(_offlineProvider.notifier);
      final result = controller.onUserMove(_badMove);
      controller.toggleHint();
      expect(container.read(_offlineProvider).hint, isNull);
      expect(container.read(_offlineProvider).hintShown, isFalse);
      await result;
      controller.toggleHint();
      expect(container.read(_offlineProvider).hint, _goodMove);
    });

    test('says when there is no other one', () async {
      final (container, _) = await _startPuzzle();
      final controller = container.read(_offlineProvider.notifier);
      controller.viewSolution();
      for (var i = 0; i < 100 && !container.read(_offlineProvider).isQueueEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(container.read(_offlineProvider).isQueueEmpty, isTrue);
      expect(await controller.loadNextPuzzle(), isFalse);
      expect(container.read(_offlineProvider).puzzle, puzzle2);

      final storage = await container.read(puzzleBatchStorageProvider.future);
      await storage.save(userId: null, data: batch);
      expect(await controller.loadNextPuzzle(), isTrue);
      expect(container.read(_offlineProvider).puzzle.puzzle.id, puzzle.puzzle.id);
      expect(container.read(_offlineProvider).isQueueEmpty, isFalse);
    });
  });
}

/// Loads [puzzle2] without a network and waits for its first move, played by the opponent.
///
/// It is kept loaded until the returned function is called.
Future<(ProviderContainer, void Function())> _startPuzzle() async {
  final container = await lichessClientContainer(
    MockClient((_) async => throw const SocketException('No network')),
  );
  final sub = container.listen(_offlineProvider, (_, _) {});
  addTearDown(sub.close);
  expect(container.read(_offlineProvider).mode, PuzzleMode.load);
  await Future<void>.delayed(const Duration(milliseconds: 1050));
  expect(container.read(_offlineProvider).mode, PuzzleMode.play);
  return (container, sub.close);
}

final _offlineProvider = puzzleControllerProvider(
  PuzzleContext(puzzle: puzzle2, angle: PuzzleThemeKey.mix, userId: null),
);

final _goodMove = MoveOrDrop.parse('7c5c')!;
final _badMove = MoveOrDrop.parse('7c7d')!;

/// Waits for the fire-and-forget queue fill kicked off by the controller.
Future<void> _waitForFill(ProviderContainer container) async {
  for (int i = 0; i < 200 && container.read(puzzleQueueFillerProvider); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(container.read(puzzleQueueFillerProvider), isFalse, reason: 'the fill should be done');
}

final _initialContext = PuzzleContext(
  puzzle: makePuzzle(const PuzzleId('pId3')),
  angle: PuzzleThemeKey.mix,
  userId: _userId,
);

const _emptyBatch = '{"puzzles":[]}';

final _batchOf2 = makePuzzleBatchJson([
  makePuzzle(const PuzzleId('20yWT')),
  makePuzzle(const PuzzleId('7H5EV')),
]);
