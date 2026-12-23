import 'package:collection/collection.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:lichess_mobile/src/widgets/platform_choice_chip.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

class const TimeControlModal({
  required final ClockConfig clockConfig,
  required final ValueSetter<ClockConfig> onSelected,
  super.key,
}) extends StatelessWidget {
  static const _horizontalPadding = EdgeInsets.symmetric(horizontal: 16.0);

  @override
  Widget build(BuildContext context) {
    void onSelected(ClockConfig choice) {
      Navigator.pop(context);
      this.onSelected(choice);
    }

    return BottomSheetScrollableContainer(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      children: [
        Padding(
          padding: _horizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SettingsSectionTitle(context.l10n.timeControl),
              Text(
                '${context.l10n.minutesPerSide} | ${context.l10n.byoyomiInSeconds}',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: textShade(context, 0.7)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4.0),
        Card.filled(
          margin: Styles.horizontalBodyPadding.add(Styles.sectionBottomPadding),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, choices) in ClockConfig.presets.slices(3).indexed) ...[
                  if (index > 0) const SizedBox(height: 8.0),
                  _Choices(clockConfig, choices: choices, onSelected: onSelected),
                ],
              ],
            ),
          ),
        ),
        Card.filled(
          margin: _horizontalPadding,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 16.0),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: clockConfig.isCustom,
                title: _SectionTitle(title: context.l10n.custom, icon: Icons.tune),
                tilePadding: EdgeInsets.zero,
                minTileHeight: 0,
                children: [
                  Builder(
                    builder: (context) {
                      ClockConfig custom = clockConfig;
                      return StatefulBuilder(
                        builder: (context, setState) {
                          return Column(
                            children: [
                              ClockConfigSetting(
                                value: custom,
                                contentPadding: EdgeInsets.zero,
                                onChanged: (value) => setState(() => custom = value),
                              ),
                              FilledButton(
                                onPressed: custom.isInfinite ? null : () => onSelected(custom),
                                child: Text(context.l10n.mobileOkButton),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class const _Choices(
  final ClockConfig selected, {
  required final List<ClockConfig> choices,
  required final void Function(ClockConfig choice) onSelected,
}) extends StatelessWidget {
  static const spacing = SizedBox(width: 8.0);

  @override
  Widget build(BuildContext context) {
    final choiceWidgets = choices
        .mapIndexed((index, choice) {
          return [
            Expanded(
              child: _ChoiceChip(
                key: ValueKey(choice),
                label: Text(choice.display, style: Styles.bold),
                selected: selected == choice,
                onSelected: (bool selected) {
                  if (selected) onSelected(choice);
                },
              ),
            ),
            if (index < choices.length - 1) spacing,
          ];
        })
        .flattened
        .toList();

    return Row(children: choiceWidgets);
  }
}

class const _ChoiceChip({
  required final Widget label,
  required final bool selected,
  required final void Function(bool selected) onSelected,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      // Fills the width of its column, like the Material chip.
      return PlatformChoiceChip(
        label: Center(
          // The pill's horizontal padding leaves little room in a third of a narrow screen:
          // shrink a long label (15|60) rather than wrapping it.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: DefaultTextStyle.merge(style: Styles.timeControl, child: label),
          ),
        ),
        selected: selected,
        onSelected: onSelected,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: selected
            ? ColorScheme.of(context).secondaryContainer
            : ColorScheme.of(context).surfaceContainerLow,
        borderRadius: const BorderRadius.all(Radius.circular(5.0)),
        border: Border.fromBorderSide(
          BorderSide(
            color: selected
                ? ColorScheme.of(context).secondaryContainer
                : Theme.of(context).dividerColor,
            width: 1.0,
          ),
        ),
      ),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(5.0)),
        onTap: () => onSelected(true),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Center(
            child: DefaultTextStyle.merge(
              style: Styles.timeControl.copyWith(
                color: selected
                    ? ColorScheme.of(context).onPrimaryContainer
                    : ColorScheme.of(context).onSurfaceVariant,
              ),
              child: label,
            ),
          ),
        ),
      ),
    );
  }
}

class const _SectionTitle({required final String title, required final IconData icon})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20.0),
        const SizedBox(width: 10),
        Text(title, style: _titleStyle),
      ],
    );
  }
}

const TextStyle _titleStyle = TextStyle(fontSize: 16);
