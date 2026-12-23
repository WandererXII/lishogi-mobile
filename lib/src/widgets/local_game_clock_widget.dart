import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/local_game_clock.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:material_ui/material_ui.dart';

/// The clock of [side] in a game played on the device.
class const LocalGameClockWidget({
  required final LocalGameClockState clock,
  required final Side side,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sideClock = clock.clockOf(side);
    if (sideClock == null) return const SizedBox.shrink();

    return Clock.side(
      sideClock,
      byoyomi: clock.byoyomi,
      totalPeriods: clock.config.totalPeriods,
      active: clock.activeSide == side,
      emergencyThreshold: clock.config.emergencyThreshold,
      clockTenths: ref.watch(clockTenthsProvider).value ?? defaultAccountPreferences.clockTenths,
    );
  }
}
