import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_slot.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:meta/meta.dart';
import 'package:multistockfish/multistockfish.dart';
import 'package:yaneuraou/yaneuraou.dart';

/// What engine to create.
///
/// A spec is a value type, because it is the identity of a live engine: two callers asking for the
/// same spec get the same [Engine], and two specs that would run in the same slot are by
/// construction the same spec. See [EngineSlot].
sealed class const EngineSpec() {
  EngineSlot get slot;

  /// Whether the engine only applies its `Threads` and `USI_Hash` on `isready`, and clears its table
  /// then, instead of on `usinewgame`.
  bool get reloadsOnReady;

  /// A short name for the engine, for logs and failure reports.
  String get label;

  /// The name to show the user. The version is not the app's to advertise.
  String get displayName;

  String get shortName;
}

/// Fairy-Stockfish, on the plugin.
@immutable
final class const StockfishSpec.fairy() extends EngineSpec {
  @override
  EngineSlot get slot => EngineSlot.fairy;

  /// The plugin flavor this spec starts.
  StockfishFlavor get flavor => StockfishFlavor.variant;

  @override
  bool get reloadsOnReady => false;

  @override
  String get label => flavor.name;

  @override
  String get displayName => 'Fairy-Stockfish';

  @override
  String get shortName => 'Fairy SF';

  @override
  bool operator ==(Object other) => other is StockfishSpec && other.slot == slot;

  @override
  int get hashCode => slot.hashCode;

  @override
  String toString() => 'StockfishSpec(${flavor.name})';
}

/// YaneuraOu, which is much stronger, but only plays standard shogi.
@immutable
final class const YaneuraOuSpec() extends EngineSpec {
  @override
  EngineSlot get slot => EngineSlot.yaneuraOu;

  @override
  bool get reloadsOnReady => true;

  @override
  String get label => 'yaneuraou';

  @override
  String get displayName => 'YaneuraOu';

  @override
  String get shortName => displayName;

  @override
  bool operator ==(Object other) => other is YaneuraOuSpec;

  @override
  int get hashCode => slot.hashCode;

  @override
  String toString() => 'YaneuraOuSpec()';
}

/// The engine lishogi uses for a game from [initialPosition], or to analyse it (`engineCode` in
/// `ui/shogi/src/engine-name.ts`).
///
/// [level] is the one of the computer, in a game against it.
EngineSpec engineSpecFor({
  required Variant variant,
  required Position initialPosition,
  StockfishLevel? level,
}) {
  final hasBothKings = Side.values.every(
    (side) => initialPosition.board.piecesOf(side, Role.king).size == 1,
  );
  return variant == Variant.standard &&
          (level == null || level.yaneuraOuLimit != null) &&
          hasBothKings &&
          initialPosition.isSearchable
      ? const YaneuraOuSpec()
      : const StockfishSpec.fairy();
}

/// Whether YaneuraOu can be used: it runs on this device, and has not failed to start.
///
/// After a failure, everything goes on with Fairy-Stockfish until the app is restarted.
final yaneuraOuAvailabilityProvider = NotifierProvider<YaneuraOuAvailability, bool>(
  YaneuraOuAvailability.new,
  name: 'YaneuraOuAvailabilityProvider',
);

class YaneuraOuAvailability() extends Notifier<bool> {
  @override
  bool build() => isYaneuraOuSupported;

  void onStartFailure() => state = false;
}

/// The engine for an [EvaluationContext]: to evaluate its positions, and to play it if it is a game
/// against the computer.
final engineSpecProvider = Provider.autoDispose.family<EngineSpec, EvaluationContext>(
  (ref, context) => ref.watch(yaneuraOuAvailabilityProvider)
      ? engineSpecFor(
          variant: context.variant,
          initialPosition: context.initialPosition,
          level: context.opponentLevel,
        )
      : const StockfishSpec.fairy(),
  name: 'EngineSpecProvider',
);
