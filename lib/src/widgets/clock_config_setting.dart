import 'package:collection/collection.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/non_linear_slider.dart';
import 'package:material_ui/material_ui.dart';

/// The sliders to set a time control: time, byoyomi, number of periods and increment.
class const ClockConfigSetting({
  required final ClockConfig value,

  /// Called when a slider is released.
  required final ValueChanged<ClockConfig> onChanged,
  final EdgeInsetsGeometry? contentPadding,
  super.key,
}) extends StatelessWidget {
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
          onChanged: (time) => onChanged(value.copyWith(time: time)),
        ),
        SliderSetting(
          title: context.l10n.byoyomiInSeconds,
          value: value.byoyomi,
          values: ClockConfig.availableByoyomis,
          contentPadding: contentPadding,
          onChanged: (byoyomi) => onChanged(value.copyWith(byoyomi: byoyomi)),
        ),
        if (value.hasByoyomi)
          SliderSetting(
            title: context.l10n.numberOfPeriods,
            value: value.totalPeriods,
            values: ClockConfig.availablePeriods,
            contentPadding: contentPadding,
            onChanged: (periods) => onChanged(value.copyWith(periods: periods)),
          ),
        SliderSetting(
          title: context.l10n.incrementInSeconds,
          value: value.increment,
          values: ClockConfig.availableIncrements,
          contentPadding: contentPadding,
          onChanged: (increment) => onChanged(value.copyWith(increment: increment)),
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
