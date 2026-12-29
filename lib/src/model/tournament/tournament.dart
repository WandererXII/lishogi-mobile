import 'package:collection/collection.dart' show IterableExtension;
import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart' show TournamentFormat;
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:logging/logging.dart';

part 'tournament.freezed.dart';

final _logger = Logger('Tournament');

enum TournamentFreq() implements Comparable<TournamentFreq> {
  hourly,
  daily,
  eastern,
  weekly,
  weekend,
  monthly,
  shield,
  yearly,
  unique;

  static final IMap<String, TournamentFreq> nameMap = IMap(TournamentFreq.values.asNameMap());

  @override
  int compareTo(TournamentFreq other) {
    return values.indexOf(other).compareTo(values.indexOf(this));
  }
}

enum TournamentStatus(final int id) {
  created(10),
  started(20),
  finished(30);

  factory fromId(int id) => values.lastWhere((s) => s.id <= id, orElse: () => .created);
}

typedef TournamentLists = ({
  IList<LightTournament> started,
  IList<LightTournament> created,
  IList<LightTournament> finished,
});

/// The user in a tournament.
///
/// The server gives the [gameId] of the game to play, but not always the [fullId] to play it.
typedef TournamentMe = ({
  int rank,
  GameId? gameId,
  GameFullId? fullId,
  bool? withdraw,
  Duration? pauseDelay,
});

/// The names of the [teams] that play each other.
typedef TeamBattleData = ({IMap<TeamId, String> teams, int nbLeaders, IList<TeamId>? joinWith});

const int kStandingsPageSize = 10;
typedef StandingPage = ({int page, IList<StandingPlayer> players});

@freezed
sealed class const TournamentMeta._() with _$TournamentMeta {
  const factory({
    required String createdBy,
    required String fullName,
    @Default(TournamentFormat.arena) TournamentFormat format,

    /// Null for a correspondence tournament, see [daysPerTurn].
    required ClockConfig? clockConfig,
    int? daysPerTurn,
    required bool rated,
    @Default(false) bool hasMaxRating,
    required Duration duration,
    required Perf perf,
    required TournamentFreq? freq,
    required Variant variant,

    /// Whether a password is needed to join.
    @Default(false) bool isPrivate,
    TeamBattleData? teamBattle,
  }) = _TournamentMeta;

  factory fromServerJson(Map<String, Object?> json) =>
      _tournamentMetaFromPick(pick(json).required());
}

TournamentMeta _tournamentMetaFromPick(RequiredPick pick) {
  final variant = pick('variant').asVariantOrThrow();
  final hasClock = pick('clock', 'limit').value != null;
  return TournamentMeta(
    fullName: pick('fullName').asStringOrThrow(),
    format: TournamentFormat.nameMap[pick('system').asStringOrThrow()] ?? .arena,
    clockConfig: hasClock ? pick('clock').letOrThrow(ClockConfig.fromPick) : null,
    daysPerTurn: pick('clock', 'days').asIntOrNull(),
    rated: pick('rated').asBoolOrThrow(),
    createdBy: pick('createdBy').asStringOrThrow(),
    hasMaxRating: pick('hasMaxRating').asBoolOrFalse(),
    duration: pick('minutes').asDurationFromMinutesOrThrow(),
    perf: Perf.of(variant, hasClock: hasClock),
    freq: pick(
      'schedule',
      'freq',
    ).letOrNull((pick) => TournamentFreq.nameMap[pick.asStringOrThrow()]),
    variant: variant,
    isPrivate: pick('private').asBoolOrFalse(),
    teamBattle: pick('teamBattle').asTeamBattleDataOrNull(),
  );
}

@freezed
sealed class const LightTournament._() with _$LightTournament {
  const factory({
    required TournamentId id,
    required TournamentMeta meta,
    required TournamentStatus status,
    required int nbPlayers,
    required DateTime startsAt,
    required DateTime finishesAt,
    required LightUser? winner,
  }) = _LightTournament;

  factory fromServerJson(Map<String, Object?> json) =>
      _lightTournamentFromPick(pick(json).required());

  factory fromPick(RequiredPick pick) => _lightTournamentFromPick(pick);

  bool get isSystemTournament => meta.freq != null;
}

LightTournament _lightTournamentFromPick(RequiredPick pick) {
  return LightTournament(
    id: pick('id').asTournamentIdOrThrow(),
    meta: _tournamentMetaFromPick(pick),
    startsAt: pick('startsAt').asDateTimeFromMillisecondsOrThrow(),
    finishesAt: pick('finishesAt').asDateTimeFromMillisecondsOrThrow(),
    status: TournamentStatus.fromId(pick('status').asIntOrThrow()),
    nbPlayers: pick('nbPlayers').asIntOrThrow(),
    winner: pick('winner').asLightUserOrNull(),
  );
}

typedef Verdicts = ({IList<Verdict> list, bool accepted});

typedef Verdict = ({String condition, bool ok});

@freezed
sealed class const Tournament._() with _$Tournament {
  const factory({
    required TournamentId id,
    required TournamentMeta meta,
    required bool berserkable,
    required FeaturedGame? featuredGame,
    required String? description,
    required bool? isFinished,
    required bool? isStarted,
    required bool private,
    required (Duration, DateTime)? timeToStart,
    required (Duration, DateTime)? timeToFinish,
    required bool pairingsClosed,
    required TournamentMe? me,
    required int nbPlayers,
    required StandingPage? standing,
    required Verdicts verdicts,
    required int socketVersion,

    /// Whether only the players who are already in it can join.
    @Default(false) bool isClosed,
    @Default(false) bool isFull,

    /// Whether the organizer has to approve the new players, who are candidates until then.
    @Default(false) bool candidatesOnly,
    @Default(false) bool candidatesFull,

    /// Whether the user is waiting for the approval of the organizer, or was refused.
    @Default(false) bool isCandidate,
    @Default(false) bool isDenied,

    /// The number of players who did not leave, only given to the players of small arenas.
    int? nbActivePlayers,

    /// A saying about shogi, in Japanese and in English.
    ({String japanese, String english})? proverb,
    DateTime? startsAt,
    TournamentStats? stats,
    ChatData? chat,
    IList<TeamStanding>? teamStanding,

    /// The rank and the score of the team of the user, only given when there are many teams.
    TeamStanding? myTeam,

    /// The games being played between the best players of an arena.
    @Default(IListConst([])) IList<TournamentDuel> duels,

    /// The games to play in a tournament that is not an arena.
    ///
    /// Those of a round-robin are only there once something happened to them, see
    /// [arrangementBetween].
    @Default(IListConst([])) IList<Arrangement> arrangements,

    /// The users who ask to join, and those who may not. Only the organizer gets them.
    @Default(IListConst([])) IList<LightUser> candidates,
    @Default(IListConst([])) IList<LightUser> denied,

    /// The position the games start from, if it is not the usual one.
    ({String name, String sfen})? position,
  }) = _Tournament;

  bool get isArena => meta.format == .arena;

  bool isOrganizer(UserId? userId) => userId != null && meta.createdBy == userId.value;

  /// The game of a round-robin between two players, made up if nothing happened to it yet.
  Arrangement arrangementBetween(UserId a, UserId b) {
    final [user1, user2] = [a, b].sortedBy((id) => id.value);
    final id = '${this.id}/$user1;$user2';
    return arrangements.firstWhereOrNull((arrangement) => arrangement.id == id) ??
        Arrangement(id: id, user1: user1, user2: user2);
  }

  /// The arrangement with this [id], or null if there is none.
  Arrangement? arrangementById(String id) {
    if (arrangements.firstWhereOrNull((arrangement) => arrangement.id == id) case final found?) {
      return found;
    }
    if (meta.format != .robin) return null;
    return switch (id.split('/').last.split(';')) {
      [final user1, final user2] => arrangementBetween(UserId(user1), UserId(user2)),
      _ => null,
    };
  }

  StandingPlayer? playerOf(UserId? userId) =>
      standing?.players.firstWhereOrNull((player) => player.user.id == userId);

  factory fromServerJson(Map<String, Object?> json) {
    return _tournamentFromPick(pick(json).required());
  }

  Tournament updateFromPartialServerJson(Map<String, Object?> json) =>
      _updateTournamentFromPartialPick(this, pick(json).required());

  Tournament updateStandingsFromServerJson(Map<String, Object?> json) {
    return copyWith(standing: pick(json).asStandingPageOrThrow());
  }

  /// Adds [arrangement], or updates it if it is already there.
  Tournament updateArrangement(Arrangement arrangement) {
    final index = arrangements.indexWhere((a) => a.id == arrangement.id);
    return copyWith(
      arrangements: index == -1
          ? arrangements.add(arrangement)
          : arrangements.replace(index, arrangement),
    );
  }
}

Tournament _tournamentFromPick(RequiredPick pick) {
  return Tournament(
    id: pick('id').asTournamentIdOrThrow(),
    socketVersion: pick('socketVersion').asIntOrThrow(),
    meta: _tournamentMetaFromPick(pick),
    featuredGame: pick('featured').asFeaturedGameOrNull(),
    description: pick('description').asStringOrNull(),
    startsAt: pick('startsAt').letOrNull((p) => DateTime.parse(p.asStringOrThrow())),
    isFinished: pick('isFinished').asBoolOrNull(),
    isStarted: pick('isStarted').asBoolOrNull(),
    private: pick('private').asBoolOrFalse(),
    timeToStart: _timeToStartFromPick(pick),
    timeToFinish: pick('secondsToFinish')
        .letOrNull((p) => (p.asDurationFromSecondsOrThrow(), DateTime.now())),
    pairingsClosed: pick('pairingsClosed').asBoolOrFalse(),
    me: pick('me').asTournamentMeOrNull(),
    isClosed: pick('isClosed').asBoolOrFalse(),
    isFull: pick('isFull').asBoolOrFalse(),
    candidatesOnly: pick('candidatesOnly').asBoolOrFalse(),
    candidatesFull: pick('candidatesFull').asBoolOrFalse(),
    isCandidate: pick('isCandidate').asBoolOrFalse(),
    isDenied: pick('isDenied').asBoolOrFalse(),
    nbActivePlayers: pick('nbActivePlayers').asIntOrNull(),
    nbPlayers: pick('nbPlayers').asIntOrThrow(),
    standing: pick('standing').asStandingPageOrNull(),
    berserkable: pick('berserkable').asBoolOrFalse(),
    verdicts: pick('verdicts').asVerdictsOrThrow(),
    stats: pick('stats').letOrNull((p) => TournamentStats._fromPick(p)),
    chat: pick('chat').letOrNull((p) => chatDataFromPick(p)),
    position: pick('position', 'sfen').value == null
        ? null
        : pick('position').letOrNull(
            (p) => (name: p('name').asStringOrNull() ?? '', sfen: p('sfen').asStringOrThrow()),
          ),
    proverb: pick('proverb').letOrNull(
      (p) => (japanese: p('japanese').asStringOrThrow(), english: p('english').asStringOrThrow()),
    ),
    teamStanding: pick('teamStanding').asTeamStandingListOrNull(),
    myTeam: pick('myTeam').letOrNull(_teamStandingFromPick),
    duels: _duelsFromPick(pick('duels')),
    arrangements: _arrangementsFromPick(pick('standing', 'arrangements')),
    candidates: pick('candidates').asListOrEmpty((p) => p.asLightUserOrThrow()).toIList(),
    denied: pick('denied').asListOrEmpty((p) => p.asLightUserOrThrow()).toIList(),
  );
}

/// The time before the start, which the server gives as 0 for a tournament that is started.
(Duration, DateTime)? _timeToStartFromPick(RequiredPick pick) => pick('isStarted').asBoolOrFalse()
    ? null
    : pick('secondsToStart').letOrNull((p) => (p.asDurationFromSecondsOrThrow(), DateTime.now()));

Tournament _updateTournamentFromPartialPick(Tournament tournament, RequiredPick pick) {
  final newFeaturedGameId = pick('featured', 'id').asGameIdOrNull();
  return tournament.copyWith(
    // Sometimes a new SFEN comes in via the websocket, but the API reload response
    // still has the SFEN of the previous move, leading to sync issues.
    // So only copy the whole game here if it's a new ID.
    featuredGame: tournament.featuredGame?.id != newFeaturedGameId
        ? pick('featured').asFeaturedGameOrNull()
        : tournament.featuredGame,
    isFinished: pick('isFinished').asBoolOrNull(),
    isStarted: pick('isStarted').asBoolOrNull(),
    pairingsClosed: pick('pairingsClosed').asBoolOrFalse(),
    timeToStart: _timeToStartFromPick(pick),
    timeToFinish: pick('secondsToFinish')
        .letOrNull((p) => (p.asDurationFromSecondsOrThrow(), DateTime.now())),
    me: pick('me').asTournamentMeOrNull(),
    isClosed: pick('isClosed').asBoolOrFalse(),
    isFull: pick('isFull').asBoolOrFalse(),
    candidatesOnly: pick('candidatesOnly').asBoolOrFalse(),
    candidatesFull: pick('candidatesFull').asBoolOrFalse(),
    isCandidate: pick('isCandidate').asBoolOrFalse(),
    isDenied: pick('isDenied').asBoolOrFalse(),
    nbActivePlayers: pick('nbActivePlayers').asIntOrNull(),
    nbPlayers: pick('nbPlayers').asIntOrThrow(),
    standing: pick('standing').asStandingPageOrNull(),
    teamStanding: pick('teamStanding').asTeamStandingListOrNull(),
    myTeam: pick('myTeam').letOrNull(_teamStandingFromPick),
    duels: _duelsFromPick(pick('duels')),
    arrangements: _arrangementsFromPick(pick('standing', 'arrangements')),
    candidates: pick('candidates').asListOrEmpty((p) => p.asLightUserOrThrow()).toIList(),
    denied: pick('denied').asListOrEmpty((p) => p.asLightUserOrThrow()).toIList(),
  );
}

IList<Arrangement> _arrangementsFromPick(Pick pick) =>
    pick.asListOrEmpty((p) => Arrangement._fromPick(p.required())).toIList();

/// The points of a game that is won, drawn or lost.
typedef ArrangementPoints = ({int win, int draw, int loss});

const ArrangementPoints kDefaultArrangementPoints = (win: 3, draw: 2, loss: 1);

/// A game to play between two players of a tournament that is not an arena.
@freezed
sealed class const Arrangement._() with _$Arrangement {
  const factory({
    required String id,

    /// The players, null as long as they are not decided.
    required UserId? user1,
    required UserId? user2,
    String? name,

    /// The side of [user1], if it is decided.
    Side? side,
    GameId? gameId,

    /// The games whose result was annulled.
    @Default(IListConst([])) IList<GameId> annulledGameIds,
    GameStatus? status,
    UserId? winner,

    /// When the players agreed to play, or the organizer decided it.
    DateTime? scheduledAt,

    /// The times suggested by the players, until they agree on one.
    DateTime? suggestedAt1,
    DateTime? suggestedAt2,

    /// Whether the organizer decided the time.
    @Default(false) bool isTimeLocked,
    DateTime? startedAt,
    @Default(kDefaultArrangementPoints) ArrangementPoints points,
  }) = _Arrangement;

  factory fromServerJson(Map<String, Object?> json) => Arrangement._fromPick(pick(json).required());

  /// Whether the game is being played.
  bool get isOngoing =>
      gameId != null && (status == null || status!.value <= GameStatus.started.value);

  bool get isFinished => gameId != null && !isOngoing;

  bool isPlayer(UserId? userId) => userId != null && (userId == user1 || userId == user2);

  UserId? opponentOf(UserId userId) => userId == user1 ? user2 : user1;

  Side? sideOf(UserId userId) => userId == user1 ? side : side?.opposite;

  DateTime? suggestedBy(UserId userId) => userId == user1 ? suggestedAt1 : suggestedAt2;

  /// The points that the game gave to [userId], null as long as it is not finished.
  int? pointsOf(UserId? userId) => !isFinished || !isPlayer(userId)
      ? null
      : winner == null
      ? points.draw
      : winner == userId
      ? points.win
      : points.loss;

  factory _fromPick(RequiredPick pick) => Arrangement(
    id: pick('id').asStringOrThrow(),
    user1: pick('user1', 'id').asUserIdOrNull(),
    user2: pick('user2', 'id').asUserIdOrNull(),
    name: pick('name').asStringOrNull(),
    side: pick('color').asSideOrNull(),
    gameId: pick('gameId').asGameIdOrNull(),
    annulledGameIds: pick('prevGameIds').asListOrEmpty((p) => p.asGameIdOrThrow()).toIList(),
    status: pick('status').asGameStatusOrNull(),
    winner: pick('winner').asUserIdOrNull(),
    scheduledAt: pick('scheduledAt').asDateTimeFromMillisecondsOrNull(),
    suggestedAt1: pick('user1', 'scheduledAt').asDateTimeFromMillisecondsOrNull(),
    suggestedAt2: pick('user2', 'scheduledAt').asDateTimeFromMillisecondsOrNull(),
    isTimeLocked: pick('locked').asBoolOrFalse(),
    startedAt: pick('startedAt').asDateTimeFromMillisecondsOrNull(),
    points: (
      win: pick('points', 'w').asIntOrNull() ?? kDefaultArrangementPoints.win,
      draw: pick('points', 'd').asIntOrNull() ?? kDefaultArrangementPoints.draw,
      loss: pick('points', 'l').asIntOrNull() ?? kDefaultArrangementPoints.loss,
    ),
  );
}

/// A game being played between two of the best players of an arena.
typedef TournamentDuel = ({GameId id, TournamentDuelPlayer player1, TournamentDuelPlayer player2});

typedef TournamentDuelPlayer = ({LightUser user, int? rating, int? rank});

IList<TournamentDuel> _duelsFromPick(Pick pick) => pick
    .asListOrEmpty((duel) {
      final players = duel('p').asListOrEmpty(
        (p) => (
          user: LightUser(
            id: UserId.fromUserName(p('n').asStringOrThrow()),
            name: p('n').asStringOrThrow(),
            title: p('t').asStringOrNull(),
          ),
          rating: p('r').asIntOrNull(),
          rank: p('k').asIntOrNull(),
        ),
      );
      return switch (players) {
        [final player1, final player2] => (
          id: duel('id').asGameIdOrThrow(),
          player1: player1,
          player2: player2,
        ),
        _ => null,
      };
    })
    .nonNulls
    .toIList();

typedef StandingSheet = ({bool fire, IList<int> scores});

@freezed
sealed class const StandingPlayer._() with _$StandingPlayer {
  const factory({
    required LightUser user,
    required int rating,
    required bool provisional,
    required int score,
    required int rank,
    required StandingSheet sheet,
    required bool withdraw,

    /// Whether the organizer removed the player, whose points don't count anymore.
    @Default(false) bool isKicked,
    TeamId? teamId,
  }) = _StandingPlayer;
}

/// Reads a player of a standing.
///
/// Only arenas give a [rank]. In the others the server sends all the players, in no order.
StandingPlayer _standingPlayerFromPick(RequiredPick pick, {int? rank}) {
  return StandingPlayer(
    user: pick.asLightUserOrThrow(),
    rating: pick('rating').asIntOrThrow(),
    provisional: pick('provisional').asBoolOrFalse(),
    score: pick('score').asIntOrThrow(),
    rank: rank ?? pick('rank').asIntOrThrow(),
    sheet: (
      fire: pick('sheet', 'fire').asBoolOrFalse(),
      scores: pick('sheet', 'scores').asListOrEmpty(_sheetScoreFromPick).toIList(),
    ),
    withdraw: pick('withdraw').asBoolOrFalse(),
    isKicked: pick('kicked').asBoolOrFalse(),
    teamId: pick('team').asTeamIdOrNull(),
  );
}

@freezed
sealed class const TeamStanding._() with _$TeamStanding {
  const factory({
    required int rank,
    required TeamId id,
    required int score,
    required IList<TeamPlayer> players,
  }) = _TeamStanding;
}

@freezed
sealed class const TeamPlayer._() with _$TeamPlayer {
  const factory({required LightUser user, required int score}) = _TeamPlayer;
}

@freezed
sealed class const FeaturedPlayer._() with _$FeaturedPlayer {
  const factory({
    required LightUser user,
    required int? rank,
    required bool? berserk,
    required int? rating,
    required bool provisional,
  }) = _FeaturedPlayer;

  factory fromServerJson(Map<String, Object?> json) =>
      _featuredPlayerFromPick(pick(json).required());
}

FeaturedPlayer _featuredPlayerFromPick(RequiredPick pick) {
  return FeaturedPlayer(
    user: pick.asLightUserOrThrow(),
    rank: pick('rank').asIntOrNull(),
    berserk: pick('berserk').asBoolOrNull(),
    rating: pick('rating').asIntOrNull(),
    provisional: pick('provisional').asBoolOrFalse(),
  );
}

@freezed
sealed class const FeaturedGame._() with _$FeaturedGame {
  const factory({
    required GameId id,
    required FeaturedPlayer sente,
    required FeaturedPlayer gote,
    required Side orientation,
    required String sfen,
    required MoveOrDrop? lastMove,
  }) = _FeaturedGame;

  FeaturedPlayer playerOf(Side side) => side == Side.sente ? sente : gote;
}

FeaturedGame _featuredGameFromPick(RequiredPick pick) {
  return FeaturedGame(
    id: pick('id').asGameIdOrThrow(),
    sente: FeaturedPlayer.fromServerJson(pick('sente').asMapOrThrow()),
    gote: FeaturedPlayer.fromServerJson(pick('gote').asMapOrThrow()),
    orientation: pick('color').asSideOrThrow(),
    sfen: pick('sfen').asStringOrThrow(),
    lastMove: pick('lastMove').asUsiMoveOrNull(),
  );
}

@freezed
sealed class const TournamentStats._() with _$TournamentStats {
  const factory({
    required int nbMoves,
    required int nbGames,
    required int nbDraws,
    required int nbBerserks,
    required int nbGoteWins,
    required int nbSenteWins,
    required int averageRating,
  }) = _TournamentStats;

  factory fromServerJson(Map<String, Object?> json) =>
      TournamentStats._fromPick(pick(json).required());

  factory _fromPick(RequiredPick pick) {
    return TournamentStats(
      nbMoves: pick('moves').asIntOrThrow(),
      nbGames: pick('games').asIntOrThrow(),
      nbDraws: pick('draws').asIntOrThrow(),
      nbBerserks: pick('berserks').asIntOrThrow(),
      nbGoteWins: pick('goteWins').asIntOrThrow(),
      nbSenteWins: pick('senteWins').asIntOrThrow(),
      averageRating: pick('averageRating').asIntOrThrow(),
    );
  }

  int get drawRate => _rate(nbDraws);
  int get berserkRate => _rate(nbBerserks);
  int get goteWinRate => _rate(nbGoteWins);
  int get senteWinRate => _rate(nbSenteWins);

  int _rate(int nb) => nbGames == 0 ? 0 : (nb / nbGames * 100).round();
}

extension TournamentExtension on Pick {
  /// Reads a list of tournaments, without those that the app doesn't know how to read.
  IList<LightTournament> asTournamentListOrThrow() => asListOrThrow((p) {
    try {
      return LightTournament.fromPick(p);
    } on PickException catch (e) {
      _logger.warning('Skipping tournament: $e');
      return null;
    }
  }).nonNulls.toIList();

  Verdict asVerdictOrThrow() {
    final requiredPick = this.required();
    return (
      condition: requiredPick('condition').asStringOrThrow(),
      ok: requiredPick('verdict').asStringOrThrow() == 'ok',
    );
  }

  Verdicts asVerdictsOrThrow() {
    final requiredPick = this.required();
    return (
      list: requiredPick('list')
          .asListOrThrow((pick) => pick.asVerdictOrThrow())
          .where(
            // we don't want to show the condition specific to the bot players
            // since it makes no sense a a bot player use the app
            (v) => v.condition != 'Bot players are not allowed',
          )
          .toIList(),
      accepted: requiredPick('accepted').asBoolOrThrow(),
    );
  }

  TournamentMe? asTournamentMeOrNull() {
    if (value == null) return null;
    try {
      final requiredPick = this.required();
      return (
        rank: requiredPick('rank').asIntOrThrow(),
        gameId: requiredPick('gameId').asGameIdOrNull(),
        fullId: requiredPick('fullId').asGameFullIdOrNull(),
        withdraw: requiredPick('withdraw').asBoolOrNull(),
        pauseDelay: requiredPick('pauseDelay').asDurationFromSecondsOrNull(),
      );
    } catch (e) {
      return null;
    }
  }

  StandingPage asStandingPageOrThrow() {
    final requiredPick = this.required();
    if (requiredPick('page').value == null) {
      final players = requiredPick('players')
          .asListOrThrow((p) => p.required())
          .sortedByCompare(
            (p) => (
              p('kicked').asBoolOrFalse() ? -1 : p('score').asIntOrThrow(),
              p('magicScore').asIntOrNull() ?? 0,
            ),
            (a, b) => a.$1 != b.$1 ? b.$1.compareTo(a.$1) : b.$2.compareTo(a.$2),
          );
      return (
        page: 1,
        players: [
          for (final (i, player) in players.indexed) _standingPlayerFromPick(player, rank: i + 1),
        ].lock,
      );
    }
    return (
      page: requiredPick('page').asIntOrThrow(),
      players: requiredPick('players')
          .asListOrThrow((pick) => _standingPlayerFromPick(pick.required()))
          .toIList(),
    );
  }

  StandingPage? asStandingPageOrNull() {
    if (value == null) return null;
    try {
      return asStandingPageOrThrow();
    } catch (_) {
      return null;
    }
  }

  FeaturedGame? asFeaturedGameOrNull() {
    if (value == null) return null;
    try {
      return _featuredGameFromPick(this.required());
    } catch (_) {
      return null;
    }
  }

  TeamBattleData? asTeamBattleDataOrNull() {
    if (value == null) return null;
    try {
      final requiredPick = this.required();
      return (
        // The lists of tournaments only have the ids of the teams, without their names.
        teams: switch (requiredPick('teams').value) {
          final List<Object?> ids => IMap({for (final id in ids) TeamId('$id'): '$id'}),
          _ => IMap({
            for (final MapEntry(key: id, value: name) in requiredPick(
              'teams',
            ).asMapOrThrow<String, String>().entries)
              TeamId(id): name,
          }),
        },
        nbLeaders: requiredPick('nbLeaders').asIntOrThrow(),
        joinWith: requiredPick('joinWith').asListOrNull((p) => p.asTeamIdOrThrow())?.toIList(),
      );
    } catch (_) {
      return null;
    }
  }

  IList<TeamStanding>? asTeamStandingListOrNull() {
    if (value == null) return null;
    try {
      return asListOrThrow((pick) => _teamStandingFromPick(pick.required())).toIList();
    } catch (_) {
      return null;
    }
  }

  IList<TeamStanding> asTeamStandingListOrThrow() {
    final requiredPick = this.required();
    return requiredPick.asListOrThrow((pick) => _teamStandingFromPick(pick.required())).toIList();
  }
}

typedef PlayerStats = ({int game, int berserk, int win});

@freezed
sealed class const TournamentPlayer._() with _$TournamentPlayer {
  factory({
    required LightUser user,
    required int rating,
    required int score,
    required bool fire,
    required int? performance,
    required int? rank,
    required PlayerStats stats,
    required IList<TournamentPairing> pairings,
    TeamId? teamId,
  }) = _TournamentPlayer;
  factory fromServerJson(Map<String, Object?> json) =>
      _tournamentPlayerFromPick(pick(json).required());
}

@freezed
sealed class const TournamentTeam._() with _$TournamentTeam {
  factory({
    required TeamId id,
    required int nbPlayers,
    required int rating,
    required int? performance,
    required int score,
    required IList<TeamPlayerDetailed> topPlayers,
  }) = _TournamentTeam;

  factory fromServerJson(Map<String, Object?> json) =>
      _tournamentTeamFromPick(pick(json).required());
}

@freezed
sealed class const TeamPlayerDetailed._() with _$TeamPlayerDetailed {
  const factory({
    required LightUser user,
    required int rating,
    required int score,
    required bool fire,
  }) = _TeamPlayerDetailed;
}

@freezed
sealed class const TournamentPairing._() with _$TournamentPairing {
  const factory({
    required GameId gameId,
    required Side color,

    /// Null if the account is gone.
    required LightUser? opponent,
    required int? opponentRating,
    required bool? win,
    required GameStatus? status,
    required int? score,
    required bool berserk,
  }) = _TournamentPairing;
}

TournamentPlayer _tournamentPlayerFromPick(RequiredPick pick) {
  final player = pick('player').required();
  return TournamentPlayer(
    user: player.asLightUserOrThrow(),
    rating: player('rating').asIntOrThrow(),
    score: player('score').asIntOrThrow(),
    fire: player('fire').asBoolOrFalse(),
    stats: (
      game: player('nb', 'game').asIntOrThrow(),
      berserk: player('nb', 'berserk').asIntOrNull() ?? 0,
      win: player('nb', 'win').asIntOrThrow(),
    ),
    performance: player('performance').asIntOrNull(),
    rank: player('rank').asIntOrNull(),
    pairings: (pick('pairings').value != null ? pick('pairings') : pick('arrangements'))
        .asListOrThrow(_pairingFromPick)
        .toIList(),
    teamId: player('team').asTeamIdOrNull(),
  );
}

TournamentTeam _tournamentTeamFromPick(RequiredPick pick) {
  return TournamentTeam(
    id: pick('id').asTeamIdOrThrow(),
    nbPlayers: pick('nbPlayers').asIntOrThrow(),
    rating: pick('rating').asIntOrThrow(),
    performance: pick('perf').asIntOrNull(),
    score: pick('score').asIntOrThrow(),
    topPlayers: pick('topPlayers')
        .asListOrThrow((p) => _teamPlayerDetailedFromPick(p.required()))
        .toIList(),
  );
}

TeamPlayerDetailed _teamPlayerDetailedFromPick(RequiredPick pick) {
  return TeamPlayerDetailed(
    user: pick.asLightUserOrThrow(),
    rating: pick('rating').asIntOrThrow(),
    score: pick('score').asIntOrThrow(),
    fire: pick('fire').asBoolOrFalse(),
  );
}

/// Reads the points of a game, given with a flag if they are doubled or part of a streak.
int _sheetScoreFromPick(RequiredPick pick) =>
    pick.value is List ? pick(0).asIntOrThrow() : pick.asIntOrThrow();

TournamentPairing _pairingFromPick(RequiredPick pick) {
  return TournamentPairing(
    gameId: pick('id').asGameIdOrThrow(),
    color: pick('color').asSideOrThrow(),
    opponent: pick('op').asLightUserOrNull(),
    opponentRating: pick('op', 'rating').asIntOrNull(),
    win: pick('win').asBoolOrNull(),
    status: pick('status').asGameStatusOrNull(),
    score: pick('score').letOrNull(_sheetScoreFromPick),
    berserk: pick('berserk').asBoolOrFalse(),
  );
}

TeamStanding _teamStandingFromPick(RequiredPick pick) {
  return TeamStanding(
    rank: pick('rank').asIntOrThrow(),
    id: pick('id').asTeamIdOrThrow(),
    score: pick('score').asIntOrThrow(),
    players: pick('players').asListOrThrow((p) => _teamPlayerFromPick(p.required())).toIList(),
  );
}

TeamPlayer _teamPlayerFromPick(RequiredPick pick) {
  return TeamPlayer(user: pick('user').asLightUserOrThrow(), score: pick('score').asIntOrThrow());
}
