import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_queue_filler.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

class const PuzzleSettingsScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const PuzzleSettingsScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(authControllerProvider)?.user.id;
    final PuzzlePrefs(:autoNext, :rated, :difficulty) = ref.watch(puzzlePreferencesProvider);
    final isOnline = ref.watch(isDeviceOnlineProvider);
    final isFillingQueue = ref.watch(puzzleQueueFillerProvider);
    final canChangeQueue = isOnline && !isFillingQueue;

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.settingsSettings)),
      body: ListView(
        children: [
          ListSection(
            children: [
              SwitchSettingTile(
                title: Text(context.l10n.puzzleJumpToNextPuzzleImmediately),
                value: autoNext,
                onChanged: ref.read(puzzlePreferencesProvider.notifier).setAutoNext,
              ),
              // The server does not choose the puzzles of an anonymous user by their rating, and
              // limits how many of them it gives.
              if (userId != null) ...[
                SwitchSettingTile(
                  title: Text(context.l10n.rated),
                  value: rated,
                  onChanged: ref.read(puzzlePreferencesProvider.notifier).setRated,
                ),
                SettingsListTile(
                  settingsLabel: Text(context.l10n.puzzleDifficultyLevel),
                  settingsValue: puzzleDifficultyL10n(context, difficulty),
                  // The saved puzzles are replaced.
                  enabled: canChangeQueue,
                  onTap: () async {
                    PuzzleDifficulty selected = difficulty;
                    await showChoicePicker(
                      context,
                      choices: PuzzleDifficulty.values,
                      selectedItem: difficulty,
                      labelBuilder: (t) => Text(puzzleDifficultyL10n(context, t)),
                      onSelectedItemChanged: (value) => selected = value,
                    );
                    if (!context.mounted || selected == difficulty) return;
                    unawaited(
                      ref
                          .read(puzzleQueueFillerProvider.notifier)
                          .changeDifficulty(selected, userId: userId),
                    );
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
