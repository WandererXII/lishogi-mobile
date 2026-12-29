import 'dart:async';

import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_offer.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_repository.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:logging/logging.dart';

part 'lobby_controller.freezed.dart';

/// Something about the user's own offer that the lobby has to tell them.
sealed class const LobbyNotice();

/// The server removed the offer, or the user left the lobby, which cancels it.
class const LobbyOfferDropped() extends LobbyNotice;

/// The game could not be offered, for the [reason] given by the server, if any.
class const LobbyOfferFailed([final String? reason]) extends LobbyNotice;

@freezed
sealed class const LobbyState._() with _$LobbyState {
  const factory({
    /// The real time games on offer, null until the server lists them.
    IList<LobbyOffer>? hooks,

    /// Incremented when the list of correspondence seeks changed on the server.
    @Default(0) int seeksRevision,

    /// The offer of the user that is being sent to the server.
    GameSeek? pending,

    /// The game that just started from an offer, until the view opens it.
    GameFullId? startedGame,

    /// What to tell the user, until the view shows it.
    LobbyNotice? notice,
  }) = _LobbyState;

  /// The real time game that the user offers, null if there is none.
  LobbyOffer? get myHook => hooks?.where((hook) => hook.isMyHook).firstOrNull;

  /// Whether the user waits for an opponent in real time, which leaving the lobby puts an end to.
  bool get hasRealTimeOffer => myHook != null || pending?.clock != null;
}

/// The lobby of the server: the games that players offer, and the one that the user does.
///
/// As on the website, a real time offer (a hook) lives as long as the lobby socket of its owner, so
/// leaving the lobby cancels it. The socket is only open between [enter] and [leave].
final lobbyControllerProvider = NotifierProvider<LobbyController, LobbyState>(
  LobbyController.new,
  name: 'LobbyControllerProvider',
);

class LobbyController() extends Notifier<LobbyState> {
  static final socketUri = Uri(path: '/lobby/socket/v5');

  /// How often to look after the connection, and to ask again for the hooks when there are none.
  static const refreshInterval = Duration(seconds: 15);

  static const _connectionTimeout = Duration(seconds: 10);

  /// How long the server can take to tell what became of an offer, on the socket.
  static const _answerTimeout = Duration(seconds: 3);

  final _logger = Logger('LobbyController');

  SocketClient? _client;
  StreamSubscription<SocketEvent>? _eventSubscription;
  StreamSubscription<void>? _connectionSubscription;
  Timer? _refreshTimer;
  Timer? _answerTimer;

  /// Whether the server took an offer, but neither listed it nor started its game in time.
  bool _isAnswerOverdue = false;

  /// Identifies the last offer made, so that the end of an older one is ignored.
  int _offerId = 0;

  /// Whether leaving the lobby cancelled the offer of the user, who is told so when they come back.
  bool _wasCancelledByLeaving = false;

  @override
  LobbyState build() {
    ref.onDispose(_close);
    return const LobbyState();
  }

  /// Opens the lobby, unless it is.
  void enter() {
    if (_client == null) {
      final client = _client = ref.read(socketPoolProvider).open(socketUri);
      _eventSubscription = client.stream.listen(_onEvent);
      _connectionSubscription = client.connectedStream.listen((_) => _requestHooks());
      _refreshTimer = Timer.periodic(refreshInterval, (_) => _refresh());
      // It may still be connected from a moment ago.
      if (client.nbConnectionSuccess > 0) _requestHooks();
    }
    if (_wasCancelledByLeaving) {
      _wasCancelledByLeaving = false;
      state = state.copyWith(notice: const LobbyOfferDropped());
    }
  }

  /// Whether the lobby is open and its socket works.
  bool get isConnected => _client?.isConnected ?? false;

  /// Leaves the lobby, which cancels the real time offer of the user. A correspondence seek does not
  /// need the lobby: one that is being sent carries on.
  void leave() {
    if (_client == null) return;
    if (state.hasRealTimeOffer) {
      _wasCancelledByLeaving = true;
      _sendCancel();
    }
    final isSendingSeek = state.pending != null && state.pending!.clock == null;
    if (!isSendingSeek) _offerId++;
    _close();
    state = state.copyWith(hooks: null, pending: isSendingSeek ? state.pending : null);
  }

  /// Offers a game: the server starts it at once when a compatible one is on offer, and lists it
  /// otherwise. It replaces the previous real time offer of the user.
  ///
  /// Failures are told with [LobbyState.notice].
  Future<void> create(GameSeek seek) async {
    if (state.pending != null) return;
    if (!ref.read(isDeviceOnlineProvider)) {
      state = state.copyWith(notice: const LobbyOfferFailed());
      return;
    }

    // This offer is what the user wants now, whatever became of the previous one.
    _wasCancelledByLeaving = false;
    enter();
    _reopenSocket();
    final client = _client!;
    // Keeps the socket open until the server has the offer, even if the user leaves the lobby in the
    // meantime: the offer can only be cancelled there.
    final keepOpen = client.stream.listen((_) {});
    final offerId = ++_offerId;
    _stopWaiting();
    state = state.copyWith(pending: seek, notice: null);
    if (seek.clock != null) {
      unawaited(ref.read(recentGameSeekProvider.notifier).addSeek(seek));
    }

    try {
      // The server only keeps the hooks of the connected sockets, and tells the start of the game
      // there.
      await client.firstConnection.timeout(_connectionTimeout);
      final account = seek.ratingDelta != null ? await ref.read(accountProvider.future) : null;
      if (offerId != _offerId) return;

      await ref.withClient(
        (client) => LobbyRepository(client).createSeek(
          account != null ? seek.withRatingRangeOf(account) : seek,
          sri: ref.read(preloadedDataProvider).requireValue.sri,
        ),
      );
    } catch (e, st) {
      _logger.warning('Could not create the seek', e, st);
      if (!ref.mounted || offerId != _offerId) return;
      final reason = e is ServerException ? pick(e.jsonError, 'error').asStringOrNull() : null;
      state = state.copyWith(pending: null, notice: LobbyOfferFailed(reason));
      return;
    } finally {
      // Cancelled while the request was on its way. A newer offer has already replaced this one.
      if (ref.mounted && offerId != _offerId && seek.clock != null && state.pending == null) {
        _sendCancel(client);
      }
      unawaited(keepOpen.cancel());
    }

    if (!ref.mounted || offerId != _offerId) return;

    if (seek.clock == null) {
      state = state.copyWith(pending: null);
      _reloadSeeks();
    } else if (state.pending != null) {
      _answerTimer?.cancel();
      _answerTimer = Timer(_answerTimeout, () {
        _isAnswerOverdue = true;
        _requestHooks();
      });
    }
  }

  /// Cancels the real time offer of the user.
  void cancel() {
    _offerId++;
    _stopWaiting();
    _sendCancel();
    state = state.copyWith(pending: null, hooks: state.hooks?.removeWhere((hook) => hook.isMyHook));
  }

  /// Joins the game of another player. The server says nothing if it is gone.
  void join(LobbyOffer offer) =>
      _client?.send(offer.isRealTime ? 'join' : 'joinSeek', offer.id, noRetry: true);

  /// Cancels a correspondence seek of the user.
  void cancelSeek(LobbyOffer seek) => _client?.send('cancelSeek', seek.id, noRetry: true);

  /// Call when the view opened [LobbyState.startedGame].
  void onGameOpened() => state = state.copyWith(startedGame: null);

  /// Call when the view showed [LobbyState.notice].
  void onNoticeShown() => state = state.copyWith(notice: null);

  void _onEvent(SocketEvent event) {
    switch (event.topic) {
      case 'hooks':
        final hadOffer = state.myHook != null || _isAnswerOverdue;
        _setHooks(_parseHooks(event.data));
        // Lost while the socket was down.
        if (hadOffer && state.myHook == null) _onOfferDropped();
      case 'had':
        final added = _parseHooks([event.data]);
        _setHooks(
          [
            for (final hook in state.hooks ?? const IListConst<LobbyOffer>([]))
              if (added.every((other) => other.id != hook.id)) hook,
            ...added,
          ].lock,
        );
      case 'hrm':
        final ids = _splitIds(event.data);
        final hadOffer = state.myHook != null;
        _setHooks(state.hooks?.removeWhere((hook) => ids.contains(hook.id)));
        if (hadOffer && state.myHook == null && state.pending == null) {
          // Either it expired, or its game starts and the redirection is on its way.
          _answerTimer?.cancel();
          _answerTimer = Timer(_answerTimeout, () {
            if (state.myHook == null && state.pending == null) _onOfferDropped();
          });
        }
      case 'hli':
        final ids = _splitIds(event.data);
        final hooks = state.hooks;
        _setHooks(hooks?.removeWhere((hook) => !hook.isMyHook && !ids.contains(hook.id)));
      case 'reload_seeks':
        _reloadSeeks();
      case 'redirect':
        final fullId = pick(event.data, 'id').asGameFullIdOrNull();
        if (fullId == null) return;
        _offerId++;
        _stopWaiting();
        state = state.copyWith(
          startedGame: fullId,
          pending: null,
          hooks: state.hooks?.removeWhere((hook) => hook.isMyHook),
        );
    }
  }

  void _setHooks(IList<LobbyOffer>? hooks) {
    state = state.copyWith(hooks: hooks);
    if (state.myHook != null) {
      _stopWaiting();
      if (state.pending?.clock != null) state = state.copyWith(pending: null);
    }
  }

  void _onOfferDropped() {
    _stopWaiting();
    _offerId++;
    state = state.copyWith(pending: null, notice: const LobbyOfferDropped());
  }

  void _refresh() {
    _reopenSocket();
    if (state.hooks?.isEmpty ?? true) _requestHooks();
  }

  /// Gets the lobby socket back when another one took its place in the pool, for example to send a
  /// challenge from a sheet, and is done.
  void _reopenSocket() {
    final pool = ref.read(socketPoolProvider);
    if (pool.currentClient.route.path == kDefaultSocketRoute || state.pending != null) {
      pool.open(socketUri);
    }
  }

  void _requestHooks() => _client?.send('hookIn', null, noRetry: true);

  /// Not queued when the socket is down: the server drops the hook of a socket that left.
  void _sendCancel([SocketClient? client]) =>
      (client ?? _client)?.send('cancel', null, noRetry: true);

  void _reloadSeeks() => state = state.copyWith(seeksRevision: state.seeksRevision + 1);

  void _close() {
    _eventSubscription?.cancel();
    _connectionSubscription?.cancel();
    _refreshTimer?.cancel();
    _stopWaiting();
    _client = null;
  }

  void _stopWaiting() {
    _answerTimer?.cancel();
    _isAnswerOverdue = false;
  }

  /// Reads the hooks sent by the server, without those that this version of the app cannot read.
  IList<LobbyOffer> _parseHooks(dynamic data) {
    final hooks = <LobbyOffer>[];
    for (final json in data as List<dynamic>) {
      try {
        hooks.add(LobbyOffer.fromHookJson(json as Map<String, dynamic>));
      } catch (e, st) {
        _logger.warning('Could not read the hook $json', e, st);
      }
    }
    return hooks.lock;
  }
}

/// The ids of hooks, which the server sends glued together.
Set<String> _splitIds(dynamic data) {
  const idLength = 8;
  final ids = data as String;
  return {
    for (var i = 0; i + idLength <= ids.length; i += idLength) ids.substring(i, i + idLength),
  };
}
