import 'package:lichess_mobile/src/model/engine/engine_slot.dart';
import 'package:meta/meta.dart';
import 'package:multistockfish/multistockfish.dart';

/// What engine to create.
///
/// A spec is a value type, because it is the identity of a live engine: two callers asking for the
/// same spec get the same [Engine], and two specs that would run in the same native library are
/// by construction the same spec. See [EngineSlot].
sealed class const EngineSpec() {
  /// The native library this engine runs in.
  EngineSlot get slot;

  /// A short name for the engine, for logs and failure reports.
  String get label;
}

/// Fairy-Stockfish, on the plugin.
@immutable
final class const StockfishSpec.fairy() extends EngineSpec {
  @override
  EngineSlot get slot => EngineSlot.fairy;

  /// The plugin flavor this spec starts.
  StockfishFlavor get flavor => StockfishFlavor.variant;

  @override
  String get label => flavor.name;

  @override
  bool operator ==(Object other) => other is StockfishSpec && other.slot == slot;

  @override
  int get hashCode => slot.hashCode;

  @override
  String toString() => 'StockfishSpec(${flavor.name})';
}

/// The engine of the app, for analysis as well as for play.
const kEngineSpec = StockfishSpec.fairy();
