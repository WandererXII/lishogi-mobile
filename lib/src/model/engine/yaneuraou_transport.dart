import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/engine/engine_diagnostics.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/engine_transport.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:yaneuraou/yaneuraou.dart';

/// How long the engine may take to answer `usi`.
const _kHandshakeTimeout = Duration(seconds: 5);

/// How long the engine may take to read its network and answer `isready`.
const _kReadyTimeout = Duration(seconds: 10);

/// How long the engine may take to quit before it is killed.
const _kQuitTimeout = Duration(seconds: 1);

/// How many of the last lines of the engine a failure reports.
const _kReportedLines = 5;

/// An [EngineTransport] over YaneuraOu, which runs in a process of its own.
///
/// The engine calls `exit()` when something is wrong, and quits when its input is closed, which the
/// system does when the app dies.
class YaneuraOuTransport._(
  final Process _process,
  @override final IMap<String, String> startOptions,
) implements EngineTransport {
  this {
    // Both have to be read, or the engine blocks once a pipe is full.
    _outputDone = Future.wait([
      _process.stdout.transform(_decoder).transform(const LineSplitter()).forEach(_receive),
      _process.stderr.transform(_decoder).transform(const LineSplitter()).forEach(_remember),
    ]).then((_) {}, onError: (Object _) {});
    // Writing to an engine that is gone fails here. Its exit code tells the rest.
    _process.stdin.done.ignore();
    // Reading the exit code is also what leaves no zombie behind.
    _process.exitCode.then(_onExit);
    _controller.onListen = _replayStartupLines;
  }

  static final _logger = Logger('YaneuraOuTransport');

  static const _decoder = Utf8Decoder(allowMalformed: true);

  /// Starts the engine and completes when it has read its network.
  static Future<YaneuraOuTransport> connect() async {
    final installation = await installYaneuraOu();
    return await start(installation.executable, evalDirectory: installation.evalDirectory);
  }

  @visibleForTesting
  static Future<YaneuraOuTransport> start(
    String executable, {
    required String evalDirectory,
    List<String> arguments = const [],
  }) async {
    final process = await Process.start(executable, arguments, workingDirectory: evalDirectory);
    final transport = YaneuraOuTransport._(
      process,
      IMap({
        'EvalDir': evalDirectory,
        'BookFile': 'no_book',
        'EnteringKingRule': 'CSARule27H',
        // The defaults are 4 threads and a table of 1 GB.
        'Threads': '1',
        'USI_Hash': '16',
      }),
    );
    try {
      await transport._ask('usi', 'usiok', _kHandshakeTimeout);
      for (final MapEntry(:key, :value) in transport.startOptions.entries) {
        transport.send('setoption name $key value $value');
      }
      await transport._ask('isready', 'readyok', _kReadyTimeout);
    } catch (_) {
      await transport.dispose();
      rethrow;
    }
    return transport;
  }

  final _controller = StreamController<String>.broadcast();
  final _death = Completer<EngineFailure?>();

  /// The lines the engine wrote before anyone could listen, replayed to the first listener.
  final List<String> _startupLines = [];
  bool _replayed = false;

  /// The end of what the engine wrote, for failure reports.
  final List<String> _lastLines = [];

  late final Future<void> _outputDone;

  /// The answer [_ask] is waiting for.
  ({String line, Completer<void> completer})? _awaited;

  Future<void>? _disposal;

  @override
  EngineSpec get spec => const YaneuraOuSpec();

  @override
  Stream<String> get lines => _controller.stream;

  @override
  Future<EngineFailure?> get death => _death.future;

  @override
  bool get isDead => _death.isCompleted;

  @override
  EngineDiagnostics? get diagnostics => null;

  @override
  void send(String command) {
    if (_disposal != null || isDead) {
      _logger.fine('Dropping "$command": the engine is gone or on its way out.');
      return;
    }
    _write(command);
  }

  @override
  Future<void> dispose() => _disposal ??= _quit();

  Future<void> _quit() async {
    if (isDead) return;
    _write('quit');
    unawaited(_process.stdin.close().catchError((Object _) {}));
    final timer = Timer(_kQuitTimeout, () {
      _logger.warning('The engine does not quit; killing it');
      _process.kill(ProcessSignal.sigkill);
    });
    await death;
    timer.cancel();
  }

  void _write(String command) {
    try {
      _process.stdin.writeln(command);
    } catch (e, st) {
      _logger.warning('The engine could not be sent "$command"', e, st);
    }
  }

  /// Sends [command] and waits for the engine to answer with the line [answer].
  Future<void> _ask(String command, String answer, Duration timeout) async {
    final completer = Completer<void>();
    _awaited = (line: answer, completer: completer);
    send(command);
    try {
      await Future.any([
        completer.future,
        death.then((failure) => throw StateError('The engine exited: ${failure?.message}')),
      ]).timeout(timeout);
    } finally {
      _awaited = null;
    }
  }

  void _replayStartupLines() {
    if (_replayed) return;
    _replayed = true;
    _startupLines.forEach(_controller.add);
    _startupLines.clear();
  }

  void _receive(String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || _controller.isClosed) return;
    _remember(trimmed);
    if (_awaited case (line: final awaited, :final completer)
        when awaited == trimmed && !completer.isCompleted) {
      completer.complete();
    }
    if (_replayed) {
      _controller.add(trimmed);
    } else {
      _startupLines.add(trimmed);
    }
  }

  void _remember(String line) {
    _lastLines.add(line);
    if (_lastLines.length > _kReportedLines) _lastLines.removeAt(0);
  }

  Future<void> _onExit(int exitCode) async {
    // What the engine wrote just before it exited says why.
    await _outputDone.timeout(const Duration(milliseconds: 200), onTimeout: () {});
    _death.complete(
      _disposal != null
          ? null
          : EngineFailure(
              kind: EngineFailureKind.runtime,
              message: 'The engine exited with code $exitCode after: ${_lastLines.join(' | ')}',
              engine: spec.label,
            ),
    );
    unawaited(_controller.close());
  }
}
