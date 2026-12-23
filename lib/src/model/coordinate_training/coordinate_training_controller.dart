import 'dart:async';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/coordinate_training/coordinate_training_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';

part 'coordinate_training_controller.freezed.dart';

final _logger = Logger('CoordinateTraining');

enum Guess() {
  correct,
  incorrect,
}

final coordinateTrainingControllerProvider =
    NotifierProvider.autoDispose<CoordinateTrainingController, CoordinateTrainingState>(
      CoordinateTrainingController.new,
      name: 'CoordinateTrainingControllerProvider',
    );

class CoordinateTrainingController() extends Notifier<CoordinateTrainingState> {
  final _random = Random(DateTime.now().millisecondsSinceEpoch);

  final _stopwatch = Stopwatch();

  Timer? _updateTimer;

  @override
  CoordinateTrainingState build() {
    ref.onDispose(() {
      _updateTimer?.cancel();
      _stopwatch.stop();
    });
    final sideChoice = ref.watch(
      coordinateTrainingPreferencesProvider.select((value) => value.sideChoice),
    );
    return CoordinateTrainingState(orientation: _getOrientation(sideChoice));
  }

  void startTraining(Duration? timeLimit) {
    final currentCoord = _randomCoord();
    state = state.copyWith(
      currentCoord: currentCoord,
      nextCoord: _randomCoord(previous: currentCoord),
      score: 0,
      timeLimit: timeLimit,
      elapsed: Duration.zero,
      lastGuess: null,
    );

    _updateTimer?.cancel();
    _stopwatch.reset();
    _stopwatch.start();
    _updateTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (state.timeLimit != null && _stopwatch.elapsed > state.timeLimit!) {
        _finishTraining();
      } else {
        state = state.copyWith(elapsed: _stopwatch.elapsed);
      }
    });
  }

  void _finishTraining() {
    if (ref.read(authControllerProvider) != null) {
      unawaited(_sendScore(side: state.orientation, score: state.score));
    }
    unawaited(
      ref
          .read(coordinateTrainingPreferencesProvider.notifier)
          .addScore(side: state.orientation, score: state.score),
    );
    final orientation = _getOrientation(ref.read(coordinateTrainingPreferencesProvider).sideChoice);
    _updateTimer?.cancel();
    _stopwatch.stop();
    state = CoordinateTrainingState(
      lastGuess: state.lastGuess,
      lastScore: state.score,
      orientation: orientation,
    );
  }

  /// Adds the score to those of the account, which the website shows.
  Future<void> _sendScore({required Side side, required int score}) async {
    try {
      await ref
          .read(lichessClientProvider)
          .postRead(
            Uri(path: '/training/coordinate/score'),
            body: {'color': side.name, 'score': '$score'},
          );
    } catch (e, st) {
      _logger.warning('Could not send the score', e, st);
    }
  }

  void abortTraining() {
    final orientation = _getOrientation(ref.read(coordinateTrainingPreferencesProvider).sideChoice);
    _updateTimer?.cancel();
    _stopwatch.stop();
    state = CoordinateTrainingState(orientation: orientation);
  }

  Side _getOrientation(SideChoice choice) => switch (choice) {
    SideChoice.sente => Side.sente,
    SideChoice.gote => Side.gote,
    SideChoice.random => _randomSide(),
  };

  /// Generate a random side
  Side _randomSide() => Side.values[Random().nextInt(Side.values.length)];

  /// Generate a random square that is not the same as the [previous] square
  Square _randomCoord({Square? previous}) {
    final dims = dimensions(Rule.shogi);
    while (true) {
      final square = Square.fromCoords(
        File(_random.nextInt(dims.files)),
        Rank(_random.nextInt(dims.ranks)),
      );
      if (square != previous) {
        return square;
      }
    }
  }

  void guessCoordinate(Square coord) {
    final correctGuess = coord == state.currentCoord;

    if (correctGuess) {
      state = state.copyWith(
        currentCoord: state.nextCoord,
        nextCoord: _randomCoord(previous: state.nextCoord),
        score: state.score + 1,
      );
    }

    state = state.copyWith(lastGuess: correctGuess ? Guess.correct : Guess.incorrect);
  }
}

@freezed
sealed class const CoordinateTrainingState._() with _$CoordinateTrainingState {
  const factory({
    @Default(null) Square? currentCoord,
    @Default(null) Square? nextCoord,
    @Default(0) int score,
    @Default(null) Duration? timeLimit,
    @Default(null) Duration? elapsed,
    @Default(null) Guess? lastGuess,
    required Side orientation,
    @Default(null) int? lastScore,
  }) = _CoordinateTrainingState;

  bool get trainingActive => elapsed != null;

  double? get timeFractionElapsed => (elapsed != null && timeLimit != null)
      ? elapsed!.inMilliseconds / timeLimit!.inMilliseconds
      : null;
}
