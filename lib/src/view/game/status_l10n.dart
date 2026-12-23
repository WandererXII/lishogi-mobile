import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/widgets.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';

/// How the game ended, or that it is still played.
///
/// The players are called shitate and uwate if the game has a handicap ([isHandicap]).
String gameStatusL10n(
  BuildContext context, {
  required GameStatus status,
  required Position lastPosition,
  Side? winner,
  bool isHandicap = false,
}) {
  final l10n = context.l10n;
  // Without a winner, the player who had to move did not.
  final loser = l10n.sideName(winner?.opposite ?? lastPosition.turn, isHandicap: isHandicap);

  return switch (status) {
    .created || .started || .paused => l10n.playingRightNow,
    .aborted => l10n.gameAborted,
    .mate => l10n.checkmate,
    .resign => l10n.xResigned(loser),
    .stalemate => l10n.stalemate,
    .timeout => l10n.xLeftTheGame(loser),
    .draw => l10n.draw,
    .outoftime => l10n.timeOut,
    .cheat => l10n.cheatDetected,
    .noStart => l10n.xDidntMove(loser),
    .tryRule => l10n.tryRule,
    .perpetualCheck => l10n.perpetualCheck,
    .impasse27 => l10n.impasse,
    .royalsLost => l10n.royalsLost,
    .bareKing => l10n.bareKing,
    .repetition => l10n.repetition,
    .check => l10n.check,
    .illegalMove => l10n.illegalMove,
    .unknown || .unknownFinish => l10n.finished,
  };
}
