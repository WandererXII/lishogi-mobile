import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:lichess_mobile/src/utils/riverpod.dart';

/// Interface for Notifier's State that uses [ServerAnalysisMixin].
mixin ServerAnalysisMixinState {
  /// If null, server analysis can not be requested currently, e.g. because the analyzed game is still ongoing.
  ServerAnalysisSource? get serverAnalysisSource;
}

/// A mixin to provide server analysis functionality to an [AsyncNotifier].
///
/// The parent must implement the following:
/// - [positionTree] to provide the tree where the evaluations are stored.
/// - [onServerAnalysisEvent] to react to new analysis events from ongoing server analysis and update internal state.
mixin ServerAnalysisMixin<T extends ServerAnalysisMixinState> on AnyNotifier<AsyncValue<T>, T> {
  late ServerAnalysisService _serverAnalysisService;

  Root get positionTree;

  ValueListenable<ServerAnalysisSource?> get currentServerAnalysis =>
      _serverAnalysisService.currentAnalysis;

  @override
  WhenComplete runBuild() {
    _serverAnalysisService = ref.watch(serverAnalysisServiceProvider);

    // Avoid registering the listener multiple times when the notifier is rebuilt.
    _serverAnalysisService.lastAnalysisEvent.removeListener(_onServerAnalysisEvent);
    _serverAnalysisService.lastAnalysisEvent.addListener(_onServerAnalysisEvent);

    ref.onDispose(() {
      _serverAnalysisService.lastAnalysisEvent.removeListener(_onServerAnalysisEvent);
    });

    return super.runBuild();
  }

  @mustCallSuper
  Future<void> requestServerAnalysis([Side? side]) async {
    final serverAnalysisSource = state.requireValue.serverAnalysisSource;
    if (serverAnalysisSource != null) {
      await ref.read(serverAnalysisServiceProvider).requestAnalysis(serverAnalysisSource, side);
    } else {
      return await Future.error('Cannot request server analysis');
    }
  }

  Future<void> onServerAnalysisEvent(ServerEvalEvent event);

  Future<void> _onServerAnalysisEvent() async {
    if (ref.read(serverAnalysisServiceProvider).lastAnalysisEvent.value
        case (final source, final event) when source == state.value?.serverAnalysisSource) {
      positionTree.merge(event.tree);
      await onServerAnalysisEvent(event);
    }
  }

  @protected
  IList<ExternalEval>? makeAcplChartData() {
    final mainline = positionTree.mainline;
    if (!mainline.any((node) => node.serverEval != null)) return null;
    return IList([
      for (final node in mainline)
        node.serverEval ??
            ExternalEval(
              cp: null,
              // Shows a checkmate as the max eval.
              mate: node.position.isCheckmate
                  ? node.position.turn == Side.sente
                        ? -1
                        : 1
                  : null,
            ),
    ]);
  }
}
