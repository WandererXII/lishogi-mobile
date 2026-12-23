import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';

/// The smallest table worth giving the engine at all.
const _kMinHashInMb = 16;

/// The biggest table size the engine can ask for.
const kMaxHashPerEngineInMb = 256;

/// How the engine shares the device with the app.
///
/// The two axes are settled at different times, and that asymmetry is the whole of this class.
///
/// **Memory is fixed when the engine is created.** `USI_Hash` is allocated when the option is set and
/// freed when the engine exits, so the table belongs to the engine and not to any one search —
/// and no caller has a reason to want a different one, which is what lets [engineHash] be a single
/// number nobody passes around. See [engineHash] for what bounds it.
///
/// **Cores are negotiated per search**, because callers legitimately disagree about them: the analysis
/// screen has a slider, an offline game does not. That freedom is not free. `setoption name Threads`
/// destroys and recreates the thread pool, clears the search history, reallocates and zeroes the table
/// *at the current size*, and re-runs `Search::init()` — all synchronously on the thread running the
/// USI loop. So in an offline game, where the opponent and the evaluator behind the hints take turns on
/// the same engine, both ask for the same [offlineThreads].
class const EngineBudget({
  /// The memory budget for the engine on this device, in MB: a share of the device's RAM, see
  /// [engineMaxMemoryFor].
  required final int maxMemoryInMb,

  /// The most cores an engine may search on.
  required final int maxCores,
}) {
  /// The threads the engine of an analysis screen asks for, given the core count the user chose.
  ///
  /// Nothing but a clamp: on these screens the whole device is the analysis, and the user is the
  /// one deciding how much of it to spend.
  int analysisThreads(int requested) => _clamp(requested);

  /// The transposition table the engine is created with.
  ///
  /// Half the budget, as the table is not all the memory an engine takes, and never more than
  /// [kMaxHashPerEngineInMb] in a single block.
  int get engineHash =>
      math.min(kMaxHashPerEngineInMb, math.max(_kMinHashInMb, maxMemoryInMb ~/ 2));

  /// The threads the engine of an offline computer game asks for, to play as well as to evaluate.
  ///
  /// Half the budget, floored at 1. It searches during the player's turn too, while the board is being
  /// touched and animated, so an engine that saturates the device shows up as dropped frames.
  int get offlineThreads => math.max(1, maxCores ~/ 2);

  /// The lines the evaluator of an offline computer game asks for.
  ///
  /// A third line is another whole search tree, so it is only worth asking for on a device with
  /// cores to spare — where it buys a hint a third good move to choose between, instead of a
  /// slower one with two.
  int get offlineEvalMultiPv => maxCores >= 6 ? 3 : 2;

  /// A thread count a caller asked for, brought inside the budget.
  int _clamp(int requested) => math.min(math.max(1, requested), maxCores);

  @override
  String toString() =>
      'EngineBudget(memory: ${maxMemoryInMb}MB, cores: $maxCores, hash: ${engineHash}MB)';
}

/// The device's engine budget.
final engineBudgetProvider = Provider<EngineBudget>((ref) {
  return EngineBudget(
    maxMemoryInMb: ref.watch(preloadedDataProvider).requireValue.engineMaxMemoryInMb,
    maxCores: maxEngineCores,
  );
}, name: 'EngineBudgetProvider');
