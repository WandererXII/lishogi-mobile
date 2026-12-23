import 'world.dart';

/// Troubles of the network and of the server, on demand.
class Network() {
  /// How long each answer is held back.
  Duration delay = Duration.zero;

  /// Until then connections are closed without an answer.
  DateTime? offlineUntil;

  /// The answers to come for a path: an error, so many times.
  final failures = <String, ({int status, int left})>{};

  bool get isOffline => offlineUntil?.isAfter(DateTime.now()) ?? false;

  /// The status of the error to answer for [path], if any.
  int? takeFailure(String path) {
    final failure = failures[path];
    if (failure == null) return null;
    if (failure.left <= 1) {
      failures.remove(path);
    } else {
      failures[path] = (status: failure.status, left: failure.left - 1);
    }
    return failure.status;
  }

  void closeSockets(World world) {
    for (final client in world.clients.toList()) {
      client.socket.close(1001, 'mock');
    }
  }
}
