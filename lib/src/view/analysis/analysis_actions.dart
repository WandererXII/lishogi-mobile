import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/offline_computer/offline_computer_game_screen.dart';
import 'package:lichess_mobile/src/view/over_the_board/over_the_board_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:material_ui/material_ui.dart';

void openBoardEditor(BuildContext context, Variant variant, String sfen, Side orientation) {
  Navigator.of(context).push(
    BoardEditorScreen.buildRoute((
      initialVariant: variant,
      initialSfen: sfen,
      initialOrientation: orientation,
    )),
  );
}

Future<void> showContinueFromHereMenu(BuildContext context, Variant variant, String sfen) {
  return showAdaptiveActionSheet(
    context: context,
    actions: [
      if (variant.hasEngine)
        BottomSheetAction(
          leading: const Icon(Icons.memory),
          makeLabel: (context) => Text(context.l10n.playWithTheMachine),
          onPressed: () =>
              Navigator.of(context)
                  .push(OfflineComputerGameScreen.buildRoute(variant: variant, initialSfen: sfen)),
        ),
      BottomSheetAction(
        leading: const Icon(Icons.table_restaurant_outlined),
        makeLabel: (context) => Text(context.l10n.mobileOverTheBoard),
        onPressed: () =>
            Navigator.of(context)
                .push(OverTheBoardScreen.buildRoute(variant: variant, initialSfen: sfen)),
      ),
    ],
  );
}
