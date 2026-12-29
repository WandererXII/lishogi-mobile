import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

final _logger = Logger('ServerStatus');

/// The availability of the lishogi main server.
enum ServerStatus() {
  /// The lishogi server is up.
  up,

  /// The lishogi server is undergoing planned maintenance (HTTP 503).
  maintenance,

  /// The lishogi server is unreachable (HTTP 502), or does not answer.
  down,
}

/// The current [ServerStatus] of the lishogi main server.
///
/// See [ServerStatusNotifier] for how this is determined.
final serverStatusProvider = NotifierProvider<ServerStatusNotifier, ServerStatus>(
  ServerStatusNotifier.new,
  name: 'ServerStatusProvider',
);

/// Tracks the availability of the lishogi main server.
///
/// The state is derived from the HTTP status codes returned by the lishogi main server: its frontend
/// servers answer with a 503 during planned maintenance and a 502 when the backend is unreachable.
/// Responses from the CDN are never taken into account, as it runs on its own servers.
///
/// A request that gets no answer says nothing by itself, as the network may be the problem: the
/// [ServerMonitor] finds out, and also when a server that was unavailable is back.
class ServerStatusNotifier() extends Notifier<ServerStatus> {
  /// The server is assumed to be up until a response says otherwise.
  @override
  ServerStatus build() => ServerStatus.up;

  /// Called by [ConnectivityChangesNotifier] when the app is resumed.
  ///
  /// Assumes the server is back up, so that the widgets needing it are rebuilt and make their
  /// requests again. If the server is still unavailable the next response puts us back in the
  /// outage state, which is how the website behaves too.
  void onAppResumed() {
    if (state != ServerStatus.up) {
      _logger.info('App resumed, assuming the lishogi server is reachable again.');
      state = ServerStatus.up;
    }
  }

  /// Called by [LichessClient] for every response received from the lishogi main server.
  ///
  /// Client errors are ignored: a 404 or a 401 says nothing about the health of the server, so
  /// they must neither trigger nor clear an outage.
  void handleHttpResponse(int statusCode) {
    final newStatus = switch (statusCode) {
      502 => ServerStatus.down,
      503 => ServerStatus.maintenance,
      >= 200 && < 400 => ServerStatus.up,
      _ => null,
    };

    if (newStatus != null) _setStatus(newStatus, 'HTTP $statusCode');
  }

  /// Called by the [ServerMonitor] with the [statusCode] of the answer to a request that it made to
  /// know the status of the server, or null if there was none.
  ///
  /// Any answer that does not tell of an outage comes from a server that is up.
  void onProbe(int? statusCode) => _setStatus(switch (statusCode) {
    null || 502 => ServerStatus.down,
    503 => ServerStatus.maintenance,
    _ => ServerStatus.up,
  }, statusCode != null ? 'HTTP $statusCode' : 'no answer');

  void _setStatus(ServerStatus newStatus, String reason) {
    if (newStatus == state) return;
    if (newStatus == ServerStatus.up) {
      _logger.info('Server reachable again ($reason).');
    } else {
      _logger.warning('Server status: ${newStatus.name} ($reason).');
    }
    state = newStatus;
  }
}
