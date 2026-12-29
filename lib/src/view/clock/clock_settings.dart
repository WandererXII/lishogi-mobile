import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_controller.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/clock/clock_config_modal.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

const _iconSize = 38.0;
const _kIconPadding = EdgeInsets.all(10.0);

/// The strip between the two clocks.
///
/// While a clock runs, all it has is a button to pause. The others need the clock to be stopped, and
/// are only there when it is.
class const ClockSettings({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:isRunning, :canResume, :clockOrientation) = ref.watch(
      clockToolControllerProvider.select(
        (state) => (
          isRunning: state.running,
          canResume: state.paused && state.flagged == null,
          clockOrientation: state.clockOrientation,
        ),
      ),
    );
    final isSoundEnabled = ref.watch(
      generalPreferencesProvider.select((prefs) => prefs.isSoundEnabled),
    );
    final controller = ref.read(clockToolControllerProvider.notifier);

    if (isRunning) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Tooltip(
          message: context.l10n.pause,
          child: FilledButton(
            onPressed: controller.pause,
            child: RotatedBox(
              quarterTurns: clockOrientation.quarterTurns,
              child: const Icon(Icons.pause, size: _iconSize),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          if (canResume)
            _ClockButton(
              clockOrientation: clockOrientation,
              label: context.l10n.mobileResume,
              icon: Icons.play_arrow,
              isFilled: true,
              onPressed: controller.resume,
            ),
          _ClockButton(
            clockOrientation: clockOrientation,
            label: context.l10n.reset,
            icon: Icons.refresh,
            onPressed: controller.reset,
          ),
          _ClockButton(
            clockOrientation: clockOrientation,
            label: context.l10n.settingsSettings,
            icon: Icons.settings,
            onPressed: () {
              final screenHeight = MediaQuery.heightOf(context);
              showAdaptiveBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                constraints: BoxConstraints(maxHeight: screenHeight - (screenHeight / 10)),
                builder: (_) => ClockConfigModal(
                  // Seed from the last global choice, not the current per-side times, so editing a
                  // single clock does not change what this modal shows.
                  clock: ref.read(clockToolPreferencesProvider).clockConfig,
                  onSelected: controller.updateOptions,
                ),
              );
            },
          ),
          _ClockButton(
            clockOrientation: clockOrientation,
            label: context.l10n.sound,
            icon: isSoundEnabled ? Icons.volume_up : Icons.volume_off,
            onPressed: ref.read(generalPreferencesProvider.notifier).toggleSoundEnabled,
          ),
          _ClockButton(
            clockOrientation: clockOrientation,
            label: context.l10n.mobileFlipClock,
            icon: Icons.screen_rotation,
            onPressed: () => controller.toggleOrientation(clockOrientation.toggle),
          ),
          _ClockButton(
            clockOrientation: clockOrientation,
            label: context.l10n.close,
            icon: Icons.home,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class const _ClockButton({
  required final ClockOrientation clockOrientation,
  required final String label,
  required final IconData icon,
  required final VoidCallback onPressed,
  final bool isFilled = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final makeButton = isFilled ? IconButton.filled : IconButton.new;
    return Expanded(
      child: RotatedBox(
        quarterTurns: clockOrientation.quarterTurns,
        child: Center(
          child: makeButton(
            padding: _kIconPadding,
            tooltip: label,
            iconSize: _iconSize,
            onPressed: onPressed,
            icon: Icon(icon),
          ),
        ),
      ),
    );
  }
}
