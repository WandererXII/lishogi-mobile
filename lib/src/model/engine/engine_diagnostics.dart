import 'package:multistockfish/multistockfish.dart';

/// A snapshot of what a native engine is doing.
///
/// The engine runs on a thread Dart does not own, and its state alone only says *that* it failed.
/// The plugin publishes more: a lifecycle phase, a step within it, how long it has been there, and
/// whatever the native side last complained about. This is that snapshot with the plugin's types
/// flattened out.
class EngineDiagnostics {
  const new({
    required this.phase,
    required this.step,
    required this.elapsed,
    required this.looksStuck,
    this.lastError,
  });

  new stockfish(StockfishDiagnostics diagnostics)
    : phase = diagnostics.phase.name,
      step = diagnostics.step,
      elapsed = diagnostics.elapsed,
      looksStuck = diagnostics.looksStuck,
      lastError = diagnostics.lastError;

  /// The engine's lifecycle phase, e.g. `engineBooting` or `uciLoop`.
  final String phase;

  /// The step within [phase], e.g. `nnue` or `engine_teardown`.
  final String step;

  /// How long the engine has been on this step.
  final Duration elapsed;

  /// Whether the engine looks wedged rather than merely busy.
  ///
  /// Decided by the plugin, because what counts as too long depends on the step: loading a network is
  /// real work where another transition is a handover.
  final bool looksStuck;

  /// The most recent error reported by the native library, if any.
  final String? lastError;

  @override
  String toString() {
    final buffer = StringBuffer(
      'phase=$phase${step.isEmpty ? '' : ' step=$step'} for ${elapsed.inMilliseconds}ms',
    );
    if (looksStuck) buffer.write(' (STUCK)');
    if (lastError != null) buffer.write('; native error: $lastError');
    return buffer.toString();
  }
}
