import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_state.dart';
import 'package:lichess_mobile/src/model/analysis/server_analysis_mixin.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/chat/chat_mixin.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:shogiground/shogiground.dart';

part 'study_controller.freezed.dart';

/// How long the server has to confirm a move before the app checks that it was saved.
///
/// Longer than the time that the socket gives to a ping, so that a new connection which does not work
/// is already gone by then.
const kStudyMoveConfirmationTimeout = Duration(seconds: 10);

typedef StudyOptions = ({StudyId id, StudyChapterId? initialChapter});

final studyControllerProvider = AsyncNotifierProvider.autoDispose
    .family<StudyController, StudyState, StudyOptions>(
      StudyController.new,
      name: 'StudyControllerProvider',
    );

enum ChapterServerAnalysisStatus() {
  canRequest,
  notEnoughMoves,
  notWriteable,
  available,
}

class StudyController(final StudyOptions options)
    extends AsyncNotifier<StudyState>
    with EngineEvaluationMixin, ServerAnalysisMixin, ChatMixin<StudyState>
    implements GameTreeNotifier {
  late Root _root;

  Timer? _opponentFirstMoveTimer;
  StreamSubscription<SocketEvent>? _socketSubscription;
  final _likeDebouncer = Debouncer(const Duration(milliseconds: 500));

  SocketClient? _socketClient;
  StreamSubscription<void>? _socketConnectedSubscription;

  /// The moves added to the study that the server has not confirmed yet, the oldest first.
  final _unconfirmedMoves = <({StudyChapterId chapterId, UsiPath path})>{};
  Timer? _confirmationTimer;
  bool _isCheckingUnconfirmedMoves = false;

  /// Whether the user knows that moves are not saved, until the server saves one again.
  bool _hasWarnedOfUnsavedMoves = false;

  @override
  @protected
  SocketClient? get socketClient => _socketClient;

  @override
  @protected
  Root get positionTree => _root;

  @override
  @protected
  StringId get chatId => options.id;

  @override
  @protected
  String get chatReportResource => 'study/${options.id}';

  @override
  @protected
  bool get chatIsPublic => true;

  @override
  Future<StudyState> build() async {
    ref.onDispose(() {
      _opponentFirstMoveTimer?.cancel();
      _socketSubscription?.cancel();
      _socketConnectedSubscription?.cancel();
      _confirmationTimer?.cancel();
      _unconfirmedMoves.clear();
      _likeDebouncer.cancel();
    });
    final socketPool = ref.watch(socketPoolProvider);
    final data = await ref
        .read(studyRepositoryProvider)
        .getStudy(id: options.id, chapterId: options.initialChapter);

    _socketClient = socketPool.open(
      Uri(path: '/study/${options.id}/socket/v6'),
      version: data.study.socketVersion,
    );
    _socketSubscription?.cancel();
    _socketSubscription = _socketClient?.stream.listen(handleSocketEvent);
    // The moves made while the socket was down are only sent now.
    _socketConnectedSubscription?.cancel();
    _socketConnectedSubscription = _socketClient?.connectedStream.listen(
      (_) => _restartConfirmationTimer(),
    );

    _loadChapter(data);
    final chatState = await initChat(data.study.chat);

    // The engine may have changed the state in the meantime.
    return state.requireValue.copyWith(chatState: chatState);
  }

  @override
  void onCurrentPathEvalChanged(bool isSameEvalString) {
    _refreshCurrentNode(recomputeRootView: !isSameEvalString);
  }

  void _refreshCurrentNode({bool recomputeRootView = false}) {
    state = AsyncData(
      state.requireValue.copyWith(
        root: recomputeRootView ? _root.view : state.requireValue.root,
        currentNode: StudyCurrentNode.fromNode(_root.nodeAt(state.requireValue.currentPath)),
      ),
    );
  }

  Future<void> nextChapter() async {
    if (state.hasValue) {
      final chapters = state.requireValue.study.chapters;
      final currentChapterIndex = chapters.indexWhere(
        (chapter) => chapter.id == state.requireValue.study.chapter.id,
      );
      goToChapter(chapters[currentChapterIndex + 1].id);
    }
  }

  Future<void> goToChapter(StudyChapterId chapterId) async {
    final data = await ref
        .read(studyRepositoryProvider)
        .getStudy(id: options.id, chapterId: chapterId);
    if (!ref.mounted) return;

    _hasWarnedOfUnsavedMoves = false;
    _loadChapter(data);
    _ensureItsOurTurnIfGamebook();
  }

  void _loadChapter(StudyData data) {
    final StudyData(:study, :tree, :serverAnalysis) = data;

    final variant = study.chapter.setup.variant;
    final orientation = study.chapter.setup.orientation;

    final UserId? me = ref.read(authControllerProvider)?.user.id;

    // The chat is that of the whole study.
    final chatState = state.value?.chatState;

    // Some studies have illegal starting positions. This is usually the case for introductory
    // chapters. We do not treat this as an error, but display a static board instead.
    if (tree == null) {
      final illegalPositionState = StudyState(
        chatState: chatState,
        myId: me,
        variant: variant,
        study: study,
        currentPath: UsiPath.empty,
        clocks: null,
        isOnMainline: true,
        root: null,
        currentNode: StudyCurrentNode.illegalPosition(),
        // EvaluationContext needs an initial position, but it doesn't matter what we pass here,
        // since the position is illegal and `isComputerAnalysisAllowed` is false anyway.
        evaluationContext: EvaluationContext(
          id: study.chapter.id,
          variant: variant,
          initialPosition: variant.initialPosition,
        ),
        pov: orientation,
        isComputerAnalysisAllowed: false,
        gamebookActive: false,
      );
      state = AsyncData(illegalPositionState);
      return;
    }

    _root = tree;

    const currentPath = UsiPath.empty;
    MoveOrDrop? lastMove;

    final studyState = StudyState(
      chatState: chatState,
      myId: me,
      variant: variant,
      study: study,
      currentPath: currentPath,
      clocks: _getClocks(currentPath),
      isOnMainline: true,
      root: _root.view,
      currentNode: StudyCurrentNode.fromNode(_root),
      evaluationContext: EvaluationContext(
        id: study.chapter.id,
        variant: variant,
        initialPosition: _root.position,
      ),
      lastMove: lastMove,
      pov: orientation,
      isComputerAnalysisAllowed:
          study.chapter.features.computer && !study.chapter.gamebook && _root.position.isSearchable,
      gamebookActive: study.chapter.gamebook,
      serverAnalysis: serverAnalysis,
      acplChartData: serverAnalysis != null ? makeAcplChartData() : null,
    );

    // We need to define the state value in the build method because `requestEval` require the state
    // to have a value.
    state = AsyncData(studyState);

    if (state.requireValue.isEngineAvailable(evaluationPrefs)) {
      socketClient?.firstConnection.then((_) {
        if (!ref.mounted) return;
        requestEval();
      });
    }
  }

  void toggleLike() {
    _likeDebouncer(() {
      if (!state.hasValue) return;
      final liked = state.requireValue.study.liked;
      _socketClient?.send('like', {'liked': !liked});
      state = AsyncValue.data(
        state.requireValue.copyWith(study: state.requireValue.study.copyWith(liked: !liked)),
      );
    });
  }

  @protected
  @override
  void updateChatState(ChatState newState) {
    state = AsyncValue.data(state.requireValue.copyWith(chatState: newState));
  }

  @protected
  @override
  void handleSocketEvent(SocketEvent event) {
    super.handleSocketEvent(event);

    if (!state.hasValue) {
      assert(false, 'received a game SocketEvent while StudyState is null');
      return;
    }
    switch (event.topic) {
      case 'liking':
        final data = (event.data as Map<String, dynamic>)['l'] as Map<String, dynamic>;
        final likes = data['likes'] as int;
        final bool meLiked = data['me'] as bool;
        state = AsyncValue.data(
          state.requireValue.copyWith(
            study: state.requireValue.study.copyWith(liked: meLiked, likes: likes),
          ),
        );

      // Sent to everyone in the study, the author of the move included. Whoever made it, the move
      // is in the study. The `sri` of the author is not the one of the app: lila-ws hides it.
      case 'addNode':
        if (event.data case {
          'p': {'chapterId': final String chapterId, 'path': final String path},
          'n': {'id': final String nodeId},
        }) {
          final isConfirmed = _unconfirmedMoves.remove((
            chapterId: StudyChapterId(chapterId),
            path: UsiPath(path + nodeId),
          ));
          if (isConfirmed) {
            _hasWarnedOfUnsavedMoves = false;
            _restartConfirmationTimer();
          }
        }

      // The server refused a change of ours, without saying which one.
      case 'reload':
        if (event.data case {'chapterId': final String chapterId}
            when chapterId == _unconfirmedMoves.firstOrNull?.chapterId.value) {
          // Once warned, the timer is enough: no need to check each refused move.
          if (!_hasWarnedOfUnsavedMoves) _checkUnconfirmedMoves();
        }
    }
  }

  // Some gamebook studies start with the opponent's turn, so trigger their move after a delay
  void _ensureItsOurTurnIfGamebook() {
    _opponentFirstMoveTimer?.cancel();
    if (state.requireValue.isAtStartOfChapter &&
        state.requireValue.gamebookActive &&
        state.requireValue.gamebookComment == null &&
        state.requireValue.currentPosition != null &&
        state.requireValue.currentPosition!.turn != state.requireValue.pov) {
      _opponentFirstMoveTimer = Timer(const Duration(milliseconds: 750), () {
        userNext();
      });
    }
  }

  void onUserMove(MoveOrDrop move) {
    if (!state.hasValue || state.requireValue.currentPosition == null) return;

    if (!state.requireValue.currentPosition!.isLegal(move)) return;

    _sendMoveToSocket(move);

    final (newPath, isNewNode) = _root.addMoveAt(state.requireValue.currentPath, move);
    if (newPath != null) {
      if (isNewNode && state.requireValue.isWriteable) _expectConfirmation(newPath);
      _setPath(newPath, shouldRecomputeRootView: isNewNode, shouldForceShowVariation: true);
    }

    if (state.requireValue.gamebookActive) {
      final comment = state.requireValue.gamebookComment;
      // If there's no explicit comment why the move was good/bad, trigger next/previous move automatically
      if (comment == null) {
        Timer(const Duration(milliseconds: 750), () {
          if (!ref.mounted) return;
          if (state.requireValue.isOnMainline) {
            userNext();
          } else {
            userPrevious();
          }
        });
      }
    }
  }

  void showGamebookSolution() {
    onUserMove(state.requireValue.currentNode.children.first);
  }

  void userPrevious({bool fastSeek = false}) {
    if (state.hasValue) {
      _setPath(
        state.requireValue.currentPath.penultimate,
        isNavigating: true,
        keepCollapsed: fastSeek,
      );
    }
  }

  void userNext({bool fastSeek = false}) {
    final state = this.state.value;
    if (state!.currentNode.children.isEmpty) return;
    _setPath(
      state.currentPath + _root.nodeAt(state.currentPath).children.first.id,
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
    final state = this.state.value;
    if (state != null) {
      this.state = AsyncValue.data(state.copyWith(pov: state.pov.opposite));
    }
  }

  void reset() {
    if (state.hasValue) {
      _setPath(UsiPath.empty);
      _ensureItsOurTurnIfGamebook();
    }
  }

  @override
  void userJump(UsiPath path) {
    _setPath(path);
  }

  @override
  void expandVariations(UsiPath path) {
    if (!state.hasValue) return;

    final node = _root.nodeAt(path);

    final childrenToShow = _root.isOnMainline(path) ? node.children.skip(1) : node.children;

    for (final child in childrenToShow) {
      child.isCollapsed = false;
      for (final grandChild in child.children) {
        grandChild.isCollapsed = false;
      }
    }
    state = AsyncValue.data(state.requireValue.copyWith(root: _root.view));
  }

  @override
  void collapseVariations(UsiPath path) {
    if (!state.hasValue) return;

    final node = _root.nodeAt(path);

    for (final child in node.children) {
      child.isCollapsed = true;
    }

    state = AsyncValue.data(state.requireValue.copyWith(root: _root.view));
  }

  @override
  void promoteVariation(UsiPath path, bool toMainline) {
    final state = this.state.value;
    if (state == null) return;
    _root.promoteAt(path, toMainline: toMainline);
    this.state = AsyncValue.data(
      state.copyWith(isOnMainline: _root.isOnMainline(state.currentPath), root: _root.view),
    );

    _recordChange('promote', {
      'toMainline': toMainline,
      'path': path.value,
      'ch': state.currentChapter.id.value,
    });
  }

  @override
  void deleteFromHere(UsiPath path) {
    if (!state.hasValue) return;

    _root.deleteAt(path);
    final chapterId = state.requireValue.currentChapter.id;
    _unconfirmedMoves.removeWhere((m) => m.chapterId == chapterId && m.path.contains(path));
    _recordChange('deleteNode', {'path': path.value, 'jumpTo': path.penultimate.value});
    _setPath(path.penultimate, shouldRecomputeRootView: true);
  }

  @override
  String makeUsiLine(UsiPath path) => _root.makeUsiLine(path);

  void _sendMoveToSocket(MoveOrDrop move) {
    final state = this.state.requireValue;
    if (state.isWriteable == false) return;

    _recordChange('anaUsi', {
      'usi': move.usi,
      'sfen': state.currentPosition!.sfen,
      'path': state.currentPath.value,
      'variant': state.variant.name,
    });
  }

  void _recordChange(String socketEvent, Map<String, dynamic> data) {
    if (!state.hasValue) return;
    if (state.requireValue.isWriteable == false) return;

    _socketClient?.send(socketEvent, {...data, 'ch': state.requireValue.study.chapter.id.value});
  }

  void _expectConfirmation(UsiPath path) {
    final isFirst = _unconfirmedMoves.isEmpty;
    _unconfirmedMoves.add((chapterId: state.requireValue.currentChapter.id, path: path));
    // The next moves don't restart the timer, or a fast player would never be warned.
    if (isFirst) _restartConfirmationTimer();
  }

  void _restartConfirmationTimer() {
    _confirmationTimer?.cancel();
    if (_unconfirmedMoves.isEmpty) return;
    _confirmationTimer = Timer(kStudyMoveConfirmationTimeout, () {
      // Without connection the moves wait to be sent: the timer starts again once connected.
      if (_socketClient?.isConnected == true) _checkUnconfirmedMoves();
    });
  }

  /// Looks for the oldest unconfirmed move in the study as the server has it, and warns the user if
  /// it is not there.
  ///
  /// The confirmation alone is not enough to tell: the socket may have missed it.
  Future<void> _checkUnconfirmedMoves() async {
    final oldest = _unconfirmedMoves.firstOrNull;
    if (oldest == null || _isCheckingUnconfirmedMoves) return;

    _isCheckingUnconfirmedMoves = true;
    try {
      final StudyData(:study, :tree) = await ref
          .read(studyRepositoryProvider)
          .getStudy(id: options.id, chapterId: oldest.chapterId);
      if (!ref.mounted) return;

      final isSaved = tree?.nodeAtOrNull(oldest.path) != null;
      if (isSaved && _unconfirmedMoves.contains(oldest)) {
        _hasWarnedOfUnsavedMoves = false;
        // The socket missed events, and would hold back all the next ones to wait for them.
        final socketVersion = _socketClient?.version;
        final studyVersion = study.socketVersion;
        if (socketVersion != null && studyVersion != null && studyVersion > socketVersion) {
          _socketClient?.setVersion(studyVersion);
        }
      }
      _unconfirmedMoves.removeWhere(
        (move) => move.chapterId == oldest.chapterId && tree?.nodeAtOrNull(move.path) != null,
      );
      if (_unconfirmedMoves.contains(oldest)) _warnOfUnsavedMoves();
    } on ServerException {
      if (!ref.mounted) return;
      if (_unconfirmedMoves.contains(oldest)) _warnOfUnsavedMoves();
    } catch (_) {
      // The network is failing: check again later.
      if (!ref.mounted) return;
    } finally {
      _isCheckingUnconfirmedMoves = false;
    }
    _restartConfirmationTimer();
  }

  /// The moves stay on the board: the user may want to copy them, or to play them again.
  void _warnOfUnsavedMoves() {
    _unconfirmedMoves.clear();
    if (_hasWarnedOfUnsavedMoves) return;
    _hasWarnedOfUnsavedMoves = true;
    ref
        .read(uiEventBusProvider)
        .emit(const ShowErrorEvent('Could not save your last moves in the study'));
  }

  void _setPath(
    UsiPath path, {
    bool shouldForceShowVariation = false,
    bool shouldRecomputeRootView = false,

    /// Whether the user is navigating through the moves (as opposed to playing a move).
    bool isNavigating = false,
    bool keepCollapsed = false,
  }) {
    final state = this.state.value;
    if (state == null) return;

    final pathChange = state.currentPath != path;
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
        : state.root;

    final isForward = path.size > state.currentPath.size;
    if (currentNode is Branch) {
      if (pathChange) {
        final moveFeedbackService = ref.read(moveFeedbackServiceProvider);
        if (!isNavigating && isForward) {
          moveFeedbackService.playedMove(currentNode.playedMove);
        } else {
          moveFeedbackService.replayedMove(currentNode.playedMove);
        }
      }

      this.state = AsyncValue.data(
        state.copyWith(
          currentPath: path,
          clocks: _getClocks(path),
          isOnMainline: _root.isOnMainline(path),
          currentNode: StudyCurrentNode.fromNode(currentNode),
          lastMove: currentNode.playedMove.move,
          root: rootView,
        ),
      );
    } else {
      this.state = AsyncValue.data(
        state.copyWith(
          currentPath: path,
          clocks: _getClocks(path),
          isOnMainline: _root.isOnMainline(path),
          currentNode: StudyCurrentNode.fromNode(currentNode),
          lastMove: null,
          root: rootView,
        ),
      );
    }

    if (pathChange) {
      this.state = AsyncData(this.state.requireValue.copyWith(engineInThreatMode: false));
      requestEval();
    }
  }

  @override
  Future<void> onServerAnalysisEvent(ServerEvalEvent event) async {
    final curState = state.requireValue;
    state = AsyncData(
      curState.copyWith(
        acplChartData: makeAcplChartData(),
        serverAnalysis: event.analysis ?? curState.serverAnalysis,
        root: _root.view,
      ),
    );
  }

  ({Duration? parentClock, Duration? clock}) _getClocks(UsiPath path) {
    final node = _root.nodeAt(path);
    final parent = _root.parentAt(path);

    return (parentClock: node is Branch ? parent.clock : node.clock, clock: node.clock);
  }
}

enum GamebookState() {
  startLesson,
  findTheMove,
  correctMove,
  incorrectMove,
  lessonComplete,
}

@freezed
sealed class const StudyState._()
    with _$StudyState, EvaluationMixinState<StudyState>, ChatMixinState, ServerAnalysisMixinState
    implements CommonAnalysisState {
  @override
  StudyState withThreatMode(bool engineInThreatMode) =>
      copyWith(engineInThreatMode: engineInThreatMode);

  const factory({
    UserId? myId,
    bool? isAdmin,
    required Study study,

    /// The variant of the current chapter
    required Variant variant,

    /// Immutable view of the whole tree. Null if the chapter's starting position is illegal.
    required ViewRoot? root,

    /// The current node in the study tree view.
    ///
    /// This is an immutable copy of the actual [Node] at the `currentPath`.
    /// We don't want to use [Node.view] here because it'd copy the whole tree
    /// under the current node and it's expensive.
    required StudyCurrentNode currentNode,

    /// The path to the current node in the analysis view.
    required UsiPath currentPath,

    /// Whether the current path is on the mainline.
    required bool isOnMainline,

    /// The context that the local engine is initialized with.
    required EvaluationContext evaluationContext,

    /// The side to display the board from.
    required Side pov,

    /// Whether local evaluation is allowed for this study.
    required bool isComputerAnalysisAllowed,

    /// Clocks if available.
    required ({Duration? parentClock, Duration? clock})? clocks,

    /// Whether we're currently in gamebook mode, where the user has to find the right moves.
    required bool gamebookActive,

    /// The last move played.
    MoveOrDrop? lastMove,

    @Default(false) bool engineInThreatMode,

    /// The server analysis, if one has been triggered on this chapter.
    ServerAnalysis? serverAnalysis,

    /// Optional ACPL chart data of the game, coming from server analysis.
    IList<ExternalEval>? acplChartData,

    ChatState? chatState,
  }) = _StudyState;

  /// Whether the current user is the owner of the study.
  bool get amIOwner => myId == study.ownerId || (isAdmin == true && canIContribute);

  /// The current user's member information, if available.
  StudyMember? get myMember => myId != null ? study.members[myId!] : null;

  /// Whether the current user can contribute to the study.
  bool get canIContribute => myMember?.role == 'w';

  /// Whether the study is writeable by the current user
  bool get isWriteable => canIContribute && !gamebookActive;

  /// Whether the engine is available for evaluation
  @override
  bool isEngineAvailable(EngineEvaluationPrefState prefs) =>
      isComputerAnalysisAllowed && prefs.isEnabled;

  bool get isServerAnalysisAllowed => !gamebookActive && study.chapter.features.computer;

  ChapterServerAnalysisStatus get chapterServerAnalysisStatus {
    if (serverAnalysis != null) {
      return ChapterServerAnalysisStatus.available;
    }

    if (root == null || root!.mainline.length < 4) {
      return ChapterServerAnalysisStatus.notEnoughMoves;
    }
    if (!isWriteable) {
      return ChapterServerAnalysisStatus.notWriteable;
    }
    return ChapterServerAnalysisStatus.canRequest;
  }

  @override
  ServerAnalysisSource? get serverAnalysisSource =>
      ServerAnalysisSource.studyChapter(studyId: study.id, chapterId: study.chapter.id);

  EngineGaugeParams? engineGaugeParams(EngineEvaluationPrefState prefs) => isEngineAvailable(prefs)
      ? (
          isLocalEngineAvailable: isEngineAvailable(prefs),
          orientation: pov,
          position: currentPosition!,
          savedEval: currentNode.eval,
          serverEval: currentNode.serverEval,
          filters: (context: evaluationContext, path: currentPath),
        )
      : null;

  @override
  Position? get currentPosition => currentNode.position;

  StudyChapter get currentChapter => study.chapter;
  bool get canGoNext => currentNode.children.isNotEmpty;
  bool get canGoBack => currentPath.size > UsiPath.empty.size;

  String get currentChapterTitle {
    final index = study.getChapterIndex(currentChapter.id);
    return '${index + 1}. ${study.chapters[index].name}';
  }

  bool get hasNextChapter => study.chapter.id != study.chapters.last.id;

  bool get isAtEndOfChapter => isOnMainline && currentNode.children.isEmpty;

  bool get isAtStartOfChapter => currentPath.isEmpty;

  String? get gamebookComment {
    final comment = currentNode.comments.map((comment) => comment.text).join('\n');
    return comment.isNotEmpty
        ? comment
        : gamebookState == GamebookState.incorrectMove
        ? gamebookDeviationComment
        : null;
  }

  /// Shown when the user asks for help to find the move to play in the current position.
  String? get gamebookHint => _mainlineGamebook?.hint;

  /// Shown when the current position follows a move that is not the expected one.
  String? get gamebookDeviationComment => _mainlineGamebook?.deviation;

  /// What the lesson says of the position of the mainline as deep as the current one.
  Gamebook? get _mainlineGamebook => currentPath.isEmpty
      ? root?.annotations.gamebook
      : root?.mainline.elementAtOrNull(currentPath.size - 1)?.annotations.gamebook;

  GamebookState get gamebookState {
    if (isAtEndOfChapter) return GamebookState.lessonComplete;

    final bool myTurn = currentNode.position!.turn == pov;
    if (isAtStartOfChapter && !myTurn) return GamebookState.startLesson;

    return myTurn
        ? GamebookState.findTheMove
        : isOnMainline
        ? GamebookState.correctMove
        : GamebookState.incorrectMove;
  }

  bool get isIntroductoryChapter => currentNode.isRoot && currentNode.children.isEmpty;

  PlayerSide get playerSide =>
      gamebookActive ? (pov == Side.sente ? PlayerSide.sente : PlayerSide.gote) : PlayerSide.both;

  PlayersAnalysis? get playersAnalysis => switch (serverAnalysis) {
    ServerAnalysis(:final sente, :final gote) => (sente: sente, gote: gote),
    null => null,
  };

  @override
  bool get chatEnabled => study.chat != null;
}

@freezed
sealed class const StudyCurrentNode._()
    with _$StudyCurrentNode
    implements AnalysisCurrentNodeInterface {
  const factory({
    // Null if the chapter's starting position is illegal.
    required Position? position,
    required List<MoveOrDrop> children,
    required bool isRoot,
    PlayedMove? playedMove,
    ClientEval? eval,
    ExternalEval? serverEval,
    @Default(NodeAnnotations.empty) NodeAnnotations annotations,
  }) = _StudyCurrentNode;

  factory illegalPosition() {
    return const StudyCurrentNode(position: null, children: [], isRoot: true);
  }

  factory fromNode(Node node) => StudyCurrentNode(
    playedMove: node is Branch ? node.playedMove : null,
    position: node.position,
    isRoot: node is Root,
    children: node.children.map((n) => n.playedMove.move).toList(),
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
