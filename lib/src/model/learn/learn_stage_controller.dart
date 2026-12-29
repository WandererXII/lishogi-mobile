import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_level_state.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_score.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

part 'learn_stage_controller.freezed.dart';

/// Delay before a scripted opponent move.
const kLearnOpponentMoveDelay = Duration(milliseconds: 1000);

/// Delay before the opponent shows why a failed move was wrong.
const kLearnFailureFollowUpDelay = Duration(milliseconds: 600);

/// Delay between a completed level and the next one.
const kLearnNextLevelDelay = Duration(milliseconds: 1450);

/// The learn stage being played, identified by the stage.
///
/// [learnProgressProvider] must be loaded before reading this provider.
final learnStageControllerProvider = NotifierProvider.autoDispose
    .family<LearnStageController, LearnStageState, LearnStage>(
      LearnStageController.new,
      name: 'LearnStageControllerProvider',
    );

/// Plays the levels of a stage in order.
class LearnStageController(final LearnStage _stage) extends Notifier<LearnStageState> {
  final List<Timer> _timers = [];

  @override
  LearnStageState build() {
    ref.onDispose(_cancelTimers);

    final progress = ref.read(learnProgressProvider).value ?? LearnProgress.empty;
    final levelIndex = progress.nextLevelIndex(_stage);
    final starting = levelIndex == 0 && progress.stageScore(_stage) == 0;

    scheduleMicrotask(() {
      if (!ref.mounted) return;
      if (starting) {
        _play(Sound.learnStageStart);
      } else {
        _startLevel();
      }
    });

    return LearnStageState(
      stage: _stage,
      levelIndex: levelIndex,
      level: LearnLevelState.initial(_stage.levels[levelIndex]),
      starting: starting,
    );
  }

  /// Dismisses the stage introduction and starts the first level.
  void hideIntro() {
    if (!state.starting) return;
    state = state.copyWith(starting: false);
    _startLevel();
  }

  /// Leaves the level about the look of the pieces, once the player likes it.
  void completePieceChoice() {
    if (!state.level.level.isPieceChoice) return;
    ref.read(learnProgressProvider.notifier).saveScore(_stage, state.levelIndex, kLearnMaxScore);
    _play(Sound.learnLevelEnd);
    next();
  }

  /// Plays a [move] of the player.
  void onUserMove(MoveOrDrop move) {
    final level = state.level;
    if (state.starting || !level.isPlayerTurn) return;

    _play(level.isStarAt(move) || level.isCapture(move) ? Sound.capture : Sound.move);
    _onLevelChanged(level.playerMove(move));
  }

  void _onLevelChanged(LearnLevelState level) {
    state = state.copyWith(level: level);
    switch (level.status) {
      case .playing:
        if (level.isScriptedReplyDue) _schedule(kLearnOpponentMoveDelay, _scriptedReply);
      case .completed:
        _onLevelCompleted(level.score!);
      case .failed:
        _play(Sound.learnFailure);
        _schedule(kLearnFailureFollowUpDelay, () {
          final replied = level.failureReply();
          if (replied == level) return;
          state = state.copyWith(level: replied);
          _play(level.isCapture(replied.lastMove!) ? Sound.capture : Sound.move);
        });
    }
  }

  /// Restarts the current level.
  void retry() => goToLevel(state.levelIndex);

  /// Goes to the level at [index], or to the stage completion if it is past the last level.
  void goToLevel(int index) {
    _cancelTimers();
    if (index >= _stage.levels.length) {
      if (!state.stageCompleted) {
        state = state.copyWith(stageCompleted: true);
        _play(Sound.learnStageEnd);
      }
      return;
    }
    state = LearnStageState(
      stage: _stage,
      levelIndex: index,
      level: LearnLevelState.initial(_stage.levels[index]),
    );
    _startLevel();
  }

  /// Goes to the next level, or to the stage completion after the last one.
  void next() => goToLevel(state.levelIndex + 1);

  void _startLevel() {
    if (state.level.isScriptedReplyDue) {
      _schedule(kLearnOpponentMoveDelay, _scriptedReply);
    }
  }

  void _scriptedReply() {
    final level = state.level;
    if (!level.isScriptedReplyDue) return;
    final replied = level.scriptedReply();
    _play(level.isCapture(replied.lastMove!) ? Sound.capture : Sound.move);
    _onLevelChanged(replied);
  }

  void _onLevelCompleted(int score) {
    ref.read(learnProgressProvider.notifier).saveScore(_stage, state.levelIndex, score);
    _schedule(const Duration(milliseconds: 250), () => _play(Sound.learnLevelEnd));
    _schedule(kLearnNextLevelDelay, next);
  }

  void _schedule(Duration delay, void Function() callback) {
    _timers.add(
      Timer(delay, () {
        if (ref.mounted) callback();
      }),
    );
  }

  void _cancelTimers() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  void _play(Sound sound) {
    final isMusic = sound == Sound.learnStageStart || sound == Sound.learnStageEnd;
    ref.read(soundServiceProvider).play(sound, volume: isMusic ? 0.4 : 1.0);
  }
}

@freezed
sealed class const LearnStageState._() with _$LearnStageState {
  const factory({
    required LearnStage stage,
    required int levelIndex,
    required LearnLevelState level,

    /// Whether the stage introduction is shown.
    @Default(false) bool starting,

    /// Whether the last level of the stage was completed.
    @Default(false) bool stageCompleted,
  }) = _LearnStageState;

  bool get isLastLevel => levelIndex == stage.levels.length - 1;
}
