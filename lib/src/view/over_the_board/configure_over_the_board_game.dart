import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_clock.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/start_position_setting.dart';
import 'package:lichess_mobile/src/widgets/variant_setting.dart';
import 'package:material_ui/material_ui.dart';

void showConfigureGameSheet(
  BuildContext context, {
  required bool isDismissible,
  Variant? variant,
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
      return _ConfigureOverTheBoardGameSheet(variant: variant, initialSfen: initialSfen);
    },
  );
}

class const _ConfigureOverTheBoardGameSheet({
  /// The variant of [initialSfen], or null for the last one played.
  final Variant? variant,
  final String? initialSfen,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ConfigureOverTheBoardGameSheet> createState() =>
      _ConfigureOverTheBoardGameSheetState();
}

class _ConfigureOverTheBoardGameSheetState()
    extends ConsumerState<_ConfigureOverTheBoardGameSheet> {
  late ClockConfig _clockConfig = ref.read(overTheBoardPreferencesProvider).clockConfig;

  late Variant _variant = widget.variant ?? ref.read(overTheBoardPreferencesProvider).variant;

  late String? _initialSfen = widget.initialSfen;

  void _setVariant(Variant variant) {
    if (variant == _variant) return;
    setState(() {
      _variant = variant;
      _initialSfen = null;
    });
    ref.read(overTheBoardPreferencesProvider.notifier).setVariant(variant);
  }

  void _setClockConfig(ClockConfig config) {
    setState(() => _clockConfig = config);
    ref.read(overTheBoardPreferencesProvider.notifier).setClockConfig(config);
  }

  void _startGame() {
    ref.read(overTheBoardClockProvider.notifier).setupClock(_clockConfig);
    ref
        .read(overTheBoardGameControllerProvider.notifier)
        .startNewGame(_variant, _clockConfig, initialSfen: _initialSfen);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetScrollableContainer(
      padding: EdgeInsets.zero,
      footer: FilledButton(
        onPressed: isValidStartPosition(_initialSfen, variant: _variant) ? _startGame : null,
        child: Text(context.l10n.play),
      ),
      children: [
        ListSection(
          materialFilledCard: true,
          children: [
            VariantSetting(variant: _variant, onChanged: _setVariant),
            ClockConfigSetting(value: _clockConfig, onChanged: _setClockConfig),
            StartPositionSetting(
              variant: _variant,
              sfen: _initialSfen,
              onChanged: (sfen) => setState(() => _initialSfen = sfen),
            ),
          ],
        ),
      ],
    );
  }
}
