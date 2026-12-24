import 'dart:async';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/engine/engine_diagnostics.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/engine_transport.dart';

/// The `option` declarations Fairy-Stockfish prints during its `usi` handshake.
///
/// Only the ones the app ever sets, which are the only ones option hygiene has to put back.
const kFakeOptionDeclarations = [
  'option name Threads type spin default 1 min 1 max 512',
  'option name USI_Hash type spin default 16 min 1 max 33554432',
  'option name USI_MultiPV type spin default 1 min 1 max 500',
  'option name Skill_Level type spin default 20 min -20 max 20',
  'option name USI_Variant type combo default shogi var chess var minishogi var shogi',
];

const kFakeYaneuraOuOptionDeclarations = [
  'option name Threads type spin default 4 min 1 max 1024',
  'option name USI_Hash type spin default 1024 min 1 max 33554432',
  'option name MultiPV type spin default 1 min 1 max 600',
  'option name EvalDir type string default eval',
];

/// What the plugin has read from the engine before it hands it over: it starts it in UCI, in which
/// the options have other names.
const _uciHandshake = [
  'Fairy-Stockfish 14 by Fabian Fichter',
  'id name Fairy-Stockfish 14',
  'option name Hash type spin default 16 min 1 max 33554432',
  'option name MultiPV type spin default 1 min 1 max 500',
  'option name Skill Level type spin default 20 min -20 max 20',
  'option name UCI_Variant type combo default chess var chess var minishogi var shogi',
  'uciok',
];

/// An [EngineTransport] that records what was sent to it and lets a test answer by hand.
///
/// This is the seam for testing the USI protocol itself: no plugin, no isolates, no engine — just
/// the lines in and the lines out. Only the `usi` handshake is answered by itself.
class FakeTransport({
  @override final EngineSpec spec = const StockfishSpec.fairy(),

  /// The options the engine declares in its `usi` handshake.
  final List<String> optionDeclarations = kFakeOptionDeclarations,
  @override final IMap<String, String> startOptions = const IMapConst({}),
}) implements EngineTransport {
  this {
    _controller.onListen = () {
      if (_replayed) return;
      _replayed = true;
      _uciHandshake.forEach(_controller.add);
    };
  }

  /// How many times the engine was asked to speak USI.
  int usiHandshakeCount = 0;

  /// Every command the engine was sent after the handshake, in order.
  final List<String> commands = [];

  final _controller = StreamController<String>.broadcast();
  final _death = Completer<EngineFailure?>();
  bool _replayed = false;

  /// The commands sent since the last [takeCommands].
  List<String> takeCommands() {
    final taken = List<String>.of(commands);
    commands.clear();
    return taken;
  }

  /// Answers with a line, as the engine would.
  void emit(String line) {
    if (!_controller.isClosed) _controller.add(line);
  }

  /// Kills the engine, with [failure] if it died badly.
  void die([EngineFailure? failure]) {
    if (_death.isCompleted) return;
    _death.complete(failure);
    if (!_controller.isClosed) _controller.close();
  }

  @override
  Stream<String> get lines => _controller.stream;

  @override
  Future<EngineFailure?> get death => _death.future;

  @override
  bool get isDead => _death.isCompleted;

  @override
  EngineDiagnostics? get diagnostics => const EngineDiagnostics(
    phase: 'idle',
    step: 'idle',
    elapsed: Duration.zero,
    looksStuck: false,
  );

  @override
  void send(String command) {
    if (isDead) return;
    if (command == 'usi') {
      usiHandshakeCount++;
      ['id name Fairy-Stockfish 14', ...optionDeclarations, 'usiok'].forEach(emit);
      return;
    }
    commands.add(command);
  }

  @override
  Future<void> dispose() async {
    die();
  }
}
