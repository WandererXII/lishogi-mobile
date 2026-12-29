import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_player.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_state.dart';
import 'package:lichess_mobile/src/model/analysis/forecast.dart';
import 'package:lichess_mobile/src/model/analysis/server_analysis_mixin.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_repository_providers.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/tv/tv_socket_events.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/account_service.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:logging/logging.dart';

part 'analysis_controller.freezed.dart';

final _logger = Logger('AnalysisController');

@freezed
sealed class const AnalysisOptions._() with _$AnalysisOptions {
  const factory standalone({
    required Variant variant,
    @Default(null) int? initialMoveCursor,
    @Default(Side.sente) Side orientation,
  }) = Standalone;

  /// The analysis of a line that is not a game of the server.
  const factory line({
    required StringId id,
    required Side orientation,
    int? initialMoveCursor,

    /// The position and moves to analyse, as [UsiLine] writes them.
    required String usiLine,
    required Variant variant,
    required bool isComputerAnalysisAllowed,

    /// The clock left after each move, if the line is a game played with [clockConfig].
    IList<Duration>? clocks,
    ClockConfig? clockConfig,

    /// The time spent on each move, if it is known otherwise than by the [clocks].
    IList<Duration>? moveTimes,

    /// The imported game that the line comes from, for its variations and comments.
    GameRecord? record,

    /// The players and the result, if the line is a game. A player without a name is null.
    AnalysisPlayer? sente,
    AnalysisPlayer? gote,
    AnalysisGameResult? result,
  }) = AnalysisLine;

  const factory archivedGame({
    required Side orientation,
    int? initialMoveCursor,
    required GameId gameId,
  }) = ArchivedGame;

  const factory activeCorrespondenceGame({
    required Side orientation,
    int? initialMoveCursor,
    required GameFullId gameFullId,
  }) = ActiveCorrespondenceGame;

  bool get isServerGameAnalysis => this is ArchivedGame;

  GameId? get gameId => switch (this) {
    ArchivedGame(:final gameId) => gameId,
    AnalysisLine() || Standalone() => null,
    ActiveCorrespondenceGame(:final gameFullId) => gameFullId.gameId,
  };

  StringId get contextId => switch (this) {
    ArchivedGame(:final gameId) => gameId,
    AnalysisLine(:final id) => id,
    Standalone() => const StringId('standalone'),
    ActiveCorrespondenceGame(:final gameFullId) => gameFullId.gameId,
  };
}

enum AnalysisGameResult() {
  senteWins,
  goteWins,
  draw,
  other;

  /// Reads the `Result` tag of the chapter of a study.
  static AnalysisGameResult fromTag(String? result) {
    return switch (result) {
      '1-0' => AnalysisGameResult.senteWins,
      '0-1' => AnalysisGameResult.goteWins,
      '½-½' => AnalysisGameResult.draw,
      '1/2-1/2' => AnalysisGameResult.draw,
      _ => AnalysisGameResult.other,
    };
  }

  static AnalysisGameResult? ofRecord(GameRecord? record) => switch (record?.result) {
    .senteWins => .senteWins,
    .goteWins => .goteWins,
    .draw => .draw,
    null => null,
  };

  /// The result of a game that is over, or [other] if it had none.
  static AnalysisGameResult ofGame(BaseGame game) => switch (game.winner) {
    .sente => .senteWins,
    .gote => .goteWins,
    null => game.finished && !game.aborted ? .draw : .other,
  };

  String? resultToString(Side side) => switch (this) {
    senteWins => side == Side.sente ? '1' : '0',
    goteWins => side == Side.sente ? '0' : '1',
    draw => '½',
    other => null,
  };
}

/// A provider for [AnalysisController].
final analysisControllerProvider = AsyncNotifierProvider.autoDispose
    .family<AnalysisController, AnalysisState, AnalysisOptions>(
      AnalysisController.new,
      name: 'AnalysisControllerProvider',
    );

({Root root, UsiPath path, Variant variant})? _savedStandalone;

@visibleForTesting
void clearSavedStandaloneAnalysis() {
  _savedStandalone = null;
}

class AnalysisController(final AnalysisOptions options)
    extends AsyncNotifier<AnalysisState>
    with EngineEvaluationMixin, ServerAnalysisMixin<AnalysisState>
    implements GameTreeNotifier {
  static final Uri socketUri = Uri(path: '/analysis/socket/v5');

  StreamSubscription<SocketEvent>? _socketSubscription;

  late Root _root;
  late Variant _variant;
  late UsiPath _currentPath;

  @override
  @protected
  late SocketClient socketClient;

  @override
  @protected
  Root get positionTree => _root;

  GameRepository get _gameRepository => ref.read(gameRepositoryProvider);

  @override
  Future<AnalysisState> build() async {
    ref.onDispose(() {
      _socketSubscription?.cancel();
    });

    socketClient = ref.watch(socketPoolProvider).open(AnalysisController.socketUri);
    _socketSubscription?.cancel();
    _socketSubscription = socketClient.stream.listen(_handleSocketEvent);

    isOnline(ref.read(sessionlessClientProvider)).then((online) {
      if (!ref.mounted) return;
      if (!online) {
        socketClient.close();
      }
    });

    PlayersAnalysis? playersAnalysis;
    PlayableGame? activeCorrespondenceGame;
    ExportedGame? archivedGame;

    switch (options) {
      case ArchivedGame(:final gameId):
        {
          archivedGame = await ref.watch(archivedGameProvider(gameId).future);
          _variant = archivedGame!.meta.variant;
          _root = archivedGame.makeTree();
          playersAnalysis = archivedGame.playersAnalysis;
        }
      case AnalysisLine(
        :final variant,
        :final usiLine,
        :final clocks,
        :final clockConfig,
        :final record,
      ):
        {
          _variant = variant;
          final line = UsiLine.parse(usiLine, rule: variant.rule);
          _root = record != null
              ? Root.fromRecord(record)
              : Root.fromMoves(line.position, line.moves);
          _root.clock = clockConfig?.startTime;
          if (clocks != null) {
            for (final (index, node) in _root.mainline.indexed) {
              node.clock = clocks.elementAtOrNull(index);
            }
          }
        }
      case Standalone(:final variant):
        {
          final saved = _savedStandalone;
          _variant = saved?.variant ?? variant;
          _root = saved?.root ?? Root(position: _variant.initialPosition);

          // We want to keep the standalone analysis session alive even if the user navigates away
          ref.onCancel(() {
            if (_root.mainline.isNotEmpty) {
              _savedStandalone = (root: _root, path: _currentPath, variant: _variant);
            }
          });
        }
      case ActiveCorrespondenceGame(:final gameFullId):
        {
          activeCorrespondenceGame = await _gameRepository.getActiveCorrespondenceGame(gameFullId);
          _variant = activeCorrespondenceGame.meta.variant;
          _root = activeCorrespondenceGame.makeTree();
        }
    }

    final isComputerAnalysisAllowed =
        _root.position.isSearchable &&
        switch (options) {
          AnalysisLine(:final isComputerAnalysisAllowed) => isComputerAnalysisAllowed,
          ArchivedGame() => _canAnalyse(archivedGame),
          Standalone() => true,
          ActiveCorrespondenceGame() => false,
        };

    final currentPath = switch (options) {
      Standalone() when _savedStandalone != null => _savedStandalone!.path,
      AnalysisOptions(:final initialMoveCursor?) => UsiPath.fromNodeList(
        _root.mainline.take(initialMoveCursor),
      ),
      _ => _root.mainlinePath,
    };
    final currentNode = _root.nodeAt(currentPath);

    Forecast? forecast;

    if (activeCorrespondenceGame != null) {
      // Premove paths are saved on the server, so if the user has already added some premoves on web,
      // we need to add them to our tree here as well.
      // Adding nodes in the loop below changes _root.mainline, so save the current mainline path here
      final gameMainlinePath = _root.mainlinePath;

      final paths = <UsiPath>[];
      for (final line
          in activeCorrespondenceGame.correspondenceForecast ??
              const IListConst<IList<MoveOrDrop>>([])) {
        _root.addMovesAt(gameMainlinePath, line);
        paths.add(UsiPath.fromUsiMoves(line.map((move) => move.usi), rule: _variant.rule));
      }

      forecast = Forecast(onMyTurn: activeCorrespondenceGame.isMyTurn, lines: paths.lock);
    }

    // don't use ref.watch here: we don't want to invalidate state when the
    // analysis preferences change
    final prefs = ref.read(analysisPreferencesProvider);

    final analysisState = AnalysisState(
      variant: _variant,
      gameId: options.gameId,
      archivedGame: archivedGame,
      currentPath: currentPath,
      clocks: _getClocks(currentPath),
      mainlineClocks: _getMainlineClocks(),
      clockConfig: switch (options) {
        AnalysisLine(:final clockConfig) => clockConfig,
        _ => null,
      },
      recordedMoveTimes: switch (options) {
        AnalysisLine(:final moveTimes) => moveTimes,
        _ => null,
      },
      pathToLiveMove: activeCorrespondenceGame != null
          ? _liveMovePath(activeCorrespondenceGame)
          : null,
      forecast: forecast,
      isOnMainline: _root.isOnMainline(currentPath),
      root: _root.view,
      currentNode: AnalysisCurrentNode.fromNode(currentNode),
      lastMove: currentNode is Branch ? currentNode.playedMove.move : null,
      pov: options.orientation,
      isComputerAnalysisAllowed: isComputerAnalysisAllowed,
      isServerAnalysisEnabled: prefs.enableServerAnalysis,
      evaluationContext: EvaluationContext(
        id: options.contextId,
        variant: _variant,
        initialPosition: _root.position,
      ),
      playersAnalysis: playersAnalysis,
      acplChartData: playersAnalysis != null ? makeAcplChartData() : null,
    );

    // We need to define the state value in the build method because `requestEval` require the state
    // to have a value.
    state = AsyncData(analysisState);
    _currentPath = analysisState.currentPath;

    socketClient.firstConnection
        .timeout(const Duration(seconds: 3))
        .onError((_, _) {})
        .whenComplete(() {
          if (!ref.mounted) return;
          if (state.requireValue.isEngineAvailable(evaluationPrefs)) {
            requestEval();
          } else if (options case ActiveCorrespondenceGame(:final gameFullId)) {
            socketClient.send('startWatching', gameFullId.gameId.value);
          }
        });

    return analysisState;
  }

  /// Whether [game] is over, or was played elsewhere.
  static bool _canAnalyse(ExportedGame? game) =>
      game != null && (game.finished || game.source.isImport);

  /// The path of the last move that was played in [game], which the forecast lines come after.
  UsiPath _liveMovePath(PlayableGame game) =>
      UsiPath.fromNodeList(_root.mainline.take(game.steps.length - 1));

  /// Starts an empty standalone analysis of another variant.
  void changeVariant(Variant variant) {
    assert(options is Standalone);
    if (variant == _variant) return;
    _savedStandalone = (
      root: Root(position: variant.initialPosition),
      path: UsiPath.empty,
      variant: variant,
    );
    ref.invalidateSelf();
  }

  void clearSavedStandaloneAnalysis() {
    _savedStandalone = null;
    ref.invalidateSelf();
  }

  Future<void> onFocusRegained() async {
    if (options case ActiveCorrespondenceGame(:final gameFullId)) {
      final updatedGame = await _gameRepository.getActiveCorrespondenceGame(gameFullId);
      if (!ref.mounted) return;
      _addNewLiveMoves(
        updatedGame.steps
            // Skip one more step, since the first one is the initial position
            .skip(1 + state.requireValue.pathToLiveMove!.size)
            .map((step) => step.playedMove!.move),
      );
    }
  }

  void _addNewLiveMoves(Iterable<MoveOrDrop> moves) {
    final newLiveMovePath = _root.addMovesAt(state.requireValue.pathToLiveMove!, moves);

    _root.promoteAt(newLiveMovePath!, toMainline: true);
    _setPath(
      // If the move cursor was on the live move, follow the game and move to the new live move.
      // Otherwise, stay on the current path.
      state.requireValue.pathToLiveMove == state.requireValue.currentPath
          ? newLiveMovePath
          : state.requireValue.currentPath,
      shouldRecomputeRootView: true,
      shouldForceShowVariation: true,
    );

    state = AsyncData(
      state.requireValue.copyWith(
        forecast: moves.fold(
          state.requireValue.forecast,
          (forecast, move) => forecast!.playMove(move),
        ),
        pathToLiveMove: newLiveMovePath,
      ),
    );
  }

  void _handleSocketEvent(SocketEvent event) {
    if (!state.hasValue) {
      return;
    }

    switch (event.topic) {
      case 'sfen':
        _handleSfenEvent(SfenSocketEvent.fromJson(event.data as Map<String, dynamic>));
    }
  }

  void _handleSfenEvent(SfenSocketEvent sfenEvent) {
    final isNewMove =
        sfenEvent.id == options.gameId &&
        state.requireValue.liveMoveNode != null &&
        // The server sends an initial SFEN event on connection, ignore that here
        !state.requireValue.liveMoveNode!.position.sfen.startsWith(sfenEvent.sfen);

    if (!isNewMove) {
      return;
    }

    final livePosition = state.requireValue.liveMoveNode!.position;
    final isNextMove =
        livePosition.isLegal(sfenEvent.lastMove) &&
        livePosition.playUnchecked(sfenEvent.lastMove).sfen.startsWith(sfenEvent.sfen);

    if (isNextMove) {
      _addNewLiveMoves([sfenEvent.lastMove]);
    } else {
      // Moves were missed, for example while the socket was disconnected.
      unawaited(onFocusRegained());
    }
  }

  @override
  void onCurrentPathEvalChanged(bool isSameEvalString) {
    _refreshCurrentNode(recomputeRootView: !isSameEvalString);
  }

  void _refreshCurrentNode({bool recomputeRootView = false}) {
    state = AsyncData(
      state.requireValue.copyWith(
        root: recomputeRootView ? _root.view : state.requireValue.root,
        currentNode: AnalysisCurrentNode.fromNode(_root.nodeAt(state.requireValue.currentPath)),
      ),
    );
  }

  void onUserMove(MoveOrDrop move, {bool shouldReplace = false}) {
    if (!state.requireValue.currentPosition.isLegal(move)) return;

    final (newPath, isNewNode) = _root.addMoveAt(
      state.requireValue.currentPath,
      move,
      replace: shouldReplace,
      isUserAdded: options.isServerGameAnalysis,
    );
    if (newPath != null) {
      _setPath(newPath, shouldRecomputeRootView: isNewNode, shouldForceShowVariation: true);
    }
  }

  void userPrevious({bool fastSeek = false}) {
    _setPath(
      state.requireValue.currentPath.penultimate,
      isNavigating: true,
      keepCollapsed: fastSeek,
    );
  }

  void userNext({bool fastSeek = false}) {
    final curState = state.requireValue;
    if (!curState.currentNode.hasChild) return;
    _setPath(
      curState.currentPath + _root.nodeAt(curState.currentPath).children.first.id,
      isNavigating: true,
      keepCollapsed: fastSeek,
    );
  }

  void jumpToNthNodeOnMainline(int n) {
    UsiPath path = _root.mainlinePath;
    while (!path.penultimate.isEmpty) {
      path = path.penultimate;
    }
    Node? node = _root.nodeAt(path);
    int count = 0;

    while (node != null && count < n) {
      if (node.children.isNotEmpty) {
        path = path + node.children.first.id;
        node = _root.nodeAt(path);
        count++;
      } else {
        break;
      }
    }

    if (node != null) {
      userJump(path);
    }
  }

  void toggleBoard() {
    final curState = state.requireValue;
    state = AsyncData(curState.copyWith(pov: curState.pov.opposite));
  }

  @override
  void userJump(UsiPath path) {
    _setPath(path);
  }

  @override
  void expandVariations(UsiPath path) {
    final node = _root.nodeAt(path);

    final childrenToShow = _root.isOnMainline(path) ? node.children.skip(1) : node.children;

    for (final child in childrenToShow) {
      child.isCollapsed = false;
      for (final grandChild in child.children) {
        grandChild.isCollapsed = false;
      }
    }
    state = AsyncData(state.requireValue.copyWith(root: _root.view));
  }

  @override
  void collapseVariations(UsiPath path) {
    final node = _root.nodeAt(path);

    for (final child in node.children) {
      child.isCollapsed = true;
    }

    state = AsyncData(state.requireValue.copyWith(root: _root.view));
  }

  @override
  void promoteVariation(UsiPath path, bool toMainline) {
    _root.promoteAt(path, toMainline: toMainline);
    final curState = state.requireValue;
    state = AsyncData(
      curState.copyWith(isOnMainline: _root.isOnMainline(curState.currentPath), root: _root.view),
    );
  }

  @override
  void deleteFromHere(UsiPath path) {
    _root.deleteAt(path);
    _setPath(path.penultimate, shouldRecomputeRootView: true);
  }

  @override
  String makeUsiLine(UsiPath path) => _root.makeUsiLine(path);

  void addCurrentPathAsPremove() {
    final previousState = state.requireValue;
    state = AsyncData(
      state.requireValue.copyWith(
        forecast: state.requireValue.forecast!.add(
          state.requireValue.currentPath.stripPrefix(state.requireValue.pathToLiveMove!),
        ),
      ),
    );

    if (!state.requireValue.forecast!.onMyTurn) {
      _syncForecast(previousState);
    }
  }

  void playPendingMoveAndSaveForecast() {
    if (!state.hasValue || state.requireValue.pendingMove == null) return;

    final previousState = state.requireValue;
    final moveToPlay = previousState.pendingMove!.move;

    final newForecast = state.requireValue.forecast!.playMove(moveToPlay);

    final newLiveMovePath = UsiPath.join(
      state.requireValue.pathToLiveMove!,
      UsiPath.fromId(UsiCharPair.fromMove(moveToPlay, rule: _variant.rule)),
    );

    state = AsyncData(
      state.requireValue.copyWith(forecast: newForecast, pathToLiveMove: newLiveMovePath),
    );

    _saveForecast(
      newForecast.toApiForecast(_root.branchAt(newLiveMovePath)!.view),
      moveToPlay: moveToPlay,
      previousState: previousState,
    );
  }

  void removePremovePath(UsiPath path) {
    final previousState = state.requireValue;
    state = AsyncData(previousState.copyWith(forecast: previousState.forecast!.remove(path)));

    _syncForecast(previousState);
  }

  void _syncForecast(AnalysisState previousState) {
    final pathToLiveMove = state.requireValue.pathToLiveMove!;

    _saveForecast(
      state.requireValue.forecast!.toApiForecast(
        pathToLiveMove.isEmpty ? _root.view : _root.branchAt(pathToLiveMove)!.view,
      ),
      previousState: previousState,
    );
  }

  /// Sends the forecast, and goes back to that of [previousState] if the server did not take it.
  Future<void> _saveForecast(
    String forecast, {
    required AnalysisState previousState,
    MoveOrDrop? moveToPlay,
  }) async {
    try {
      await _gameRepository.saveForecast(
        gameId: (options as ActiveCorrespondenceGame).gameFullId,
        forecast: forecast,
        moveToPlay: moveToPlay,
      );
    } catch (e, st) {
      _logger.warning('Could not save the forecast', e, st);
      if (!ref.mounted) return;
      ref
          .read(uiEventBusProvider)
          .emit(const ShowErrorEvent('Could not save the conditional premoves'));
      state = AsyncData(
        state.requireValue.copyWith(
          forecast: previousState.forecast,
          pathToLiveMove: previousState.pathToLiveMove,
        ),
      );
    }
  }

  /// Makes the text of the mainline, from the initial position, to share it.
  String makeExportUsi() => UsiLine(
    position: _root.position,
    moves: [for (final node in _root.mainline) node.playedMove.move],
  ).toString();

  /// The moves with their variations and comments, to write them as KIF or CSA.
  GameRecord makeExportRecord() => switch (options) {
    AnalysisLine(:final record?) => _root.toRecord(
      tags: record.tags,
      // How the game ended only makes sense after its own moves.
      termination:
          _root.mainline.map((node) => node.playedMove.move).toIList() ==
              record.steps.map((step) => step.move).toIList()
          ? record.termination
          : null,
    ),
    AnalysisLine(:final sente, :final gote) => _root.toRecord(
      tags: IMap({'Sente': ?sente?.name, 'Gote': ?gote?.name}),
    ),
    _ => _root.toRecord(),
  };

  Future<void> toggleBookmark() async {
    if (state.hasValue) {
      final game = state.requireValue.archivedGame;
      if (game == null) return;
      final toggledBookmark = !(game.data.bookmarked ?? false);
      await ref.read(accountServiceProvider).setGameBookmark(game.id, bookmark: toggledBookmark);
      if (!ref.mounted) return;
      state = AsyncValue.data(
        state.requireValue.copyWith(
          archivedGame: state.requireValue.archivedGame?.copyWith(
            data: game.data.copyWith(bookmarked: toggledBookmark),
          ),
        ),
      );
    }
  }

  void _setPath(
    UsiPath path, {
    bool shouldForceShowVariation = false,
    bool shouldRecomputeRootView = false,

    /// Whether the user is navigating through the moves (as opposed to playing a move).
    bool isNavigating = false,
    bool keepCollapsed = false,
  }) {
    _currentPath = path;
    final curState = state.requireValue;
    final pathChange = curState.currentPath != path;
    final currentNode = _root.nodeAt(path);

    bool pathWasExpanded = false;
    if (pathChange && !keepCollapsed) {
      for (final child in currentNode.children) {
        if (child.isCollapsed) {
          child.isCollapsed = false;
          pathWasExpanded = true;
        }
      }
    }

    // always show variation if the user plays a move
    if (shouldForceShowVariation && currentNode is Branch && currentNode.isCollapsed) {
      _root.updateAt(path, (node) {
        if (node is Branch) node.isCollapsed = false;
      });
    }

    // root view is only used to display move list, so we need to
    // recompute the root view only when the nodelist length changes
    // or a variation is hidden/shown
    final rootView = shouldForceShowVariation || shouldRecomputeRootView || pathWasExpanded
        ? _root.view
        : curState.root;

    final isForward = path.size > curState.currentPath.size;
    if (currentNode is Branch) {
      if (pathChange) {
        final moveFeedbackService = ref.read(moveFeedbackServiceProvider);
        if (!isNavigating && isForward) {
          moveFeedbackService.playedMove(currentNode.playedMove);
        } else {
          moveFeedbackService.replayedMove(currentNode.playedMove);
        }
      }

      state = AsyncData(
        curState.copyWith(
          currentPath: path,
          clocks: _getClocks(path),
          isOnMainline: _root.isOnMainline(path),
          currentNode: AnalysisCurrentNode.fromNode(currentNode),
          lastMove: currentNode.playedMove.move,
          root: rootView,
        ),
      );
    } else {
      state = AsyncData(
        curState.copyWith(
          currentPath: path,
          clocks: _getClocks(path),
          isOnMainline: _root.isOnMainline(path),
          currentNode: AnalysisCurrentNode.fromNode(currentNode),
          lastMove: null,
          root: rootView,
        ),
      );
    }

    if (pathChange) {
      state = AsyncData(state.requireValue.copyWith(engineInThreatMode: false));
      requestEval();
    }
  }

  /// The clock left after each mainline move, null unless every one of them carries a reading.
  IList<Duration>? _getMainlineClocks() {
    final clocks = _root.mainline.map((branch) => branch.clock).toIList();
    return clocks.isEmpty || clocks.any((clock) => clock == null)
        ? null
        : clocks.map((clock) => clock!).toIList();
  }

  /// The clocks to show either side of the board at [path].
  ///
  /// The node holds the clock of the side that has just moved, so the side to move is shown the
  /// clock of its parent — the last reading it had. Both start with that of the root.
  ({Duration? parentClock, Duration? clock}) _getClocks(UsiPath path) {
    final node = _root.nodeAt(path);
    final parent = _root.parentAt(path);

    return (parentClock: node is Branch ? parent.clock : node.clock, clock: node.clock);
  }

  @override
  Future<void> requestServerAnalysis([Side? side]) async {
    super.requestServerAnalysis(side ?? options.orientation);
  }

  @override
  Future<void> onServerAnalysisEvent(ServerEvalEvent event) async {
    state = AsyncData(
      state.requireValue.copyWith(
        acplChartData: makeAcplChartData(),
        playersAnalysis: event.analysis != null
            ? (sente: event.analysis!.sente, gote: event.analysis!.gote)
            : null,
        root: _root.view,
      ),
    );
  }
}

@freezed
sealed class const AnalysisState._()
    with _$AnalysisState, EvaluationMixinState<AnalysisState>, ServerAnalysisMixinState
    implements CommonAnalysisState {
  @override
  AnalysisState withThreatMode(bool engineInThreatMode) =>
      copyWith(engineInThreatMode: engineInThreatMode);

  const factory({
    /// The ID of the game if it's a game of the server.
    required GameId? gameId,

    /// The archived game if it's a finished game of the server.
    ExportedGame? archivedGame,

    /// The variant of the analysis.
    required Variant variant,

    /// Immutable view of the whole tree
    required ViewRoot root,

    /// The current node in the analysis view.
    ///
    /// This is an immutable copy of the actual [Node] at the `currentPath`.
    /// We don't want to use [Node.view] here because it'd copy the whole tree
    /// under the current node and it's expensive.
    required AnalysisCurrentNode currentNode,

    /// The path to the current node in the analysis view.
    required UsiPath currentPath,

    /// The clocks at the current node, if the analysed game carries any.
    required ({Duration? parentClock, Duration? clock})? clocks,

    /// The clock left after each mainline move, if every one of them carries a reading.
    ///
    /// Read off the tree once, when the analysis is loaded, so moves added since are not part of
    /// it — the same way [archivedGame] holds the game as it was played.
    IList<Duration>? mainlineClocks,

    /// The time spent on each move of an imported game.
    IList<Duration>? recordedMoveTimes,

    /// The time control of the game the line comes from, if it is not a game of the server.
    ClockConfig? clockConfig,

    /// If this is a correspondence game, the path to the last move that has been played.
    required UsiPath? pathToLiveMove,

    /// If this is a correspondence game, stores the current set of conditional premoves.
    required Forecast? forecast,

    /// Whether the current path is on the mainline.
    required bool isOnMainline,

    /// The side to display the board from.
    required Side pov,

    /// Whether computer evaluation is allowed for this analysis.
    ///
    /// Acts on both local and server analysis.
    required bool isComputerAnalysisAllowed,

    /// Whether the user has enabled server analysis.
    required bool isServerAnalysisEnabled,

    /// The context that the local engine is initialized with.
    required EvaluationContext evaluationContext,

    /// The last move played.
    MoveOrDrop? lastMove,

    /// Optional server analysis to display player stats.
    PlayersAnalysis? playersAnalysis,

    /// Optional ACPL chart data of the game, coming from server analysis.
    IList<ExternalEval>? acplChartData,

    @Default(false) bool engineInThreatMode,
  }) = _AnalysisState;

  /// The clock left after each mainline move, empty if the game was played without one.
  ///
  /// A game of the server is authoritative about its own clocks; anything else is read off the tree.
  IList<Duration> get chartClocks =>
      archivedGame?.clocks ?? mainlineClocks ?? const IListConst<Duration>([]);

  /// The time spent on each mainline move, empty if the game was played without a clock.
  IList<Duration> get chartMoveTimes =>
      archivedGame?.moveTimes ??
      recordedMoveTimes ??
      (clockConfig?.hasByoyomi == true
          ? const IListConst([])
          : moveTimesFromClocks(mainlineClocks, Duration(seconds: clockConfig?.increment ?? 0)));

  /// The result of the game, if it is a finished game of the server.
  AnalysisGameResult? get gameResult =>
      archivedGame != null ? AnalysisGameResult.ofGame(archivedGame!) : null;

  /// Whether the analysis is for a game of the server.
  bool get isServerGameAnalysis => gameId != null;

  /// Non-null if server analysis is allowed for this analysis.
  ///
  /// It must be a finished game or an imported game.
  @override
  ServerAnalysisSource? get serverAnalysisSource =>
      gameId != null && AnalysisController._canAnalyse(archivedGame)
      ? ServerAnalysisSource.game(gameId: gameId!)
      : null;

  /// Whether the user can request server analysis and has not yet done so.
  bool get canRequestServerAnalysis => serverAnalysisSource != null && !hasServerAnalysis;

  /// Whether the server analysis is available.
  bool get hasServerAnalysis => playersAnalysis != null;

  /// Whether an evaluation can be available
  bool hasAvailableEval(EngineEvaluationPrefState prefs) =>
      isEngineAvailable(prefs) ||
      (isComputerAnalysisAllowed && isServerAnalysisEnabled && hasServerAnalysis);

  /// Whether the engine is allowed for this analysis.
  bool get isEngineAllowed => isComputerAnalysisAllowed;

  ViewNode? get liveMoveNode => pathToLiveMove != null
      ? pathToLiveMove!.isEmpty
            ? root
            : root.branchesOn(pathToLiveMove!).last
      : null;

  bool get branchedOffFromLiveMove =>
      forecast != null &&
      pathToLiveMove != null &&
      currentPath != pathToLiveMove &&
      currentPath.contains(pathToLiveMove!);

  /// If the current node branches off from the live move and is not yet saved as a premove,
  /// the part of [AnalysisState.currentPath] that would be saved as a premove line. null otherwise.
  UsiPath? get currentPremoveCandidate {
    if (!branchedOffFromLiveMove) {
      return null;
    }

    final candidate = currentPath.stripPrefix(pathToLiveMove!);
    return forecast!.isCandidate(candidate) ? candidate : null;
  }

  /// If it's our turn and we have branched off from the main line, this is the move we would play
  /// if we to save the entire current path as a premove line.
  PlayedMove? get pendingMove => forecast?.onMyTurn == true && branchedOffFromLiveMove
      ? liveMoveNode!.childById(currentPath.stripPrefix(pathToLiveMove!).head!)?.playedMove
      : null;

  IList<UsiPath>? get linesForPendingMove =>
      pendingMove != null ? forecast?.linesStartingWith(pendingMove!.move) : null;

  @override
  bool isEngineAvailable(EngineEvaluationPrefState prefs) => isEngineAllowed && prefs.isEnabled;

  @override
  Position get currentPosition => currentNode.position;

  bool get canGoNext => currentNode.hasChild;
  bool get canGoBack => currentPath.size > UsiPath.empty.size;

  EngineGaugeParams engineGaugeParams(EngineEvaluationPrefState prefs) => (
    isLocalEngineAvailable: isEngineAvailable(prefs),
    orientation: pov,
    position: currentPosition,
    savedEval: currentNode.eval,
    serverEval: currentNode.serverEval,
    filters: (context: evaluationContext, path: currentPath),
  );
}

@freezed
sealed class const AnalysisCurrentNode._()
    with _$AnalysisCurrentNode
    implements AnalysisCurrentNodeInterface {
  const factory({
    required Position position,
    required bool hasChild,
    required bool isRoot,
    PlayedMove? playedMove,
    ClientEval? eval,
    ExternalEval? serverEval,
    @Default(NodeAnnotations.empty) NodeAnnotations annotations,
  }) = _AnalysisCurrentNode;

  factory fromNode(Node node) => AnalysisCurrentNode(
    playedMove: node is Branch ? node.playedMove : null,
    position: node.position,
    isRoot: node is Root,
    hasChild: node.children.isNotEmpty,
    eval: node.eval,
    serverEval: node.serverEval,
    annotations: node.annotations,
  );

  @override
  IList<Glyph> get glyphs => annotations.glyphs;

  IList<NodeComment> get comments => annotations.comments;

  /// The circles and arrows drawn on the position.
  IList<NodeShape> get shapes => annotations.shapes;
}
