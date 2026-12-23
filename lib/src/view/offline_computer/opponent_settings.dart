import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/non_linear_slider.dart';
import 'package:material_ui/material_ui.dart';

/// The opponent part of a new game form: what the engine is, and its level, followed by [children]
/// in the same section.
class const OpponentSettings({
  required final StockfishLevel level,
  required final ValueChanged<StockfishLevel> onChanged,

  /// The other settings of the game, in the section of the opponent's level.
  final List<Widget> children = const [],
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: Styles.bodySectionPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.memory, size: 40.0),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(kEngineDisplayName, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.mobileEngineDescription,
                      style: TextStyle(color: textShade(context, Styles.subtitleOpacity)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ListSection(
          materialFilledCard: true,
          children: [
            _StockfishLevelTile(level: level, onChanged: onChanged),
            ...children,
          ],
        ),
      ],
    );
  }
}

class const _StockfishLevelTile({
  required final StockfishLevel level,
  required final ValueChanged<StockfishLevel> onChanged,
}) extends StatefulWidget {
  @override
  State<_StockfishLevelTile> createState() => _StockfishLevelTileState();
}

class _StockfishLevelTileState() extends State<_StockfishLevelTile> {
  /// The level under the finger during a drag, reported only once the drag ends.
  StockfishLevel? _dragged;

  StockfishLevel get _shown => _dragged ?? widget.level;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text.rich(
        TextSpan(
          text: '${context.l10n.level}: ',
          children: [
            TextSpan(
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              text: '${_shown.level}',
            ),
          ],
        ),
      ),
      subtitle: NonLinearSlider(
        value: _shown.level,
        values: StockfishLevel.values.map((l) => l.level).toList(),
        onChange: (value) => setState(() => _dragged = StockfishLevel.values[value.toInt() - 1]),
        onChangeEnd: (value) {
          setState(() => _dragged = null);
          widget.onChanged(StockfishLevel.values[value.toInt() - 1]);
        },
      ),
    );
  }
}
