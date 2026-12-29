import 'package:collection/collection.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/non_linear_slider.dart';
import 'package:material_ui/material_ui.dart';

/// The sliders to set a time control: time and byoyomi, and the increment with [hasIncrement].
///
/// The byoyomi always has a single period, and there is always some time to play with: when the last
/// of them is set to zero, another one gets a value instead.
class const ClockConfigSetting({
  required final ClockConfig value,

  /// Called when a slider is released.
  required final ValueChanged<ClockConfig> onChanged,
  final EdgeInsetsGeometry? contentPadding,

  /// Whether to offer an increment: only for a clock outside of the app's games, which have none.
  final bool hasIncrement = false,
  super.key,
}) extends StatelessWidget {
  void _onChanged(ClockConfig config, {required ClockConfig instead}) =>
      onChanged(config.forSetup(fallback: instead, keepIncrement: hasIncrement));

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        SliderSetting(
          title: context.l10n.minutesPerSide,
          value: value.time,
          values: ClockConfig.availableTimes,
          labelBuilder: clockLabelInMinutes,
          contentPadding: contentPadding,
          onChanged: (time) =>
              _onChanged(value.copyWith(time: time), instead: const ClockConfig(0, byoyomi: 10)),
        ),
        SliderSetting(
          title: context.l10n.byoyomiInSeconds,
          value: value.byoyomi,
          values: ClockConfig.availableByoyomis,
          contentPadding: contentPadding,
          onChanged: (byoyomi) =>
              _onChanged(value.copyWith(byoyomi: byoyomi), instead: const ClockConfig(300)),
        ),
        if (hasIncrement)
          SliderSetting(
            title: context.l10n.incrementInSeconds,
            value: value.increment,
            values: ClockConfig.availableIncrements,
            contentPadding: contentPadding,
            onChanged: (increment) =>
                _onChanged(value.copyWith(increment: increment), instead: const ClockConfig(300)),
          ),
      ],
    );
  }
}

/// A slider with its [title] and the selected value above it, updated while it is dragged.
class const SliderSetting({
  required final String title,
  required final int value,
  required final List<int> values,

  /// Called when the slider is released.
  required final ValueChanged<int> onChanged,
  final String Function(num value)? labelBuilder,
  final EdgeInsetsGeometry? contentPadding,
  super.key,
}) extends StatefulWidget {
  @override
  State<SliderSetting> createState() => _SliderSettingState();
}

class _SliderSettingState() extends State<SliderSetting> {
  late int _value = _closest(widget.value);

  /// The value of the slider that is the closest to [value], which another version of the app may
  /// have stored.
  int _closest(int value) => minBy(widget.values, (v) => (v - value).abs())!;

  @override
  void didUpdateWidget(SliderSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _value = _closest(widget.value);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: widget.contentPadding,
      title: Text.rich(
        TextSpan(
          text: '${widget.title}: ',
          children: [
            TextSpan(
              style: const TextStyle(fontWeight: .bold, fontSize: 18),
              text: widget.labelBuilder?.call(_value) ?? _value.toString(),
            ),
          ],
        ),
      ),
      subtitle: NonLinearSlider(
        value: _value,
        values: widget.values,
        labelBuilder: widget.labelBuilder,
        onChange: (value) => setState(() => _value = value.toInt()),
        onChangeEnd: (value) => widget.onChanged(value.toInt()),
      ),
    );
  }
}
