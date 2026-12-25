import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/board_preview.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

/// Whether a game can start from [sfen], as chosen with a [StartPositionSetting].
///
/// The engine is more demanding than players: see [EnginePositionExtension.isSearchable].
bool isValidStartPosition(String? sfen, {required Variant variant, bool againstEngine = false}) {
  if (sfen == null) return true;
  final position = tryPositionFromSfen(sfen, rule: variant.rule, strict: true);
  return position != null && !position.isEnd() && (!againstEngine || position.isSearchable);
}

/// Chooses the position from which a game starts: the usual one, a handicap or any SFEN.
class const StartPositionSetting({
  required final Variant variant,

  /// The position, or null for the usual one.
  ///
  /// It is an empty text while the user has chosen to give a position, but has not pasted it.
  required final String? sfen,
  required final ValueChanged<String?> onChanged,

  /// The side the position is displayed from.
  final Side orientation = Side.sente,

  /// Whether the game is against the engine: see [isValidStartPosition].
  final bool againstEngine = false,
  super.key,
}) extends StatefulWidget {
  @override
  State<StartPositionSetting> createState() => _StartPositionSettingState();
}

class _StartPositionSettingState() extends State<StartPositionSetting> {
  late final _controller = TextEditingController(text: widget.sfen);

  Rule get _rule => widget.variant.rule;

  bool get _isCustom => widget.sfen != null && handicapName(widget.sfen!, rule: _rule) == null;

  @override
  void didUpdateWidget(StartPositionSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variant != widget.variant) _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    await pasteSfenFromClipboard(context, _controller, rule: _rule);
    if (mounted) widget.onChanged(_controller.text.trim());
  }

  Future<void> _chooseHandicap() => showChoicePicker<String?>(
    context,
    title: Text(context.l10n.initialPosition),
    choices: [
      null,
      '',
      for (final handicap in Handicap.values)
        if (handicap.rule == _rule) handicap.sfen,
    ],
    selectedItem: _isCustom ? '' : widget.sfen,
    labelBuilder: (sfen) => Text(_label(context, sfen)),
    onSelectedItemChanged: (sfen) => widget.onChanged(sfen == '' ? _controller.text.trim() : sfen),
  );

  String _label(BuildContext context, String? sfen) => switch (sfen) {
    null => context.l10n.mobileEvenGame,
    _ => handicapName(sfen, rule: _rule) ?? context.l10n.fromPosition,
  };

  @override
  Widget build(BuildContext context) {
    final sfen = widget.sfen;
    final isInvalid =
        sfen != null &&
        sfen.isNotEmpty &&
        !isValidStartPosition(sfen, variant: widget.variant, againstEngine: widget.againstEngine);
    return Column(
      mainAxisSize: .min,
      children: [
        SettingsListTile(
          settingsLabel: Text(context.l10n.initialPosition),
          settingsValue: _label(context, sfen),
          onTap: _chooseHandicap,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.fastOutSlowIn,
          alignment: .topCenter,
          child: _isCustom
              ? SmallBoardPreview(
                  rule: _rule,
                  orientation: widget.orientation,
                  sfen: sfen!.isEmpty || isInvalid ? emptySfen(_rule) : sfen,
                  description: TextField(
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: context.l10n.mobilePasteSfenHere,
                      hintMaxLines: 3,
                      errorText: isInvalid ? context.l10n.invalidSfen : null,
                      suffixIcon: const Icon(Icons.paste),
                    ),
                    controller: _controller,
                    readOnly: true,
                    onTap: _paste,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
