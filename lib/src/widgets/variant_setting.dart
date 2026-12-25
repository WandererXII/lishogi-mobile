import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses the variant of a game.
class const VariantSetting({
  required final Variant variant,
  required final ValueChanged<Variant> onChanged,

  /// Whether the game is against the engine, which does not know all the variants.
  final bool againstEngine = false,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SettingsListTile(
    settingsLabel: Text(context.l10n.variant),
    settingsValue: variant.label(context.l10n),
    onTap: () => showVariantPicker(
      context,
      selected: variant,
      onSelected: onChanged,
      againstEngine: againstEngine,
    ),
  );
}

Future<void> showVariantPicker(
  BuildContext context, {
  required Variant selected,
  required ValueChanged<Variant> onSelected,
  bool againstEngine = false,
}) => showChoicePicker<Variant>(
  context,
  title: Text(context.l10n.variant),
  choices: [
    for (final variant in Variant.values)
      if (!againstEngine || variant.hasEngine) variant,
  ],
  selectedItem: selected,
  labelBuilder: (variant) => Text(variant.label(context.l10n)),
  onSelectedItemChanged: onSelected,
);
