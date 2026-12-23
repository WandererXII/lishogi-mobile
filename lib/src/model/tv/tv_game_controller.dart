import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/chat/chat_mixin.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/tv/tv_controller.dart';
import 'package:lichess_mobile/src/model/tv/tv_socket_events.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:logging/logging.dart';

part 'tv_game_controller.freezed.dart';

final _logger = Logger('TvGameController');

/// How long to wait before trying again to reload a game that could not be fetched.
const _kReloadRetryDelay = Duration(seconds: 5);

/// Identifies a single game watched on the TV screen.
///
/// [source] is the parameters of the [TvController] that produced this game,
/// and lets the game controller route channel switches back to it.
typedef TvGameControllerParams = ({GameId gameId, Side orientation, TvControllerParams source});

final tvGameControllerProvider = AsyncNotifierProvider.autoDispose
    .family<TvGameController, TvGameState, TvGameControllerParams>(
      TvGameController.new,
      name: 'TvGameControllerProvider',
    );

/// Watches a single TV game: connects to its socket, exposes its state and,
/// when chat is enabled, its chat.
///
/// Chat is only enabled when watching a single game or a user's TV, not when
/// watching a TV channel.
class TvGameController(final TvGameControllerParams params)
    extends AsyncNotifier<TvGameState>
    with ChatMixin<TvGameState> {
  StreamSubscription<SocketEvent>? _socketSubscription;
  SocketClient? _socketClient;

  /// Identifies the last reload asked for, whose data is the only one applied.
  int _reloadId = 0;

  Timer? _reloadRetryTimer;
  Timer? _moveOnTimer;

  bool get _chatEnabled => params.source.channel == null;

  @override
  @protected
  StringId get chatId => params.gameId;

  @override
  @protected
  String get chatReportResource => 'game/$chatId';

  @override
  @protected
  bool get chatIsPublic => true;

  @override
  Future<TvGameState> build() async {
    ref.onDispose(() {
      _socketSubscription?.cancel();
      _reloadRetryTimer?.cancel();
      _reloadId++;
      _moveOnTimer?.cancel();
    });

    // [ref] is the notifier's current one: after a rebuild it belongs to the build that replaced
    // this one, which [onFocusRegained] starts while this one is still waiting.
    final buildRef = ref;
    final data = await _fetchRound();
    final newState = TvGameState(
      game: data.game,
      stepCursor: data.game.steps.length - 1,
      orientation: params.orientation,
      chatState: _chatEnabled ? await initChat(data.game.chat) : null,
    );
    // A build that was replaced has its result ignored, and must not hold a socket.
    if (buildRef.mounted) _connectWebsocket(data.socketVersion);
    return newState;
  }

  @override
  void onFocusRegained() {
    // No state to update: the build is still running, or failed.
    if (!state.hasValue || state.isLoading) {
      ref.invalidateSelf();
      return;
    }
    _reloadGame();
  }

  @override
  void onForegroundLost() {
    _socketSubscription?.cancel();
    _socketSubscription = null;
    _reloadRetryTimer?.cancel();
    _reloadId++;
  }

  Future<RoundData> _fetchRound() =>
      ref.read(gameRepositoryProvider).watchRound(params.gameId, params.orientation);

  /// Connects to the game's socket, to get the events that came after [version].
  void _connectWebsocket(int version) {
    _socketClient = ref
        .read(socketPoolProvider)
        .open(
          Uri(
            path: '/watch/${params.gameId}/${params.orientation.name}/v6',
            queryParameters: params.source.userId != null
                ? {'userTv': params.source.userId.toString()}
                : null,
          ),
          version: version,
          forceReconnect: true,
          onEventGapFailure: () {
            if (ref.mounted) _reloadGame();
          },
        );
    _socketSubscription?.cancel();
    _socketSubscription = _socketClient!.stream.listen(handleSocketEvent);
  }

  /// Fetches the game again and puts it in place of the current one, without losing the state of the
  /// screen.
  Future<void> _reloadGame() async {
    _reloadRetryTimer?.cancel();
    final reloadId = ++_reloadId;
    try {
      final data = await _fetchRound();
      if (!ref.mounted || reloadId != _reloadId || !state.hasValue) return;
      _applyRoundData(data);
    } catch (e, st) {
      if (!ref.mounted || reloadId != _reloadId) return;
      _logger.warning('Could not reload the game:', e, st);
      _reloadRetryTimer = Timer(_kReloadRetryDelay, _reloadGame);
    }
  }

  void _applyRoundData(RoundData data) {
    final curState = state.requireValue;
    final newGame = data.game;
    state = AsyncData(
      curState.copyWith(
        game: newGame,
        chatState: _chatEnabled ? refreshedChat(newGame.chat) : curState.chatState,
        stepCursor: curState.isReplaying
            ? curState.stepCursor.clamp(0, newGame.steps.length - 1)
            : newGame.steps.length - 1,
      ),
    );
    // The subscription is cancelled while the app is in the background.
    if (_socketSubscription == null || _socketClient?.isDisposed == true) {
      _connectWebsocket(data.socketVersion);
    } else if (_socketClient!.setVersion(data.socketVersion)) {
      // The events the socket has gone past are not in this data: reconnecting brings them again.
      _socketClient!.connect();
    }
    // The game ended while the socket was down, and with it went the `tvSelect` that moved the
    // channel, or the user, on to the next game.
    if (newGame.finished &&
        !curState.game.finished &&
        (params.source.channel != null || params.source.userId != null)) {
      _moveOnFromFinishedGame();
    }
  }

  bool canGoBack() => state.mapOrNull(data: (d) => d.value.stepCursor > 0) ?? false;

  bool canGoForward() =>
      state.mapOrNull(data: (d) => d.value.stepCursor < d.value.game.steps.length - 1) ?? false;

  void toggleBoard() {
    if (state.hasValue) {
      final curState = state.requireValue;
      state = AsyncValue.data(curState.copyWith(orientation: curState.orientation.opposite));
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
        state = AsyncValue.data(curState.copyWith(stepCursor: curState.stepCursor - 1));
        _replayCurrentMove();
      }
    }
  }

  void goToMove(int index) {
    if (state.hasValue) {
      final curState = state.requireValue;
      if (index >= 0 && index < curState.game.steps.length) {
        state = AsyncValue.data(curState.copyWith(stepCursor: index));
      }
    }
  }

  void _replayCurrentMove() {
    final current = state.requireValue;
    final move = current.game.stepAt(current.stepCursor).playedMove;
    ref.read(moveFeedbackServiceProvider).replayedMove(move);
  }

  @protected
  @override
  void updateChatState(ChatState newState) {
    state = AsyncValue.data(state.requireValue.copyWith(chatState: newState));
  }

  /// Fetches the game again, or moves on if the watched user now plays another one.
  Future<void> _reloadOrMoveOn() async {
    if (params.source.userId != null) {
      try {
        await ref.read(tvControllerProvider(params.source).notifier).resolveCurrentGame();
      } catch (e, st) {
        _logger.warning('Could not find the current game of the user:', e, st);
      }
      if (!ref.mounted || ref.read(tvControllerProvider(params.source)).value != params) return;
    }
    await _reloadGame();
  }

  /// Looks up the next game of the channel or user, after the watched game ended while the socket
  /// was down.
  ///
  /// Right after a game ends, the lookup may still return it: it is tried again, 3 s apart, until
  /// the TV moves on (which disposes this controller) or a few attempts have been made.
  void _moveOnFromFinishedGame([int attempt = 1]) {
    if (!ref.mounted) return;
    unawaited(
      ref
          .read(tvControllerProvider(params.source).notifier)
          .resolveCurrentGame()
          .catchError((_) {})
          .whenComplete(() {
            if (!ref.mounted || attempt >= 5) return;
            _moveOnTimer?.cancel();
            _moveOnTimer = Timer(
              const Duration(seconds: 3),
              () => _moveOnFromFinishedGame(attempt + 1),
            );
          }),
    );
  }

  @protected
  @override
  void handleSocketEvent(SocketEvent event) {
    super.handleSocketEvent(event);

    if (!state.hasValue) {
      return;
    }

    switch (event.topic) {
      // The server could not send the events that were missed, or the watched user started a game.
      case 'resync':
      case 'rematchTaken':
        _reloadOrMoveOn();
      case 'reload':
        if (event.data case {'t': final String topic, 'd': final Object? data}) {
          handleSocketEvent(SocketEvent(topic: topic, data: data));
        } else {
          _reloadGame();
        }
      case 'crowd':
        final data = event.data as Map<String, dynamic>;
        final watcherData = data['watchers'];
        if (watcherData != null && watcherData is Map<String, dynamic>) {
          final nb = watcherData['nb'] as int? ?? 0;
          final users =
              (watcherData['users'] as List<dynamic>?)?.map((e) => e.toString()).toIList() ??
              const IList.empty();
          state = AsyncData(state.requireValue.copyWith(nbWatchers: nb, watcherNames: users));
        }
      case 'usi':
        final curState = state.requireValue;
        final data = MoveEvent.fromJson(event.data as Map<String, dynamic>);
        // The move is already on the board, or one before it is not.
        if (data.ply != curState.game.lastPly + 1) {
          if (data.ply > curState.game.lastPly) _reloadGame();
          return;
        }
        final lastPos = curState.game.lastPosition;
        final (newPos, playedMove) = lastPos.playMove(MoveOrDrop.parse(data.usi)!);
        final newStep = GameStep(playedMove: playedMove, position: newPos);

        TvGameState newState = curState.copyWith(
          game: curState.game.copyWith(steps: curState.game.steps.add(newStep)),
        );

        if (newState.game.clock != null && data.clock != null) {
          newState = newState.copyWith.game.clock!(
            sente: data.clock!.sente,
            gote: data.clock!.gote,
            lag: data.clock!.lag,
            at: data.clock!.at,
          );
        }
        if (!curState.isReplaying) {
          newState = newState.copyWith(stepCursor: newState.stepCursor + 1);

          ref.read(moveFeedbackServiceProvider).replayedMove(playedMove);
        }

        state = AsyncData(newState);

      case 'endData':
        final endData = GameEndEvent.fromJson(event.data as Map<String, dynamic>);
        final curState = state.requireValue;

        TvGameState newState = curState.copyWith(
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
            at: DateTime.now(),
            lag: null,
          );
        }
        state = AsyncData(newState);

      case 'tvSelect':
        final json = event.data as Map<String, dynamic>;
        final eventChannel = pick(json, 'channel').asTvChannelOrNull();
        if (eventChannel != null && eventChannel == params.source.channel) {
          final data = TvSelectEvent.fromJson(json);
          ref.read(tvControllerProvider(params.source).notifier).moveToNextGame((
            data.id,
            data.orientation,
          ));
        }
    }
  }
}

@freezed
sealed class const TvGameState._() with _$TvGameState, ChatMixinState {
  const factory({
    required PlayableGame game,
    required int stepCursor,
    required Side orientation,
    ChatState? chatState,
    @Default(0) int nbWatchers,
    @Default(IList<String>.empty()) IList<String> watcherNames,
  }) = _TvGameState;

  bool get isReplaying => stepCursor < game.steps.length - 1;

  Side? get activeClockSide {
    if (game.clock == null) {
      return null;
    }

    return game.status == GameStatus.started && game.bothPlayersHavePlayed
        ? game.lastPosition.turn
        : null;
  }

  @override
  bool get chatEnabled => chatState != null;
}
