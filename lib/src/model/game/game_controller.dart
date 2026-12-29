import 'dart:async';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/chat/chat_mixin.dart';
import 'package:lichess_mobile/src/model/clock/shogi_clock.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_preferences.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/game_storage.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/account_service.dart';
import 'package:lichess_mobile/src/service/correspondence_service.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:logging/logging.dart';

part 'game_controller.freezed.dart';

/// A provider for [GameController].
final gameControllerProvider = AsyncNotifierProvider.autoDispose
    .family<GameController, GameState, GameFullId>(
      GameController.new,
      name: 'GameControllerProvider',
    );

/// Returns the [PlayableGame] with the preferences the server doesn't send with a round.
///
/// It never sends the zen mode, and sends no preference at all to a spectator.
PlayableGame _withAccountPrefs(PlayableGame game, AccountPrefState prefs) => game.copyWith(
  prefs:
      game.prefs?.copyWith(zenMode: prefs.zenMode) ??
      ServerGamePrefs(
        enablePremove: prefs.premove.value,
        confirmResign: prefs.confirmResign.value,
        submitMove: prefs.submitMove.isEnabledFor(
          isRealTime: game.isRealTime,
          hasDaysPerTurn: game.meta.daysPerTurn != null,
        ),
        zenMode: prefs.zenMode,
      ),
);

/// How long to wait before trying again to reload a game that could not be fetched.
const _kReloadRetryDelay = Duration(seconds: 5);

class GameController(final GameFullId gameFullId)
    extends AsyncNotifier<GameState>
    with ChatMixin<GameState> {
  final _logger = Logger('GameController');

  StreamSubscription<SocketEvent>? _socketSubscription;

  /// Tracks moves that were played on the board, sent to the server, possibly
  /// acked, but without a move response from the server yet.
  /// After a delay, it will trigger a reload. This might fix bugs where the
  /// board is in a transient, dirty state, where clocks don't tick, eventually
  /// causing the player to flag.
  /// It will also help with lila-ws restarts.
  Timer? _transientMoveTimer;

  /// The key of the pending move message in the socket client's retries, so that a move replaces
  /// the retries of the previous one and a reload can stop them.
  String get _moveRetryKey => gameFullId.gameId.value;

  /// Identifies the last reload asked for, whose data is the only one applied.
  int _reloadId = 0;

  Timer? _reloadRetryTimer;

  final _onFlagThrottler = Throttler(const Duration(milliseconds: 500));

  /// Whether the app was put in background since the previous move was sent.
  bool _wasInBackground = false;

  /// Whether the local clock measures the think time since the server clock switched sides, so that
  /// it can be sent as the move time.
  ///
  /// Like `shouldSendMoveTime` on the website, it is only set once a clock update arrives with a move
  /// event: a clock started when the game is loaded misses the time the server clock ran before,
  /// and sending its think time would have the server count that time as lag, using up the lag
  /// compensation quota. Until then a move is sent with the average lag instead.
  bool _shouldSendMoveTime = false;

  static Uri socketUri(GameFullId gameFullId) => Uri(path: '/play/$gameFullId/v6');

  SocketPool get _socketPool => ref.read(socketPoolProvider);

  ShogiClock? _clock;

  late SocketClient _socketClient;

  GameRepository get _gameRepository => ref.read(gameRepositoryProvider);

  @protected
  @override
  StringId get chatId => gameFullId.gameId;

  @protected
  @override
  String get chatReportResource => 'game/${gameFullId.gameId}';

  @protected
  @override
  bool get chatIsPublic => false;

  @protected
  @override
  Side? get chatPlayerSide => state.value?.game.youAre;

  @override
  Future<GameState> build() async {
    // [ref] is the notifier's current one: after a rebuild it belongs to the build that replaced
    // this one.
    final buildRef = ref;
    _shouldSendMoveTime = false;

    ref.onDispose(() {
      _socketSubscription?.cancel();
      _transientMoveTimer?.cancel();
      _clock?.dispose();
      _clock = null;
      _onFlagThrottler.cancel();
      _reloadRetryTimer?.cancel();
      _reloadId++;
    });

    final (data, prefs) = await (
      _gameRepository.getRound(gameFullId),
      ref.read(accountPreferencesProvider.future),
    ).wait;

    final game = _withAccountPrefs(data.game, prefs);
    final chatState = await initChat(game.chat);

    // This build was disposed or replaced while the game was loading: its result is ignored, and it
    // must not hold a socket or a clock.
    if (!buildRef.mounted) {
      return _initialState(game, chatState: chatState);
    }

    // Play a sound when this is a new game and we're playing it (not spectating)
    final isMyGame = game.youAre != null;
    final noMovePlayed = game.steps.length == 1;
    if (isMyGame && noMovePlayed && game.status == GameStatus.started) {
      ref.read(soundServiceProvider).play(Sound.notify);
    }

    if (game.clock != null) {
      _clock = ShogiClock(
        sente: game.clock!.sente,
        gote: game.clock!.gote,
        byoyomi: Duration(seconds: game.clockConfig.byoyomi),
        totalPeriods: game.clockConfig.totalPeriods,
        // The periods of a byoyomi have their own sounds.
        emergencyThreshold: game.clockConfig.hasByoyomi ? null : game.meta.clock?.emergency,
        onEmergency: onClockEmergency,
        onNewPeriod: _onNewPeriod,
        onByoyomiSecond: _onByoyomiSecond,
        onFlag: onFlag,
      );
      _removeBerserkPeriods(game);
      if (game.activeClockSide case final side?) {
        _clock!.startSide(side);
      }
    }

    if (game.finished) {
      _onFinishedGameLoad(game);
    }

    // The server sends the events that came after the version of the data just fetched.
    _socketClient = _openSocket(version: data.socketVersion);
    _socketSubscription?.cancel();
    _socketSubscription = _socketClient.stream.listen(handleSocketEvent);

    return _initialState(game, chatState: chatState);
  }

  GameState _initialState(PlayableGame game, {required ChatState? chatState}) => GameState(
    gameFullId: gameFullId,
    game: game,
    stepCursor: game.steps.length - 1,
    liveClock: _clock != null ? (sente: _clock!.sente, gote: _clock!.gote) : null,
    chatState: chatState,
    chatDisabledViaPrefs: ref.read(gamePreferencesProvider).enableChat == false,
  );

  @override
  void onForegroundLost() {
    // There is no socket until the game is loaded.
    if (!state.hasValue || !state.requireValue.game.playable) {
      return;
    }
    if (_socketClient.isDisposed) {
      assert(false, 'socket client should not be disposed here');
      return;
    }

    _wasInBackground = true;

    // Real time games need the socket to stay connected, or the server thinks the player left.
    // Correspondence games can and should close it while the app is in background: the server
    // doesn't send push notifications to a player who is still connected.
    if (!state.requireValue.game.isRealTime) {
      _socketClient.close();
    }
  }

  @override
  void onFocusRegained() {
    if (!state.hasValue) {
      return;
    }

    if (_socketClient.isDisposed) {
      assert(false, 'socket client should not be disposed here');
      return;
    }

    final currentClient = ref.read(socketPoolProvider).currentClient;
    if (currentClient.route != _socketClient.route) {
      _socketClient = _openSocket(version: _socketClient.version);
    } else if (!_socketClient.isConnected) {
      _socketClient.connect();
    }
  }

  void userMove(MoveOrDrop move, {bool? viaDragAndDrop, bool? isPremove}) {
    final curState = state.requireValue;

    if (!curState.game.lastPosition.isLegal(move)) {
      _logger.warning('Illegal user move $move in ${curState.game.lastPosition.sfen}');
      return;
    }
    final (newPos, playedMove) = curState.game.lastPosition.playMove(move);

    if (curState.shouldConfirmMove && isPremove != true) {
      state = AsyncValue.data(curState.copyWith(moveToConfirm: move));
      _playMoveFeedback(playedMove, skipAnimationDelay: viaDragAndDrop ?? false);
      return;
    }

    final newStep = GameStep(position: newPos, playedMove: playedMove);

    state = AsyncValue.data(
      curState.copyWith(
        game: curState.game.copyWith(steps: curState.game.steps.add(newStep)),
        stepCursor: curState.stepCursor + 1,
      ),
    );

    _playMoveFeedback(playedMove, skipAnimationDelay: viaDragAndDrop ?? false);

    _sendMoveToSocket(move, lastPly: curState.game.lastPly, isPremove: isPremove ?? false);
  }

  /// Called if the player cancels the move when confirm move preference is enabled
  void cancelMove() {
    final curState = state.requireValue;
    if (curState.game.steps.isEmpty) {
      assert(false, 'game steps cannot be empty on cancel move');
      return;
    }
    final (GameState newState, bool _) = _tryCancelMoveConfirmation(curState);
    state = AsyncValue.data(newState);
  }

  (GameState, bool) _tryCancelMoveConfirmation(GameState curState) {
    if (curState.moveToConfirm == null) {
      return (curState, false);
    }
    return (curState.copyWith(moveToConfirm: null), true);
  }

  /// Called if the player confirms the move when confirm move preference is enabled
  void confirmMove() {
    final curState = state.requireValue;
    final moveToConfirm = curState.moveToConfirm;
    if (moveToConfirm == null) {
      assert(false, 'moveToConfirm must not be null on confirm move');
      return;
    }

    if (!curState.game.lastPosition.isLegal(moveToConfirm)) {
      _logger.warning('Illegal move $moveToConfirm in ${curState.game.lastPosition.sfen}');
      state = AsyncValue.data(curState.copyWith(moveToConfirm: null));
      return;
    }
    final (newPos, playedMove) = curState.game.lastPosition.playMove(moveToConfirm);
    final newStep = GameStep(position: newPos, playedMove: playedMove);

    state = AsyncValue.data(
      curState.copyWith(
        game: curState.game.copyWith(steps: curState.game.steps.add(newStep)),
        stepCursor: curState.stepCursor + 1,
        moveToConfirm: null,
      ),
    );

    ref.read(soundServiceProvider).play(.confirmation);

    _sendMoveToSocket(moveToConfirm, lastPly: curState.game.lastPly, isPremove: false);
  }

  void cursorAt(int cursor) {
    if (state.hasValue) {
      final currentCursor = state.requireValue.stepCursor;
      if (currentCursor == cursor) {
        return;
      }
      final (newState, _) = _tryCancelMoveConfirmation(state.requireValue);
      state = AsyncValue.data(newState.copyWith(stepCursor: cursor));
      ref.read(moveFeedbackServiceProvider).selectedMove(newState.game.stepAt(cursor).playedMove);
    }
  }

  void cursorForward() {
    if (state.hasValue) {
      final curState = state.requireValue;
      if (curState.stepCursor < curState.game.steps.length - 1) {
        state = AsyncValue.data(curState.copyWith(stepCursor: curState.stepCursor + 1));
        _replayCurrentMove();
      }
    }
  }

  void cursorBackward() {
    if (state.hasValue) {
      final curState = state.requireValue;
      if (curState.stepCursor > 0) {
        final (newState, didCancel) = _tryCancelMoveConfirmation(curState);
        state = AsyncValue.data(
          newState.copyWith(stepCursor: didCancel ? newState.stepCursor : newState.stepCursor - 1),
        );
        _replayCurrentMove();
      }
    }
  }

  Future<void> toggleBookmark() async {
    if (state.hasValue) {
      final toggledBookmark = !(state.requireValue.game.bookmarked ?? false);
      await ref
          .read(accountServiceProvider)
          .setGameBookmark(gameFullId.gameId, bookmark: toggledBookmark);

      if (!ref.mounted) return;

      state = AsyncValue.data(
        state.requireValue.copyWith(
          game: state.requireValue.game.copyWith(bookmarked: toggledBookmark),
        ),
      );
    }
  }

  void toggleMoveConfirmation() {
    final curState = state.requireValue;
    state = AsyncValue.data(
      curState.copyWith(moveConfirmSettingOverride: !(curState.moveConfirmSettingOverride ?? true)),
    );
  }

  void toggleZenMode() {
    final curState = state.requireValue;
    final newZen = curState.game.prefs?.zenMode == Zen.yes ? Zen.no : Zen.yes;
    state = AsyncValue.data(
      curState.copyWith.game(prefs: curState.game.prefs?.copyWith(zenMode: newZen)),
    );
    ref.read(accountPreferencesProvider.notifier).setZen(newZen);
  }

  void onToggleChat(bool isChatEnabled) {
    state = AsyncValue.data(state.requireValue.copyWith(chatDisabledViaPrefs: !isChatEnabled));
    if (isChatEnabled) {
      // The messages that came while the chat was disabled were not kept.
      _reloadGame();
    }
  }

  /// Play a sound when the clock is about to run out
  Future<void> onClockEmergency(Side activeSide) async {
    if (activeSide != state.value?.game.youAre) return;
    final shouldPlay = await ref.read(clockSoundProvider.future);
    if (shouldPlay) {
      ref.read(soundServiceProvider).play(Sound.lowTime);
    }
  }

  void _onNewPeriod(Side activeSide) {
    if (activeSide != state.value?.game.youAre) return;
    ref.read(soundServiceProvider).play(Sound.byoyomi);
  }

  void _onByoyomiSecond(Side activeSide, int secondsLeft) {
    if (activeSide != state.value?.game.youAre) return;
    ref
        .read(soundServiceProvider)
        .playCountdown(secondsLeft: secondsLeft, period: _clock!.byoyomiOf(activeSide).inSeconds);
  }

  void onFlag() {
    _onFlagThrottler(() {
      if (state.hasValue) {
        _socketClient.send('flag', state.requireValue.game.sideToMove.name);
      }
    });
  }

  void moreTime() {
    _socketClient.send('moretime', null);
  }

  void berserk() {
    if (state.value?.canBerserk == true && state.value?.hasBerserked == false) {
      _socketClient.send('berserk', null);
    }
  }

  void abortGame() {
    _socketClient.send('abort', null);
  }

  void resignGame() {
    _socketClient.send('resign', null);
  }

  void forceResign() {
    _socketClient.send('resign-force', null);
  }

  void forceDraw() {
    _socketClient.send('draw-force', null);
  }

  void offerOrAcceptDraw() {
    _socketClient.send('draw-yes', null);
  }

  void cancelOrDeclineDraw() {
    _socketClient.send('draw-no', null);
  }

  /// Offers to adjourn the game, or accepts the offer of the opponent.
  void offerOrAcceptPause() {
    _socketClient.send('pause-yes', null);
  }

  void cancelOrDeclinePause() {
    _socketClient.send('pause-no', null);
  }

  /// Offers to resume an adjourned game, or accepts the offer of the opponent.
  void offerOrAcceptResume() {
    _socketClient.send('resume-yes', null);
  }

  void cancelOrDeclineResume() {
    _socketClient.send('resume-no', null);
  }

  void offerTakeback() {
    _socketClient.send('takeback-yes', null);
  }

  void acceptTakeback() {
    _socketClient.send('takeback-yes', null);
  }

  void cancelOrDeclineTakeback() {
    _socketClient.send('takeback-no', null);
  }

  void proposeOrAcceptRematch() {
    _socketClient.send('rematch-yes', null);
  }

  Future<void> challengeRematch() async {
    final repository = ref.read(challengeRepositoryProvider);
    await repository.rematchOfGame(gameFullId.gameId);
    // The server doesn't return the created challenge, so fetch the outgoing
    // challenges to find it, which allows the user to cancel it later.
    final challenges = await repository.list();
    if (!ref.mounted) return;
    final challenge = challenges.outward.firstWhereOrNull((c) => c.rematchOf == gameFullId.gameId);
    final curState = state.requireValue;
    state = AsyncValue.data(curState.copyWith(correspondenceRematchId: challenge?.id));
  }

  /// Cancels the rematch challenge previously created by [challengeRematch].
  Future<void> cancelRematchChallenge() async {
    final challengeId = state.requireValue.correspondenceRematchId;
    if (challengeId == null) return;
    await ref.read(challengeRepositoryProvider).cancel(challengeId);
    if (!ref.mounted) return;
    state = AsyncValue.data(state.requireValue.copyWith(correspondenceRematchId: null));
  }

  void declineRematch() {
    _socketClient.send('rematch-no', null);
  }

  SocketClient _openSocket({required int? version}) {
    return _socketPool.open(
      socketUri(gameFullId),
      version: version,
      forceReconnect: true,
      onEventGapFailure: () {
        if (ref.mounted) _reloadGame();
      },
    );
  }

  /// Update the internal clock on clock server event
  void _updateClock({
    required SideClock sente,
    required SideClock gote,
    required Side? activeSide,
    Duration? lag,
  }) {
    final clock = _clock;
    if (clock == null) return;
    // Stopped first, or the clock of the player who moved would keep running for an instant from the
    // time that the server gives, enough to show a second less.
    if (activeSide != clock.activeSide) clock.stop();
    clock.setClocks(sente: sente, gote: gote);
    if (activeSide != null) clock.startSide(activeSide, delay: lag);
  }

  /// Keeps the clock of the game object, which is not the one displayed, in line with [_clock].
  void _syncGameClock() {
    final clock = _clock;
    final curState = state.requireValue;
    if (clock == null || curState.game.clock == null) return;
    state = AsyncValue.data(
      curState.copyWith.game.clock!(sente: clock.sente.value, gote: clock.gote.value),
    );
  }

  /// Sends [move] to the server, with the move time when it is known, as the web client does.
  ///
  /// A premove is sent with a zero move time, so that the server counts all the time it took to
  /// reach it as lag. A move made while the local clock is not ticking (before both players have
  /// moved), or before [_shouldSendMoveTime] is set, is sent without a move time but with the
  /// average lag, which the server uses instead.
  ///
  /// [lastPly] is the ply of the position in which the move was made: the server ignores a move made
  /// in a position that is not the current one anymore.
  void _sendMoveToSocket(MoveOrDrop move, {required int lastPly, required bool isPremove}) {
    final clock = _clock;
    final wasRunning = clock?.isRunning ?? false;
    final thinkTime = clock?.stop();
    final Duration? moveTime = clock == null || !_shouldSendMoveTime
        ? null
        : isPremove
        ? Duration.zero
        : wasRunning
        ? thinkTime
        : null;
    final withLag = clock != null && (!_shouldSendMoveTime || !wasRunning);

    final withBlur = _wasInBackground;
    _wasInBackground = false;
    final payload = {
      'u': move.usi,
      'p': lastPly,
      if (moveTime != null) 's': (moveTime.inMilliseconds * 0.1).round().toRadixString(36),
      if (withBlur) 'b': 1,
    };
    _logger.fine(
      'Sending $payload (move time: ${moveTime?.inMilliseconds} ms, think time: '
      '${thinkTime?.inMilliseconds} ms, premove: $isPremove, clock was running: $wasRunning, '
      'with lag: $withLag)',
    );
    _socketClient.send('usi', payload, ackable: true, retryKey: _moveRetryKey, withLag: withLag);

    // A move sent before the event of the previous one came back replaces its timer: left running,
    // that one would reload the game 10 s later for nothing.
    _transientMoveTimer?.cancel();
    _transientMoveTimer = Timer(const Duration(seconds: 10), () {
      _logger.fine('No move event 10 s after sending $payload, reloading the game');
      _reloadGame();
    });
  }

  /// Move feedback while playing
  void _playMoveFeedback(PlayedMove playedMove, {bool skipAnimationDelay = false}) {
    final pieceAnimationDuration = state.value?.hasPieceAnimation == true
        ? ref.read(boardPreferencesProvider).pieceAnimationDuration
        : Duration.zero;
    final delay = pieceAnimationDuration ~/ 2;

    void playFeedback() {
      if (ref.mounted) {
        ref.read(moveFeedbackServiceProvider).playedMove(playedMove);
      }
    }

    if (skipAnimationDelay || delay <= Duration.zero) {
      playFeedback();
    } else {
      Timer(delay, playFeedback);
    }
  }

  void _replayCurrentMove() {
    final current = state.requireValue;
    final move = current.game.stepAt(current.stepCursor).playedMove;
    ref.read(moveFeedbackServiceProvider).replayedMove(move);
  }

  /// Whether the move on the board at [ply] is [usi], or there is no move at [ply] to compare it
  /// with.
  bool _hasMoveAt(PlayableGame game, {required int ply, required String usi}) {
    final index = game.steps.indexWhere((step) => step.position.ply == ply);
    final localMove = index > 0 ? game.steps[index].playedMove?.move : null;
    return localMove == null || localMove.usi == usi;
  }

  /// Fetches the game again and puts it in place of the current one, without losing the state of the
  /// screen.
  ///
  /// The events that came after the data was made are then received again. Tries again later when the
  /// game cannot be fetched.
  Future<void> _reloadGame() async {
    _logger.info('Reloading game data');
    _reloadRetryTimer?.cancel();
    final reloadId = ++_reloadId;
    try {
      final data = await _gameRepository.getRound(gameFullId);
      if (!ref.mounted || reloadId != _reloadId || !state.hasValue) return;
      _applyRoundData(data);
    } catch (e, st) {
      if (!ref.mounted || reloadId != _reloadId) return;
      _logger.warning('Could not reload the game:', e, st);
      _reloadRetryTimer = Timer(_kReloadRetryDelay, _reloadGame);
    }
  }

  /// Takes the byoyomi of the players of [game] who went berserk.
  void _removeBerserkPeriods(PlayableGame game) {
    for (final side in Side.values) {
      if (game.playerOf(side).berserk == true) _clock?.removePeriods(side);
    }
  }

  void _applyRoundData(RoundData data) {
    // The board now shows what the server knows, so any optimistically-applied move is either
    // confirmed or gone: clear the pending-move marker, and stop the periodic retries of the move,
    // or one could play it after the board has shown it undone. A copy already sent may still be
    // played: the move event handler reloads the game if the board has moved on since.
    _transientMoveTimer?.cancel();
    _socketClient.cancelAck(_moveRetryKey);

    final curState = state.requireValue;

    final newGame = _withAccountPrefs(
      data.game,
      ref.read(accountPreferencesProvider).value ?? defaultAccountPreferences,
    );
    final isOpponentOnGame =
        newGame.playerOf(newGame.youAre?.opposite ?? Side.sente).onGame ?? false;

    // A pending (unconfirmed) move was selected for the previous live position. If that position
    // changed (e.g. a takeback), the move could be applied to a different position and render an
    // illegal one, so it must be dropped.
    final positionChanged = newGame.lastPosition.sfen != curState.game.lastPosition.sfen;

    state = AsyncValue.data(
      curState.copyWith(
        game: newGame,
        // Clamp in case a takeback happened to prevent problems with cursorForward()
        stepCursor: curState.isReplaying
            ? curState.stepCursor.clamp(0, newGame.steps.length - 1)
            : newGame.steps.length - 1,
        moveToConfirm: curState.isReplaying || positionChanged ? null : curState.moveToConfirm,
        opponentLeftCountdown: isOpponentOnGame ? null : curState.opponentLeftCountdown,
        chatState: refreshedChat(newGame.chat),
      ),
    );

    if (newGame.clock != null) {
      final activeSide = state.requireValue.activeClockSide;
      // The think time stays valid only if the clock keeps ticking for the same side: a clock
      // (re)started now would miss the time the server clock already ran.
      if (_clock?.isRunning != true || _clock?.activeSide != activeSide) {
        _shouldSendMoveTime = false;
      }
      _removeBerserkPeriods(newGame);
      _updateClock(sente: newGame.clock!.sente, gote: newGame.clock!.gote, activeSide: activeSide);
    }

    // The events the socket has gone past are not in this data: reconnecting brings them again.
    if (_socketClient.setVersion(data.socketVersion)) {
      _socketClient.connect();
    }
  }

  @protected
  @override
  void updateChatState(ChatState newState) {
    state = AsyncValue.data(state.requireValue.copyWith(chatState: newState));
  }

  @override
  void handleSocketEvent(SocketEvent event) {
    super.handleSocketEvent(event);
    // If we are unmounting ignore incoming socket traffic
    if (!ref.mounted) return;

    if (!state.hasValue) {
      if (event.version != null) {
        // The socket won't bring it again, so the game has to be fetched once there is a state.
        _logger.warning('received $event while game state not yet available');
        Timer.run(() {
          if (ref.mounted) _reloadGame();
        });
      }
      return;
    }

    switch (event.topic) {
      // The server could not send the events that were missed.
      case 'resync':
        _reloadGame();

      // Server asking for a reload, or in some cases the reload itself contains
      // another topic message
      case 'reload':
        if (event.data is Map<String, dynamic>) {
          final data = event.data as Map<String, dynamic>;
          if (data['t'] == null) {
            _reloadGame();
            return;
          }
          final reloadEvent = SocketEvent(topic: data['t'] as String, data: data['d']);
          handleSocketEvent(reloadEvent);
        } else {
          _reloadGame();
        }

      // Move event, received after sending a move or receiving a move from the
      // opponent
      case 'usi':
        final curState = state.requireValue;
        final data = MoveEvent.fromJson(event.data as Map<String, dynamic>);
        final playedSide = data.ply.isOdd ? Side.sente : Side.gote;
        final lastPly = curState.game.lastPly;
        final outcome = data.ply == lastPly + 1
            ? 'adding it to the board'
            : data.ply <= lastPly
            ? 'already on the board'
            : 'skipped, a ply is missing';
        _logger.fine(
          'Received ${event.topic} v${event.version} ${event.data} '
          '(${playedSide == curState.game.youAre ? 'own' : 'opponent'} move, '
          'local last ply: $lastPly, $outcome)',
        );

        // A move at a ply the board already has must be the one on the board. Otherwise the board
        // went its own way, e.g. a move sent when the socket opened was played after the resync
        // had undone it, and another move was made on the board in between. The server rejected
        // that one, and only a reload brings the board back in line with it. The pending move was
        // made in a position the server never had: its retries stop now, as the reconnect would
        // resend it before the resync, and it could be legal and get played by then.
        if (data.ply <= lastPly && !_hasMoveAt(curState.game, ply: data.ply, usi: data.usi)) {
          _logger.warning(
            'Received ${event.topic} ${data.usi} at ply ${data.ply}, which is not the move on the '
            'board, reloading the game',
          );
          _socketClient.cancelAck(_moveRetryKey);
          _reloadGame();
          return;
        }

        GameState newState = curState.copyWith(
          game: curState.game.copyWith(
            winner: data.winner,
            status: data.status ?? curState.game.status,
            // Update forecast: keep only the lines with the move that was just played and remove the first move
            correspondenceForecast: curState.game.correspondenceForecast
                ?.where((line) => line.firstOrNull?.usi == data.usi)
                .map((line) => line.removeAt(0))
                .where((line) => line.isNotEmpty)
                .toIList(),
          ),
        );

        if (playedSide == curState.game.youAre) {
          _transientMoveTimer?.cancel();
        }

        // add opponent move
        if (data.ply == curState.game.lastPly + 1) {
          final lastPos = curState.game.lastPosition;
          final (newPos, playedMove) = lastPos.playMove(MoveOrDrop.parse(data.usi)!);
          final newStep = GameStep(playedMove: playedMove, position: newPos);

          newState = newState.copyWith(
            game: newState.game.copyWith(steps: newState.game.steps.add(newStep)),
            // Clear any pending move confirmation since the position has changed.
            moveToConfirm: null,
          );

          if (!curState.isReplaying) {
            newState = newState.copyWith(stepCursor: newState.stepCursor + 1);

            _playMoveFeedback(playedMove);
          }
        }

        if (data.clock != null) {
          final lag = newState.game.playable && newState.game.isMyTurn
              // my own clock doesn't need to be compensated for
              ? Duration.zero
              // server will send the lag only if it's more than 10ms
              // default lag of 10ms is also used by web client
              : data.clock?.lag ?? const Duration(milliseconds: 10);

          _shouldSendMoveTime = true;
          _updateClock(
            sente: data.clock!.sente,
            gote: data.clock!.gote,
            lag: lag,
            activeSide: newState.activeClockSide,
          );

          if (newState.game.clock != null) {
            // we don't rely on these values to display the clock, but let's keep
            // the game object in sync
            newState = newState.copyWith.game.clock!(
              sente: data.clock!.sente,
              gote: data.clock!.gote,
            );
          } else if (newState.game.correspondenceClock != null) {
            newState = newState.copyWith.game.correspondenceClock!(
              sente: data.clock!.sente.timeLeft,
              gote: data.clock!.gote.timeLeft,
              resetId: DateTime.now().millisecondsSinceEpoch,
            );
          }
        }

        if (newState.game.expiration != null) {
          if (newState.game.bothPlayersHavePlayed) {
            newState = newState.copyWith.game(expiration: null);
          } else {
            newState = newState.copyWith.game(
              expiration: (
                idle: newState.game.expiration!.idle,
                timeToMove: curState.game.expiration!.timeToMove,
                movedAt: DateTime.now(),
              ),
            );
          }
        }

        if (!curState.game.isRealTime) {
          ref.read(correspondenceServiceProvider).updateStoredGame(gameFullId, newState.game);
          ref.read(ongoingGamesProvider.notifier).updateGame(gameFullId, newState.game);
        }

        state = AsyncValue.data(newState);

      // End game event
      case 'endData':
        final endData = GameEndEvent.fromJson(event.data as Map<String, dynamic>);

        // A move (typically an auto-fired premove) may have been applied
        // optimistically to the board but never confirmed by the server because
        // the game ended first — e.g. the player flagged, so the premove was
        // rejected. The transient move timer is still active in that case. Roll
        // the unconfirmed move back so the final position (and the result text
        // derived from it) matches the server.
        GameState curState = state.requireValue;
        if (_transientMoveTimer?.isActive == true && curState.game.steps.length > 1) {
          final confirmedSteps = curState.game.steps.removeLast();
          curState = curState.copyWith(
            game: curState.game.copyWith(steps: confirmedSteps),
            stepCursor: curState.stepCursor.clamp(0, confirmedSteps.length - 1),
            moveToConfirm: null,
          );
          state = AsyncValue.data(curState);
        }
        _transientMoveTimer?.cancel();

        GameState newState = curState.copyWith(
          game: curState.game.copyWith(
            status: endData.status,
            winner: endData.winner,
            boosted: endData.boosted,
            sente: curState.game.sente.copyWith(ratingDiff: endData.ratingDiff?.sente),
            gote: curState.game.gote.copyWith(ratingDiff: endData.ratingDiff?.gote),
          ),
        );

        if (endData.clock != null && newState.game.clock != null) {
          newState = newState.copyWith.game.clock!(
            sente: endData.clock!.sente,
            gote: endData.clock!.gote,
          );
          _updateClock(
            sente: endData.clock!.sente,
            gote: endData.clock!.gote,
            activeSide: newState.activeClockSide,
          );
        }

        if (curState.game.bothPlayersHavePlayed) {
          final youAre = curState.game.youAre;
          final sound = switch (endData.winner) {
            _ when youAre == null => Sound.notify,
            null => Sound.draw,
            final winner => winner == youAre ? Sound.victory : Sound.defeat,
          };
          Timer(const Duration(milliseconds: 500), () {
            if (!ref.mounted) return;
            ref.read(soundServiceProvider).play(sound);
          });
        }

        if (!curState.game.isRealTime) {
          ref.read(correspondenceServiceProvider).updateStoredGame(gameFullId, newState.game);
          ref.read(ongoingGamesProvider.notifier).updateGame(gameFullId, newState.game);
        }

        state = AsyncValue.data(newState);

        if (!newState.game.aborted) {
          _getPostGameData()
              .then((data) {
                if (!ref.mounted) return;
                final game = _mergePostGameData(state.requireValue.game, data);
                state = AsyncValue.data(state.requireValue.copyWith(game: game));
                _storeGame(game);
              })
              .catchError((Object e, StackTrace s) {
                _logger.warning('Could not get post game data', e, s);
              });
        }

      // Time given to a player, or taken from one who went berserk
      case 'clockInc':
        final data = pick(event.data).required();
        final side = data('color').asSideOrThrow();
        final clock = _clock;
        if (clock == null) return;
        clock.giveTime(
          side,
          data('time').asDurationFromCentiSecondsOrThrow(),
          spentPeriods: data('periods').asIntOrNull(),
        );
        _syncGameClock();

      // The time left to each correspondence player
      case 'cclock':
        final data = pick(event.data).required();
        final curState = state.requireValue;
        if (curState.game.correspondenceClock == null) return;
        state = AsyncValue.data(
          curState.copyWith.game.correspondenceClock!(
            sente: data('sente').asDurationFromSecondsOrThrow(),
            gote: data('gote').asDurationFromSecondsOrThrow(),
            resetId: DateTime.now().millisecondsSinceEpoch,
          ),
        );

      // Crowd event, sent when a player quits or joins the game
      case 'crowd':
        final data = event.data as Map<String, dynamic>;
        final senteOnGame = data['sente'] as bool?;
        final goteOnGame = data['gote'] as bool?;
        final curState = state.requireValue;
        final opponent = curState.game.youAre?.opposite;
        GameState newState = curState;
        if (senteOnGame != null) {
          newState = newState.copyWith.game(sente: newState.game.sente.setOnGame(senteOnGame));
          if (opponent == Side.sente && senteOnGame == true) {
            newState = newState.copyWith(opponentLeftCountdown: null);
          }
        }
        if (goteOnGame != null) {
          newState = newState.copyWith.game(gote: newState.game.gote.setOnGame(goteOnGame));
          if (opponent == Side.gote && goteOnGame == true) {
            newState = newState.copyWith(opponentLeftCountdown: null);
          }
        }
        final watcherData = data['watchers'];
        if (watcherData != null && watcherData is Map<String, dynamic>) {
          final nb = watcherData['nb'] as int? ?? 0;
          final users =
              (watcherData['users'] as List<dynamic>?)?.map((e) => e.toString()).toIList() ??
              const IList.empty();
          newState = newState.copyWith(nbWatchers: nb, watcherNames: users);
        }

        state = AsyncValue.data(newState);

      // Gone event, sent when the opponent has quit the game for long enough
      // than we can claim victory
      case 'gone':
        final isGone = event.data as bool;
        GameState newState = state.requireValue;
        final youAre = newState.game.youAre;
        newState = newState.copyWith.game(
          sente: youAre == Side.sente ? newState.game.sente : newState.game.sente.setGone(isGone),
          gote: youAre == Side.gote ? newState.game.gote : newState.game.gote.setGone(isGone),
        );
        state = AsyncValue.data(newState);

      // Event sent when the opponent has quit the game, to display a countdown
      // before claiming victory is possible
      case 'goneIn':
        final timeLeft = Duration(seconds: event.data as int);
        state = AsyncValue.data(
          state.requireValue.copyWith(opponentLeftCountdown: (timeLeft, clock.now())),
        );

      // Event sent when a player adds or cancels a draw offer
      case 'drawOffer':
        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith(
            lastDrawOfferAtPly: side != null && side == curState.game.youAre
                ? curState.game.lastPly
                : curState.lastDrawOfferAtPly,
            game: curState.game.copyWith(
              sente: curState.game.sente.copyWith(
                offeringDraw: side == null ? null : side == Side.sente,
              ),
              gote: curState.game.gote.copyWith(
                offeringDraw: side == null ? null : side == Side.gote,
              ),
            ),
          ),
        );

      // Events sent when a player adds or cancels an offer to adjourn or resume the game
      case 'pauseOffer':
        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith.game(
            sente: curState.game.sente.copyWith(offeringPause: side == Side.sente),
            gote: curState.game.gote.copyWith(offeringPause: side == Side.gote),
          ),
        );

      case 'resumeOffer':
        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith.game(
            sente: curState.game.sente.copyWith(offeringResume: side == Side.sente),
            gote: curState.game.gote.copyWith(offeringResume: side == Side.gote),
          ),
        );

      // Event sent when a player adds or cancels a takeback offer
      case 'takebackOffers':
        final data = event.data as Map<String, dynamic>;
        final sente = pick(data['sente']).asBoolOrNull();
        final gote = pick(data['gote']).asBoolOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith(
            game: curState.game.copyWith(
              sente: curState.game.sente.copyWith(proposingTakeback: sente ?? false),
              gote: curState.game.gote.copyWith(proposingTakeback: gote ?? false),
            ),
          ),
        );

      // Event sent when a player adds or cancels a rematch offer
      case 'rematchOffer':
        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith(
            game: curState.game.copyWith(
              sente: curState.game.sente.copyWith(
                offeringRematch: side == null ? null : side == Side.sente,
              ),
              gote: curState.game.gote.copyWith(
                offeringRematch: side == null ? null : side == Side.gote,
              ),
            ),
          ),
        );

      // Event sent when a rematch is taken. Not used for now, except to prevent
      // sending another rematch offer, which should not happen
      case 'rematchTaken':
        final nextId = pick(event.data).asGameIdOrThrow();
        state = AsyncValue.data(state.requireValue.copyWith.game(rematch: nextId));

      // Event sent after a rematch is taken, to redirect to the new game
      case 'redirect':
        _onRedirect(event.data as Map<String, dynamic>);

      case 'analysisProgress':
        final data = ServerEvalEvent.fromJson(event.data as Map<String, dynamic>);
        final curState = state.requireValue;
        state = AsyncValue.data(
          curState.copyWith.game(
            sente: curState.game.sente.copyWith(analysis: data.analysis?.sente),
            gote: curState.game.gote.copyWith(analysis: data.analysis?.gote),
            evals: data.evals,
          ),
        );

      case 'berserk':
        ref.read(soundServiceProvider).play(Sound.berserk);

        final side = pick(event.data).asSideOrNull();
        final curState = state.requireValue;
        if (side != null) _clock?.removePeriods(side);

        state = AsyncValue.data(
          curState.copyWith.game(
            sente: curState.game.sente.copyWith(
              berserk: side == Side.sente || curState.game.sente.berserk == true,
            ),
            gote: curState.game.gote.copyWith(
              berserk: side == Side.gote || curState.game.gote.berserk == true,
            ),
          ),
        );
    }
  }

  /// Leaves for the rematch, whose id comes in different forms.
  Future<void> _onRedirect(Map<String, dynamic> data) async {
    final id = pick(data, 'id').asStringOrThrow();
    try {
      final fullId = switch (id.length) {
        12 => GameFullId(id),
        // An anonymous player gets their player id as the cookie of a browser. The server knows the
        // others from their session.
        _ => switch (pick(data, 'cookie', 'value').asStringOrNull()) {
          final playerId? => GameFullId('$id$playerId'),
          null => await _gameRepository.getFullId(GameId(id)),
        },
      };
      if (!ref.mounted) return;
      state = AsyncValue.data(state.requireValue.copyWith(redirectGameId: fullId));
    } on Exception catch (e, st) {
      _logger.warning('Could not find the id to play $id:', e, st);
    }
  }

  Future<void> _storeGame(PlayableGame game) async {
    if (game.finished) {
      final gameStorage = await ref.read(gameStorageProvider.future);
      final existing = await gameStorage.fetch(gameId: gameFullId.gameId);
      final finishedAt = existing?.data.lastMoveAt ?? DateTime.now();
      await gameStorage.save(game.toExportedGame(finishedAt: finishedAt));
    }
  }

  Future<ExportedGame> _getPostGameData() {
    return _gameRepository.getGame(gameFullId.gameId);
  }

  Future<void> _onFinishedGameLoad(PlayableGame game) async {
    if (!game.isRealTime) {
      ref.read(correspondenceServiceProvider).updateStoredGame(gameFullId, game);
    }

    PlayableGame gameWithPostData = game;
    try {
      final result = await _getPostGameData();
      gameWithPostData = _mergePostGameData(game, result, rewriteSteps: true);
    } catch (e, st) {
      _logger.warning('Could not get post game data', e, st);
    }

    await _storeGame(gameWithPostData);

    if (!ref.mounted) return;

    state = AsyncValue.data(state.requireValue.copyWith(game: gameWithPostData));
  }

  PlayableGame _mergePostGameData(
    PlayableGame game,
    ExportedGame data, {

    /// Whether to rewrite the steps with the clock data from the archived game
    ///
    /// This should not be done when the game has just finished, because we
    /// don't want to confuse the user with a changing clock.
    bool rewriteSteps = false,
  }) {
    IList<GameStep> newSteps = game.steps;
    if (rewriteSteps && game.meta.clock != null && data.clocks != null) {
      final initialTime = game.clockConfig.startTime;
      Duration senteClock = initialTime;
      Duration goteClock = initialTime;
      newSteps = game.steps.mapIndexed((index, element) {
        final clock = index > 0 ? data.clocks!.elementAtOrNull(index - 1) : null;
        if (clock != null) {
          if (game.steps[index - 1].position.turn == Side.sente) {
            senteClock = clock;
          } else {
            goteClock = clock;
          }
        }
        return element.copyWith(archivedSenteClock: senteClock, archivedGoteClock: goteClock);
      }).toIList();
    }

    return game.copyWith(
      steps: newSteps,
      clocks: data.clocks,
      sente: game.sente.copyWith(analysis: data.sente.analysis),
      gote: game.gote.copyWith(analysis: data.gote.analysis),
      evals: data.evals,
    );
  }
}

typedef LiveGameClock = ({ValueListenable<SideClock> sente, ValueListenable<SideClock> gote});

@freezed
sealed class const GameState._() with _$GameState, ChatMixinState {
  const factory({
    @Default(0) int nbWatchers,
    @Default(IList<String>.empty()) IList<String> watcherNames,
    required GameFullId gameFullId,
    required PlayableGame game,
    required int stepCursor,
    required LiveGameClock? liveClock,
    int? lastDrawOfferAtPly,
    (Duration, DateTime)? opponentLeftCountdown,

    /// Game only setting to override the account preference
    bool? moveConfirmSettingOverride,

    /// Set if confirm move preference is enabled and player played a move
    MoveOrDrop? moveToConfirm,

    /// Game full id used to redirect to the new game of the rematch
    GameFullId? redirectGameId,

    /// Id of the rematch challenge created when the opponent is offline in a
    /// clockless game (see [GameController.challengeRematch]).
    ChallengeId? correspondenceRematchId,

    ChatState? chatState,

    required bool chatDisabledViaPrefs,
  }) = _GameState;

  /// The [Position] at the current cursor.
  Position get currentPosition {
    if (moveToConfirm != null) {
      final lastPos = game.lastPosition;
      return lastPos.playUnchecked(moveToConfirm!);
    }
    return game.positionAt(stepCursor);
  }

  /// Whether the zen mode is active.
  bool get isZenModeActive => game.prefs?.zenMode == Zen.yes;

  /// Whether piece animations are enabled for this game. They are not in the fastest games.
  bool get hasPieceAnimation => game.meta.hasPieceAnimation;

  bool get canPremove => game.isRealTime;
  bool get shouldConfirmMove => moveConfirmSettingOverride ?? game.prefs?.submitMove ?? false;

  bool get isReplaying => stepCursor < game.steps.length - 1;
  bool get canGoForward => stepCursor < game.steps.length - 1;
  bool get canGoBackward => stepCursor > 0;

  bool get canBerserk =>
      game.meta.tournament?.berserkable == true &&
      game.playable &&
      !game.bothPlayersHavePlayed &&
      game.youAre != null;
  bool get hasBerserked => game.youAre != null && game.playerOf(game.youAre!).berserk == true;

  // Only if this game is part of a tournament
  TournamentMeta? get tournament => game.meta.tournament;

  /// Not after a game with an increment, which only the website can create.
  bool get canGetNewOpponent =>
      !game.playable &&
      game.isRealTime &&
      game.source == GameSource.lobby &&
      (game.meta.clock?.config.increment ?? 0) == 0;

  bool get canOfferDraw => game.drawable && (lastDrawOfferAtPly ?? -99) < game.lastPly - 20;

  bool get canShowClaimWinCountdown => !game.isMyTurn && game.resignable;

  bool get canOfferRematch => game.rematch == null && game.rematchable;

  /// Time left to move for the active player if an expiration is set
  Duration? get timeToMove {
    if (!game.playable || game.expiration == null) {
      return null;
    }
    final timeLeft =
        game.expiration!.movedAt.difference(DateTime.now()) + game.expiration!.timeToMove;

    if (timeLeft.isNegative) {
      return Duration.zero;
    }
    return timeLeft;
  }

  /// The side whose clock is ticking, see [PlayableGame.activeClockSide].
  Side? get activeClockSide => game.activeClockSide;

  AnalysisOptions get analysisOptions => game.finished
      ? AnalysisOptions.archivedGame(
          orientation: game.youAre ?? Side.sente,
          initialMoveCursor: stepCursor,
          gameId: gameFullId.gameId,
        )
      : game.playable && !game.isRealTime && game.youAre != null
      ? AnalysisOptions.activeCorrespondenceGame(
          orientation: game.youAre ?? Side.sente,
          initialMoveCursor: stepCursor,
          gameFullId: gameFullId,
        )
      : AnalysisOptions.line(
          id: gameFullId.gameId,
          orientation: game.youAre ?? Side.sente,
          initialMoveCursor: stepCursor,
          usiLine: game.usiLine.toString(),
          variant: game.meta.variant,
          isComputerAnalysisAllowed: false,
        );

  GameChatOptions? get chatOptions =>
      chatDisabledViaPrefs || isZenModeActive || game.meta.tournament != null
      ? null
      : GameChatOptions(
          id: gameFullId,
          opponent: game.youAre != null ? game.playerOf(game.youAre!.opposite).user : null,
        );

  @override
  bool get chatEnabled => chatOptions != null;
}
