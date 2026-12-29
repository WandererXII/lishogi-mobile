import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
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
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Opens a game screen for the given [LightExportedGame].
///
/// Will open [GameScreen] if the game Id is a [GameFullId], otherwise [AnalysisScreen].
void openGameScreen(
  BuildContext context, {
  required LightExportedGame game,
  required Side orientation,
  String? loadingSfen,
  MoveOrDrop? loadingLastMove,
  DateTime? lastMoveAt,
}) {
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
}

/// Makes the actions of a [showShareActionSheet] for a game of the server.
///
/// The game URL can always be shared; the GIF and KIF exports are only available once the game is
/// [finished].
List<BottomSheetAction> makeGameShareActions(
  BuildContext context,
  WidgetRef ref, {
  required GameId gameId,
  required Side orientation,
  required bool finished,
  required Variant variant,
}) {
  return [
    BottomSheetAction(
      leading: const Icon(Icons.link),
      makeLabel: (context) => Text(context.l10n.mobileShareGameURL),
      onPressed: () {
        launchShareDialog(
          context,
          ShareParams(uri: lichessGameUri(gameId, orientation: orientation)),
        );
      },
    ),
    if (finished) ...[
      BottomSheetAction(
        leading: const Icon(Icons.gif_box_outlined),
        makeLabel: (context) => Text(context.l10n.mobileGameAsGIF),
        onPressed: () => shareGameGif(context, ref, gameId: gameId, orientation: orientation),
      ),
      BottomSheetAction(
        leading: const Icon(Icons.description_outlined),
        makeLabel: (context) => Text('KIF: ${context.l10n.mobileDownloadAnnotated}'),
        onPressed: () => shareGameKif(context, ref, gameId: gameId, annotated: true),
      ),
      BottomSheetAction(
        leading: const Icon(Icons.description_outlined),
        makeLabel: (context) => Text('KIF: ${context.l10n.mobileDownloadRaw}'),
        onPressed: () => shareGameKif(context, ref, gameId: gameId),
      ),
      if (variant == .standard)
        BottomSheetAction(
          leading: const Icon(Icons.description_outlined),
          makeLabel: (context) => const Text('CSA'),
          onPressed: () => shareGameCsa(context, ref, gameId: gameId),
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
  required Variant variant,
}) => showShareActionSheet(
  context: context,
  actions: makeGameShareActions(
    context,
    ref,
    gameId: gameId,
    orientation: orientation,
    finished: finished,
    variant: variant,
  ),
);
