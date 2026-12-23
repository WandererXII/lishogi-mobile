import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/coordinate_training/coordinate_training_controller.dart';
import 'package:lichess_mobile/src/model/coordinate_training/coordinate_training_preferences.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';
import '../auth/fake_auth_storage.dart';

/// Runs a timed session that finishes on its own and returns the score it recorded.
///
/// The controller measures elapsed time with a real [Stopwatch], so finishing a session
/// takes real time: the session below is limited to 100ms and waited out.
Future<int> _runSessionUntilFinished(
  ProviderContainer container, {
  required bool withCorrectGuess,
}) async {
  final controller = container.read(coordinateTrainingControllerProvider.notifier);
  controller.startTraining(const Duration(milliseconds: 100));

  if (withCorrectGuess) {
    controller.guessCoordinate(container.read(coordinateTrainingControllerProvider).currentCoord!);
  }

  await Future<void>.delayed(const Duration(milliseconds: 400));

  final state = container.read(coordinateTrainingControllerProvider);
  expect(state.trainingActive, isFalse, reason: 'the timed session should have finished');
  return state.lastScore!;
}

void main() {
  group('CoordinateTrainingController score persistence', () {
    test('finishing training saves the score for the played side', () async {
      final container = await makeContainer();
      // The controller is autoDispose: keep it alive for the duration of the test.
      final sub = container.listen(coordinateTrainingControllerProvider, (_, _) {});

      await container
          .read(coordinateTrainingPreferencesProvider.notifier)
          .setSideChoice(SideChoice.sente);

      final score = await _runSessionUntilFinished(container, withCorrectGuess: true);
      expect(score, 1);

      final prefs = container.read(coordinateTrainingPreferencesProvider);
      expect(prefs.scores.sente, [1]);
      expect(prefs.scores.averageSente, 1.0);
      expect(prefs.scores.gote, isEmpty);

      sub.close();
    });

    test('finishing training sends the score to the account', () async {
      final posts = <http.Request>[];
      final container = await lichessClientContainer(
        MockClient((request) {
          if (request.method == 'POST') posts.add(request);
          return mockResponse('', 200);
        }),
        authUser: fakeAuthUser,
      );
      final sub = container.listen(coordinateTrainingControllerProvider, (_, _) {});
      await container
          .read(coordinateTrainingPreferencesProvider.notifier)
          .setSideChoice(SideChoice.gote);

      await _runSessionUntilFinished(container, withCorrectGuess: true);

      expect(posts.single.url.path, '/training/coordinate/score');
      expect(posts.single.bodyFields, {'color': 'gote', 'score': '1'});
      sub.close();
    });

    test('a finished session with no correct guess records a score of 0', () async {
      final container = await makeContainer();
      final sub = container.listen(coordinateTrainingControllerProvider, (_, _) {});

      await container
          .read(coordinateTrainingPreferencesProvider.notifier)
          .setSideChoice(SideChoice.sente);

      final score = await _runSessionUntilFinished(container, withCorrectGuess: false);
      expect(score, 0);

      final prefs = container.read(coordinateTrainingPreferencesProvider);
      expect(prefs.scores.sente, [0]);
      expect(prefs.scores.averageSente, 0.0);

      sub.close();
    });

    test('a session with a random side choice credits the side that was played', () async {
      final container = await makeContainer();
      final sub = container.listen(coordinateTrainingControllerProvider, (_, _) {});

      await container
          .read(coordinateTrainingPreferencesProvider.notifier)
          .setSideChoice(SideChoice.random);

      // The played side is drawn at random, so play until both sides have come up and check
      // after every session that only the side that was played got credited.
      final sidesPlayed = <Side>{};
      int senteCount = 0;
      int goteCount = 0;

      for (int attempt = 0; attempt < 20 && sidesPlayed.length < 2; attempt++) {
        final playedSide = container.read(coordinateTrainingControllerProvider).orientation;
        final score = await _runSessionUntilFinished(container, withCorrectGuess: true);
        expect(score, 1);

        if (playedSide == Side.sente) {
          senteCount++;
        } else {
          goteCount++;
        }
        sidesPlayed.add(playedSide);

        final stored = container.read(coordinateTrainingPreferencesProvider).scores;
        expect(stored.sente, List.filled(senteCount, 1), reason: 'sente tally after $playedSide');
        expect(stored.gote, List.filled(goteCount, 1), reason: 'gote tally after $playedSide');
      }

      expect(sidesPlayed, {
        Side.sente,
        Side.gote,
      }, reason: 'a random side choice should have dealt both orientations');

      sub.close();
    });

    test('aborting training does not save a score', () async {
      final container = await makeContainer();
      final sub = container.listen(coordinateTrainingControllerProvider, (_, _) {});

      await container
          .read(coordinateTrainingPreferencesProvider.notifier)
          .setSideChoice(SideChoice.gote);

      final controller = container.read(coordinateTrainingControllerProvider.notifier);
      controller.startTraining(const Duration(seconds: 30));
      controller.guessCoordinate(
        container.read(coordinateTrainingControllerProvider).currentCoord!,
      );
      expect(container.read(coordinateTrainingControllerProvider).score, 1);

      controller.abortTraining();

      // Persistence is fire-and-forget, so let pending saves settle before asserting.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(container.read(coordinateTrainingControllerProvider).trainingActive, isFalse);
      expect(
        container.read(coordinateTrainingPreferencesProvider).scores,
        CoordinateScores.defaults,
        reason: 'an aborted session must not be recorded as a score',
      );

      sub.close();
    });
  });
}
