import 'package:flutter/widgets.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';

/// Presentation icons for the [Perf] enum, kept out of the model layer.
extension PerfIcon on Perf {
  IconData get icon => switch (this) {
    .realTime => LichessIcons.standard,
    .minishogi => LichessIcons.minishogi,
    .chushogi => LichessIcons.chushogi,
    .annanshogi => LichessIcons.annanshogi,
    .kyotoshogi => LichessIcons.kyotoshogi,
    .checkshogi => LichessIcons.checkshogi,
    .dobutsu => LichessIcons.dobutsu,
    .correspondence => LichessIcons.correspondence,
    .puzzle => LichessIcons.puzzle,
    .storm => LichessIcons.storm,
  };
}
