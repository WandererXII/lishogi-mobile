import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/game_export.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Opens a game screen for the given [LightExportedGame].
///
/// Will open [GameScreen] if the game Id is a [GameFullId], otherwise [AnalysisScreen].
///
/// If the game is not read supported, a snackbar is shown.
void openGameScreen(
  BuildContext context, {
  required LightExportedGame game,
  required Side orientation,
  String? loadingSfen,
  MoveOrDrop? loadingLastMove,
  DateTime? lastMoveAt,
}) {
  if (game.variant.isReadSupported) {
    Navigator.of(context).pushHidingTabBar(
      game.fullId != null
          ? GameScreen.buildRoute(
              source: ExistingGameSource(game.fullId!),
              loadingPosition: (
                variant: game.variant,
                sfen: loadingSfen,
                lastMove: loadingLastMove,
                orientation: orientation,
              ),
              lastMoveAt: lastMoveAt,
            )
          : AnalysisScreen.buildRoute(
              AnalysisOptions.archivedGame(
                orientation: orientation,
                gameId: game.id,
                initialMoveCursor: 0,
              ),
            ),
    );
  } else {
    showSnackBar(context, 'This variant is not supported yet.', type: SnackBarType.info);
  }
}

/// Makes the game sharing actions of a "Share & export" submenu.
///
/// The game URL can always be shared; the GIF and KIF exports are only available once the game is
/// [finished].
List<ContextMenuAction> makeFinishedGameShareMenuActions(
  BuildContext context,
  WidgetRef ref, {
  required GameId gameId,
  required Side orientation,
  required bool finished,
}) {
  return [
    ContextMenuAction(
      label: context.l10n.mobileShareGameURL,
      onPressed: () {
        launchShareDialog(
          context,
          ShareParams(uri: lichessGameUri(gameId, orientation: orientation)),
        );
      },
    ),
    if (finished) ...[
      ContextMenuAction(
        label: context.l10n.mobileGameAsGIF,
        onPressed: () => shareGameGif(context, ref, gameId: gameId, orientation: orientation),
      ),
      ContextMenuAction(
        label: 'KIF: ${context.l10n.mobileDownloadAnnotated}',
        onPressed: () => shareGameKif(context, ref, gameId: gameId, annotated: true),
      ),
      ContextMenuAction(
        label: 'KIF: ${context.l10n.mobileDownloadRaw}',
        onPressed: () => shareGameKif(context, ref, gameId: gameId),
      ),
    ],
  ];
}

/// Shows the ways to share a game: its URL, and its KIF or GIF if it is [finished].
Future<void> showGameShareSheet(
  BuildContext context,
  WidgetRef ref, {
  required GameId gameId,
  required Side orientation,
  required bool finished,
}) => showAdaptiveActionSheet(
  context: context,
  title: Text(context.l10n.mobileShare, style: TextTheme.of(context).titleMedium),
  actions: [
    for (final action in makeFinishedGameShareMenuActions(
      context,
      ref,
      gameId: gameId,
      orientation: orientation,
      finished: finished,
    ))
      BottomSheetAction(makeLabel: (_) => Text(action.label), onPressed: action.onPressed!),
  ],
);
