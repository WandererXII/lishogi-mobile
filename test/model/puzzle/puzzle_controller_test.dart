import 'dart:math' show max;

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
  group('PuzzleController.changeDifficulty', () {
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

      await container.read(ctrlProvider.notifier).changeDifficulty(PuzzleDifficulty.harder);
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

      await container.read(ctrlProvider.notifier).changeDifficulty(PuzzleDifficulty.harder);
      await _waitForFill(container);

      expect(nbBatchReq, equals(1), reason: 'only the resetBatch request, no fill');
      expect(container.read(puzzleQueueFillerProvider), isFalse);
    });
  });
}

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
