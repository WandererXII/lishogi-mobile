import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/lobby/correspondence_seeks.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_offer.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

extension LobbyOfferL10n on LobbyOffer {
  /// The clock, or the days per turn.
  String timeLabel(AppLocalizations l10n) =>
      clock ?? (days != null ? l10n.nbDays(days!) : l10n.unlimited);

  /// The variant and the handicap, null for an ordinary game of standard shogi.
  String? setupLabel(AppLocalizations l10n) {
    final parts = [
      if (variant != Variant.standard) variant.label(l10n),
      if (handicapSfen case final sfen?) handicapName(sfen, rule: variant.rule) ?? l10n.handicap,
    ];
    return parts.isEmpty ? null : parts.join(' • ');
  }
}

/// A game offered by another player: a tap opens a sheet to join it.
class const LobbyOfferTile({required final LobbyOffer offer, super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authControllerProvider)?.user.id;
    final account = ref.watch(accountProvider).value;
    final canJoin = offer.actionFor(me, account) == .join;

    return Opacity(
      opacity: canJoin ? 1.0 : 0.5,
      child: ListTile(
        leading: Icon(offer.perf.icon),
        title: UserFullNameWidget(
          user: offer.user,
          rating: offer.rating,
          provisional: offer.provisional,
        ),
        subtitle: Text(
          [
            if (offer.rated) context.l10n.rated else context.l10n.casual,
            ?offer.setupLabel(context.l10n),
          ].join(' • '),
        ),
        trailing: Text(
          offer.timeLabel(context.l10n),
          style: TextTheme.of(context).titleMedium?.copyWith(fontWeight: .bold),
        ),
        onTap: canJoin
            ? () => showAdaptiveBottomSheet<void>(
                context: context,
                useRootNavigator: true,
                isScrollControlled: true,
                builder: (_) => JoinOfferSheet(offer: offer),
              )
            : () => showSnackBar(
                context,
                offer.user != null && offer.user!.id == me
                    ? 'You offered this game from another device'
                    : me == null
                    ? context.l10n.registeredJoinTheGame
                    : context.l10n.outsideYourRating,
              ),
      ),
    );
  }
}

/// A game that the user offers, which stands out from the others, with a button to cancel it.
class const MyOfferTile({
  required final IconData icon,
  required final String time,
  required final bool rated,
  final String? setup,

  /// Null when the offer cannot be cancelled yet.
  required final VoidCallback? onCancel,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final foreground = colorScheme.onPrimaryContainer;

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.primaryContainer,
      child: ListTile(
        iconColor: foreground,
        textColor: foreground,
        contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 8.0),
        leading: Icon(icon),
        title: Text(context.l10n.waitingForOpponent, style: const TextStyle(fontWeight: .w600)),
        subtitle: Text(
          [time, if (rated) context.l10n.rated else context.l10n.casual, ?setup].join(' • '),
        ),
        trailing: TextButton(
          style: TextButton.styleFrom(foregroundColor: foreground),
          onPressed: onCancel,
          child: Text(context.l10n.cancel),
        ),
      ),
    );
  }
}

/// The details of a game offered by another player, with a button to join it.
///
/// It stays open until the game starts, which closes it, or tells that the offer is gone.
class const JoinOfferSheet({required final LobbyOffer offer, super.key})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<JoinOfferSheet> createState() => _JoinOfferSheetState();
}

class _JoinOfferSheetState() extends ConsumerState<JoinOfferSheet> {
  /// How long to wait for the game to start before the user can try again.
  static const _joinTimeout = Duration(seconds: 5);

  Timer? _joinTimer;

  @override
  void dispose() {
    _joinTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final offers = offer.isRealTime
        ? ref.watch(lobbyControllerProvider.select((lobby) => lobby.hooks))
        : ref.watch(correspondenceSeeksProvider).value;
    final isAvailable = offers?.any((other) => other.id == offer.id) ?? true;
    final isHandicap = offer.handicapSfen != null;
    final mySide = offer.side?.opposite;

    return BottomSheetScrollableContainer(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
      children: [
        Center(
          child: UserFullNameWidget(
            user: offer.user,
            rating: offer.rating,
            provisional: offer.provisional,
            style: TextTheme.of(context).titleLarge,
          ),
        ),
        const SizedBox(height: 16.0),
        Row(
          mainAxisAlignment: .center,
          spacing: 8.0,
          children: [
            Icon(offer.perf.icon, size: 28.0),
            Text(
              offer.timeLabel(context.l10n),
              style: TextTheme.of(context).headlineMedium?.copyWith(fontWeight: .bold),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        Text(
          [
            if (offer.rated) context.l10n.rated else context.l10n.casual,
            ?offer.setupLabel(context.l10n),
          ].join(' • '),
          textAlign: .center,
          style: TextTheme.of(context).bodyLarge,
        ),
        const SizedBox(height: 4.0),
        Text(
          mySide != null
              ? context.l10n.youPlayAsX(context.l10n.sideName(mySide, isHandicap: isHandicap))
              : context.l10n.randomColor,
          textAlign: .center,
          style: TextTheme.of(context).bodyLarge,
        ),
        const SizedBox(height: 24.0),
        FilledButton(
          onPressed: isAvailable && _joinTimer == null
              ? () {
                  ref.read(lobbyControllerProvider.notifier).join(offer);
                  setState(() {
                    _joinTimer = Timer(_joinTimeout, () => setState(() => _joinTimer = null));
                  });
                }
              : null,
          child: Text(isAvailable ? context.l10n.joinTheGame : 'Offer no longer available'),
        ),
      ],
    );
  }
}
