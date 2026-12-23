import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

/// Sets the time control of the clock tool, for one player or for both.
class const ClockConfigModal({
  required final ClockConfig clock,
  required final ValueSetter<ClockConfig> onSelected,
  super.key,
}) extends StatefulWidget {
  @override
  State<ClockConfigModal> createState() => _ClockConfigModalState();
}

class _ClockConfigModalState() extends State<ClockConfigModal> {
  late ClockConfig _clock = widget.clock;

  @override
  Widget build(BuildContext context) {
    return BottomSheetScrollableContainer(
      children: [
        ListSection(
          materialFilledCard: true,
          children: [
            ClockConfigSetting(value: _clock, onChanged: (value) => setState(() => _clock = value)),
          ],
        ),
        Padding(
          padding: Styles.horizontalBodyPadding,
          child: Row(
            spacing: 16.0,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.cancel),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: _clock.isInfinite
                      ? null
                      : () {
                          widget.onSelected(_clock);
                          Navigator.of(context).pop();
                        },
                  child: Text(context.l10n.mobileOkButton),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
