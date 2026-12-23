import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_providers.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:logging/logging.dart';

final _logger = Logger('EngineOpponent');

/// Thrown when a [EngineOpponent.findMove] request does not produce a move.
///
/// Either it was superseded by another one, or the engine was stopped or died before answering.
class const MoveSearchCancelled() implements Exception {
  @override
  String toString() => 'MoveSearchCancelled: the move search was cancelled';
}

/// Thrown when the engine did not find a legal move, even when asked a second time.
class const MoveNotFound(
  /// The position the opponent had to play in.
  final Position position,

  /// What the engine answered, if it did.
  final UsiMove? answer,
) implements Exception {
  @override
  String toString() => 'MoveNotFound: the engine answered $answer in $position';
}

/// Fairy-Stockfish playing at one of its levels.
///
/// The whole of "how strong is the computer" lives here: the skill level, how long it thinks and how
/// deep. It knows nothing about evaluation, hints or practice comments: those belong to the evaluator,
/// even though both run on the same engine.
class EngineOpponent({
  required final Ref _ref,
  required final StockfishLevel level,

  /// How the engine shares the device.
  required final EngineBudget _budget,
}) {
  Search? _search;
  Completer<MoveOrDrop>? _pending;

  /// The move of the opponent in [position], the one reached by [moves] from [initialPosition].
  ///
  /// The move is always legal. An answer that is not, or no answer because the engine died, makes the
  /// opponent try a second time: see [_runSearch].
  ///
  /// Last caller wins: the search it replaces is failed rather than left waiting, because a search
  /// the engine has already begun still answers, but that answer is for a position the game has
  /// moved on from.
  ///
  /// [game] identifies the game this move is played in — the opponent outlives the games it
  /// plays, two games at the same level being the same opponent on the same engine, and nothing
  /// about a position says which of them it belongs to. It reaches the engine as
  /// [SearchRequest.game].
  ///
  /// Throws [MoveSearchCancelled] if the search is superseded or stopped, [MoveNotFound] if the
  /// engine has no legal move to give, and the reason why the engine did not start if it did not.
  Future<MoveOrDrop> findMove({
    required Position initialPosition,
    required IList<UsiMove> moves,
    required Position position,
    required Variant variant,
    required Object game,
  }) {
    stop();

    final completer = Completer<MoveOrDrop>();
    _pending = completer;
    unawaited(_findMove(completer, initialPosition, moves, position, variant, game));
    return completer.future;
  }

  Future<void> _findMove(
    Completer<MoveOrDrop> completer,
    Position initialPosition,
    IList<UsiMove> moves,
    Position position,
    Variant variant,
    Object game,
  ) async {
    try {
      final answer = await _runSearch(
        completer,
        _buildRequest(initialPosition: initialPosition, moves: moves, variant: variant, game: game),
      );
      if (!identical(_pending, completer)) return;
      if (_legalMove(position, answer) case final move?) {
        _pending = null;
        completer.complete(move);
        return;
      }

      // The engine can play a pawn drop that mates, which it takes for a legal move that loses, and one
      // that disagrees about a move played before is not searching the position of the game any more.
      // It is given the position itself, and the moves to choose from.
      _logger.warning('The engine answered $answer in $position; asking again');
      final secondAnswer = await _runSearch(
        completer,
        _buildRequest(
          initialPosition: position,
          moves: const IListConst([]),
          searchMoves: position.legalMoves.map((move) => move.usi).toIList(),
          variant: variant,
          game: game,
        ),
      );
      if (!identical(_pending, completer)) return;
      final move = _legalMove(position, secondAnswer);
      if (move == null) throw MoveNotFound(position, secondAnswer);
      _pending = null;
      completer.complete(move);
    } catch (error, stackTrace) {
      if (!identical(_pending, completer)) return;
      _pending = null;
      completer.completeError(error, stackTrace);
    }
  }

  /// Runs [request] for [completer], unless it is not the pending one any more.
  ///
  /// The answer of the engine is null if it died, in which case the next search starts another one.
  Future<UsiMove?> _runSearch(Completer<MoveOrDrop> completer, SearchRequest request) async {
    final provider = engineProvider(kEngineSpec);
    final Engine engine;
    try {
      engine = await _ref.read(provider.future);
    } catch (_) {
      // So that asking again later is not answered with the same failure.
      if (_ref.mounted) _ref.invalidate(provider);
      rethrow;
    }
    if (!identical(_pending, completer)) return null;

    final search = engine.search(request);
    _search = search;
    final answer = await search.bestMove;
    if (identical(_search, search)) _search = null;
    if (engine.isDead && _ref.mounted) _ref.invalidate(provider);
    return answer;
  }

  MoveOrDrop? _legalMove(Position position, UsiMove? answer) {
    final move = answer == null ? null : MoveOrDrop.parse(answer);
    return move != null && position.isLegal(move) ? move : null;
  }

  /// Abandons the search in progress, if there is one.
  void stop() {
    _search?.stop();
    _search = null;
    final pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(const MoveSearchCancelled());
    }
  }

  SearchRequest _buildRequest({
    required Position initialPosition,
    required IList<UsiMove> moves,
    required Variant variant,
    required Object game,
    IList<UsiMove>? searchMoves,
  }) {
    _logger.info(
      'Finding a move at ply ${initialPosition.ply + moves.length}: '
      'level=${level.level}, skill=${level.skill}, cores=${_budget.offlineThreads}, '
      'searchTime=${level.searchTime.inMilliseconds}ms, depth=${level.depth}',
    );

    return SearchRequest(
      initialPosition: initialPosition,
      moves: moves,
      searchMoves: searchMoves,
      variant: variant,
      limit: SearchLimit.movetime(level.searchTime, depth: level.depth),
      threads: _budget.offlineThreads,
      // The complete option set for this search. The candidates among which the engine picks its move
      // under the highest skill level are not `USI_MultiPV`: it always considers at least four.
      options: IMap({'Skill_Level': level.skill.toString()}),
      game: game,
    );
  }
}

/// The opponent playing at a [StockfishLevel], and the engine it plays on.
///
/// Watching this is what keeps that engine alive: an offline game holds its opponent for as long
/// as it is being played, and lets go of it — and of the engine — when it ends.
final engineOpponentProvider = Provider.autoDispose.family<EngineOpponent, StockfishLevel>((
  ref,
  level,
) {
  // Listened to rather than watched: this gives the opponent's engine the same lifetime as the
  // opponent, so that [findMove] never has to start one, without rebuilding — and so disposing —
  // the opponent every time the engine's [AsyncValue] moves on.
  ref.listen(engineProvider(kEngineSpec), (_, _) {});

  final opponent = EngineOpponent(ref: ref, level: level, budget: ref.read(engineBudgetProvider));

  ref.onDispose(opponent.stop);

  return opponent;
}, name: 'EngineOpponentProvider');
