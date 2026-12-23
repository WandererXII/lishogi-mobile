import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/local_game_clock.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_clock.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:lichess_mobile/src/widgets/start_position_setting.dart';
import 'package:material_ui/material_ui.dart';

void showConfigureGameSheet(
  BuildContext context, {
  required bool isDismissible,
  String? initialSfen,
}) {
  final double screenHeight = MediaQuery.heightOf(context);
  showAdaptiveBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    constraints: BoxConstraints(maxHeight: screenHeight - (screenHeight / 10)),
    builder: (BuildContext context) {
      return _ConfigureOverTheBoardGameSheet(initialSfen: initialSfen);
    },
  );
}

class const _ConfigureOverTheBoardGameSheet({final String? initialSfen})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ConfigureOverTheBoardGameSheet> createState() =>
      _ConfigureOverTheBoardGameSheetState();
}

class _ConfigureOverTheBoardGameSheetState()
    extends ConsumerState<_ConfigureOverTheBoardGameSheet> {
  late ClockConfig _clockConfig = ref.read(overTheBoardPreferencesProvider).clockConfig;

  /// The clock to go back to from a game without clock.
  late ClockConfig _lastClockConfig = _clockConfig.isInfinite
      ? const ClockConfig(600, byoyomi: 30)
      : _clockConfig;

  late String? _initialSfen = widget.initialSfen;

  TimeControlType get _timeControlType =>
      _clockConfig.isInfinite ? TimeControlType.unlimited : TimeControlType.clock;

  Future<void> _setClockConfig(ClockConfig config) async {
    setState(() {
      _clockConfig = config;
      if (!config.isInfinite) _lastClockConfig = config;
    });
    final preferences = ref.read(overTheBoardPreferencesProvider.notifier);
    final timeControlType = _timeControlType;
    await preferences.setClockConfig(config);
    await preferences.setTimeControlType(timeControlType);
  }

  void _startGame() {
    ref.read(overTheBoardClockProvider.notifier).setupClock(_clockConfig);
    ref
        .read(overTheBoardGameControllerProvider.notifier)
        .startNewGame(_clockConfig, initialSfen: _initialSfen);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetScrollableContainer(
      children: [
        ListSection(
          materialFilledCard: true,
          children: [
            SettingsListTile(
              settingsLabel: Text(context.l10n.timeControl),
              settingsValue: _timeControlType.label(context.l10n),
              onTap: () {
                showChoicePicker<TimeControlType>(
                  context,
                  title: Text(context.l10n.timeControl),
                  choices: TimeControlType.values,
                  selectedItem: _timeControlType,
                  labelBuilder: (control) => Text(control.label(context.l10n)),
                  onSelectedItemChanged: (control) => _setClockConfig(
                    control == .unlimited ? const ClockConfig.infinite() : _lastClockConfig,
                  ),
                );
              },
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _clockConfig.isInfinite
                  ? const SizedBox.shrink()
                  : ClockConfigSetting(value: _clockConfig, onChanged: _setClockConfig),
            ),
            StartPositionSetting(
              sfen: _initialSfen,
              onChanged: (sfen) => setState(() => _initialSfen = sfen),
            ),
          ],
        ),
        Padding(
          padding: Styles.horizontalBodyPadding,
          child: FilledButton(
            onPressed: isValidStartPosition(_initialSfen) ? _startGame : null,
            child: Text(context.l10n.play),
          ),
        ),
      ],
    );
  }
}

void showConfigureDisplaySettings(BuildContext context) {
  showAdaptiveBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext context) {
      return const OverTheBoardDisplaySettings();
    },
  );
}

class const OverTheBoardDisplaySettings() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(overTheBoardPreferencesProvider);

    return BottomSheetScrollableContainer(
      children: [
        SwitchSettingTile(
          title: Text(context.l10n.mobileFlipPiecesAfterMove),
          value: prefs.flipPiecesAfterMove,
          onChanged: (_) =>
              ref.read(overTheBoardPreferencesProvider.notifier).toggleFlipPiecesAfterMove(),
        ),
        SwitchSettingTile(
          title: Text(context.l10n.mobileBlindfold),
          value: prefs.blindfoldMode,
          onChanged: (_) =>
              ref.read(overTheBoardPreferencesProvider.notifier).toggleBlindfoldMode(),
        ),
      ],
    );
  }
}
