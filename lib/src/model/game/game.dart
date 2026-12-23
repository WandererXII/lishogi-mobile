import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart' show AppLocalizations;
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/material_diff.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/offline_computer/computer_analysis.dart';

part 'game.freezed.dart';
part 'game.g.dart';

/// Clamps negative durations to zero, so that lag compensation cannot produce a negative move
/// time.
Duration _atLeastZero(Duration duration) => duration < Duration.zero ? Duration.zero : duration;

/// The time spent on each move, in ply order, given the clock left after each one.
///
/// The time spent on a move is the clock the player had left after their previous move, plus the
/// increment, minus the clock they have left after this one. Each side's first move is reported as
/// [Duration.zero], since the clock is not running before it. This matches the derivation of the
/// server.
///
/// Returns an empty list when there are no clocks to derive them from (correspondence, unclocked
/// games and most imported games).
IList<Duration> moveTimesFromClocks(IList<Duration>? clocks, Duration increment) {
  if (clocks == null || clocks.isEmpty) {
    return const IListConst<Duration>([]);
  }
  return IList([
    for (var i = 0; i < clocks.length; i++)
      if (i < 2) Duration.zero else _atLeastZero(clocks[i - 2] + increment - clocks[i]),
  ]);
}

/// Common interface for all games.
abstract mixin class BaseGame() {
  StringId get id;

  GameMeta get meta;

  /// Game steps, cannot be empty.
  IList<GameStep> get steps;

  IList<ExternalEval>? get evals;
  IList<Duration>? get clocks;

  String? get initialSfen;

  GameStatus get status;

  /// The time control of the game, [ClockConfig.infinite] if it is played without a clock.
  ClockConfig get clockConfig => meta.clock?.config ?? const ClockConfig.infinite();

  /// Whether the game is played with a clock, and not by correspondence or without any limit.
  bool get isRealTime => meta.clock != null;

  /// Whether the game is properly finished (not aborted).
  bool get finished => status.value >= GameStatus.mate.value;
  bool get aborted => status == GameStatus.aborted;

  /// Whether the game is still playable (not finished, aborted, adjourned or imported).
  bool get playable =>
      status.value < GameStatus.aborted.value &&
      status != GameStatus.unknown &&
      status != GameStatus.paused;

  /// The number of moves played since the start of the game.
  int get playedPlies => steps.length - 1;

  bool get bothPlayersHavePlayed => playedPlies > 1;

  /// This field is null if the game is being watched as a spectator, and
  /// represents the side that the current player is playing as otherwise.
  Side? get youAre;

  Side? get winner;

  Player get sente;
  Player get gote;

  /// Player of the playing point of view. Null if spectating.
  Player? get me => youAre == null
      ? null
      : youAre == Side.sente
      ? sente
      : gote;

  /// Opponent from the playing point of view. Null if spectating.
  Player? get opponent => youAre == null
      ? null
      : youAre == Side.sente
      ? gote
      : sente;

  Position get lastPosition;

  String shareTitle(AppLocalizations l10n) =>
      '${meta.perf.label(l10n)} • ${l10n.xVsY(sente.fullName(l10n), gote.fullName(l10n))}';

  /// Returns the side of the player with the given id, or null if the player is not in the game.
  Side? playerSideOf(UserId id) {
    if (sente.user?.id == id) {
      return Side.sente;
    } else if (gote.user?.id == id) {
      return Side.gote;
    } else {
      return null;
    }
  }

  Player playerOf(Side side) {
    return side == Side.sente ? sente : gote;
  }

  PlayersAnalysis? get playersAnalysis => sente.analysis != null && gote.analysis != null
      ? (sente: sente.analysis!, gote: gote.analysis!)
      : null;

  /// The time spent on each move, in ply order, derived from [clocks].
  ///
  /// Empty with a byoyomi: the clock goes back to a full period after a move, and does not tell how
  /// long the move took.
  IList<Duration> get moveTimes => clockConfig.hasByoyomi
      ? const IListConst([])
      : moveTimesFromClocks(clocks, Duration(seconds: clockConfig.increment));

  /// Converts the game to a tree representation.
  Root makeTree() {
    final root = Root(position: steps.first.position, clock: meta.clock?.config.startTime);
    Node current = root;
    for (final (index, step) in steps.skip(1).indexed) {
      final eval = evals?.elementAtOrNull(index);
      final judgment = eval?.judgment;
      final glyph = judgment != null ? Glyph.fromJudgment(judgment.name) : null;
      final nextNode = Branch(
        playedMove: step.playedMove!,
        position: step.position,
        clock: clocks?.elementAtOrNull(index),
        serverEval: eval?.hasEval == true ? eval : null,
        annotations: NodeAnnotations(
          comments: IList([
            if (judgment != null)
              NodeComment(
                text: _commentWithMove(judgment.comment, eval!, ply: current.position.ply),
                by: const CommentAuthor.computer(),
              ),
          ]),
          glyphs: IList([?glyph]),
        ),
      );
      current.addChild(nextNode);

      // add analysis variation if any
      Node variationNode = current;
      for (final usi in (eval?.variation ?? '').split(' ').where((usi) => usi.isNotEmpty)) {
        final move = MoveOrDrop.parse(usi);
        if (move == null || !variationNode.position.isLegal(move)) break;
        final (position, playedMove) = variationNode.position.playMove(move);
        final child = Branch(playedMove: playedMove, position: position, isComputerVariation: true);
        variationNode.addChild(child);
        variationNode = child;
      }

      current = nextNode;
    }
    return root;
  }

  /// The comment of the server on a mistake, in which the best move is plain USI, with that move
  /// marked as such, so that it is shown in the preferred notation.
  static String _commentWithMove(String comment, ExternalEval eval, {required int ply}) {
    final best = eval.variation?.split(' ').first ?? eval.bestMove;
    if (best == null || best.isEmpty || comment.contains('[usi:')) return comment;
    return comment.replaceFirst(best, '[usi:$ply.$best]');
  }

  /// The moves of the game with the position they start from, to share or import it.
  UsiLine get usiLine => UsiLine(
    position: steps.first.position,
    moves: [for (final step in steps.skip(1)) step.playedMove!.move],
  );
}

/// Common interface for playable and exported games from the server.
abstract mixin class ServerGame() implements BaseGame {
  @override
  GameId get id;
}

/// Common interface for local games (created offline).
abstract mixin class LocalGame() implements BaseGame {
  @override
  StringId get id;

  /// Derived from the [GameStep.clock] readings taken as the game was played.
  ///
  /// Null unless every move carries one: a game played without a time control has none at all,
  /// and a game that was saved before its clocks were recorded has only the later ones, which
  /// would not line up with the moves they are read against.
  @override
  IList<Duration>? get clocks {
    final moveClocks = steps.skip(1).map((step) => step.clock).toIList();
    return moveClocks.isEmpty || moveClocks.any((clock) => clock == null)
        ? null
        : moveClocks.map((clock) => clock!).toIList();
  }
}

/// A mixin that provides methods to access game data at a specific step.
mixin IndexableSteps on BaseGame {
  /// The points [side] is ahead at that step, see [materialAdvantage].
  int materialAdvantageAt(int cursor, Side side) => materialAdvantage(steps[cursor].position, side);

  Hand handAt(int cursor, Side side) => steps[cursor].position.hands.side(side);

  GameStep stepAt(int cursor) => steps[cursor];

  /// The moves of the game, written in [notation].
  List<String> movesText(MoveNotation notation) =>
      lineText(notation, steps.first.position, steps.skip(1).map((step) => step.playedMove!.move));

  MoveOrDrop? moveAt(int cursor) {
    return steps[cursor].playedMove?.move;
  }

  Position positionAt(int cursor) => steps[cursor].position;

  Duration? archivedSenteClockAt(int cursor) => steps[cursor].archivedSenteClock;

  Duration? archivedGoteClockAt(int cursor) => steps[cursor].archivedGoteClock;

  Duration? archivedClockOf(Side side, int cursor) {
    return side == Side.sente ? steps[cursor].archivedSenteClock : steps[cursor].archivedGoteClock;
  }

  MoveOrDrop? get lastMove {
    return steps.last.playedMove?.move;
  }

  Position get initialPosition => steps.first.position;
  int get initialPly => steps.first.position.ply;

  @override
  Position get lastPosition => steps.last.position;

  int get lastPly => steps.last.position.ply;
}

enum GameSource() {
  lobby,
  friend,
  ai,
  api,
  tournament,
  position,
  import,
  importLive,
  simul,
  unknown;

  /// The sources by the name the server gives them, which is in lower case.
  static final nameMap = IMap({for (final source in values) source.name.toLowerCase(): source});

  /// Whether the game was imported on the server, and thus not played on the site.
  bool get isImport => this == GameSource.import || this == GameSource.importLive;
}

enum TournamentFormat() {
  /// Players are paired as soon as they are free.
  arena,

  /// Everyone plays everyone.
  robin,

  /// The organizer decides who plays whom.
  organized;

  static final nameMap = IMap(TournamentFormat.values.asNameMap());

  String get label => switch (this) {
    arena => 'Arena',
    robin => 'Round-robin',
    organized => 'Organized',
  };
}

@freezed
sealed class const ServerGamePrefs._() with _$ServerGamePrefs {
  const factory({
    required bool enablePremove,
    required bool confirmResign,
    required bool submitMove,
    required Zen zenMode,
  }) = _ServerGamePrefs;
}

@Freezed(fromJson: true, toJson: true)
sealed class const TournamentMeta._() with _$TournamentMeta {
  const factory({
    required TournamentId id,
    required String name,
    @JsonKey(unknownEnumValue: TournamentFormat.arena) required TournamentFormat format,

    /// The time left when the game was loaded, null if the tournament is over.
    ({Duration timeLeft, DateTime at})? clock,
    required bool berserkable,
    ({int sente, int gote})? ranks,
  }) = _TournamentMeta;

  factory fromJson(Map<String, dynamic> json) => _$TournamentMetaFromJson(json);

  bool get isOngoing => (clock?.timeLeft ?? Duration.zero) > Duration.zero;
  bool get isFinished => !isOngoing;
}

@Freezed(fromJson: true, toJson: true)
sealed class const GameMeta._() with _$GameMeta {
  @Assert('!(clock != null && daysPerTurn != null)')
  const factory({
    required DateTime createdAt,
    required bool rated,
    required Variant variant,
    required Perf perf,
    ({
      ClockConfig config,

      /// Remaining time threshold to switch the clock to "emergency" mode.
      Duration? emergency,

      /// Time added to the clock by the "add more time" button.
      Duration? moreTime,
    })?
    clock,
    int? daysPerTurn,

    /// Whether the game is part of a simultaneous exhibition.
    @Default(false) bool isSimul,

    /// Only if this game is part of a tournament.
    TournamentMeta? tournament,
  }) = _GameMeta;

  factory fromJson(Map<String, dynamic> json) => _$GameMetaFromJson(json);

  /// Whether the players have to play, and cannot abort the game.
  bool get isMandatory => isSimul || tournament?.format == TournamentFormat.arena;

  /// How long the game is expected to last, null without a clock.
  Duration? get estimatedDuration => clock?.config.estimatedDuration;

  /// Whether moving pieces are animated: the shortest games leave no time for that.
  bool get hasPieceAnimation => (estimatedDuration?.inSeconds ?? 1200) > 60;
}

/// The [GameMeta.clock] of a locally played game, null if it is played without a time control.
({ClockConfig config, Duration? emergency, Duration? moreTime})? clockMetaOf(
  ClockConfig clockConfig,
) => clockConfig.isInfinite ? null : (config: clockConfig, emergency: null, moreTime: null);

@Freezed(fromJson: true, toJson: true)
sealed class const CorrespondenceClockData._() with _$CorrespondenceClockData {
  const factory({
    required Duration sente,
    required Duration gote,
    // Opaque token that the CorrespondenceClock widget uses to detect a new
    // server-authoritative reading and reset its displayed time. Excluded from
    // JSON so that serialized games always deserialize to resetId == 0, which
    // is fine: the offline screen drives resets via lastModified instead.
    @JsonKey(includeFromJson: false, includeToJson: false) @Default(0) int resetId,
  }) = _CorrespondenceClockData;

  factory fromJson(Map<String, dynamic> json) => _$CorrespondenceClockDataFromJson(json);

  Duration forSide(Side side) => side == Side.sente ? sente : gote;
}

/// The lines a player prepared: the moves to answer with, if the opponent plays the expected ones.
typedef CorrespondenceForecast = IList<IList<MoveOrDrop>>;

@freezed
sealed class GameStep with _$GameStep {
  const factory({
    required Position position,
    PlayedMove? playedMove,

    /// The remaining sente clock time at this step. Only available when the
    /// game is finished.
    Duration? archivedSenteClock,

    /// The remaining gote clock time at this step. Only available when the
    /// game is finished.
    Duration? archivedGoteClock,

    /// The time left to the side that just played this step's move, increment included.
    ///
    /// Only set for locally played games with a time control (over the board, or against the
    /// engine); server games carry their clocks in [archivedSenteClock] and [archivedGoteClock]
    /// instead.
    Duration? clock,

    /// The computer analysis data for this step (only used in offline computer mode).
    ComputerAnalysis? computerAnalysis,
  }) = _GameStep;
}

/// Converts a list of [GameStep]s to a JSON list.
String stepsToJson(IList<GameStep> steps) {
  final objs = steps
      .mapIndexed(
        (i, e) => {
          if (i == 0) 'sfen': e.position.sfen,
          if (i == 0) 'rule': e.position.rule.name,
          'usi': e.playedMove?.move.usi,
          if (e.clock != null) 'clk': e.clock!.inMilliseconds,
          ...?e.computerAnalysis?.toStepJson(),
        },
      )
      .toList(growable: false);
  return jsonEncode(objs);
}

/// Converts a JSON list to a list of [GameStep]s.
IList<GameStep> stepsFromJson(String json) {
  final objs = jsonDecode(json) as List<dynamic>;
  final first = objs.first as Map<String, dynamic>;
  final initialSfen = first['sfen'] as String;
  final rule = Rule.values.byName(first['rule'] as String);
  Position position = positionFromSfen(initialSfen, rule: rule);
  final List<GameStep> steps = [GameStep(position: position)];
  for (final obj in objs.skip(1)) {
    final step = obj as Map<String, dynamic>;
    final usi = step['usi'] as String?;
    if (usi == null) {
      break;
    }
    final move = MoveOrDrop.parse(usi)!;
    final clock = step['clk'] as int?;
    final (next, playedMove) = position.playMove(move);
    position = next;
    steps.add(
      GameStep(
        position: position,
        playedMove: playedMove,
        clock: clock != null ? Duration(milliseconds: clock) : null,
        computerAnalysis: ComputerAnalysis.fromStepJson(step),
      ),
    );
  }
  return steps.toIList();
}
