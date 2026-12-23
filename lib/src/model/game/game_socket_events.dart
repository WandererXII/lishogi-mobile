import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/utils/json.dart';

part 'game_socket_events.freezed.dart';

/// The data of a round, with the version of the last socket event it includes.
@freezed
sealed class RoundData with _$RoundData {
  const factory({required PlayableGame game, required int socketVersion}) = _RoundData;

  factory fromJson(Map<String, dynamic> json) => RoundData(
    game: PlayableGame.fromServerJson(json),
    socketVersion: pick(json, 'player', 'version').asIntOrThrow(),
  );
}

@freezed
sealed class const MoveEvent._() with _$MoveEvent {
  const factory({
    /// The ply of the position after the move.
    required int ply,
    required String usi,
    GameStatus? status,
    Side? winner,
    ({SideClock sente, SideClock gote, Duration? lag, DateTime at})? clock,
  }) = _MoveEvent;

  factory fromJson(Map<String, dynamic> json) => _moveEventFromPick(pick(json).required());
}

MoveEvent _moveEventFromPick(RequiredPick pick) => MoveEvent(
  ply: pick('ply').asIntOrThrow(),
  usi: pick('usi').asStringOrThrow(),
  status: pick('status').asGameStatusOrNull(),
  winner: pick('winner').asSideOrNull(),
  clock: pick('clock').letOrNull(
    (it) => (
      at: clock.now(),
      sente: SideClock(
        timeLeft: it('sente').asDurationFromSecondsOrThrow(),
        spentPeriods: it('sPer').asIntOrNull() ?? 0,
      ),
      gote: SideClock(
        timeLeft: it('gote').asDurationFromSecondsOrThrow(),
        spentPeriods: it('gPer').asIntOrNull() ?? 0,
      ),
      lag: it('lag').asDurationFromCentiSecondsOrNull(),
    ),
  ),
);

@freezed
sealed class const GameEndEvent._() with _$GameEndEvent {
  const factory({
    required GameStatus status,
    Side? winner,
    ({int sente, int gote})? ratingDiff,
    bool? boosted,
    ({SideClock sente, SideClock gote})? clock,
  }) = _GameEndEvent;

  factory fromJson(Map<String, dynamic> json) => _gameEndEventFromPick(pick(json).required());
}

GameEndEvent _gameEndEventFromPick(RequiredPick pick) {
  return GameEndEvent(
    status: pick('status').asGameStatusOrThrow(),
    winner: pick('winner').asSideOrNull(),
    ratingDiff: pick('ratingDiff')
        .letOrNull((it) => (sente: it('sente').asIntOrThrow(), gote: it('gote').asIntOrThrow())),
    boosted: pick('boosted').asBoolOrNull(),
    clock: pick('clock').letOrNull(
      (it) => (
        sente: SideClock(
          timeLeft: it('sc').asDurationFromCentiSecondsOrThrow(),
          spentPeriods: it('sp').asIntOrNull() ?? 0,
        ),
        gote: SideClock(
          timeLeft: it('gc').asDurationFromCentiSecondsOrThrow(),
          spentPeriods: it('gp').asIntOrNull() ?? 0,
        ),
      ),
    ),
  );
}

/// The progress of a computer analysis on the server, of a game or of the chapter of a study.
@freezed
sealed class const ServerEvalEvent._() with _$ServerEvalEvent {
  const factory({
    /// The tree of the game, with the evals known so far.
    required Root tree,
    ServerAnalysis? analysis,
    required bool isAnalysisComplete,
  }) = _ServerEvalEvent;

  factory fromJson(Map<String, dynamic> json, {Rule rule = Rule.shogi}) {
    final analysis = pick(json, 'analysis');
    final tree = Root.fromServerPick(pick(json, 'tree'), rule: rule);
    return ServerEvalEvent(
      tree: tree,
      analysis: analysis.letOrNull(ServerAnalysis.fromPick),
      isAnalysisComplete: switch ((
        analysis('partial').asBoolOrNull(),
        pick(json, 'serverEval', 'done').asBoolOrNull(),
      )) {
        (final partial?, _) => !partial,
        // The chapter of a study tells it apart from the summary.
        (_, final done?) => done,
        _ => tree.mainline.every((node) => node.serverEval != null || node.children.isEmpty),
      },
    );
  }

  /// The evals of the moves, as an exported game has them.
  IList<ExternalEval> get evals => IList([
    for (final (index, node) in tree.mainline.indexed)
      (node.serverEval ?? const ExternalEval(cp: null, mate: null)).copyWith(
        variation: _variationUsi(index == 0 ? tree : tree.mainline.elementAt(index - 1)),
        judgment: _judgmentOf(node),
      ),
  ]);
}

String? _variationUsi(Node parent) {
  final variation = parent.children.skip(1).where((node) => node.isComputerVariation).firstOrNull;
  if (variation == null) return null;
  return [variation, ...variation.mainline].map((node) => node.playedMove.usi).join(' ');
}

({String name, String comment})? _judgmentOf(Branch node) {
  final glyph = node.annotations.glyphs.firstOrNull;
  final comment = node.annotations.comments.firstWhereOrNull((comment) => comment.isComputer);
  if (glyph == null || comment == null) return null;
  final name = switch (glyph) {
    .dubious => 'inaccuracy',
    .mistake => 'mistake',
    .blunder => 'blunder',
    _ => null,
  };
  return name != null ? (name: name, comment: comment.text) : null;
}

/// The summary of the computer analysis of a game, for both players.
@freezed
sealed class ServerAnalysis with _$ServerAnalysis {
  const factory({
    required StringId id,
    required PlayerAnalysis sente,
    required PlayerAnalysis gote,
  }) = _ServerAnalysis;

  factory fromPick(RequiredPick pick) => ServerAnalysis(
    id: pick('id').asStringIdOrThrow(),
    sente: pick('sente').letOrThrow(PlayerAnalysis.fromPick),
    gote: pick('gote').letOrThrow(PlayerAnalysis.fromPick),
  );
}
