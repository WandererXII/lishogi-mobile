import 'dart:async';

import 'package:clock/clock.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/server_status.dart';
import 'package:lichess_mobile/src/network/socket.dart';

/// Where the [ServerMonitor] asks whether the server is up: a small page, the same for everybody,
/// that lishogi itself answers.
@visibleForTesting
final serverProbeUri = lichessUri('/robots.txt');

/// The [ServerMonitor], created by the app at start.
///
/// Those who have a failure to report must check that it exists.
final serverMonitorProvider = Provider<ServerMonitor>((ref) {
  final monitor = ServerMonitor(ref);
  ref.onDispose(monitor.dispose);
  return monitor;
}, name: 'ServerMonitorProvider');

/// Notices that the server does not answer at all, and that it is back.
///
/// A failed request or socket connection is only a hint, as a bad network causes them too: the
/// server is then asked, twice if needed, and only the lack of any answer changes what the app
/// shows. The server is unavailable if something else answers, and the device is offline otherwise.
///
/// The server is asked again regularly as long as it is unavailable or the device offline, and
/// never while all is well, nor in the background.
class ServerMonitor(final Ref _ref) {
  this {
    _lifecycleListener = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    _ref.listen(lichessConnectionStatusProvider, _onStatusChange, fireImmediately: true);
  }

  /// How long the server can take to answer.
  static const _timeout = Duration(seconds: 5);

  /// How long to trust an answer of the server, whatever fails in the meantime: the sockets may be
  /// all that does not work.
  static const _answerTrust = Duration(seconds: 10);

  /// How long to wait before asking a server that did not answer a second time.
  static const _confirmDelay = Duration(seconds: 2);

  /// The delays between the probes of a server that does not answer. The last one repeats.
  static const _retryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 15),
  ];

  late final AppLifecycleListener _lifecycleListener;
  Timer? _retryTimer;
  int _retries = 0;
  bool _isProbing = false;

  /// Whether the server did not answer once, while all was well until then.
  bool _isSuspect = false;
  bool _isDisposed = false;
  DateTime? _answeredAt;

  bool _isVisible = switch (WidgetsBinding.instance.lifecycleState) {
    .hidden || .paused || .detached => false,
    _ => true,
  };

  /// Whether the server was unavailable or being asked, or the device offline, when the app went to
  /// the background.
  bool _isCheckDueOnShow = false;

  bool get _isAllWell => _ref.read(lichessConnectionStatusProvider) == .online;

  void dispose() {
    _isDisposed = true;
    _retryTimer?.cancel();
    _lifecycleListener.dispose();
  }

  /// Call when a request to the server got no answer, or when its socket has trouble.
  void onFailure() {
    // The next probe is already scheduled.
    if (!_isVisible || !_isAllWell || _isSuspect) return;
    final answeredAt = _answeredAt;
    if (answeredAt != null && clock.now().difference(answeredAt) < _answerTrust) return;
    _probe();
  }

  void _onHide() {
    _isVisible = false;
    _isCheckDueOnShow = !_isAllWell || _isSuspect || _isProbing;
    _isSuspect = false;
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _onShow() {
    _isVisible = true;
    _retries = 0;
    if (_isCheckDueOnShow || !_isAllWell) _probe();
    _isCheckDueOnShow = false;
  }

  void _onStatusChange(LichessConnectionStatus? previous, LichessConnectionStatus status) {
    if (status == .online) {
      _retryTimer?.cancel();
      _retryTimer = null;
      _retries = 0;
      _isSuspect = false;
      // The sockets may be waiting for up to a minute before their next attempt. They hear about a
      // device that is back online by themselves.
      if (previous != null && previous.isServerUnavailable) {
        _ref.read(socketPoolProvider).onServerBack();
      }
    } else {
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    if (!_isVisible || _isProbing || (_retryTimer?.isActive ?? false)) return;
    final delay = _retryDelays[_retries.clamp(0, _retryDelays.length - 1)];
    _retryTimer = Timer(delay, () {
      _retries++;
      _probe();
    });
  }

  Future<void> _probe() async {
    if (_isProbing) return;
    _isProbing = true;
    _retryTimer?.cancel();
    // Taken now: the app assumes that the server is back when it is resumed, but an outage that was
    // already known does not have to be confirmed again.
    final isEnough = !_isAllWell || _isSuspect;
    try {
      // Without any network there is nothing to ask, and the plugin tells when there is one.
      if (_isAllWell || await _hasNetwork()) await _askServer(isEnough: isEnough);
    } finally {
      _isProbing = false;
      if (!_isDisposed) {
        if (!_isAllWell) {
          _scheduleRetry();
        } else if (_isSuspect && _isVisible) {
          _retryTimer = Timer(_confirmDelay, _probe);
        }
      }
    }
  }

  Future<bool> _hasNetwork() async {
    try {
      final result = await _ref.read(connectivityPluginProvider).checkConnectivity();
      return result.any((type) => type != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// Asks the server, and concludes that something is wrong if it does not answer and this
  /// [isEnough] to tell.
  Future<void> _askServer({required bool isEnough}) async {
    if (_isDisposed) return;
    final answer = _ref
        .read(sessionlessClientProvider)
        .head(
          serverProbeUri,
          headers: const {kQuietRequestHeader: '1', 'Cache-Control': 'no-cache'},
        )
        .timeout(_timeout)
        .then<int?>((response) => response.statusCode, onError: (_) => null);

    if (!isEnough) {
      final statusCode = await answer;
      if (_isDisposed || !_isVisible) return;
      if (statusCode != null) {
        _onAnswer(statusCode);
      } else {
        _isSuspect = true;
      }
      return;
    }
    _isSuspect = false;

    // Asked at the same time, to know within the same delay which of the two is the problem.
    await _ref
        .read(connectivityChangesProvider.notifier)
        .checkAlongside(answer.then((statusCode) => statusCode != null));
    final statusCode = await answer;

    // The system may cut the network of an app in the background.
    if (_isDisposed || !_isVisible) return;

    if (statusCode != null) {
      _onAnswer(statusCode);
    } else if (_ref.read(isDeviceOnlineProvider)) {
      // The status of the server is unknown as long as the device is offline.
      _ref.read(serverStatusProvider.notifier).onProbe(null);
    }
  }

  void _onAnswer(int statusCode) {
    _answeredAt = clock.now();
    _ref.read(serverStatusProvider.notifier).onProbe(statusCode);
  }
}
