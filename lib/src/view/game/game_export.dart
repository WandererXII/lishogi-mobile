import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/service/game_share_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Fetches the GIF of the game and launches the share dialog.
Future<void> shareGameGif(
  BuildContext context,
  WidgetRef ref, {
  required GameId gameId,
  required Side orientation,
}) async {
  try {
    final (gif, game) = await ref.read(gameShareServiceProvider).gameGif(gameId, orientation);
    if (context.mounted) {
      launchShareDialog(
        context,
        ShareParams(
          fileNameOverrides: ['$gameId.gif'],
          files: [gif],
          subject: game.shareTitle(context.l10n),
        ),
      );
    }
  } catch (e) {
    debugPrint(e.toString());
    if (context.mounted) {
      showSnackBar(context, 'Failed to get GIF', type: SnackBarType.error);
    }
  }
}

/// Fetches the CSA of the game and launches the share dialog.
Future<void> shareGameCsa(BuildContext context, WidgetRef ref, {required GameId gameId}) async {
  try {
    final csa = await ref.read(gameShareServiceProvider).csa(gameId);
    if (context.mounted) {
      launchShareDialog(context, ShareParams(text: csa));
    }
  } catch (e) {
    if (context.mounted) {
      showSnackBar(context, 'Failed to get CSA', type: SnackBarType.error);
    }
  }
}

/// Fetches the KIF of the game and launches the share dialog.
Future<void> shareGameKif(
  BuildContext context,
  WidgetRef ref, {
  required GameId gameId,
  bool annotated = false,
}) async {
  try {
    final kif = await ref.read(gameShareServiceProvider).kif(gameId, annotated: annotated);
    if (context.mounted) {
      launchShareDialog(context, ShareParams(text: kif));
    }
  } catch (e) {
    if (context.mounted) {
      showSnackBar(context, 'Failed to get KIF', type: SnackBarType.error);
    }
  }
}
