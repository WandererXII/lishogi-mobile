import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/network/socket_host.dart';
import 'package:logging/logging.dart';

part 'server_analysis_service.freezed.dart';

final _logger = Logger('ServerAnalysisService');

const _kMaxWaitForServerAnalysis = Duration(minutes: 10);

@freezed
sealed class const ServerAnalysisSource._() with _$ServerAnalysisSource {
  const factory game({required GameId gameId}) = _GameServerAnalysisSource;

  const factory studyChapter({required StudyId studyId, required StudyChapterId chapterId}) =
      _StudyChapterServerAnalysisSource;
}

/// Raised when the server refused to start an analysis, carrying the reason.
class ServerAnalysisRequestException(
  /// The reason the server refused.
  final ServerAnalysisRequestError error,

  /// The server's refusal text, shown to the user.
  final String message,
) {
  @override
  String toString() => 'ServerAnalysisRequestException: $error ($message)';
}

/// Why the server refused to start an analysis for a game.
enum ServerAnalysisRequestError() {
  alreadyAnalysed,

  /// The user reached the daily limit, or another of their games is being analysed.
  limitReached,
  notAnalysable,
  unknown;

  factory fromStatusCode(int statusCode) => switch (statusCode) {
    400 => .notAnalysable,
    409 => .alreadyAnalysed,
    429 => .limitReached,
    _ => .unknown,
  };
}

/// A provider for [ServerAnalysisService].
final serverAnalysisServiceProvider = Provider<ServerAnalysisService>((Ref ref) {
  return ServerAnalysisService(ref);
}, name: 'ServerAnalysisServiceProvider');

class ServerAnalysisService(final Ref ref) {
  StreamSubscription<SocketEvent>? _socketSubscription;

  final _currentAnalysis = ValueNotifier<ServerAnalysisSource?>(null);

  Completer<void>? _analysisCompleter;

  final _analysisProgress = ValueNotifier<(ServerAnalysisSource, ServerEvalEvent)?>(null);

  /// The current game being analyzed.
  ValueListenable<ServerAnalysisSource?> get currentAnalysis => _currentAnalysis;

  /// The last analysis progress event received from the server.
  ValueListenable<(ServerAnalysisSource, ServerEvalEvent)?> get lastAnalysisEvent =>
      _analysisProgress;

  SocketClient? _socketClient;

  /// Request server analysis for a game.
  ///
  /// This will return a future that completes when the server analysis is launched (but not when
  /// it is finished).
  Future<void> requestAnalysis(ServerAnalysisSource source, [Side? side]) async {
    // If we are already listening for analysis updates of this exact game/study,
    // don't tear everything down and reconnect.
    if (_currentAnalysis.value == source &&
        _socketSubscription != null &&
        _analysisCompleter != null) {
      return;
    }

    _cancelAnalysis();

    final uri = Uri(
      path: switch (source) {
        _GameServerAnalysisSource(:final gameId) =>
          '/watch/$gameId/${(side ?? Side.sente).name}/v6',
        _StudyChapterServerAnalysisSource(:final studyId) => '/study/$studyId/socket/v6',
      },
    );

    _socketClient = SocketClient(
      uri,
      channelFactory: ref.read(webSocketChannelFactoryProvider),
      getSession: () => ref.read(authControllerProvider),
      packageInfo: ref.read(preloadedDataProvider).requireValue.packageInfo,
      deviceInfo: ref.read(preloadedDataProvider).requireValue.deviceInfo,
      sri: ref.read(preloadedDataProvider).requireValue.sri,
      resolveHost: ref.read(socketHostResolverProvider).resolve,
      onHostFailure: ref.read(socketHostResolverProvider).reportFailure,
    );
    _socketClient!.connect();
    final completer = _analysisCompleter = Completer<void>();
    _socketSubscription = _socketClient!.stream.listen(
      (event) {
        final data = event.data;
        if (data is! Map<String, dynamic>) return;

        // The socket of a study is that of all of its chapters.
        final chapterId = switch (source) {
          _GameServerAnalysisSource() => null,
          _StudyChapterServerAnalysisSource(:final chapterId) => chapterId.value,
        };

        switch (event.topic) {
          case 'analysisProgress' when data['ch'] == chapterId:
            final progress = ServerEvalEvent.fromJson(data);
            _analysisProgress.value = (source, progress);
            if (progress.isAnalysisComplete && !completer.isCompleted) completer.complete();

          // The user reached the daily limit, for example.
          case 'serverEvalDeclined' when data['chapterId'] == chapterId:
            _logger.warning('Server refused to analyse chapter $chapterId');
            ref
                .read(uiEventBusProvider)
                .emit(const ShowErrorEvent('The server refused to analyse this chapter'));
            _cancelAnalysis();
        }
      },
      onDone: () {
        _cancelAnalysis();
      },
      cancelOnError: true,
    );

    switch (source) {
      case _GameServerAnalysisSource(:final gameId):
        try {
          await ref.read(gameRepositoryProvider).requestServerAnalysis(gameId);
          _currentAnalysis.value = source;
        } on ServerException catch (e, st) {
          final error = ServerAnalysisRequestError.fromStatusCode(e.statusCode);
          switch (error) {
            case ServerAnalysisRequestError.alreadyAnalysed:
              _logger.fine('Game $gameId is already analysed');
              _currentAnalysis.value = source;
            case ServerAnalysisRequestError.limitReached:
            case ServerAnalysisRequestError.notAnalysable:
              _logger.warning('Server refused to analyse game $gameId: $error', e, st);
              _cancelAnalysis();
              throw ServerAnalysisRequestException(error, e.message);
            case ServerAnalysisRequestError.unknown:
              _logger.severe('ServerException requesting server analysis', e, st);
              _cancelAnalysis();
              rethrow;
          }
        } catch (e, st) {
          _logger.severe('Error requesting server analysis', e, st);
          _cancelAnalysis();
          rethrow;
        }

      case _StudyChapterServerAnalysisSource(:final chapterId):
        _currentAnalysis.value = source;
        final socketClient = _socketClient!;
        socketClient.firstConnection
            .timeout(const Duration(seconds: 3))
            .then(
              (_) => socketClient.send('requestAnalysis', chapterId),
              onError: (Object e, StackTrace st) {
                _logger.severe('Error connecting to analysis socket', e, st);
                if (_analysisCompleter == completer) _cancelAnalysis();
              },
            );
    }

    completer.future
        .timeout(_kMaxWaitForServerAnalysis)
        .onError((Object error, StackTrace stackTrace) {
          if (error is! TimeoutException) {
            Error.throwWithStackTrace(error, stackTrace);
          }
          _logger.warning(
            'Server analysis did not complete within $_kMaxWaitForServerAnalysis',
            error,
            stackTrace,
          );
        })
        .whenComplete(() {
          // Another analysis may have been requested since.
          if (_analysisCompleter == completer) _cancelAnalysis();
        });
  }

  /// Cancel the ongoing server analysis, if any.
  void _cancelAnalysis() {
    _socketSubscription?.cancel();
    _socketSubscription = null;
    _currentAnalysis.value = null;
    _analysisCompleter = null;
    if (_socketClient?.isDisposed != true) {
      _socketClient?.dispose();
      _socketClient = null;
    }
  }
}

/// A provider that exposes the current game being analyzed by the server.
final currentAnalysisProvider =
    NotifierProvider.autoDispose<CurrentAnalysis, ServerAnalysisSource?>(
      CurrentAnalysis.new,
      name: 'CurrentAnalysisProvider',
    );

class CurrentAnalysis() extends Notifier<ServerAnalysisSource?> {
  @override
  ServerAnalysisSource? build() {
    final listenable = ref.watch(serverAnalysisServiceProvider).currentAnalysis;

    listenable.addListener(_listener);

    ref.onDispose(() {
      listenable.removeListener(_listener);
    });

    return listenable.value;
  }

  void _listener() {
    final source = ref.read(serverAnalysisServiceProvider).currentAnalysis.value;
    if (state != source) {
      state = source;
    }
  }
}
