import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/game/status_l10n.dart';
import 'package:lichess_mobile/src/widgets/glass_modal.dart';
import 'package:material_ui/material_ui.dart';

enum GameOutcome() {
  win,
  loss,
  draw,

  /// One of the players won, and the user is not one of them: a game played over the board.
  decided,
  aborted;

  IconData get icon => switch (this) {
    .win || .decided => Icons.emoji_events,
    .loss => Icons.flag,
    .draw => Icons.handshake,
    .aborted => Icons.block,
  };

  Color color(BuildContext context) => switch (this) {
    .win => context.lichessColors.green,
    .loss => context.lichessColors.red,
    .decided => ColorScheme.of(context).primary,
    .draw || .aborted => ColorScheme.of(context).onSurfaceVariant,
  };
}

class const GameResultData({
  required final GameOutcome outcome,
  required final String headline,

  /// How the game ended, unless [headline] says it.
  final String? reason,

  /// A few facts about the game: the number of moves, its time control...
  final List<String> facts = const [],
}) {
  /// The result of [game] for the player of [pointOfView], or for both players if it is null.
  factory ofGame(
    BuildContext context,
    BaseGame game, {
    Side? pointOfView,
    List<String> facts = const [],
  }) {
    final l10n = context.l10n;
    final isHandicap = isHandicapSfen(game.initialSfen, rule: game.meta.variant.rule);
    final winner = game.winner;
    final outcome = !game.finished
        ? GameOutcome.aborted
        : winner == null
        ? GameOutcome.draw
        : pointOfView == null
        ? GameOutcome.decided
        : winner == pointOfView
        ? GameOutcome.win
        : GameOutcome.loss;
    final reason = gameStatusL10n(
      context,
      status: game.status,
      lastPosition: game.lastPosition,
      winner: winner,
      isHandicap: isHandicap,
    );
    final headline = switch (outcome) {
      .win => l10n.victory,
      .loss => l10n.defeat,
      .draw => l10n.draw,
      .decided => l10n.xIsVictorious(l10n.sideName(winner!, isHandicap: isHandicap)),
      .aborted => reason,
    };
    return GameResultData(
      outcome: outcome,
      headline: headline,
      reason: reason == headline ? null : reason,
      facts: [
        if (game.playedPlies > 0) l10n.nbMoves(game.playedPlies),
        if (game.isRealTime) game.clockConfig.display,
        ...facts,
      ],
    );
  }
}

/// A button of the [GameResultDialogLayout], which closes the dialog itself if it has to.
class const GameResultAction({
  required final String label,

  /// Null to show the button disabled.
  required final VoidCallback? onPressed,

  /// Whether the button can be the main one of the dialog: the first action that can is.
  final bool primary = true,
});

/// The dialog that tells how a game ended, whoever it was played against.
///
/// It scrolls when it doesn't fit, and is in two columns on a screen that is wide but not tall.
class const GameResultDialogLayout({
  required final GameResultData result,

  /// The rating of the user after the game and how much it changed, in a rated game.
  final ({String value, int diff})? rating,

  /// Said above the [actions], which it explains.
  final String? message,
  required final List<GameResultAction> actions,
  final VoidCallback? onShare,
  super.key,
}) extends StatelessWidget {
  static const _maxWidth = 360.0;
  static const _maxWideWidth = 600.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.height < 480.0 && size.width >= 560.0;
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    final header = _Header(result: result, rating: rating);
    final buttons = _Actions(message: message, actions: actions);
    final content = Stack(
      children: [
        SingleChildScrollView(
          child: isWide
              ? Row(
                  children: [
                    Expanded(child: header),
                    Expanded(child: buttons),
                  ],
                )
              : Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .stretch,
                  children: [header, buttons],
                ),
        ),
        if (onShare != null)
          PositionedDirectional(
            top: 4.0,
            start: 4.0,
            child: IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: context.l10n.mobileShare,
              onPressed: onShare,
            ),
          ),
        PositionedDirectional(
          top: 4.0,
          end: 4.0,
          child: IconButton(
            icon: const Icon(Icons.close),
            tooltip: context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );

    if (isIOS) {
      return GlassDialogFrame(
        opaque: true,
        child: Material(type: MaterialType.transparency, child: content),
      );
    }
    return Dialog(
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isWide ? _maxWideWidth : _maxWidth),
        child: content,
      ),
    );
  }
}

class const _Header({
  required final GameResultData result,
  required final ({String value, int diff})? rating,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = result.outcome.color(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Padding(
      // The buttons in the corners are next to the icon only.
      padding: const EdgeInsets.fromLTRB(24.0, 28.0, 24.0, 0.0),
      child: Column(
        mainAxisSize: .min,
        children: [
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: const CircleBorder(),
              color: color.withValues(alpha: 0.16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Icon(result.outcome.icon, size: 36.0, color: color),
            ),
          ),
          const SizedBox(height: 16.0),
          Text(
            result.headline,
            style: textTheme.headlineSmall?.copyWith(fontWeight: .bold),
            textAlign: .center,
          ),
          if (result.reason case final reason?) ...[
            const SizedBox(height: 4.0),
            Text(
              reason,
              style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: .center,
            ),
          ],
          if (rating case (:final value, :final diff)) ...[
            const SizedBox(height: 16.0),
            Semantics(
              label: context.l10n.rating,
              child: Text.rich(
                TextSpan(
                  text: value,
                  children: [
                    TextSpan(
                      text: '  ${diff > 0 ? '+' : ''}$diff',
                      style: TextStyle(
                        color: diff > 0
                            ? context.lichessColors.green
                            : diff < 0
                            ? context.lichessColors.red
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: .w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
          if (result.facts.isNotEmpty) ...[
            const SizedBox(height: 12.0),
            Text(
              result.facts.join(' • '),
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: .center,
            ),
          ],
        ],
      ),
    );
  }
}

class const _Actions({
  required final String? message,
  required final List<GameResultAction> actions,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final primary = actions.where((action) => action.primary).firstOrNull;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: 8.0,
        children: [
          if (message case final message?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(message, textAlign: .center),
            ),
          for (final action in actions)
            if (action == primary)
              FilledButton(
                onPressed: action.onPressed,
                child: Text(action.label, textAlign: .center),
              )
            else
              FilledButton.tonal(
                onPressed: action.onPressed,
                child: Text(action.label, textAlign: .center),
              ),
        ],
      ),
    );
  }
}
