import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/lobby/correspondence_seeks.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_offer.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/auth/sign_in_error.dart';
import 'package:lichess_mobile/src/view/lobby/lobby_offer_tile.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

/// The room left for the floating button below the last offer.
const _kFloatingButtonSpace = 88.0;

/// The real time games on offer, live.
class const LobbyTab({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobby = ref.watch(lobbyControllerProvider);
    final pending = lobby.pending?.clock != null ? lobby.pending : null;
    final myHook = pending == null ? lobby.myHook : null;
    final cancel = ref.read(lobbyControllerProvider.notifier).cancel;

    final myOffer = pending != null
        ? MyOfferTile(
            icon: pending.perf.icon,
            time: pending.clock!.display,
            rated: pending.rated,
            setup: switch (pending.variant) {
              null || .standard => null,
              final variant => variant.label(context.l10n),
            },
            onCancel: cancel,
          )
        : myHook != null
        ? MyOfferTile(
            icon: myHook.perf.icon,
            time: myHook.timeLabel(context.l10n),
            rated: myHook.rated,
            setup: myHook.setupLabel(context.l10n),
            onCancel: cancel,
          )
        : null;

    final hooks = lobby.hooks;
    if (hooks == null && myOffer == null) return const CenterLoadingIndicator();

    return _OfferList(
      offers: hooks?.removeWhere((hook) => hook.isMyHook) ?? const IListConst([]),
      myOffers: [?myOffer],
      empty: const _EmptyList(
        icon: Icons.groups_outlined,
        title: 'Nobody is waiting for a game',
        message: 'Create one: it stays here until somebody joins.',
      ),
    );
  }
}

/// The correspondence games on offer.
class const CorrespondenceTab({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seeksAsync = ref.watch(correspondenceSeeksProvider);
    final pending = ref.watch(lobbyControllerProvider.select((lobby) => lobby.pending));
    final me = ref.watch(authControllerProvider)?.user.id;

    if (seeksAsync.isLoading && !seeksAsync.hasValue) return const CenterLoadingIndicator();

    final seeks = seeksAsync.value ?? const IListConst<LobbyOffer>([]);
    bool isMine(LobbyOffer seek) => me != null && seek.user?.id == me;

    return HapticRefreshIndicator(
      onRefresh: ref.read(correspondenceSeeksProvider.notifier).reload,
      child: _OfferList(
        offers: seeks.removeWhere(isMine),
        myOffers: [
          if (pending != null && pending.days != null)
            MyOfferTile(
              icon: pending.perf.icon,
              time: context.l10n.nbDays(pending.days!),
              rated: pending.rated,
              onCancel: null,
            ),
          for (final seek in seeks.where(isMine))
            MyOfferTile(
              icon: seek.perf.icon,
              time: seek.timeLabel(context.l10n),
              rated: seek.rated,
              setup: seek.setupLabel(context.l10n),
              onCancel: () => ref.read(lobbyControllerProvider.notifier).cancelSeek(seek),
            ),
        ],
        empty: seeksAsync.hasError
            ? const _EmptyList(
                icon: Icons.error_outline,
                title: 'Could not load the games',
                message: 'Pull down to try again.',
              )
            : _EmptyList(
                icon: Icons.mail_outline,
                title: 'No correspondence game on offer',
                message: me != null
                    ? 'Create one: it stays here until somebody joins, even when you leave.'
                    : 'Sign in to play games with days per move.',
                action: me != null ? null : const HomeSignInButton(),
              ),
      ),
    );
  }
}

/// A list of games to join, sorted as on the website: the user's own offers, then those that they
/// can join before the others, by rating, with the variants after standard shogi.
class const _OfferList({
  required final IList<LobbyOffer> offers,
  required final List<Widget> myOffers,

  /// Shown when there is nothing to join.
  required final Widget empty,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authControllerProvider)?.user.id;
    final account = ref.watch(accountProvider).value;

    final sorted = offers.sort((a, b) {
      final canJoinA = a.actionFor(me, account) == .join;
      final canJoinB = b.actionFor(me, account) == .join;
      if (canJoinA != canJoinB) return canJoinA ? -1 : 1;
      return (b.rating ?? 0).compareTo(a.rating ?? 0);
    });
    final standard = sorted.where((offer) => offer.variant == Variant.standard);
    final variants = sorted.where((offer) => offer.variant != Variant.standard);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverList.list(
            children: [
              for (final offer in myOffers)
                Padding(padding: Styles.bodySectionPadding.copyWith(bottom: 0.0), child: offer),
              if (standard.isNotEmpty)
                ListSection(
                  hasLeading: true,
                  children: [
                    for (final offer in standard)
                      LobbyOfferTile(key: ValueKey(offer.id), offer: offer),
                  ],
                ),
              if (variants.isNotEmpty)
                ListSection(
                  header: Text(context.l10n.variants),
                  hasLeading: true,
                  children: [
                    for (final offer in variants)
                      LobbyOfferTile(key: ValueKey(offer.id), offer: offer),
                  ],
                ),
            ],
          ),
        ),
        // The user's own offer says enough on its own.
        if (offers.isEmpty && myOffers.isEmpty)
          SliverFillRemaining(hasScrollBody: false, child: empty),
        const SliverSafeArea(
          top: false,
          sliver: SliverToBoxAdapter(child: SizedBox(height: _kFloatingButtonSpace)),
        ),
      ],
    );
  }
}

class const _EmptyList({
  required final IconData icon,
  required final String title,
  required final String message,
  final Widget? action,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = textShade(context, Styles.subtitleOpacity);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Icon(icon, size: 56.0, color: color),
          const SizedBox(height: 16.0),
          Text(title, textAlign: .center, style: TextTheme.of(context).titleMedium),
          const SizedBox(height: 4.0),
          Text(
            message,
            textAlign: .center,
            style: TextTheme.of(context).bodyMedium?.copyWith(color: color),
          ),
          if (action case final action?) ...[const SizedBox(height: 16.0), action],
        ],
      ),
    );
  }
}

class const HomeSignInButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signInState = ref.watch(signInMutation);

    ref.listen(signInMutation, (_, next) => showSignInErrorSnackBar(context, next));

    return FilledButton(
      onPressed: switch (signInState) {
        MutationPending() => null,
        _ => () => startSignIn(ref),
      },
      child: Text(context.l10n.signIn),
    );
  }
}
