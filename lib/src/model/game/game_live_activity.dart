import 'dart:async';
import 'dart:io';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:logging/logging.dart';

part 'game_live_activity.freezed.dart';

/// A player shown on the game Live Activity.
@freezed
sealed class const GameLiveActivityPlayer._() with _$GameLiveActivityPlayer {
  const factory({required String name, String? title, int? rating}) = _GameLiveActivityPlayer;

  factory fromPlayer(Player player) => GameLiveActivityPlayer(
    name: player.user?.name ?? player.name ?? 'Anonymous',
    title: player.user?.title,
    rating: player.rating,
  );

  Map<String, Object?> toJson() => {'name': name, 'title': title, 'rating': rating};
}

/// The static part of the game Live Activity, set when it starts.
///
/// Must match `GameActivityAttributes` in `ios/LichessWidgets/Game Live Activity/`.
@freezed
sealed class const GameLiveActivityAttributes._() with _$GameLiveActivityAttributes {
  const factory({
    required GameFullId gameFullId,
    required Side myColor,
    required GameLiveActivityPlayer sente,
    required GameLiveActivityPlayer gote,
  }) = _GameLiveActivityAttributes;

  /// Whether [game] gets a Live Activity: a real-time game, with a clock, that the user plays
  /// against a human.
  static bool isEligible(PlayableGame game) =>
      game.youAre != null && game.playable && game.clock != null && !game.hasAI;

  /// The attributes of [game], which must be [isEligible].
  factory fromGame(GameFullId gameFullId, PlayableGame game) {
    return GameLiveActivityAttributes(
      gameFullId: gameFullId,
      myColor: game.youAre!,
      sente: .fromPlayer(game.sente),
      gote: .fromPlayer(game.gote),
    );
  }

  Map<String, Object?> toJson() => {
    'gameFullId': gameFullId.value,
    'myColor': myColor.name,
    'sente': sente.toJson(),
    'gote': gote.toJson(),
  };
}

/// The result of a finished game, shown on the Live Activity.
enum GameLiveActivityResult() {
  senteWins,
  goteWins,
  draw,
  aborted,
}

/// The dynamic part of the game Live Activity.
///
/// Must match `GameActivityAttributes.ContentState` in `ios/LichessWidgets/Game Live Activity/`.
@freezed
sealed class const GameLiveActivityState._() with _$GameLiveActivityState {
  const factory({
    /// The SFEN of the board only.
    required String sfen,
    String? lastMove,

    /// The last move, in the notation the user prefers.
    String? lastMoveText,
    required Side turn,

    /// Remaining time as of [clockAt], that of the current period in byoyomi.
    required Duration senteClock,
    required Duration goteClock,
    required DateTime clockAt,

    /// Whether the clock of [turn] is running.
    required bool clockRunning,

    /// Whether the server's claim-victory rule can apply if the player leaves the game.
    required bool claimable,

    /// How long after the server counts the player as gone to warn them that they left the game, see
    /// [leftWarningDelayOf].
    Duration? leftWarningDelay,

    /// The result of the game, once it is over.
    GameLiveActivityResult? result,
  }) = _GameLiveActivityState;

  /// The state of [game], with the clock times read from the game's live clock at [now].
  factory fromGame(
    PlayableGame game, {
    required Duration senteClock,
    required Duration goteClock,
    required DateTime now,
    required MoveNotation notation,
  }) {
    final lastPosition = game.lastPosition;
    return GameLiveActivityState(
      sfen: makeBoardSfen(lastPosition.rule, lastPosition.board),
      lastMove: game.lastMove?.usi,
      lastMoveText: switch (game.lastMove) {
        final move? => moveText(notation, game.steps[game.steps.length - 2].position, move),
        null => null,
      },
      turn: lastPosition.turn,
      senteClock: senteClock,
      goteClock: goteClock,
      clockAt: now,
      // Same rule as the game clock, see [PlayableGame.activeClockSide].
      clockRunning: game.playable && game.clock != null && game.activeClockSide != null,
      claimable: isClaimable(game),
      leftWarningDelay: leftWarningDelayOf(game),
      result: resultOf(game),
    );
  }

  /// The result of [game], or null while it is playable.
  static GameLiveActivityResult? resultOf(PlayableGame game) {
    if (game.playable) return null;
    if (game.aborted) return .aborted;
    return switch (game.winner) {
      .sente => .senteWins,
      .gote => .goteWins,
      null => .draw,
    };
  }

  /// Whether the server would let the opponent claim victory if the user left [game] now, see
  /// `Game.forceResignable` in lishogi.
  static bool isClaimable(PlayableGame game) =>
      game.resignable &&
      game.clock != null &&
      !game.hasAI &&
      game.source != GameSource.friend &&
      _estimatedDuration(game) < _verySlowGame;

  /// How long after the server counts the user as gone from [game] to warn them that they left it:
  /// half the [claimGrace], so that the warning comes before the claim.
  ///
  /// Null to warn as soon as the app stops running: when no claim is possible, and in the fast
  /// games, where the grace is too short to wait for.
  static Duration? leftWarningDelayOf(PlayableGame game) =>
      isClaimable(game) && _estimatedDuration(game) >= _slowGame ? claimGrace(game) ~/ 2 : null;

  /// How long the server waits, once it counts the user as gone from [game], before letting the
  /// opponent claim victory, see `RoundSocket.povDisconnectTimeout` in lishogi.
  static Duration claimGrace(PlayableGame game) {
    final estimate = _estimatedDuration(game);
    final factor = estimate >= _verySlowGame
        ? 3
        : estimate >= _slowGame
        ? 2
        : 1;
    return const Duration(seconds: 40) * factor ~/ (game.me?.user != null ? 1 : 2);
  }

  static const _slowGame = Duration(minutes: 10);
  static const _verySlowGame = Duration(minutes: 25);

  static Duration _estimatedDuration(PlayableGame game) =>
      game.meta.estimatedDuration ?? Duration.zero;

  Map<String, Object?> toJson() => {
    'sfen': sfen,
    'lastMove': lastMove,
    'lastMoveText': lastMoveText,
    'turn': turn.name,
    'senteClock': senteClock.inMilliseconds,
    'goteClock': goteClock.inMilliseconds,
    'clockAt': clockAt.millisecondsSinceEpoch.toDouble(),
    'clockRunning': clockRunning,
    'claimable': claimable,
    'leftWarningDelay': leftWarningDelay?.inMilliseconds,
    'result': result?.name,
  };
}

/// State of a Live Activity, as reported by ActivityKit.
enum LiveActivityState() {
  active,
  ended,
  dismissed,
  stale,
  unknown,
}

/// The channel driving the game Live Activity, as a provider so tests can replace it.
final gameLiveActivityChannelProvider = Provider<GameLiveActivityChannel>(
  (ref) => GameLiveActivityChannel.instance,
  name: 'GameLiveActivityChannelProvider',
);

/// Drives the iOS game Live Activity through the `mobile.lichess.org/live_activity` channel.
///
/// Every method is a no-op returning `null`/`false` on other platforms.
class GameLiveActivityChannel._() {
  this {
    if (_isIOS) _channel.setMethodCallHandler(_handleCall);
  }

  static final instance = GameLiveActivityChannel._();

  static const _channel = MethodChannel('mobile.lichess.org/live_activity');

  static final _log = Logger('GameLiveActivity');

  static bool get _isIOS => Platform.isIOS;

  final _stateChanges = StreamController<({String id, LiveActivityState state})>.broadcast();

  /// Changes of an activity's state, e.g. [LiveActivityState.dismissed] when the user removes it.
  Stream<({String id, LiveActivityState state})> get stateChanges => _stateChanges.stream;

  /// Whether Live Activities are available (iOS 16.2+) and allowed by the user.
  Future<bool> isSupported() async {
    if (!_isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>('isSupported') ?? false;
    } on PlatformException catch (e, st) {
      _log.severe('isSupported failed', e, st);
      return false;
    }
  }

  /// Starts a new activity and returns its id, or `null` if it could not be started.
  ///
  /// Must be called while the app is in the foreground.
  Future<String?> start(GameLiveActivityAttributes attributes, GameLiveActivityState state) async {
    if (!_isIOS) return null;
    try {
      return await _channel.invokeMethod<String>('start', {
        'attributes': attributes.toJson(),
        'state': state.toJson(),
        'socketBackgroundTimeout': kDisconnectOnBackgroundTimeout.inMilliseconds,
      });
    } on PlatformException catch (e, st) {
      _log.severe('start failed', e, st);
      return null;
    }
  }

  Future<void> update(String id, GameLiveActivityState state) async {
    if (!_isIOS) return;
    try {
      await _channel.invokeMethod<void>('update', {'id': id, 'state': state.toJson()});
    } on PlatformException catch (e, st) {
      _log.severe('update failed', e, st);
    }
  }

  /// Ends the activity, showing [state] if given, and removes it after [dismissAfter].
  Future<void> end(
    String id, {
    GameLiveActivityState? state,
    Duration dismissAfter = Duration.zero,
  }) async {
    if (!_isIOS) return;
    try {
      await _channel.invokeMethod<void>('end', {
        'id': id,
        'state': state?.toJson(),
        'dismissAfter': dismissAfter.inMilliseconds,
      });
    } on PlatformException catch (e, st) {
      _log.severe('end failed', e, st);
    }
  }

  /// Tells whether the game socket is connected: the activity shows "Reconnecting" while it isn't.
  /// Lost in the background, it also dates the "You left the game" notification, as lila counts the
  /// player as gone from then on.
  Future<void> setConnected(bool connected) async {
    if (!_isIOS) return;
    try {
      await _channel.invokeMethod<void>('setConnected', {'connected': connected});
    } on PlatformException catch (e, st) {
      _log.severe('setConnected failed', e, st);
    }
  }

  /// Ends all game activities immediately.
  Future<void> endAll() async {
    if (!_isIOS) return;
    try {
      await _channel.invokeMethod<void>('endAll');
    } on PlatformException catch (e, st) {
      _log.severe('endAll failed', e, st);
    }
  }

  Future<void> _handleCall(MethodCall call) async {
    if (call.method != 'onActivityState') return;
    final args = (call.arguments as Map<Object?, Object?>).cast<String, Object?>();
    final state = LiveActivityState.values.asNameMap()[args['state']] ?? LiveActivityState.unknown;
    _stateChanges.add((id: args['id']! as String, state: state));
  }
}
