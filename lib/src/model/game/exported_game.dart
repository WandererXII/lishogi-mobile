import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/json.dart';

part 'exported_game.freezed.dart';
part 'exported_game.g.dart';

/// A game fetched from the export API.
///
/// This usually represents a game that is finished and can be viewed by anyone, or accessed
/// offline.
/// It can also be an ongoing game that is not owned by the current user (e.g. a game of
/// a friend you're watching).
///
/// See [PlayableGame] for a game owned by the current user and that can be played unless finished.
@Freezed(fromJson: true, toJson: true)
sealed class const ExportedGame._()
    with BaseGame, _$ExportedGame, ServerGame, IndexableSteps
    implements ServerGame {
  @Assert('steps.isNotEmpty')
  factory({
    required GameId id,
    required GameMeta meta,
    // TODO refactor to not include this field
    required LightExportedGame data,
    @JsonKey(fromJson: stepsFromJson, toJson: stepsToJson) required IList<GameStep> steps,
    String? initialSfen,
    required GameStatus status,
    @JsonKey(defaultValue: GameSource.unknown, unknownEnumValue: GameSource.unknown)
    required GameSource source,
    Side? winner,

    /// The point of view of the current player or null if spectating.
    Side? youAre,
    required Player sente,
    required Player gote,
    IList<ExternalEval>? evals,
    IList<Duration>? clocks,
  }) = _ExportedGame;

  /// Create an exported game from the server API.
  ///
  /// Currently, those endpoints are supported:
  /// - GET /game/export/:id
  factory fromServerJson(Map<String, dynamic> json, {bool withBookmarked = false}) {
    return _archivedGameFromPick(pick(json).required(), withBookmarked: withBookmarked);
  }

  /// Create an exported game from a local storage JSON.
  factory fromJson(Map<String, dynamic> json) => _$ExportedGameFromJson(json);
}

/// A [LightExportedGame] associated with a point of view of a player.
typedef LightExportedGameWithPov = ({LightExportedGame game, Side pov});

/// A game exported from the API, with less data than [ExportedGame].
///
/// This is commonly used to display a list of games.
/// Endpoints that return this data:
/// - GET /api/games/user/:userId
/// - POST /games/export/_ids
@Freezed(fromJson: true, toJson: true)
sealed class const LightExportedGame._() with _$LightExportedGame {
  const factory({
    required GameId id,

    /// If the full game id is available, it means this is a game owned by the
    /// current logged in user.
    GameFullId? fullId,
    required bool rated,
    required Perf perf,
    required DateTime createdAt,
    required DateTime lastMoveAt,
    required GameStatus status,
    required Player sente,
    required Player gote,
    required Variant variant,
    GameSource? source,
    String? initialSfen,
    String? lastSfen,

    /// The moves in USI, separated by spaces.
    String? moves,
    @MoveConverter() MoveOrDrop? lastMove,
    Side? winner,
    ClockConfig? clock,
    int? daysPerTurn,
    bool? bookmarked,
    TournamentId? tournamentId,
  }) = _ExportedGameData;

  factory fromServerJson(
    Map<String, dynamic> json, {

    /// Whether to ask the server if the game is bookmarked
    bool withBookmarked = false,

    /// Whether it is already known that the game is bookmarked
    bool isBookmarked = false,
  }) {
    return _lightExportedGameFromPick(
      pick(json).required(),
      withBookmarked: withBookmarked,
      isBookmarked: isBookmarked,
    );
  }

  factory fromPick(RequiredPick pick, {bool withBookmarked = false, bool isBookmarked = false}) {
    return _lightExportedGameFromPick(
      pick,
      withBookmarked: withBookmarked,
      isBookmarked: isBookmarked,
    );
  }

  factory fromJson(Map<String, dynamic> json) => _$LightExportedGameFromJson(json);

  /// The first [count] moves, written in [notation].
  List<String> firstMovesText(MoveNotation notation, int count) => lineText(
    notation,
    // `initialSfen` alone is a function of dartshogi.
    switch (this.initialSfen) {
      final sfen? => positionFromSfen(sfen, rule: variant.rule),
      null => variant.initialPosition,
    },
    (moves ?? '').split(' ').take(count).map(MoveOrDrop.parse).nonNulls,
  );

  bool get isBookmarked => bookmarked == true;

  /// Whether the game was imported on the server, and thus not played on the site.
  bool get isImported => source?.isImport == true;

  String clockDisplay(AppLocalizations l10n) {
    return daysPerTurn != null
        ? l10n.nbDays(daysPerTurn!)
        : (clock ?? const ClockConfig.infinite()).display;
  }
}

IList<ExternalEval>? gameEvalsFromPick(RequiredPick pick) {
  return pick('analysis')
      .asListOrNull<ExternalEval>(
        (p0) => ExternalEval(
          cp: p0('eval').asIntOrNull(),
          mate: p0('mate').asIntOrNull(),
          bestMove: p0('best').asStringOrNull(),
          variation: p0('variation').asStringOrNull(),
          judgment: p0('judgment').letOrNull(
            (j) => (name: j('name').asStringOrThrow(), comment: j('comment').asStringOrThrow()),
          ),
        ),
      )
      ?.lock;
}

ExportedGame _archivedGameFromPick(RequiredPick pick, {bool withBookmarked = false}) {
  final data = _lightExportedGameFromPick(pick, withBookmarked: withBookmarked);
  final clocks = pick('clocks')
      .asListOrNull<Duration>((p0) => p0.asDurationFromCentiSecondsOrThrow());
  final initialSfen = pick('initialSfen').asStringOrNull();

  return ExportedGame(
    id: data.id,
    meta: GameMeta(
      createdAt: data.createdAt,
      variant: data.variant,
      perf: data.perf,
      rated: data.rated,
      clock: data.clock != null ? clockMetaOf(data.clock!) : null,
      daysPerTurn: data.daysPerTurn,
    ),
    source: data.source ?? GameSource.unknown,
    data: data,
    status: data.status,
    winner: data.winner,
    initialSfen: initialSfen,
    sente: data.sente,
    gote: data.gote,
    steps: _stepsFromMoves(
      pick('moves').asStringOrThrow(),
      start: initialSfen != null
          ? positionFromSfen(initialSfen, rule: data.variant.rule)
          : data.variant.initialPosition,
      startTime: data.clock?.startTime,
      clocks: clocks,
    ),
    clocks: clocks?.lock,
    evals: gameEvalsFromPick(pick),
  );
}

IList<GameStep> _stepsFromMoves(
  String moves, {
  required Position start,
  required Duration? startTime,
  required List<Duration>? clocks,
}) {
  Position position = start;
  Duration? senteClock = clocks != null ? startTime : null;
  Duration? goteClock = senteClock;
  final steps = [
    GameStep(position: position, archivedSenteClock: senteClock, archivedGoteClock: goteClock),
  ];
  final usis = moves.split(' ').where((usi) => usi.isNotEmpty);
  for (final (index, usi) in usis.indexed) {
    final side = position.turn;
    // The server only sends correct moves.
    final (next, playedMove) = position.playMove(MoveOrDrop.parse(usi)!);
    position = next;
    final clock = clocks?.elementAtOrNull(index);
    if (clock != null) {
      if (side == Side.sente) {
        senteClock = clock;
      } else {
        goteClock = clock;
      }
    }
    steps.add(
      GameStep(
        playedMove: playedMove,
        position: position,
        archivedSenteClock: senteClock,
        archivedGoteClock: goteClock,
      ),
    );
  }
  return IList(steps);
}

LightExportedGame _lightExportedGameFromPick(
  RequiredPick pick, {
  bool withBookmarked = false,
  bool isBookmarked = false,
}) {
  return LightExportedGame(
    id: pick('id').asGameIdOrThrow(),
    fullId: pick('fullId').asGameFullIdOrNull(),
    source: pick('source')
        .letOrNull((pick) => GameSource.nameMap[pick.asStringOrThrow()] ?? GameSource.unknown),
    rated: pick('rated').asBoolOrThrow(),
    perf: pick('perf').asPerfOrThrow(),
    createdAt: pick('createdAt').asDateTimeFromMillisecondsOrThrow(),
    lastMoveAt: pick('lastMoveAt').asDateTimeFromMillisecondsOrThrow(),
    status: pick('status').asGameStatusOrThrow(),
    sente: pick('players', 'sente').letOrThrow(_playerFromUserGamePick),
    gote: pick('players', 'gote').letOrThrow(_playerFromUserGamePick),
    winner: pick('winner').asSideOrNull(),
    variant: pick('variant').asVariantOrThrow(),
    initialSfen: pick('initialSfen').asStringOrNull(),
    lastSfen: pick('lastSfen').asStringOrNull(),
    moves: pick('moves').asStringOrNull(),
    lastMove: pick('lastMove').asUsiMoveOrNull(),
    clock: pick('clock').letOrNull(ClockConfig.fromPick),
    daysPerTurn: pick('daysPerTurn').asIntOrNull(),
    bookmarked: isBookmarked
        ? true
        : withBookmarked
        ? pick('bookmarked').asBoolOrFalse()
        : null,
    tournamentId: pick('tournament').asTournamentIdOrNull(),
  );
}

Player _playerFromUserGamePick(RequiredPick pick) {
  return Player(
    user: pick('user').asLightUserOrNull(),
    name: pick('name').asStringOrNull(),
    rating: pick('rating').asIntOrNull(),
    provisional: pick('provisional').asBoolOrNull(),
    ratingDiff: pick('ratingDiff').asIntOrNull(),
    aiLevel: pick('aiLevel').asIntOrNull(),
    berserk: pick('berserk').asBoolOrNull(),
    analysis: pick('analysis').letOrNull(PlayerAnalysis.fromPick),
  );
}
