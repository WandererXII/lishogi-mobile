import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/lobby/correspondence_seeks.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_offer.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/lobby/open_lobby.dart';
import 'package:lichess_mobile/src/view/play/play_bottom_sheet.dart';
import 'package:lichess_mobile/src/view/play/playban.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// The presets of the lobby: a tap offers a game with a usual time control, or starts one at once
/// when another player offers the same.
class const LobbyPresets({
  /// Called when the user taps the preset that they already offer.
  required final VoidCallback onShowOffer,
  super.key,
}) extends ConsumerWidget {
  static const _spacing = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider).value;
    if (account?.playban case final playban?) return PlaybanMessage(playban: playban);

    final me = ref.watch(authControllerProvider);
    final lobby = ref.watch(lobbyControllerProvider);
    final hooks = lobby.hooks ?? const IListConst<LobbyOffer>([]);
    final correspondenceSeeks = me != null
        ? ref.watch(correspondenceSeeksProvider).value ?? const IListConst<LobbyOffer>([])
        : const IListConst<LobbyOffer>([]);
    final myClock = lobby.pending?.clock?.display ?? lobby.myHook?.clock;

    bool isReady(GameSeek preset) => (preset.clock != null ? hooks : correspondenceSeeks).any(
      (offer) => offer.isReadyFor(preset, me?.user.id, account),
    );

    final presets = [
      for (final clock in ClockConfig.presets)
        GameSeek.preset(clock: clock, me: me, account: account),
      for (final days in GameSeek.presetDays) GameSeek.preset(days: days, me: me, account: account),
    ];
    final readyPresets = presets.where(isReady).toSet();

    final tiles = [
      for (final preset in presets)
        _PresetTile(
          key: ValueKey(preset.clock?.display ?? preset.days),
          label: preset.clock?.display ?? context.l10n.nbDays(preset.days!),
          isLarge: preset.clock != null,
          isReady: readyPresets.contains(preset),
          isMine: preset.clock != null && preset.clock!.display == myClock,
          // The server only takes the correspondence games of its users.
          isEnabled: preset.clock != null || me != null,
          onTap: () {
            if (preset.clock == null && me == null) {
              showSnackBar(context, 'Sign in to play by correspondence');
            } else if (preset.clock != null && preset.clock!.display == myClock) {
              onShowOffer();
            } else {
              offerGame(context, preset);
            }
          },
        ),
      _PresetTile(
        key: const ValueKey('custom'),
        label: context.l10n.custom,
        onTap: () => showAdaptiveBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          builder: (_) => PlayBottomSheet(navigator: Navigator.of(context)),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Stack(
          alignment: .center,
          children: [
            ExcludeSemantics(
              child: Image.asset(
                Theme.of(context).brightness == .dark
                    ? 'assets/images/logo-white.webp'
                    : 'assets/images/logo-black.webp',
                width: 88.0,
                opacity: const AlwaysStoppedAnimation(0.06),
              ),
            ),
            Column(
              spacing: _spacing,
              children: [
                for (final row in tiles.slices(3))
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: .stretch,
                      spacing: _spacing,
                      children: [for (final tile in row) Expanded(child: tile)],
                    ),
                  ),
              ],
            ),
          ],
        ),
        // Keeps its place, so that the content below does not move when a player comes or goes.
        Visibility(
          visible: readyPresets.isNotEmpty,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Row(
              mainAxisAlignment: .end,
              spacing: 6.0,
              children: [
                const _ReadyDot(),
                Text(
                  context.l10n.readyToPlay,
                  style: TextTheme.of(context).bodySmall
                      ?.copyWith(color: textShade(context, Styles.subtitleOpacity)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Marks a preset that starts a game at once, because another player offers the same.
class const _ReadyDot() extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 8.0,
    height: 8.0,
    decoration: BoxDecoration(color: context.lichessColors.green, shape: .circle),
  );
}

class const _PresetTile({
  required final String label,
  required final VoidCallback onTap,

  /// Whether the label is short, like a clock, and can be larger.
  final bool isLarge = false,
  final bool isReady = false,

  /// Whether the user is offering this game.
  final bool isMine = false,

  /// Whether the preset can be used. If not, it is still tappable, to explain why.
  final bool isEnabled = true,
  super.key,
}) extends StatelessWidget {
  static const _borderRadius = BorderRadius.all(Radius.circular(10.0));

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final cardColor = Theme.of(context).cardTheme.color ?? colorScheme.surfaceContainerLow;

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: Semantics(
        button: true,
        selected: isMine,
        hint: isReady ? context.l10n.readyToPlay : null,
        child: Material(
          // Translucent, so that the logo behind the tiles shows through.
          color: isMine ? colorScheme.primaryContainer : cardColor.withValues(alpha: 0.6),
          borderRadius: _borderRadius,
          child: InkWell(
            borderRadius: _borderRadius,
            onTap: onTap,
            child: Stack(
              alignment: .center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 4.0),
                  child: Center(
                    child: Text(
                      label,
                      textAlign: .center,
                      style: TextStyle(
                        fontSize: isLarge ? 20.0 : 16.0,
                        fontWeight: .w600,
                        color: isMine ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                if (isReady) const Positioned(top: 8.0, right: 8.0, child: _ReadyDot()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
