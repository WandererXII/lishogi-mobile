import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/bearer.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/correspondence/correspondence_game_storage.dart';
import 'package:lichess_mobile/src/model/correspondence/offline_correspondence_game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/notifications/notifications.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/network/socket_host.dart';
import 'package:lichess_mobile/src/service/notification_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart' show currentNavigatorKeyProvider;
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:logging/logging.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// A provider for [CorrespondenceService].
final correspondenceServiceProvider = Provider<CorrespondenceService>((Ref ref) {
  final service = CorrespondenceService(Logger('CorrespondenceService'), ref: ref);
  ref.onDispose(() => service.dispose());
  return service;
}, name: 'CorrespondenceServiceProvider');

/// Service that manages correspondence games.
class CorrespondenceService(final Logger _log, {required final Ref ref}) {
  StreamSubscription<ParsedLocalNotification>? _notificationResponseSubscription;
  StreamSubscription<ReceivedFcmMessage>? _fcmSubscription;

  void start() {
    _fcmSubscription = NotificationService.fcmMessageStream.listen((data) {
      final (message: fcmMessage, :fromBackground) = data;
      switch (fcmMessage) {
        case CorresGameUpdateFcmMessage(:final fullId, :final game):
          if (game != null) {
            _onServerUpdateEvent(fullId, game, fromBackground: fromBackground);
          }

        case _:
          break;
      }
    });

    _notificationResponseSubscription = NotificationService.responseStream.listen((data) {
      final (_, notification) = data;
      switch (notification) {
        case CorresGameUpdateNotification(:final fullId):
          _onNotificationResponse(fullId);
        case _:
          break;
      }
    });
  }

  void dispose() {
    _fcmSubscription?.cancel();
    _notificationResponseSubscription?.cancel();
  }

  /// Handles a notification response that caused the app to open.
  Future<void> _onNotificationResponse(GameFullId fullId) async {
    final context = ref.read(currentNavigatorKeyProvider).currentContext;
    if (context == null || !context.mounted) return;

    final rootNavState = Navigator.of(context, rootNavigator: true);
    if (rootNavState.canPop()) {
      rootNavState.popUntil((route) => route.isFirst);
    }

    Navigator.of(
      context,
      rootNavigator: true,
    ).push(GameScreen.buildRoute(source: ExistingGameSource(fullId)));
  }

  /// Syncs offline correspondence games with the server.
  Future<void> syncGames() async {
    if (_authUser == null) {
      return;
    }

    _log.info('Syncing correspondence games...');

    await playRegisteredMoves();

    final storedOngoingGames = await (await _storage).fetchOngoingGames(_authUser?.user.id);

    try {
      final gameRepository = ref.read(gameRepositoryProvider);
      final ongoingGames = await ref.read(ongoingGamesProvider.future);
      for (final sg in storedOngoingGames) {
        final game = ongoingGames.firstWhereOrNull((e) => e.id == sg.$2.id);
        if (game == null) {
          _log.info(
            'Deleting correspondence game ${sg.$2.id} because it is not present on the server anymore',
          );
          (await _storage).delete(sg.$2.id);
        }
      }

      final playableGames = await gameRepository.getMyGamesByIds(
        ISet(ongoingGames.map((e) => e.id)),
      );

      await Future.wait([
        for (final playableGame in playableGames)
          updateStoredGame(
            ongoingGames.firstWhere((e) => e.id == playableGame.id).fullId,
            playableGame,
          ),
      ]);
    } catch (e, st) {
      _log.warning('Failed to sync correspondence games', e, st);
    }
  }

  /// Plays correspondence moves that were registered while the user was offline.
  ///
  /// Returns a [Future] that completes with the number of moves played.
  Future<int> playRegisteredMoves() async {
    _log.info('Playing registered correspondence moves...');

    final games = await (await _storage)
        .fetchGamesWithRegisteredMove(_authUser?.user.id)
        .then((games) => games.map((e) => e.$2).toList());

    final channelFactory = ref.read(webSocketChannelFactoryProvider);
    final sri = ref.read(preloadedDataProvider).requireValue.sri;
    final wsHeaders = {
      'User-Agent': ref.read(userAgentProvider),
      if (_authUser != null) 'Authorization': 'Bearer ${signBearerToken(_authUser!.token)}',
    };

    int movesPlayed = 0;

    final resolver = ref.read(socketHostResolverProvider);

    for (final gameToSync in games) {
      final move = gameToSync.registeredMove;
      if (move == null) {
        continue;
      }
      WebSocketChannel? channel;
      StreamSubscription<SocketEvent>? streamSubscription;
      try {
        final RoundData(game: playableGame, :socketVersion) = await ref
            .read(gameRepositoryProvider)
            .getRound(gameToSync.fullId);

        if (!playableGame.playable || playableGame.lastPly != gameToSync.registeredMoveAtPly) {
          _log.info('Cannot play game ${gameToSync.id} move because its state has changed');
          await updateStoredGame(gameToSync.fullId, playableGame);
          continue;
        }

        // Resolved for each game, so that a failure moves the next ones to another host. The games
        // share one request for the socket domains, and the wait for it is capped.
        final host = await resolver.resolve();
        final uri = lichessWSUri(
          '/play/${gameToSync.fullId}/v6',
          queryParameters: {'sri': sri, 'v': socketVersion.toString()},
          host: host,
        );
        try {
          channel = await channelFactory.create(
            uri.toString(),
            headers: wsHeaders,
            timeout: const Duration(seconds: 5),
          );
        } catch (e) {
          if (isSocketHostFailure(e)) unawaited(resolver.reportFailure(host));
          rethrow;
        }

        final eventStream = channel.stream
            .where((e) => e != '0')
            .map((e) => SocketEvent.fromJson(jsonDecode(e as String) as Map<String, dynamic>));

        final Completer<void> movePlayedCompleter = Completer();

        streamSubscription = eventStream.listen((event) {
          if (event.topic != 'usi') return;
          final moveEvent = MoveEvent.fromJson(event.data as Map<String, dynamic>);
          // move acknowledged
          if (moveEvent.usi == move.usi && !movePlayedCompleter.isCompleted) {
            movePlayedCompleter.complete();
          }
        });

        _log.info('Playing move $move on game ${gameToSync.id} now...');
        channel.sink.add(
          jsonEncode({
            't': 'usi',
            'd': {'u': move.usi, 'p': playableGame.lastPly},
          }),
        );

        await movePlayedCompleter.future.timeout(const Duration(seconds: 3));
        movesPlayed++;

        await (await _storage).save(
          gameToSync.copyWith(registeredMove: null, registeredMoveAtPly: null),
        );
      } catch (e, st) {
        _log.severe('Failed to sync correspondence game ${gameToSync.id}', e, st);
      } finally {
        streamSubscription?.cancel();
        channel?.sink.close();
      }
    }

    return movesPlayed;
  }

  /// Handles a game update event from the server.
  Future<void> _onServerUpdateEvent(
    GameFullId fullId,
    PlayableGame game, {
    required bool fromBackground,
  }) async {
    await updateStoredGame(fullId, game);
  }

  /// Updates a stored correspondence game.
  Future<void> updateStoredGame(GameFullId fullId, PlayableGame game) async {
    return await (await ref.read(correspondenceGameStorageProvider.future)).save(
      OfflineCorrespondenceGame(
        id: game.id,
        fullId: fullId,
        meta: game.meta,
        rated: game.meta.rated,
        steps: game.steps,
        initialSfen: game.initialSfen,
        status: game.status,
        variant: game.meta.variant,
        perf: game.meta.perf,
        sente: game.sente,
        gote: game.gote,
        youAre: game.youAre,
        daysPerTurn: game.meta.daysPerTurn,
        clock: game.correspondenceClock,
        winner: game.winner,
      ),
    );
  }

  AuthUser? get _authUser => ref.read(authControllerProvider);

  Future<CorrespondenceGameStorage> get _storage =>
      ref.read(correspondenceGameStorageProvider.future);
}
