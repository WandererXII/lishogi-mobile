import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the analysis screens open with the small board, a transient choice of each screen.
///
/// On tablets in portrait, the full size board makes the analysis tabs below it tiny (see
/// https://github.com/lichess-org/mobile/issues/3150). Short phone screens get a wider board margin
/// instead (`kShortScreenBoardSideMargin`).
bool isSmallBoardByDefault(BuildContext context) => isTabletOrLarger(context);

/// Whether the board size of the analysis screens can be switched: only in portrait, since in
/// landscape the board size doesn't depend on it.
bool canToggleBoardSize(BuildContext context) =>
    MediaQuery.orientationOf(context) == Orientation.portrait;

/// The item in the menus of the analysis screens that switches between the full size board and the
/// small board.
///
/// Show it only when [canToggleBoardSize].
BottomSheetAction makeBoardSizeAction({required bool smallBoard, required VoidCallback onToggle}) =>
    BottomSheetAction(
      leading: Icon(smallBoard ? Icons.open_in_full : Icons.close_fullscreen),
      makeLabel: (context) => Text(smallBoard ? 'Large board' : context.l10n.mobileSmallBoard),
      onPressed: onToggle,
    );
