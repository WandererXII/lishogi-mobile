import 'dart:async';
import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_diagnostics.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/engine_transport.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/fairy_format.dart';
import 'package:logging/logging.dart';

final _logger = Logger('Engine');

final _spaceRegex = RegExp(r'\s+');

/// The keywords that end an option's `default` value in a USI `option` declaration.
const _optionValueTerminators = {'min', 'max', 'var'};

const _variantOption = 'USI_Variant';

/// The names of the option for the number of lines: Fairy-Stockfish has the first, YaneuraOu the second.
const _multiPvOption = 'USI_MultiPV';
const _yaneuraOuMultiPvOption = 'MultiPV';

/// Defaults for the options the app sets, used when the engine did not declare its own.
///
/// The declarations from the `usi` handshake are the real source (see [Engine._declaredDefaults]);
/// this is the fallback that keeps option hygiene working against an engine — or a fake — that
/// answers `usiok` without listing what it supports.
const _fallbackOptionDefaults = {
  'Threads': '1',
  'USI_Hash': '16',
  _multiPvOption: '1',
  'Skill_Level': '20',
  _variantOption: 'shogi',
};

/// How long a search may run.
sealed class const SearchLimit() {
  const factory movetime(Duration duration, {int? depth}) = MoveTimeLimit;
  const factory nodes(int nodes) = NodesLimit;
  const factory depth(int depth) = DepthLimit;
  const factory infinite() = InfiniteLimit;
}

final class const MoveTimeLimit(
  final Duration duration, {

  /// The depth that ends the search, if it is reached before [duration] has passed.
  final int? depth,
}) extends SearchLimit;

final class const NodesLimit(final int nodes) extends SearchLimit;

final class const DepthLimit(final int depth) extends SearchLimit;

final class const InfiniteLimit() extends SearchLimit;

/// Everything a search needs, and nothing about why it was asked for.
@immutable
class const SearchRequest({
  /// The position the [moves] are played from.
  required final Position initialPosition,

  /// The moves leading to the position to search.
  required final IList<UsiMove> moves,

  /// The variant being played. Sent as `USI_Variant` to an engine that has the option.
  required final Variant variant,
  required final SearchLimit limit,

  /// A position to search instead of the one [moves] leads to — threat mode searches a doctored
  /// SFEN that no sequence of moves can reach.
  final String? sfenOverride,

  /// The only moves the engine may consider, or null for all of them.
  final IList<UsiMove>? searchMoves,
  final int threads = 1,
  final int multiPv = 1,

  /// The complete option set for this search, beyond the ones named above.
  final IMap<String, String> options = const IMapConst({}),

  /// What game this search belongs to.
  ///
  /// An engine is shared and outlives whoever used it: two analysis screens, or an offline game's
  /// opponent and the hints computed beside it, search on the same one, and nothing in a `position`
  /// command tells it that the game moved on. This does — the engine is told `usinewgame`, and so
  /// clears the table it filled for the previous game, whenever this differs from the last
  /// search's. Anything with value equality does: a game id, an analysis context.
  required final Object game,
}) {
  /// The position to search, or null if [sfenOverride] cannot be read.
  Position? get searchedPosition => switch (sfenOverride) {
    final sfen? => tryPositionFromSfen(sfen, rule: variant.rule),
    null => moves.fold<Position>(
      initialPosition,
      (position, move) => position.playUnchecked(MoveOrDrop.parse(move)!),
    ),
  };

  /// [searchMoves], as the engine writes them.
  Iterable<String>? get fairySearchMoves {
    final searchMoves = this.searchMoves;
    if (searchMoves == null || variant == .standard) return searchMoves;
    final position = searchedPosition;
    return position == null ? null : searchMoves.map((move) => toFairyMove(position, move));
  }
}

/// One `info` line, in the engine's point of view.
@immutable
class const UsiInfo({
  required final int depth,
  required final int nodes,
  required final int multiPv,
  required final Duration elapsed,
  required final IList<UsiMove> pv,

  /// Centipawns, from the point of view of the side to move. Null for a mate score.
  final int? cp,

  /// Plies to mate, from the point of view of the side to move. Null for a centipawn score.
  final int? mate,
  final bool isLowerBound = false,
  final bool isUpperBound = false,
});

/// A search in progress.
abstract class Search() {
  /// The request this search was started for.
  SearchRequest get request;

  /// The engine's `info` lines for this search. Closed when the search ends.
  Stream<UsiInfo> get infos;

  /// The engine's `bestmove`, or null if the search was superseded, stopped before the engine
  /// answered, or cut short by the engine dying.
  Future<UsiMove?> get bestMove;

  /// Asks the engine to stop. It still emits results until its `bestmove`.
  void stop();
}

/// A USI engine.
///
/// Owns the option state — so `setoption` is only sent when the value actually changes, and an
/// option one search set is returned to its default before the next one runs — the
/// `isready`/`readyok` handshake, and the arbitration of who gets to search: an engine runs one
/// search at a time, whoever is asking.
///
/// It has no idea whether it is being used to analyse or to play. Skill levels, evaluation
/// perspective and search-time policy all live above it.
class Engine(
  final EngineTransport _transport, {

  /// The transposition table this engine was created with, in MB.
  ///
  /// A creation parameter and not a search one, because **the table belongs to the engine**:
  /// `setoption name Hash` frees the old table and allocates and zeroes a new one, synchronously,
  /// on the thread running the USI loop — so an engine two callers shared, each asking for a
  /// different size, would rebuild its table on every hand-off and be unable to read a command,
  /// `quit` included, while it did. That is not a hypothetical: on a variant offline game the
  /// opponent and the evaluator are literally the same engine.
  final int hashSizeInMb = 16,
}) {
  this {
    _linesSubscription = _transport.lines.listen(_onLine);
    // The plugin starts its engines in another protocol. This one makes the engine write moves and
    // name its options as USI does, and declare the options again.
    _transport.send('usi');
    unawaited(_transport.death.then(_onDeath));
  }

  late final StreamSubscription<String> _linesSubscription;

  /// The option values currently set on the engine, seeded with the defaults it declared.
  final Map<String, String> _options = {};

  /// The defaults the engine declared in its `usi` handshake.
  final Map<String, String> _declaredDefaults = {};

  final _name = ValueNotifier<String?>(null);
  final _isSearching = ValueNotifier(false);

  _RunningSearch? _running;
  _RunningSearch? _next;
  bool _stopRequested = false;

  /// Whether an engine that [EngineSpec.reloadsOnReady] is at it. The pending search waits for it.
  bool _reloading = false;

  /// The game the last search the engine was actually sent belonged to, or null while it has been
  /// sent none. What makes the table the engine builds up this game's rather than the last one's.
  Object? _lastGame;
  bool _disposed = false;

  /// Whether Fairy-Stockfish was given [kFairyCheckshogiDefinition].
  bool _isCheckshogiDefined = false;

  /// The variant of the last search started, so that a failure can name what the engine was doing.
  Variant? _lastVariant;

  EngineSpec get spec => _transport.spec;

  /// Whether [dispose] has been called. The engine may still be exiting; [death] says when it is
  /// actually gone.
  bool get isDisposed => _disposed;

  /// The engine's `id name`, e.g. "Fairy-Stockfish 14".
  ValueListenable<String?> get name => _name;

  /// Whether a search is running.
  ValueListenable<bool> get isSearching => _isSearching;

  /// Completes when the engine is gone, with the failure if it died badly.
  ///
  /// The transport's own death, with what only this layer knows — the variant that was being
  /// searched, and the size of the table the engine was carrying — added to the failure.
  late final Future<EngineFailure?> death = _transport.death.then(
    (failure) => failure?.withContext(variant: _lastVariant, hashSizeInMb: hashSizeInMb),
  );

  /// Whether the engine is gone, which is [death] asked synchronously.
  bool get isDead => _transport.isDead;

  EngineDiagnostics? get diagnostics => _transport.diagnostics;

  /// Starts a search, replacing whatever was running or pending.
  ///
  /// The running search is stopped, its `bestmove` is waited for, and the new one starts. Returns
  /// as soon as the request is accepted; results arrive on the returned [Search].
  Search search(SearchRequest request) {
    final search = _RunningSearch(request).._engine = this;

    if (_disposed || _transport.isDead) {
      _logger.warning('Refusing a search: the engine is gone.');
      search._finish(null);
      return search;
    }

    // The engine does not check what it is given: too many pieces, for example, crash it, and the app
    // with it. The moves of standard shogi played from a position that is fine don't have to be checked.
    final checkedPosition = request.variant == .standard
        ? request.initialPosition
        : request.searchedPosition;
    if (checkedPosition == null || !checkedPosition.isSearchable) {
      _logger.severe('Refusing to search ${checkedPosition ?? request.sfenOverride}');
      stop();
      search._finish(null);
      return search;
    }

    _next?._finish(null);
    _next = search;
    _stopRunning();

    if (spec.reloadsOnReady) {
      if (_running == null && !_reloading) _swapSearch();
      return search;
    }

    // Before the handshake, not after it: clearing the hash takes the engine a moment, and
    // `readyok` is how it says it is done. This is the order the protocol asks for, and the one
    // the app has always used.
    //
    // A fresh engine has searched nothing, so its first search is always a new game.
    if (_lastGame != request.game) {
      _lastGame = request.game;
      search._newGameSent = true;
      _transport.send('usinewgame');
    }

    _transport.send('isready');
    return search;
  }

  /// Stops the current search and drops any pending one.
  void stop() {
    _next?._finish(null);
    _next = null;
    _stopRunning();
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _next?._finish(null);
    _next = null;
    _running?._finish(null);
    _running = null;
    // Not awaited: cancelling a stream subscription takes an event-loop turn, and putting one in
    // front of the quit would delay every caller waiting on this engine to be gone — the next
    // create, most of all. [_onLine] ignores whatever arrives in the meantime.
    unawaited(_linesSubscription.cancel());
    await _transport.dispose();
    _name.dispose();
    _isSearching.dispose();
  }

  // ---------------------------------------------------------------------------
  // Engine output
  // ---------------------------------------------------------------------------

  void _onLine(String line) {
    if (_disposed) return;
    final parts = line.trim().split(_spaceRegex);
    switch (parts.first) {
      case 'id' when parts.length > 2 && parts[1] == 'name':
        _name.value = parts.sublist(2).join(' ');
      case 'option':
        _parseOptionDeclaration(parts);
      case 'uciok':
        // The options declared so far go by the names of another protocol.
        _declaredDefaults.clear();
      case 'usiok':
        _declaredDefaults.addAll(_transport.startOptions.unlock);
        // Every option is at its default until we change one, so the declarations are also the
        // engine's current state — which is what makes `setoption` deduplication correct from the
        // first search rather than from the first time we happen to set something.
        //
        // Except for the variant: changing protocol changes its default, not its value.
        _options
          ..addAll(_declaredDefaults)
          ..remove(_variantOption);
      case 'readyok':
        _reloading = false;
        _swapSearch();
      case 'bestmove':
        _onBestMove(parts);
      case 'info' when !_stopRequested:
        _onInfo(parts);
    }
  }

  void _onBestMove(List<String> parts) {
    final finished = _running;
    _running = null;
    // The engine can also answer `resign` or `win`.
    final move = finished != null && parts.length > 1
        ? MoveOrDrop.parse(fromFairyMove(finished.request.variant.rule, parts[1]))?.usi
        : null;
    finished?._finish(move);
    // [_swapSearch] is what settles [isSearching]: a search that is immediately followed by
    // another must not look like a pause to whoever is watching.
    _swapSearch();
  }

  void _onInfo(List<String> parts) {
    final running = _running;
    if (running == null) return;
    final info = _parseInfo(parts, running.request.variant.rule);
    if (info != null) running._emit(info);
  }

  void _onDeath(EngineFailure? failure) {
    if (_disposed) return;
    // Nothing is going to answer the searches that were in flight, so their callers are released
    // rather than left waiting on an engine that no longer exists.
    _next?._finish(null);
    _next = null;
    _running?._finish(null);
    _running = null;
    _isSearching.value = false;
  }

  UsiInfo? _parseInfo(List<String> parts, Rule rule) {
    int depth = 0;
    int nodes = 0;
    int multiPv = 1;
    int elapsedMs = 0;
    bool isMate = false;
    bool isLowerBound = false;
    bool isUpperBound = false;
    int? score;
    IList<UsiMove> pv = const IListConst([]);

    for (int i = 1; i < parts.length; i++) {
      if (i + 1 >= parts.length && parts[i] != 'pv') break;
      switch (parts[i]) {
        case 'depth':
          depth = int.tryParse(parts[++i]) ?? depth;
        case 'nodes':
          nodes = int.tryParse(parts[++i]) ?? nodes;
        case 'multipv':
          multiPv = int.tryParse(parts[++i]) ?? multiPv;
        case 'time':
          elapsedMs = int.tryParse(parts[++i]) ?? elapsedMs;
        case 'score':
          isMate = parts[++i] == 'mate';
          if (i + 1 >= parts.length) return null;
          score = int.tryParse(parts[++i]);
          if (score == null) return null;
          if (i + 1 < parts.length &&
              (parts[i + 1] == 'lowerbound' || parts[i + 1] == 'upperbound')) {
            isLowerBound = parts[++i] == 'lowerbound';
            isUpperBound = !isLowerBound;
          }
        case 'pv':
          // YaneuraOu ends some lines with a word, such as `win` or `rep_draw`.
          pv = parts
              .skip(++i)
              .map((move) => fromFairyMove(rule, move))
              .takeWhile((move) => MoveOrDrop.parse(move) != null)
              .toIList();
          i = parts.length;
      }
    }

    if (score == null) return null;

    return UsiInfo(
      depth: depth,
      nodes: nodes,
      multiPv: multiPv,
      elapsed: Duration(milliseconds: elapsedMs),
      pv: pv,
      cp: isMate ? null : score,
      mate: isMate ? score : null,
      isLowerBound: isLowerBound,
      isUpperBound: isUpperBound,
    );
  }

  void _parseOptionDeclaration(List<String> parts) {
    // option name <name…> type <type> [default <value…>] [min …] [max …] [var …]
    int i = 1;
    if (i >= parts.length || parts[i] != 'name') return;
    i++;
    final name = <String>[];
    while (i < parts.length && parts[i] != 'type') {
      name.add(parts[i++]);
    }
    if (name.isEmpty) return;
    // A `button` has no value to hold. Recording one would put it in [_options], where option
    // hygiene could later "reset" it — and setting a button is what presses it, so resetting
    // `Clear_Hash` would wipe the transposition table.
    if (i + 1 < parts.length && parts[i + 1] == 'button') return;

    String? value;
    while (i < parts.length) {
      if (parts[i] == 'default') {
        final tokens = <String>[];
        i++;
        while (i < parts.length && !_optionValueTerminators.contains(parts[i])) {
          tokens.add(parts[i++]);
        }
        value = tokens.join(' ');
        break;
      }
      i++;
    }

    // A `string` option with no value declares `default <empty>`.
    _declaredDefaults[name.join(' ')] = value == null || value == '<empty>' ? '' : value;
  }

  // ---------------------------------------------------------------------------
  // Search scheduling
  // ---------------------------------------------------------------------------

  /// Stops [search], whether it is running or still waiting its turn.
  void _stopSearch(_RunningSearch search) {
    if (identical(_next, search)) {
      _next = null;
      search._finish(null);
      return;
    }
    if (identical(_running, search)) _stopRunning();
  }

  void _stopRunning() {
    if (_running != null && !_stopRequested) {
      _stopRequested = true;
      _transport.send('stop');
    }
  }

  /// Starts the pending search, if the engine is free to take it.
  ///
  /// Called from `readyok` and from `bestmove`, so a search requested while another one is running
  /// starts as soon as the engine has answered the one it replaces.
  void _swapSearch() {
    if (_disposed || _running != null) return;

    _stopRequested = false;
    final next = _next;

    if (next == null) {
      _isSearching.value = false;
      return;
    }

    if (spec.reloadsOnReady && _reload(next.request)) return;

    _next = null;

    _running = next;
    _lastVariant = next.request.variant;

    // Fairy-Stockfish rebuilds its rules when the variant changes, and it must not still be
    // holding a position set up under the old ones. This one cannot go in front of the handshake
    // like the [SearchRequest.game] one above, because the option it answers is only sent here.
    final variantChanged = _applyOptions(next.request);
    if (variantChanged && !next._newGameSent) _transport.send('usinewgame');

    _transport.send(_positionCommand(next.request));
    _transport.send(
      [
        'go ${_goArguments(next.request.limit)}',
        // The engine reads every word after `searchmoves` as a move, so it comes last.
        if (next.request.fairySearchMoves case final moves?) ...['searchmoves', ...moves],
      ].join(' '),
    );
    _isSearching.value = true;
  }

  /// Prepares an engine that [EngineSpec.reloadsOnReady] for [request], and says whether it has to
  /// answer `readyok` first.
  bool _reload(SearchRequest request) {
    final options = [_options['Threads'], _options['USI_Hash']];
    _applyOptions(request);
    final isNewGame = _lastGame != request.game;
    if (!isNewGame && listEquals(options, [_options['Threads'], _options['USI_Hash']])) {
      return false;
    }

    _lastGame = request.game;
    if (isNewGame) _transport.send('usinewgame');
    _reloading = true;
    _transport.send('isready');
    return true;
  }

  /// Brings the engine's options in line with [request], and says whether the variant changed.
  bool _applyOptions(SearchRequest request) {
    // What [Engine] asks for on its own behalf, dropped when the engine did not declare it. The
    // caller's own options are not: it named them deliberately, and an engine may accept an option
    // it does not advertise.

    // `Threads` before `Hash`, and the order is load-bearing. Setting `Threads` reallocates and
    // zeroes the table at whatever `Hash` currently is, so on a new engine this way round costs one
    // zeroing of the 16MB default plus one of the real size; the other way round costs two of the
    // real size. See `EngineBudget`.
    final own = <String, String>{
      'Threads': math.min(request.threads, maxEngineCores).toString(),
      // Not from the request: see [hashSizeInMb]. Sent once, on the first search, and then held by
      // the deduplication in [_setOption] for the life of the engine.
      'USI_Hash': hashSizeInMb.toString(),
      _declaredDefaults.containsKey(_yaneuraOuMultiPvOption)
          ? _yaneuraOuMultiPvOption
          : _multiPvOption: math
          .max(1, request.multiPv)
          .toString(),
      _variantOption: request.variant.engineName,
    }..removeWhere((name, _) => !_declaresOption(name));

    final wanted = {...own, ...request.options.unlock};

    final variantChanged =
        wanted.containsKey(_variantOption) && _options[_variantOption] != wanted[_variantOption];

    // Options this search does not name go back to their default first, so that it cannot inherit
    // anything from whoever ran last.
    for (final name in _options.keys.toList()) {
      if (wanted.containsKey(name)) continue;
      final fallback = _declaredDefaults[name] ?? _fallbackOptionDefaults[name];
      if (fallback == null) {
        _logger.warning('Cannot reset the option "$name": the engine never declared its default.');
        continue;
      }
      _setOption(name, fallback);
    }

    if (!_isCheckshogiDefined && wanted[_variantOption] == Variant.checkshogi.engineName) {
      _isCheckshogiDefined = true;
      kFairyCheckshogiDefinition.forEach(_transport.send);
    }

    for (final MapEntry(key: name, :value) in wanted.entries) {
      _setOption(name, value);
    }

    return variantChanged;
  }

  /// Whether the engine declared [name] in its handshake.
  ///
  /// An engine that declared nothing at all is taken at its word instead, because refusing every
  /// option would leave it running on its own defaults; that is the case
  /// [_fallbackOptionDefaults] exists for.
  bool _declaresOption(String name) =>
      _declaredDefaults.isEmpty || _declaredDefaults.containsKey(name);

  void _setOption(String name, String value) {
    if (_options[name] == value) return;
    _options[name] = value;
    _transport.send('setoption name $name value $value');
  }

  String _positionCommand(SearchRequest request) {
    if (request.sfenOverride case final sfen?) {
      return 'position sfen ${toFairySfen(request.variant.rule, sfen)}';
    }
    return fairyPositionCommand(request.initialPosition, request.moves);
  }

  String _goArguments(SearchLimit limit) => switch (limit) {
    MoveTimeLimit(:final duration, :final depth) => [
      'movetime ${duration.inMilliseconds}',
      if (depth != null) 'depth $depth',
    ].join(' '),
    NodesLimit(:final nodes) => 'nodes $nodes',
    DepthLimit(:final depth) => 'depth $depth',
    InfiniteLimit() => 'infinite',
  };
}

class _RunningSearch(@override final SearchRequest request) implements Search {
  /// Whether `usinewgame` was already sent on this search's behalf, so that a variant change does
  /// not send a second one.
  bool _newGameSent = false;

  final _infos = StreamController<UsiInfo>.broadcast();
  final _bestMove = Completer<UsiMove?>();

  Engine? _engine;

  @override
  Stream<UsiInfo> get infos => _infos.stream;

  @override
  Future<UsiMove?> get bestMove => _bestMove.future;

  @override
  void stop() {
    if (_bestMove.isCompleted) return;
    _engine?._stopSearch(this);
  }

  void _emit(UsiInfo info) {
    if (!_infos.isClosed) _infos.add(info);
  }

  /// Ends the search, with the engine's answer or null if there will not be one.
  void _finish(UsiMove? move) {
    if (!_bestMove.isCompleted) _bestMove.complete(move);
    if (!_infos.isClosed) _infos.close();
  }
}
