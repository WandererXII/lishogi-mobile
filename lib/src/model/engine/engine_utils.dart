import 'dart:io';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

/// Maximum number of CPU cores available for engine use.
final maxEngineCores = max(Platform.numberOfProcessors - 1, 1);

/// How much of a device's RAM engines may hold, in MB, given its [physicalMemoryInMb].
int engineMaxMemoryFor(int physicalMemoryInMb) => (physicalMemoryInMb / 16).ceil();

/// A function to choose the eval that should be displayed.
Eval? pickBestEval({
  /// The eval from the local engine
  required LocalEval? localEval,

  /// The cached eval which is either a saved eval from the local evaluation or a cloud eval
  required ClientEval? savedEval,

  /// The eval from the server analysis
  required ExternalEval? serverEval,
}) {
  if (localEval?.threatMode == true) {
    return localEval;
  }

  return switch (savedEval) {
    CloudEval() => savedEval,
    final LocalEval eval => localEval != null && localEval.isBetter(eval) ? localEval : eval,
    null => localEval ?? serverEval,
  };
}

/// A function to choose the client eval that should be displayed.
ClientEval? pickBestClientEval({
  /// The eval from the local engine
  required LocalEval? localEval,

  /// The cached eval which is either a saved eval from the local evaluation or a cloud eval
  required ClientEval? savedEval,
}) {
  final eval =
      pickBestEval(localEval: localEval, savedEval: savedEval, serverEval: null) as ClientEval?;

  return eval;
}

/// The engine name to show the user. Its version is not the app's to advertise.
const kEngineDisplayName = 'Fairy-Stockfish';

/// The short form of [kEngineDisplayName].
const kEngineShortName = 'Fairy SF';

/// The (fake) position to use in threat mode searches.
Position threatModePosition(Position position) => position.copyWith(turn: position.turn.opposite);

extension EnginePositionExtension on Position {
  /// Whether the engine can search from this position.
  ///
  /// It must be one that can be played, though one of the kings may be missing, as in tsume problems,
  /// with no more pieces of each kind than in a real game: the engine crashes on boards it does not
  /// expect.
  bool get isSearchable {
    if (validate(strict: true).isError()) return false;
    final counts = _countPieces(this);
    final available = _countPieces(positionFromSfen(initialSfenOf(rule), rule: rule));
    return counts.entries.every((entry) => entry.value <= (available[entry.key] ?? 0));
  }
}

/// The number of pieces of each kind, on the board and in the hands, whether they are promoted or not.
Map<Role, int> _countPieces(Position position) {
  final counts = <Role, int>{};
  void add(Role role, int count) {
    if (count == 0) return;
    final kind = unpromoteForHand(position.rule, role) ?? role;
    counts[kind] = (counts[kind] ?? 0) + count;
  }

  for (final role in allRoles(position.rule)) {
    add(role, position.board.byRole(role).size);
  }
  for (final side in Side.values) {
    final hand = position.hands.side(side);
    for (final role in hand.roles) {
      add(role, hand.countOf(role));
    }
  }
  return counts;
}

extension EngineVariantExtension on Variant {
  /// The Fairy-Stockfish name of the variant, for the `USI_Variant` option.
  String get engineName => switch (this) {
    Variant.standard => 'shogi',
    _ => rule.name,
  };
}
