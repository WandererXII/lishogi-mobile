import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

/// Represents a lishogi rating perf item.
///
/// Standard shogi has a perf for games with a clock and one for the others. The other variants have
/// a single one each.
enum Perf(final String title, final String shortTitle) {
  realTime('Shogi', 'Shogi'),
  correspondence('Correspondence', 'Corresp.'),
  minishogi('Minishogi', 'Mini'),
  chushogi('Chushogi', 'Chu'),
  annanshogi('Annanshogi', 'Annan'),
  kyotoshogi('Kyotoshogi', 'Kyoto'),
  checkshogi('Checkshogi', 'Check'),
  dobutsu('Dobutsu', 'Dobutsu'),
  puzzle('Puzzle', 'Puzzle'),
  storm('Storm', 'Storm');

  String label(AppLocalizations l10n) => switch (this) {
    .realTime => l10n.shogi,
    .correspondence => l10n.correspondence,
    .puzzle => l10n.puzzles,
    .storm => title,
    _ => variant.label(l10n),
  };

  String shortLabel(AppLocalizations l10n) => switch (this) {
    .realTime => l10n.shogi,
    .correspondence => l10n.mobilePerfShortCorrespondence,
    .puzzle => l10n.mobilePerfShortPuzzle,
    _ => shortTitle,
  };

  /// The perf in which a game is rated.
  factory of(Variant variant, {required bool hasClock}) => switch (variant) {
    .standard => hasClock ? .realTime : .correspondence,
    .minishogi => .minishogi,
    .chushogi => .chushogi,
    .annanshogi => .annanshogi,
    .kyotoshogi => .kyotoshogi,
    .checkshogi => .checkshogi,
    .dobutsu => .dobutsu,
  };

  /// The variant of the games of this perf.
  Variant get variant => switch (this) {
    .minishogi => .minishogi,
    .chushogi => .chushogi,
    .annanshogi => .annanshogi,
    .kyotoshogi => .kyotoshogi,
    .checkshogi => .checkshogi,
    .dobutsu => .dobutsu,
    .realTime || .correspondence || .puzzle || .storm => .standard,
  };

  static final IMap<String, Perf> nameMap = IMap(Perf.values.asNameMap());
}

extension PerfExtension on Pick {
  Perf asPerfOrThrow() {
    final value = required().value;
    if (value is Perf) {
      return value;
    }
    if (value is String) {
      final perf = Perf.nameMap[value];
      if (perf != null) return perf;
    } else if (value is Map<String, dynamic>) {
      final perf = Perf.nameMap[value['key'] as String];
      if (perf != null) return perf;
    }
    throw PickException.fromPick(this, "can't be casted to Perf");
  }

  Perf? asPerfOrNull() {
    if (value == null) return null;
    try {
      return asPerfOrThrow();
    } catch (_) {
      return null;
    }
  }
}
