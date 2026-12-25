import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_controller.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/over_the_board_game.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_repository.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/game/game_result_dialog_layout.dart';
import 'package:lichess_mobile/src/view/game/status_l10n.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

class const GameResultDialog({
  required final GameFullId id,

  /// Callback to load a new opponent.
  required final void Function(PlayableGame game) onNewOpponentCallback,

  /// Callback to navigate back to the tournament of the game, once the dialog is closed.
  required final void Function(TournamentId tournamentId) onBackToTournamentCallback,

  /// Callback to open the analysis of the game, once the dialog is closed.
  ///
  /// It pushes with the game screen's context: the dialog is on the root navigator, the game screen
  /// may be in a tab navigator.
  required final void Function(AnalysisOptions options) onAnalysisCallback,

  /// Callback to share the game, once the dialog is closed.
  required final void Function(PlayableGame game) onShareCallback,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<GameResultDialog> createState() => _GameResultDialogState();
}

class _GameResultDialogState() extends ConsumerState<GameResultDialog> {
  late Timer _buttonActivationTimer;
  bool _activateButtons = false;

  @override
  void initState() {
    _buttonActivationTimer = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _activateButtons = true;
        });
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _buttonActivationTimer.cancel();
    super.dispose();
  }

  /// The rematch button action, or null to disable it. A socket offer if the
  /// opponent is online, otherwise a challenge for offline clockless games.
  VoidCallback? _rematchAction(BuildContext context, GameState value) {
    if (!_activateButtons) return null;
    final ctrlProvider = gameControllerProvider(widget.id);
    if (value.game.opponent?.onGame == true) {
      return () {
        ref.read(ctrlProvider.notifier).proposeOrAcceptRematch();
      };
    }
    if (value.game.clock == null &&
        value.game.me?.user != null &&
        value.game.opponent?.user != null) {
      return () async {
        try {
          await ref.read(ctrlProvider.notifier).challengeRematch();
        } catch (_) {
          if (context.mounted) {
            showSnackBar(context, 'Could not send the rematch challenge', type: SnackBarType.error);
          }
        }
      };
    }
    return null;
  }

  void _backToTournament(TournamentId tournamentId) {
    Navigator.of(context).popUntil((route) => route is! PopupRoute);
    widget.onBackToTournamentCallback(tournamentId);
  }

  Future<void> _cancelRematchOffer(GameState value) async {
    final notifier = ref.read(gameControllerProvider(widget.id).notifier);
    if (value.game.me?.offeringRematch == true) {
      notifier.declineRematch();
      return;
    }
    try {
      await notifier.cancelRematchChallenge();
    } catch (_) {
      if (mounted) {
        showSnackBar(context, 'Could not cancel the rematch challenge', type: SnackBarType.error);
      }
    }
  }

  void _shareGame(GameState value) {
    Navigator.of(context).pop();
    widget.onShareCallback(value.game);
  }

  @override
  Widget build(BuildContext context) {
    final ctrlProvider = gameControllerProvider(widget.id);

    switch (ref.watch(ctrlProvider)) {
      case AsyncError():
        return const Center(child: Text('Could not load game'));
      case AsyncData(:final value):
        final game = value.game;
        final tournament = value.tournament?.isOngoing == true ? value.tournament : null;
        final opponentOffersRematch = game.opponent?.offeringRematch == true;
        final rematchOfferSent =
            game.me?.offeringRematch == true || value.correspondenceRematchId != null;

        return GameResultDialogLayout(
          result: GameResultData.ofGame(context, game, pointOfView: game.youAre),
          rating: switch (game.me) {
            Player(:final rating?, :final ratingDiff?, :final provisional) => (
              value: '${rating + ratingDiff}${provisional == true ? '?' : ''}',
              diff: ratingDiff,
            ),
            _ => null,
          },
          onShare: () => _shareGame(value),
          message: opponentOffersRematch
              ? context.l10n.yourOpponentWantsToPlayANewGameWithYou
              : rematchOfferSent
              ? context.l10n.rematchOfferSent
              : null,
          actions: [
            if (opponentOffersRematch) ...[
              GameResultAction(
                label: context.l10n.accept,
                onPressed: () => ref.read(ctrlProvider.notifier).proposeOrAcceptRematch(),
              ),
              GameResultAction(
                label: context.l10n.decline,
                onPressed: () => ref.read(ctrlProvider.notifier).declineRematch(),
              ),
            ] else if (rematchOfferSent)
              GameResultAction(
                label: context.l10n.mobileCancelRematchOffer,
                primary: false,
                onPressed: () => _cancelRematchOffer(value),
              ),
            if (tournament != null)
              GameResultAction(
                label: context.l10n.backToTournament,
                onPressed: () => _backToTournament(tournament.id),
              ),
            // There is nothing to pause where the players choose when to play.
            if (tournament != null && tournament.format == .arena)
              GameResultAction(
                label: context.l10n.pause,
                onPressed: () {
                  // The tournament screen shows whether it worked.
                  ref.read(tournamentRepositoryProvider).withdraw(tournament.id).ignore();
                  _backToTournament(tournament.id);
                },
              ),
            if (value.canOfferRematch && !opponentOffersRematch && !rematchOfferSent)
              GameResultAction(
                label: context.l10n.rematch,
                onPressed: _rematchAction(context, value),
              ),
            if (value.canGetNewOpponent)
              GameResultAction(
                label: context.l10n.newOpponent,
                onPressed: _activateButtons
                    ? () {
                        Navigator.of(context).popUntil((route) => route is! PopupRoute);
                        widget.onNewOpponentCallback(game);
                      }
                    : null,
              ),
            if (game.userAnalysable)
              GameResultAction(
                label: context.l10n.analysis,
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route is! PopupRoute);
                  widget.onAnalysisCallback(value.analysisOptions);
                },
              ),
          ],
        );
      case _:
        return const Center(child: CircularProgressIndicator.adaptive());
    }
  }
}

class const OverTheBoardGameResultDialog({
  super.key,
  required final OverTheBoardGame game,
  required final VoidCallback onRematch,

  /// Callback to open the analysis of the game, once the dialog is closed.
  ///
  /// It pushes with the game screen's context: the dialog is on the root navigator, the game screen
  /// may be in a tab navigator.
  required final VoidCallback onAnalysis,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GameResultDialogLayout(
      result: GameResultData.ofGame(context, game),
      actions: [
        GameResultAction(
          label: context.l10n.rematch,
          onPressed: () {
            Navigator.pop(context);
            onRematch();
          },
        ),
        GameResultAction(
          label: context.l10n.analysis,
          onPressed: () {
            Navigator.pop(context);
            onAnalysis();
          },
        ),
      ],
    );
  }
}

/// The score of [game] and how it ended, at the end of its moves.
class const GameResult({required final BaseGame game, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isHandicap = isHandicapSfen(game.initialSfen, rule: game.meta.variant.rule);
    final showWinner = game.winner != null
        ? ' • ${context.l10n.xIsVictorious(context.l10n.sideName(game.winner!, isHandicap: isHandicap))}'
        : '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (game.status.value >= GameStatus.mate.value)
          Text(
            game.winner == null
                ? '½-½'
                : game.winner == Side.sente
                ? '1-0'
                : '0-1',
            style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 6.0),
        Text(
          '${gameStatusL10n(context, status: game.status, lastPosition: game.lastPosition, winner: game.winner, isHandicap: isHandicap)}$showWinner',
          style: const TextStyle(fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
