import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/server_monitor.dart';
import 'package:lichess_mobile/src/network/socket.dart';

import '../test_container.dart';
import '../utils/fake_connectivity.dart';
import 'fake_http_client_factory.dart';
import 'fake_websocket_channel.dart';

/// Whether [request] is the question of the monitor to the server.
bool _isProbe(http.BaseRequest request) => request.url == serverProbeUri;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  /// What the server answers, or null when it does not.
  int? serverStatusCode;

  /// Whether the hosts that tell whether the device is online answer.
  var isInternetUp = true;

  /// Whether the server hangs, rather than refusing the connection, when it does not answer.
  var isServerSilent = false;

  /// Whether the next request that is not a probe fails.
  var failNextRequest = false;

  var probes = 0;
  FakeWebSocketChannel? channel;

  // The states in between, as the system goes through them.
  void goToBackground() => <AppLifecycleState>[
    .inactive,
    .hidden,
    .paused,
  ].forEach(binding.handleAppLifecycleStateChanged);

  void comeBack() => <AppLifecycleState>[
    .hidden,
    .inactive,
    .resumed,
  ].forEach(binding.handleAppLifecycleStateChanged);

  Future<ProviderContainer> makeMonitoredContainer() async {
    // The listeners of the lifecycle need a state to start from.
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    serverStatusCode = 200;
    isInternetUp = true;
    isServerSilent = false;
    failNextRequest = false;
    probes = 0;
    channel = null;

    final container = await makeContainer(
      overrides: {
        connectivityPluginProvider: connectivityPluginProvider.overrideWith(
          (_) => FakeConnectivity(),
        ),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(
            () => MockClient((request) async {
              if (_isProbe(request)) probes++;
              if (internetCheckUris.contains(request.url)) {
                if (!isInternetUp) throw const SocketException('No internet');
                return http.Response('', 200);
              }
              if (failNextRequest && !_isProbe(request)) {
                failNextRequest = false;
                throw const SocketException('Connection reset');
              }
              if (serverStatusCode case final statusCode?) return http.Response('', statusCode);
              if (isServerSilent) await Future<void>.delayed(const Duration(minutes: 1));
              throw const SocketException('Connection refused');
            }),
          ),
        ),
        webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
          FakeWebSocketChannelFactory(
            (route) => serverStatusCode != null
                ? channel = FakeWebSocketChannel(route)
                : throw const SocketException('Connection refused'),
          ),
        ),
      },
    );
    await container.read(connectivityChangesProvider.future);
    return container;
  }

  LichessConnectionStatus status(ProviderContainer container) =>
      container.read(lichessConnectionStatusProvider);

  /// Runs [body] with a monitor and a connected socket, all timers being cancelled after it.
  void runMonitored(ProviderContainer container, void Function(FakeAsync async) body) {
    fakeAsync((async) {
      container.read(serverMonitorProvider);
      final socket = container.read(socketPoolProvider).open(Uri(path: '/lobby/socket/v5'));
      final subscription = socket.stream.listen((_) {});
      async.elapse(const Duration(seconds: 1));
      expect(socket.isConnected, isTrue);
      expect(status(container), LichessConnectionStatus.online);

      body(async);

      subscription.cancel();
      container.dispose();
      async.flushMicrotasks();
      expect(async.pendingTimers.where((timer) => timer.isPeriodic), isEmpty);
    });
  }

  test('asks nothing while all is well', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      async.elapse(const Duration(minutes: 10));
      expect(probes, 0);
    });
  });

  test('a server that refuses connections is unavailable, until it answers again', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      serverStatusCode = null;
      channel!.breakFromServer();
      async.elapse(const Duration(seconds: 3));
      expect(status(container), LichessConnectionStatus.serverDown);

      async.elapse(const Duration(minutes: 5));
      expect(status(container), LichessConnectionStatus.serverDown);
      // Every 15 seconds at most.
      expect(probes, lessThan(25));

      serverStatusCode = 200;
      async.elapse(const Duration(seconds: 15));
      expect(status(container), LichessConnectionStatus.online);
      // The socket does not wait for the end of its backoff.
      async.elapse(const Duration(seconds: 1));
      expect(container.read(socketPoolProvider).currentClient.isConnected, isTrue);

      final probesBefore = probes;
      async.elapse(const Duration(minutes: 5));
      expect(probes, probesBefore);
    });
  });

  test('a server that goes silent is noticed', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      serverStatusCode = null;
      isServerSilent = true;
      channel!.shouldSendPong = false;
      async.elapse(const Duration(seconds: 18));
      expect(status(container), LichessConnectionStatus.serverDown);
    });
  });

  test('a failed request to a server that answers changes nothing', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      final statuses = <LichessConnectionStatus>[];
      container.listen(lichessConnectionStatusProvider, (_, status) => statuses.add(status));

      failNextRequest = true;
      container.read(lichessClientProvider).get(Uri(path: '/api/account')).ignore();
      async.elapse(const Duration(minutes: 1));

      expect(probes, 1);
      expect(statuses, isEmpty);
    });
  });

  test('a failed request to a server that does not answer is enough to notice it', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      serverStatusCode = null;
      container.read(lichessClientProvider).get(Uri(path: '/api/account')).ignore();
      async.elapse(const Duration(seconds: 3));
      expect(status(container), LichessConnectionStatus.serverDown);
    });
  });

  for (final isInternetSlow in [false, true]) {
    test('one probe without an answer changes nothing'
        '${isInternetSlow ? ', even if nothing else answers' : ''}', () async {
      final container = await makeMonitoredContainer();
      runMonitored(container, (async) {
        final statuses = <LichessConnectionStatus>[];
        container.listen(lichessConnectionStatusProvider, (_, status) => statuses.add(status));

        serverStatusCode = null;
        isServerSilent = true;
        isInternetUp = !isInternetSlow;
        container.read(serverMonitorProvider).onFailure();
        async.elapse(const Duration(seconds: 6));
        expect(probes, 1);

        serverStatusCode = 200;
        isInternetUp = true;
        async.elapse(const Duration(minutes: 1));
        expect(probes, 2);
        expect(statuses, isEmpty);
      });
    });
  }

  test('sockets that fail alone do not make the server unavailable', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      final monitor = container.read(serverMonitorProvider);
      for (var i = 0; i < 20; i++) {
        monitor.onFailure();
        async.elapse(const Duration(seconds: 1));
        expect(status(container), LichessConnectionStatus.online);
      }
      expect(probes, 2);
    });
  });

  for (final (statusCode, expected) in [
    (502, LichessConnectionStatus.serverDown),
    (503, LichessConnectionStatus.serverMaintenance),
  ]) {
    test('recovers from an outage with HTTP $statusCode', () async {
      final container = await makeMonitoredContainer();
      runMonitored(container, (async) {
        serverStatusCode = statusCode;
        container.read(lichessClientProvider).get(Uri(path: '/api/account')).ignore();
        async.elapse(const Duration(minutes: 1));
        expect(status(container), expected);

        serverStatusCode = 200;
        async.elapse(const Duration(seconds: 15));
        expect(status(container), LichessConnectionStatus.online);
      });
    });
  }

  test('the device is offline when nothing answers, and recovers', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      serverStatusCode = null;
      isInternetUp = false;
      channel!.breakFromServer();
      async.elapse(const Duration(seconds: 3));
      expect(status(container), LichessConnectionStatus.networkDown);
      async.elapse(const Duration(minutes: 1));
      expect(status(container), LichessConnectionStatus.networkDown);

      // Without any event of the connectivity plugin.
      isInternetUp = true;
      serverStatusCode = 200;
      async.elapse(const Duration(seconds: 15));
      expect(status(container), LichessConnectionStatus.online);
    });
  });

  test('a device back online finds a server that is still unavailable', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      serverStatusCode = null;
      isInternetUp = false;
      channel!.breakFromServer();
      async.elapse(const Duration(seconds: 30));
      expect(status(container), LichessConnectionStatus.networkDown);

      isInternetUp = true;
      async.elapse(const Duration(seconds: 16));
      expect(status(container), LichessConnectionStatus.serverDown);
    });
  });

  test('asks nothing in the background, and at once when back', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      serverStatusCode = null;
      channel!.breakFromServer();
      async.elapse(const Duration(seconds: 3));
      expect(status(container), LichessConnectionStatus.serverDown);

      goToBackground();
      async.elapse(const Duration(seconds: 1));
      final probesBefore = probes;
      async.elapse(const Duration(minutes: 10));
      expect(probes, probesBefore);

      comeBack();
      async.elapse(const Duration(seconds: 1));
      expect(probes, greaterThan(probesBefore));
      expect(status(container), LichessConnectionStatus.serverDown);

      serverStatusCode = 200;
      async.elapse(const Duration(seconds: 15));
      expect(status(container), LichessConnectionStatus.online);
    });
  });

  test('still notices a failure after one that passed by itself', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      serverStatusCode = null;
      container.read(serverMonitorProvider).onFailure();
      async.elapse(const Duration(seconds: 1));
      expect(probes, 1);

      goToBackground();
      serverStatusCode = 200;
      async.elapse(const Duration(minutes: 1));
      expect(probes, 1);
      comeBack();
      async.elapse(const Duration(seconds: 1));
      expect(probes, 2);
      expect(status(container), LichessConnectionStatus.online);

      async.elapse(const Duration(seconds: 15));
      serverStatusCode = null;
      container.read(serverMonitorProvider).onFailure();
      async.elapse(const Duration(seconds: 3));
      expect(status(container), LichessConnectionStatus.serverDown);
    });
  });

  test('a failure in the background is no hint', () async {
    final container = await makeMonitoredContainer();
    runMonitored(container, (async) {
      goToBackground();
      container.read(serverMonitorProvider).onFailure();
      async.elapse(const Duration(minutes: 1));
      expect(probes, 0);

      comeBack();
      async.elapse(const Duration(minutes: 1));
      expect(probes, 0);
    });
  });

  test('asks nothing without a network', () async {
    probes = 0;
    final offline = await makeContainer(
      overrides: {
        connectivityPluginProvider: connectivityPluginProvider.overrideWith(
          (_) => _NoNetworkConnectivity(),
        ),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(
            () => MockClient((request) {
              if (_isProbe(request)) probes++;
              throw const SocketException('No internet');
            }),
          ),
        ),
      },
    );
    await offline.read(connectivityChangesProvider.future);
    fakeAsync((async) {
      offline.read(serverMonitorProvider);
      async.elapse(const Duration(minutes: 5));
      expect(offline.read(lichessConnectionStatusProvider), LichessConnectionStatus.networkDown);
      expect(probes, 0);
      offline.dispose();
    });
  });
}

class _NoNetworkConnectivity() extends FakeConnectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() => Future.value([ConnectivityResult.none]);
}
