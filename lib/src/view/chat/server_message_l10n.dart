import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/chat/chat_message.dart';
import 'package:lichess_mobile/src/utils/shogi_l10n.dart';

/// Translates what the server writes in the chat of a game.
///
/// A key that the app does not know is made readable: `gameResumed` gives "Game resumed".
String serverMessageL10n(AppLocalizations l10n, ServerMessage message) {
  final side = switch (message.side) {
    final side? => l10n.sideName(side, isHandicap: message.isHandicap),
    null => '',
  };
  final seconds = int.tryParse(message.extra ?? '');

  return switch (message.key) {
    'takebackPropositionSent' => l10n.takebackPropositionSent,
    'takebackPropositionCanceled' => l10n.takebackPropositionCanceled,
    'takebackPropositionDeclined' => l10n.takebackPropositionDeclined,
    'takebackPropositionAccepted' => l10n.takebackPropositionAccepted,
    'rematchOfferSent' => l10n.rematchOfferSent,
    'rematchOfferCanceled' => l10n.rematchOfferCanceled,
    'rematchOfferDeclined' => l10n.rematchOfferDeclined,
    'rematchOfferAccepted' => l10n.rematchOfferAccepted,
    'gameAborted' => l10n.gameAborted,
    'xGetsNbMoreSeconds' when seconds != null => l10n.xGetsNbMoreSeconds(seconds, side),
    'xGetsNbMoreSeconds' || 'xGetsMoreTime' => l10n.xGetsMoreTime(side),
    'xPlayedIllegalMove' => l10n.xPlayedIllegalMove(side),
    'lishogiHasBeenUpdated' => l10n.lishogiHasBeenUpdated,
    final key => _humanize(key),
  };
}

String _humanize(String key) {
  final words = key.replaceAllMapped(
    RegExp('[A-Z]'),
    (match) => ' ${match.group(0)!.toLowerCase()}',
  );
  return words.isEmpty ? words : '${words[0].toUpperCase()}${words.substring(1)}';
}
