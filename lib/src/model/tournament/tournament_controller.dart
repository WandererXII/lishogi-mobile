import 'dart:async';

import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/chat/chat_mixin.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_repository.dart';
import 'package:lichess_mobile/src/model/tv/tv_socket_events.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:logging/logging.dart';

part 'tournament_controller.freezed.dart';

final _logger = Logger('TournamentController');

final tournamentControllerProvider = AsyncNotifierProvider.autoDispose
    .family<TournamentController, TournamentState, TournamentId>(
      TournamentController.new,
      name: 'TournamentControllerProvider',
    );

class TournamentController(final TournamentId id)
    extends AsyncNotifier<TournamentState>
    with ChatMixin<TournamentState> {
  StreamSubscription<SocketEvent>? _socketSubscription;

  SocketClient? _socketClient;

  // If we join/leave too often, the server blocks us from joining, see [TournamentMe.pauseDelay].
  // However, there's no "reload" event from the socket once we're able to join again,
  // so we manually have to set this timer to schedule a reload once we can join again.
  Timer? _pauseDelayTimer;

  Timer? _reloadTimer;

  // Reloads are frequent in fast tournaments and can overlap. Only the most recent
  // one is allowed to update the state, so a slower earlier response can't revert it.
  int _reloadGeneration = 0;

  static Uri socketUri(TournamentId id) => Uri(path: '/tournament/$id/socket/v1');

  SocketPool get _socketPool => ref.read(socketPoolProvider);

  @override
  @protected
  StringId get chatId => id;

  @override
  @protected
  String get chatReportResource => 'tournament/$id';

  @override
  @protected
  bool get chatIsPublic => true;

  @override
  Future<TournamentState> build() async {
    ref.onDispose(() {
      _socketSubscription?.cancel();
      _pauseDelayTimer?.cancel();
      _reloadTimer?.cancel();
    });

    final tournament = await ref.read(tournamentRepositoryProvider).getTournament(id);

    _socketClient = _socketPool.open(socketUri(id), version: tournament.socketVersion);
    _socketSubscription?.cancel();
    _socketSubscription = _socketClient!.stream.listen(handleSocketEvent);

    final countdown = tournament.timeToStart ?? tournament.timeToFinish;
    if (countdown != null && countdown.$1 > Duration.zero) {
      _reloadTimer?.cancel();
      _reloadTimer = Timer(countdown.$1, () {
        // we don't invalidate if the tournament screen is not focused (in that case the socket won't
        // be active) because riverpod would still reload the provider which would make the tournament
        // socket to open, effectively closing all other sockets (which we don't want).
        // riverpod 3.0 will mitigate this issue since off-screen providers will have their subscriptions
        // paused.
        if (state.hasValue && _socketClient?.isActive == true) {
          ref.invalidateSelf();
        }
      });
    }

    _watchFeaturedGameIfChanged(previous: null, current: tournament.featuredGame?.id);

    return TournamentState(
      tournament: tournament,
      chatState: await initChat(tournament.chat),
      currentGame: await _findCurrentGame(tournament.me, known: state.value?.currentGame),
    );
  }

  /// The game that the user has to play, [known] if there is not another one.
  Future<GameFullId?> _findCurrentGame(TournamentMe? me, {required GameFullId? known}) async {
    final gameId = me?.gameId;
    if (gameId == null || gameId == known?.gameId) return known;
    if (me?.fullId case final fullId?) return fullId;
    try {
      return await ref.read(gameRepositoryProvider).getFullId(gameId);
    } catch (e, st) {
      _logger.warning('Could not find the player of the game $gameId', e, st);
      return known;
    }
  }

  void reopenSocketIfNeeded() {
    // Don't interfere with a running [build] (the initial one, or one after an invalidation): it
    // opens the socket itself once the tournament is loaded.
    if (!state.hasValue || state.isLoading) {
      return;
    }
    // When another [TournamentScreen] for the same tournament is already in the route stack, this
    // provider is kept alive and [build] won't re-run, so the socket (closed by the game we
    // navigated through) isn't reopened by it. The screen must only call this while it is the top
    // route: it would otherwise take the socket from the screen on top of it.
    final currentClient = ref.read(socketPoolProvider).currentClient;
    if (currentClient.route != _socketClient?.route) {
      ref.invalidateSelf();
    }
  }

  void _watchFeaturedGameIfChanged({required GameId? previous, required GameId? current}) {
    if (current != null && previous != current) {
      _socketClient?.send('startWatching', current.value);
    }
  }

  void loadNextStandingsPage() {
    if (state.hasValue) {
      _loadPage(state.requireValue.standingsPage + 1);
    }
  }

  void loadPreviousStandingsPage() {
    if (state.hasValue) {
      _loadPage(state.requireValue.standingsPage - 1);
    }
  }

  void loadFirstStandingsPage() {
    _loadPage(1);
  }

  int _pageOf(int rank) => ((rank - 1) ~/ kStandingsPageSize) + 1;

  void loadLastStandingsPage() {
    if (state.hasValue) {
      _loadPage(_pageOf(state.requireValue.tournament.nbPlayers));
    }
  }

  void jumpToMyPage() {
    if (state.value?.tournament.me != null) {
      _loadPage(_pageOf(state.requireValue.tournament.me!.rank));
    }
  }

  Future<void> _loadPage(int page) async {
    if (!state.hasValue) {
      return;
    }

    final tournament = await ref
        .read(tournamentRepositoryProvider)
        .loadPage(state.requireValue.tournament, page);

    if (!ref.mounted || !state.hasValue) {
      return;
    }

    state = AsyncValue.data(state.requireValue.copyWith(tournament: tournament));
  }

  Future<void> _reload() async {
    _logger.fine('Refreshing tournament data');

    final generation = ++_reloadGeneration;

    if (!state.hasValue) {
      return;
    }

    final Map<String, dynamic> partialJson;
    try {
      partialJson = await ref
          .read(tournamentRepositoryProvider)
          .reload(state.requireValue.tournament);
    } catch (e, st) {
      // The next event asks for it again.
      _logger.warning('Could not refresh the tournament', e, st);
      return;
    }

    if (!ref.mounted || !state.hasValue || generation != _reloadGeneration) {
      return;
    }

    // Merge into the current state, not the snapshot captured before the request:
    // the socket may have delivered a newer SFEN in the meantime.
    final tournament = state.requireValue.tournament.updateFromPartialServerJson(partialJson);

    if (tournament.me?.pauseDelay != null) {
      _pauseDelayTimer?.cancel();
      _pauseDelayTimer = Timer(tournament.me!.pauseDelay!, () {
        _reload();
      });
    }

    _watchFeaturedGameIfChanged(
      previous: state.requireValue.featuredGame?.id,
      current: tournament.featuredGame?.id,
    );

    state = AsyncValue.data(state.requireValue.copyWith(tournament: tournament));

    final currentGame = await _findCurrentGame(
      tournament.me,
      known: state.requireValue.currentGame,
    );
    if (!ref.mounted || !state.hasValue || generation != _reloadGeneration) return;
    state = AsyncValue.data(state.requireValue.copyWith(currentGame: currentGame));
  }

  @protected
  @override
  void updateChatState(ChatState newState) {
    state = AsyncValue.data(state.requireValue.copyWith(chatState: newState));
  }

  @protected
  @override
  void handleSocketEvent(SocketEvent event) {
    super.handleSocketEvent(event);

    _logger.fine('Received socket event: $event');

    if (!state.hasValue) {
      return;
    }

    switch (event.topic) {
      case 'reload':
        _reload();

      // A game of the user begins.
      case 'redirect':
        final fullId = pick(event.data).asGameFullIdOrThrow();
        state = AsyncValue.data(state.requireValue.copyWith(currentGame: fullId));

      // The tournament was edited
      case 'reloadFull':
        ref.invalidateSelf();

      case 'sfen':
        final json = event.data as Map<String, dynamic>;
        final sfenEvent = SfenSocketEvent.fromJson(json);

        final oldState = state.requireValue;

        if (sfenEvent.id == oldState.featuredGame?.id) {
          state = AsyncValue.data(
            oldState.copyWith(
              tournament: oldState.tournament.copyWith(
                featuredGame: oldState.featuredGame!.copyWith(
                  sfen: sfenEvent.sfen,
                  lastMove: sfenEvent.lastMove,
                ),
              ),
            ),
          );
        }

      case 'arrangement':
        final arrangement = Arrangement.fromServerJson(event.data as Map<String, dynamic>);
        final oldState = state.requireValue;
        state = AsyncValue.data(
          oldState.copyWith(tournament: oldState.tournament.updateArrangement(arrangement)),
        );
    }
  }

  Future<void> joinOrLeave({TeamId? teamId, String? entryCode}) async {
    final state = this.state.value;
    if (state == null) {
      return;
    }

    if (state.canLeave) {
      await ref.read(tournamentRepositoryProvider).withdraw(state.id);
    } else {
      await ref
          .read(tournamentRepositoryProvider)
          .join(state.id, teamId: teamId, entryCode: entryCode);
    }
  }

  /// Suggests to play [arrangement] at [time], or takes the suggestion back.
  ///
  /// It is agreed if the opponent suggested the same time.
  void suggestTime(Arrangement arrangement, DateTime? time) {
    _socketClient?.send('arrangement-time', {
      'id': arrangement.id,
      't': ?time?.millisecondsSinceEpoch,
    });
  }

  // The actions of the organizer. The server answers with a `reload`.

  void answerCandidate(UserId userId, {required bool accept}) {
    _socketClient?.send('process-candidate', {'u': userId.value, 'v': accept});
  }

  /// Removes a player for good.
  void kickPlayer(UserId userId) {
    _socketClient?.send('player-kick', {'v': userId.value});
  }

  void setJoiningClosed(bool isClosed) {
    _socketClient?.send('close-joining', {'v': isClosed});
  }

  /// Takes back the points of the game of [arrangement], which can be played again.
  void annulResult(Arrangement arrangement) {
    if (arrangement.gameId case final gameId?) {
      _socketClient?.send('arrangement-annul', {'id': arrangement.id, 'gid': gameId.value});
    }
  }
}

@freezed
sealed class const TournamentState._() with _$TournamentState, ChatMixinState {
  const factory({
    required Tournament tournament,
    ChatState? chatState,

    /// The last game that the user had to play.
    GameFullId? currentGame,
  }) = _TournamentState;

  String get name => tournament.meta.fullName;
  TournamentId get id => tournament.id;

  FeaturedGame? get featuredGame => tournament.featuredGame;

  /// Whether the user can join, or come back after a pause.
  bool get canJoin =>
      tournament.me?.pauseDelay == null &&
      tournament.verdicts.accepted &&
      tournament.isFinished != true &&
      !tournament.isDenied &&
      (hasJoined ||
          !tournament.isFull &&
              !tournament.isClosed &&
              !(tournament.candidatesOnly && tournament.candidatesFull));

  /// Whether the user can leave: nobody leaves a round-robin or an organized tournament once it is
  /// started.
  bool get canLeave =>
      tournament.isFinished != true &&
      (tournament.isCandidate || joined && (tournament.isArena || tournament.isStarted != true));

  /// Whether the server will give a game to the user when there is an opponent.
  bool get isWaitingForPairing =>
      tournament.isArena && joined && tournament.isStarted == true && tournament.isFinished != true;

  int get standingsPage => tournament.standing?.page ?? 1;

  int get firstRankOfPage => (standingsPage - 1) * kStandingsPageSize + 1;
  bool get hasPreviousPage => standingsPage > 1;
  bool get hasNextPage =>
      tournament.isArena && tournament.nbPlayers > standingsPage * kStandingsPageSize;

  /// True if the user has joined the tournament.
  bool get hasJoined => tournament.me != null;

  /// True if the user has joined the tournament and is not withdrawn.
  bool get joined => tournament.me != null && tournament.me!.withdraw != true;

  bool get isSpectator =>
      tournament.isFinished == true || tournament.me == null || tournament.me!.withdraw == true;

  ChatOptions? get chatOptions => tournament.chat != null
      ? TournamentChatOptions(id: tournament.id, writeable: tournament.chat!.writeable)
      : null;

  @override
  bool get chatEnabled => chatOptions != null;
}
