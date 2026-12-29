import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:logging/logging.dart';

/// A provider for the [CreateGameService].
final createGameServiceProvider = Provider.autoDispose<CreateGameService>((Ref ref) {
  final service = CreateGameService(Logger('CreateGameService'), ref: ref);
  ref.onDispose(() {
    service.dispose();
  });
  return service;
}, name: 'CreateGameServiceProvider');

/// A service to create a new game from a challenge.
class CreateGameService(final Logger _log, {required final Ref ref}) {
  ChallengeRepository get challengeRepository => ref.read(challengeRepositoryProvider);

  /// The current challenge connection if we are creating a game from a challenge.
  (
    ChallengeId,
    StreamSubscription<void>, // socket connects events
    StreamSubscription<SocketEvent>, // socket events
    Completer<ChallengeResponse>,
  )?
  _challengeConnection;

  /// The current correspondence challenge connection
  (
    ChallengeId,
    StreamSubscription<void>, // socket connects events
    StreamSubscription<SocketEvent>, // socket events
  )?
  _correspondenceChallengeConnection;

  Timer? _challengePingTimer;

  /// Create a new challenge that is either open or a directed real-time challenge.
  Future<Challenge> newOpenOrRealTimeChallenge(ChallengeRequest challengeReq) async {
    assert(challengeReq.isOpenOrRealTime);

    if (_challengeConnection != null) {
      throw StateError('Already creating a challenge.');
    }

    return await challengeRepository.create(challengeReq);
  }

  /// Wait for a response to a [challenge].
  ///
  /// Will listen to the challenge socket and await the response from the destinated user.
  Future<ChallengeResponse> waitForChallengeResponse(Challenge challenge) {
    assert(challenge.isOpenOrRealTime);
    if (_challengeConnection != null) {
      throw StateError('Already creating a challenge.');
    }

    final keepAlive = ref.keepAlive();

    // ensure the pending connection is closed in any case
    final completer = Completer<ChallengeResponse>()
      ..future.whenComplete(() {
        keepAlive.close();
        dispose();
      });

    try {
      final socketPool = ref.read(socketPoolProvider);
      final socketClient = socketPool.open(
        Uri(path: '/challenge/${challenge.id}/socket/v5'),
        version: challenge.socketVersion,
      );

      _challengeConnection = (
        challenge.id,
        socketClient.connectedStream.listen((_) {
          socketClient.send('ping', null);
          _challengePingTimer?.cancel();
          _challengePingTimer = Timer.periodic(
            const Duration(seconds: 9),
            // Not queued while the socket is down: these say the user is still waiting *now*, and
            // the listener above sends a fresh one as soon as it is back up.
            (_) => socketClient.send('ping', null, noRetry: true),
          );
        }),
        socketClient.stream.listen((event) async {
          if (event.topic == 'reload') {
            try {
              final updatedChallenge = await challengeRepository.show(challenge.id);
              if (completer.isCompleted) return;
              if (updatedChallenge.status == ChallengeStatus.accepted) {
                // The game has the id of the challenge.
                final gameFullId =
                    updatedChallenge.gameFullId ??
                    await ref.read(gameRepositoryProvider).getFullId(GameId(challenge.id.value));
                if (completer.isCompleted) return;
                completer.complete(ChallengeResponseAccepted(gameFullId: gameFullId));
              } else if (updatedChallenge.status == ChallengeStatus.declined) {
                completer.complete(
                  ChallengeResponseDeclined(
                    challenge: challenge,
                    declineReason: updatedChallenge.declineReason,
                  ),
                );
              }
            } catch (e, st) {
              _log.warning('Failed to reload challenge', e, st);
            }
          }
        }),
        completer,
      );
    } catch (e, st) {
      _log.warning('Failed to create challenge socket, completing with error', e, st);
      // if the completer is not yet completed, complete it with an error
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
    }

    return completer.future;
  }

  /// Create a new correspondence challenge.
  ///
  /// It will wait a little bit in case of an immediate decline (e.g. bots), in that case a
  /// [ChallengeDeclineReason] will be returned.
  /// Otherwise, it means the challenge was created successfully.
  Future<ChallengeDeclineReason?> newCorrespondenceChallenge(ChallengeRequest challengeReq) async {
    assert(
      challengeReq.timeControl == ChallengeTimeControlType.correspondence ||
          challengeReq.timeControl == ChallengeTimeControlType.unlimited,
    );

    if (_correspondenceChallengeConnection != null) {
      throw StateError('Already creating a correspondence challenge.');
    }

    // ensure the pending connection is closed in any case
    final completer = Completer<ChallengeDeclineReason?>()..future.whenComplete(dispose);

    try {
      _log.info('Creating new correspondence|unlimited challenge');

      final challenge = await challengeRepository.create(challengeReq);

      final socketPool = ref.read(socketPoolProvider);
      final socketClient = socketPool.open(
        Uri(path: '/challenge/${challenge.id}/socket/v5'),
        version: challenge.socketVersion,
      );

      _correspondenceChallengeConnection = (
        challenge.id,
        socketClient.connectedStream.listen((_) {
          socketClient.send('ping', null);
          _challengePingTimer?.cancel();
          _challengePingTimer = Timer.periodic(
            const Duration(seconds: 9),
            // Not queued while the socket is down: these say the user is still waiting *now*, and
            // the listener above sends a fresh one as soon as it is back up.
            (_) => socketClient.send('ping', null, noRetry: true),
          );
        }),
        socketClient.stream.listen((event) async {
          if (event.topic == 'reload') {
            try {
              final updatedChallenge = await challengeRepository.show(challenge.id);
              if (updatedChallenge.status == ChallengeStatus.declined) {
                completer.complete(
                  updatedChallenge.declineReason ?? ChallengeDeclineReason.generic,
                );
              }
            } catch (e, st) {
              _log.warning('Failed to reload challenge', e, st);
            }
          }
        }),
      );

      // wait a bit to see if the challenge is declined immediately
      await Future<void>.delayed(const Duration(seconds: 1));
      // if the completer is not yet completed, complete it with null
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    } catch (e, st) {
      _log.warning('Failed to create challenge', e, st);
      // if the completer is not yet completed, complete it with an error
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
    }

    return await completer.future;
  }

  /// Cancel the current real-time challenge creation.
  Future<void> cancelChallenge() async {
    final id = _challengeConnection?.$1;
    if (id != null) {
      try {
        _log.info('Cancelling challenge');
        await challengeRepository.cancel(id);
        if (_challengeConnection != null && _challengeConnection!.$4.isCompleted == false) {
          _challengeConnection!.$4.complete(const ChallengeResponseCancelled());
        }
      } catch (e, st) {
        _log.warning('Failed to cancel challenge: $e', e, st);
        // The user has left anyway: without this, the pings would tell the opponent that somebody
        // waits, and no other challenge could be made.
        if (_challengeConnection case (final current, _, _, final completer)
            when current == id && !completer.isCompleted) {
          completer.complete(const ChallengeResponseCancelled());
        }
        rethrow;
      }
    }
  }

  /// Dispose the service.
  void dispose() {
    _challengePingTimer?.cancel();
    _challengeConnection?.$2.cancel();
    _challengeConnection?.$3.cancel();
    _challengeConnection = null;
    _correspondenceChallengeConnection?.$2.cancel();
    _correspondenceChallengeConnection?.$3.cancel();
    _correspondenceChallengeConnection = null;
  }
}
