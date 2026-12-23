import 'package:dartshogi/dartshogi.dart' hide Position;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/board_editor/board_editor_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/filter.dart';
import 'package:material_ui/material_ui.dart';

/// The side to play and the usual starting positions.
class const BoardEditorFilters({required final BoardEditorControllerParams? params, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorController = boardEditorControllerProvider(params);
    final editorState = ref.watch(editorController);
    final rule = editorState.variant.rule;
    final currentPosition = sfenWithoutMoveNumber(editorState.sfen);

    return BottomSheetScrollableContainer(
      // With the groups' own padding, 16 around the content and between the groups.
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      children: [
        Padding(
          padding: _kGroupPadding,
          child: Filter<Side>(
            filterType: FilterType.singleChoice,
            choices: Side.values,
            choiceLabel: (side) => Text(context.l10n.xPlays(context.l10n.sideName(side))),
            choiceSelected: (side) => editorState.sideToPlay == side,
            onSelected: (side, selected) {
              if (selected) ref.read(editorController.notifier).setSideToPlay(side);
            },
          ),
        ),
        Padding(
          padding: _kGroupPadding,
          child: Filter<String>(
            filterName: context.l10n.initialPosition,
            filterType: FilterType.singleChoice,
            choices: [
              initialSfen(rule),
              for (final handicap in Handicap.values)
                if (handicap.rule == rule) handicap.sfen,
            ],
            choiceLabel: (sfen) =>
                Text(handicapName(sfen, rule: rule) ?? context.l10n.mobileEvenGame),
            choiceSelected: (sfen) => sfenWithoutMoveNumber(sfen) == currentPosition,
            onSelected: (sfen, _) => ref.read(editorController.notifier).loadSfen(sfen),
          ),
        ),
      ],
    );
  }
}

/// The padding of each group of chips.
const _kGroupPadding = EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0);
