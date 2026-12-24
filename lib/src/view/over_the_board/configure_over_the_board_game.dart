import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_clock.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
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
    showDragHandle: true,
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

  late String? _initialSfen = widget.initialSfen;

  void _setClockConfig(ClockConfig config) {
    setState(() => _clockConfig = config);
    ref.read(overTheBoardPreferencesProvider.notifier).setClockConfig(config);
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
      padding: EdgeInsets.zero,
      footer: FilledButton(
        onPressed: isValidStartPosition(_initialSfen) ? _startGame : null,
        child: Text(context.l10n.play),
      ),
      children: [
        ListSection(
          materialFilledCard: true,
          children: [
            ClockConfigSetting(value: _clockConfig, onChanged: _setClockConfig),
            StartPositionSetting(
              sfen: _initialSfen,
              onChanged: (sfen) => setState(() => _initialSfen = sfen),
            ),
          ],
        ),
      ],
    );
  }
}
