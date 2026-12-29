import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/chat/chat_message.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/json.dart';

part 'playable_game.freezed.dart';

/// A game that can be played or watched.
///
/// The [youAre] field is null if the game is being watched as a spectator, and
/// represents the side that the current player is playing as otherwise.
///
/// Typically used for a game in progress, or a finished game that is owned by
/// the current logged in player.
///
/// See also:
/// - [ExportedGame] for a game that is finished and not owned by the current user.
@freezed
sealed class const PlayableGame._()
    with BaseGame, _$PlayableGame, ServerGame, IndexableSteps
    implements ServerGame {
  @Assert('steps.isNotEmpty')
  factory({
    required GameId id,
    required GameMeta meta,
    required GameSource source,
    required IList<GameStep> steps,
    String? initialSfen,
    required GameStatus status,
    Side? winner,
    required Player sente,
    required Player gote,
    required bool moretimeable,
    required bool takebackable,
    IList<ExternalEval>? evals,
    IList<Duration>? clocks,

    /// The side that the current player is playing as. This is null if viewing
    /// the game as a spectator.
    Side? youAre,
    bool? bookmarked,
    ServerGamePrefs? prefs,
    PlayableClockData? clock,
    CorrespondenceClockData? correspondenceClock,
    CorrespondenceForecast? correspondenceForecast,
    bool? boosted,
    ({Duration idle, Duration timeToMove, DateTime movedAt})? expiration,
    ChatData? chat,

    /// The game id of the next game if a rematch has been accepted.
    GameId? rematch,
  }) = _PlayableGame;

  /// Create a playable game from the round data of the server.
  ///
  /// The endpoints that give it are:
  /// - GET /:gameFullId, for a player
  /// - GET /:gameId/:side, for a spectator
  /// - GET /api/mobile/my-games
  factory fromServerJson(Map<String, dynamic> json) {
    return _playableGameFromPick(pick(json).required());
  }

  Side get sideToMove => lastPosition.turn;

  SideClock? clockOf(Side side) => clock?.forSide(side);

  bool get hasAI => sente.isAI || gote.isAI;

  bool get imported => source == GameSource.import;

  /// Whether it is the current player's turn.
  bool get isMyTurn => sideToMove == youAre;

  bool get abortable => status == GameStatus.started && !bothPlayersHavePlayed && !meta.isMandatory;
  bool get resignable => playable && !abortable;

  /// Whether a draw can be offered: only chushogi knows draws by agreement.
  bool get drawable =>
      meta.variant == Variant.chushogi &&
      playable &&
      !abortable &&
      !(me?.offeringDraw == true) &&
      !hasAI;

  /// Whether adjourning the game can be offered. The server only accepts it in chushogi.
  bool get pausable =>
      meta.variant == Variant.chushogi &&
      !meta.isMandatory &&
      playable &&
      lastPly >= 20 &&
      !(me?.offeringPause == true) &&
      !hasAI;
  bool get rematchable =>
      (finished || (aborted && (!meta.rated || source != GameSource.lobby))) &&
      meta.tournament == null &&
      boosted != true;
  bool get canTakeback =>
      takebackable &&
      playable &&
      bothPlayersHavePlayed &&
      !(me?.proposingTakeback == true) &&
      !(opponent?.proposingTakeback == true);
  bool get canGiveTime => moretimeable && playable && clock != null;

  /// The side whose clock is ticking, or null if no clock is.
  ///
  /// The clock ticks once both players have moved, or earlier if the server says it runs.
  Side? get activeClockSide {
    if (clock == null && correspondenceClock == null) return null;
    if (status != GameStatus.started) return null;
    if (bothPlayersHavePlayed || clock?.running == true) return sideToMove;
    return null;
  }

  bool get canClaimWin =>
      opponent?.isGone == true && playable && youAre != null && !isMyTurn && resignable;

  bool get userAnalysable =>
      finished && steps.length > 4 || (playable && (clock == null || youAre == null));

  ExportedGame toExportedGame({required DateTime finishedAt}) {
    return ExportedGame(
      id: id,
      meta: meta,
      source: source,
      data: LightExportedGame(
        id: id,
        variant: meta.variant,
        lastMoveAt: finishedAt,
        lastSfen: lastPosition.sfen,
        lastMove: lastMove,
        createdAt: meta.createdAt,
        perf: meta.perf,
        rated: meta.rated,
        winner: winner,
        status: status,
        sente: sente,
        gote: gote,
        clock: meta.clock?.config,
      ),
      initialSfen: this.initialSfen,
      steps: steps,
      status: status,
      winner: winner,
      sente: sente,
      gote: gote,
      youAre: youAre,
      evals: evals,
      clocks: clocks,
    );
  }
}

@freezed
sealed class const PlayableClockData._() with _$PlayableClockData {
  const factory({
    required bool running,
    required SideClock sente,
    required SideClock gote,

    /// The network lag of the clock.
    ///
    /// Will be sent along with move events.
    required Duration? lag,

    /// The time when the clock event was received.
    required DateTime at,
  }) = _PlayableClockData;

  SideClock forSide(Side side) => side == Side.sente ? sente : gote;
}

PlayableGame _playableGameFromPick(RequiredPick pick) {
  final gamePick = pick('game').required();
  final meta = _playableGameMetaFromPick(pick);
  final initialSfen = gamePick('initialSfen').asStringOrNull();
  // Whoever watches a game sees it from the side of `player`, but does not play it.
  final side = pick('player', 'color').asSideOrThrow();
  final isSpectator = pick('player', 'spectator').asBoolOrFalse();
  final player = pick('player').letOrThrow(_playerFromPick);
  final opponent = pick('opponent').letOrThrow(_playerFromPick);

  Position position = initialSfen != null
      ? positionFromSfen(initialSfen, rule: meta.variant.rule)
      : meta.variant.initialPosition;

  // The moves are all it takes: positions, plies, captures and checks are worked out here.
  final moves =
      pick('usis').asListOrNull((usi) => usi.asUsiMoveOrThrow()) ??
      // The round of a notification only has `steps`, whose first one is the initial position.
      pick('steps').asListOrThrow((step) => step('usi').asUsiMoveOrNull()).nonNulls;

  final steps = [GameStep(position: position)];
  for (final move in moves) {
    final (next, playedMove) = position.playMove(move);
    position = next;
    steps.add(GameStep(playedMove: playedMove, position: position));
  }

  return PlayableGame(
    id: gamePick('id').asGameIdOrThrow(),
    meta: meta,
    source:
        gamePick('source').letOrNull((pick) => GameSource.nameMap[pick.asStringOrThrow()]) ??
        GameSource.unknown,
    initialSfen: initialSfen,
    steps: steps.toIList(),
    sente: side == Side.sente ? player : opponent,
    gote: side == Side.gote ? player : opponent,
    clock: pick('clock').letOrNull(_playableClockDataFromPick),
    correspondenceClock: pick('correspondence').letOrNull(_correspondenceClockDataFromPick),
    correspondenceForecast: pick('forecast', 'steps').letOrNull(_correspondenceForecastFromPick),
    status: gamePick('status').asGameStatusOrThrow(),
    winner: gamePick('winner').asSideOrNull(),
    boosted: gamePick('boosted').asBoolOrNull(),
    moretimeable: pick('moretimeable').asBoolOrFalse(),
    takebackable: pick('takebackable').asBoolOrFalse(),
    youAre: isSpectator ? null : side,
    prefs: isSpectator ? null : pick('pref').letOrNull(_gamePrefsFromPick),
    bookmarked: pick('bookmarked').asBoolOrNull(),
    expiration: pick('expiration').letOrNull((it) {
      final idle = it('idleMillis').asDurationFromMilliSecondsOrThrow();
      return (
        idle: idle,
        timeToMove: it('millisToMove').asDurationFromMilliSecondsOrThrow(),
        movedAt: DateTime.now().subtract(idle),
      );
    }),
    chat: pick('chat').letOrNull((p) => chatDataFromPick(p)),
    rematch: gamePick('rematch').asGameIdOrNull(),
  );
}

GameMeta _playableGameMetaFromPick(RequiredPick pick) {
  return GameMeta(
    createdAt: pick('game', 'createdAt').asDateTimeFromMillisecondsOrThrow(),
    rated: pick('game', 'rated').asBoolOrThrow(),
    perf: pick('game', 'perf').asPerfOrThrow(),
    variant: pick('game', 'variant').asVariantOrThrow(),
    clock: pick('clock').letOrNull(
      (it) => (
        config: ClockConfig.fromPick(it),
        emergency: it('emerg').asDurationFromSecondsOrNull(),
        moreTime: it('moretime').asDurationFromSecondsOrNull(),
      ),
    ),
    daysPerTurn: pick('correspondence').letOrNull((it) => it('daysPerTurn').asIntOrThrow()),
    isSimul: pick('simul').value != null,
    tournament: pick('tournament').letOrNull(_tournamentMetaFromPick),
  );
}

TournamentMeta _tournamentMetaFromPick(RequiredPick pick) => TournamentMeta(
  id: pick('id').asTournamentIdOrThrow(),
  name: pick('name').asStringOrThrow(),
  format: TournamentFormat.nameMap[pick('format').asStringOrNull() ?? ''] ?? TournamentFormat.arena,
  clock: pick('secondsToFinish')
      .letOrNull((it) => (timeLeft: it.asDurationFromSecondsOrThrow(), at: DateTime.now())),
  berserkable: pick('berserkable').asBoolOrFalse(),
  ranks: pick('ranks')
      .letOrNull((p) => (sente: p('sente').asIntOrThrow(), gote: p('gote').asIntOrThrow())),
);

ServerGamePrefs _gamePrefsFromPick(RequiredPick pick) {
  return ServerGamePrefs(
    enablePremove: pick('enablePremove').asBoolOrFalse(),
    confirmResign: pick('confirmResign').asBoolOrFalse(),
    submitMove: pick('submitMove').asBoolOrFalse(),
    zenMode: Zen.fromInt(pick('zen').asIntOrNull() ?? 0),
  );
}

Player _playerFromPick(RequiredPick pick) {
  return Player(
    user: pick('user').asLightUserOrNull(),
    name: pick('name').asStringOrNull(),
    rating: pick('rating').asIntOrNull(),
    provisional: pick('provisional').asBoolOrNull(),
    ratingDiff: pick('ratingDiff').asIntOrNull(),
    aiLevel: pick('ai').asIntOrNull(),
    aiCode: pick('aiCode').asStringOrNull(),
    onGame: pick('onGame').asBoolOrNull(),
    isGone: pick('isGone').asBoolOrNull(),
    berserk: pick('berserk').asBoolOrNull(),
    offeringDraw: pick('offeringDraw').asBoolOrNull(),
    offeringRematch: pick('offeringRematch').asBoolOrNull(),
    offeringPause: pick('offeringPause').asBoolOrNull(),
    offeringResume: pick('offeringResume').asBoolOrNull(),
    proposingTakeback: pick('proposingTakeback').asBoolOrNull(),
  );
}

PlayableClockData _playableClockDataFromPick(RequiredPick pick) {
  return PlayableClockData(
    running: pick('running').asBoolOrThrow(),
    sente: SideClock(
      timeLeft: pick('sente').asDurationFromSecondsOrThrow(),
      spentPeriods: pick('sPeriods').asIntOrNull() ?? 0,
    ),
    gote: SideClock(
      timeLeft: pick('gote').asDurationFromSecondsOrThrow(),
      spentPeriods: pick('gPeriods').asIntOrNull() ?? 0,
    ),
    lag: pick('lag').asDurationFromCentiSecondsOrNull(),
    at: DateTime.now(),
  );
}

CorrespondenceClockData _correspondenceClockDataFromPick(RequiredPick pick) {
  return CorrespondenceClockData(
    sente: pick('sente').asDurationFromSecondsOrThrow(),
    gote: pick('gote').asDurationFromSecondsOrThrow(),
    resetId: DateTime.now().millisecondsSinceEpoch,
  );
}

CorrespondenceForecast _correspondenceForecastFromPick(RequiredPick pick) => IList(
  pick.asListOrThrow((line) => IList(line.asListOrThrow((step) => step('usi').asUsiMoveOrThrow()))),
);
