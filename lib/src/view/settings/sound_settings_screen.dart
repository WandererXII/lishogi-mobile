import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

const kMasterVolumeValues = [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0];

class const SoundSettingsScreen({super.key}) extends StatelessWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const SoundSettingsScreen());
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.sound)),
      body: const _Body(),
    );
  }
}

/// Returns a volume label in percentage.
String volumeLabel(double value) => '${(value * 100).round()}%';

class const _Body() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final generalPrefs = ref.watch(generalPreferencesProvider);

    return ListView(
      children: [
        ListSection(
          children: [
            SliderSettingsTile(
              icon: const Icon(Icons.volume_up),
              value: generalPrefs.masterVolume,
              values: kMasterVolumeValues,
              onChangeEnd: (value) {
                ref.read(generalPreferencesProvider.notifier).setMasterVolume(value);
              },
              labelBuilder: volumeLabel,
            ),
          ],
        ),
        ChoicePicker(
          header: SettingsSectionTitle(context.l10n.preferencesSystemSound),
          choices: SoundTheme.values,
          selectedItem: generalPrefs.soundTheme,
          titleBuilder: (theme) => Text(theme.label(context.l10n)),
          onSelectedItemChanged: (theme) async {
            await ref.read(generalPreferencesProvider.notifier).setSoundTheme(theme);
            await ref.read(soundServiceProvider).reload(preview: Sound.move);
          },
        ),
        ChoicePicker(
          header: SettingsSectionTitle(context.l10n.clock),
          choices: ClockSoundTheme.values,
          selectedItem: generalPrefs.clockSoundTheme,
          titleBuilder: (theme) => Text(theme.label(context.l10n)),
          onSelectedItemChanged: (theme) async {
            await ref.read(generalPreferencesProvider.notifier).setClockSoundTheme(theme);
            await ref.read(soundServiceProvider).reload(preview: Sound.byoyomi);
          },
        ),
      ],
    );
  }
}
