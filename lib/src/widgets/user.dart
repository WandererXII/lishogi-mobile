import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A Wifi icon representing that the user is currently connected (online) or not.
class const ConnectedIcon({
  required final bool isConnected,

  /// Whether to show "is on game" labels in tooltips.
  final bool shouldShowIsOnGameLabels = false,
  final double? size,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final label = isConnected
        ? (shouldShowIsOnGameLabels ? context.l10n.mobilePlayerJoined : context.l10n.online)
        : (shouldShowIsOnGameLabels ? context.l10n.mobilePlayerLeft : context.l10n.offline);
    return Tooltip(
      message: label,
      child: Icon(
        isConnected ? Symbols.circle : Symbols.wifi_off,
        color: isConnected ? context.lichessColors.green : textShade(context, 0.3),
        size: size,
        fill: 1,
      ),
    );
  }
}

/// App bar title for the user and profile screens.
///
/// Shows the user's avatar and name, with a subtitle displaying the online status, or the time they
/// were last seen active if offline.
class const UserAppBarTitleWidget({
  required final LightUser user,
  required final bool isOnline,

  /// The last time the user was seen active, shown when [isOnline] is false.
  final DateTime? seenAt,

  /// Shown instead of the [UserAvatar] of [user], e.g. the [AccountAvatar] of the signed in user.
  final Widget? avatar,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final subtitleTextStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: Styles.subtitleOpacity),
    );
    return Row(
      mainAxisSize: .min,
      children: [
        avatar ?? UserAvatar(user, radius: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              UserFullNameWidget(user: user),
              if (isOnline)
                Row(
                  mainAxisSize: .min,
                  spacing: 4,
                  children: [
                    const ConnectedIcon(isConnected: true, size: 10),
                    Flexible(
                      child: Text(
                        context.l10n.online,
                        style: subtitleTextStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              else if (seenAt != null)
                Text(
                  context.l10n.lastSeenActive(relativeDate(context.l10n, seenAt!)),
                  style: subtitleTextStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              else
                Text(
                  context.l10n.offline,
                  style: subtitleTextStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A wing icon representing a Lishogi patron.
class const PatronIcon({final double? size, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      LichessIcons.patron,
      size: size ?? DefaultTextStyle.of(context).style.fontSize,
      semanticLabel: context.l10n.patronLishogiPatron,
    );
  }
}

/// Displays a user name and title with an optional rating.
class UserFullNameWidget extends StatelessWidget {
  const new({
    required this.user,
    this.name,
    this.aiLevel,
    this.rating,
    this.ratingDiff,
    this.provisional,
    this.shouldShowOnline = false,
    this.showPatron = true,
    this.style,
    this.onTap,
    super.key,
  });

  const new player({
    required this.user,
    this.name,
    required this.aiLevel,
    this.rating,
    this.ratingDiff,
    this.provisional,
    this.shouldShowOnline = false,
    this.showPatron = true,
    this.style,
    this.onTap,
    super.key,
  });

  final LightUser? user;
  final String? name;
  final int? rating;

  final int? ratingDiff;

  /// The AI level, if the player is the computer.
  final int? aiLevel;

  /// Whether the rating is provisional.
  final bool? provisional;
  final TextStyle? style;

  /// Whether to show the online status.
  final bool? shouldShowOnline;

  /// If the user is a patron, show the patron icon in front of their name. Defaults to `true`.
  final bool showPatron;

  /// Callback when the user taps on the name.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final provisionalStr = provisional == true ? '?' : '';
    final ratingStr = rating != null ? '$rating$provisionalStr' : null;

    final displayName =
        user?.name ??
        name ??
        (aiLevel != null
            ? context.l10n.engineName(engineOfLevel(aiLevel!).displayName, aiLevel!)
            : context.l10n.anonymous);

    final contextTextStyle = style ?? DefaultTextStyle.of(context).style;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (user != null && shouldShowOnline == true)
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: ConnectedIcon(isConnected: user?.isOnline == true),
          ),
        if (showPatron && user?.isPatron == true)
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: PatronIcon(size: contextTextStyle.fontSize),
          ),
        if (user?.title != null) ...[
          Text(
            user!.title!,
            style: (style ?? const TextStyle()).copyWith(
              color: user?.title == 'BOT'
                  ? context.lichessColors.fancy
                  : context.lichessColors.brag,
              fontWeight: user?.title == 'BOT' ? null : FontWeight.bold,
            ),
          ),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
        if (ratingStr != null) ...[
          const SizedBox(width: 5),
          Text(
            ratingStr,
            style: contextTextStyle.copyWith(
              fontWeight: FontWeight.w400,
              fontSize: contextTextStyle.fontSize != null ? contextTextStyle.fontSize! - 3 : 13,
              color: textShade(context, 0.8),
            ),
          ),
        ],
        if (ratingDiff != null) ...[
          const SizedBox(width: 5),
          Text(
            ratingDiff! > 0 ? '+$ratingDiff' : '$ratingDiff',
            style: contextTextStyle.copyWith(
              fontWeight: .w400,
              fontSize: contextTextStyle.fontSize != null ? contextTextStyle.fontSize! - 3 : 13,
              color: ratingDiff! > 0
                  ? context.lichessColors.green
                  : ratingDiff! == 0
                  ? textShade(context, Styles.subtitleOpacity)
                  : context.lichessColors.red,
            ),
          ),
        ],
      ],
    );
    if (onTap != null) {
      return TapRipple(onTap: onTap, child: content);
    }
    return content;
  }
}

/// A circular avatar for a Lishogi user.
///
/// Shows the initial of the user, with a background color derived from it.
class const UserAvatar(final LightUser user, {final double radius = 20.0, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final initial = user.name[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: _colorForInitial(initial, Theme.of(context).brightness),
      child: Text(initial, style: const TextStyle(color: Colors.white)),
    );
  }
}

/// The avatar of an account the user is signed in to, as shown by the account button and the
/// account switcher, with the account [initials] (see [accountInitials]).
class const AccountAvatar({required final String initials, final double radius = 20.0, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CircleAvatar(radius: radius, child: Text(initials));
}

Color _colorForInitial(String initial, Brightness brightness) {
  // Palettes are sorted by hue (red → orange → lime → green → teal → cyan →
  // blue → indigo → purple → pink), with neutrals (blueGrey, brown) woven in.
  // All colors verified for WCAG AA white-text contrast (≥4.5:1).
  // Dark mode uses lighter shades where contrast still holds.
  //
  // Index formula: (codeUnit * 11) % 26.
  // 11 is coprime with 26, so it produces a permutation of 0‥25.
  // Each consecutive letter lands ~11 steps away in the hue-sorted palette,
  // i.e. ~152° apart on the color wheel — giving strong visual variety for
  // alphabetically close names (A/B, H/I, etc.).
  final colors = brightness == Brightness.dark
      ? [
          // ── reds / warm (~0–25°) ──────────────────────────────────────────
          Colors.red.shade700,
          Colors.redAccent.shade700,
          Colors.deepOrange.shade900,
          Colors.brown.shade600,
          // ── yellow-greens (~65–130°) ──────────────────────────────────────
          Colors.lime.shade900,
          Colors.lightGreen.shade900,
          Colors.green.shade800,
          // ── teals / cyans (~170–200°) ─────────────────────────────────────
          Colors.teal.shade700,
          Colors.teal.shade900,
          Colors.cyan.shade900,
          Colors.lightBlue.shade900,
          // ── blue-greys (desaturated ~200°) ────────────────────────────────
          Colors.blueGrey.shade600,
          Colors.blueGrey.shade800,
          // ── blues (~215°) ─────────────────────────────────────────────────
          Colors.blue.shade800,
          Colors.blue.shade900,
          // ── indigos (~230–245°) ───────────────────────────────────────────
          Colors.indigo.shade500,
          Colors.indigo.shade600,
          Colors.indigo.shade800,
          Colors.indigoAccent.shade700,
          // ── deep purples (~265–275°) ──────────────────────────────────────
          Colors.deepPurple.shade500,
          Colors.deepPurple.shade700,
          Colors.deepPurpleAccent.shade700,
          // ── purples (~285–295°) ───────────────────────────────────────────
          Colors.purple.shade500,
          Colors.purple.shade800,
          // ── pinks (~330–350°) ─────────────────────────────────────────────
          Colors.pink.shade700,
          Colors.pinkAccent.shade700,
        ]
      : [
          // ── reds / warm (~0–25°) ──────────────────────────────────────────
          Colors.red.shade800,
          Colors.redAccent.shade700,
          Colors.deepOrange.shade900,
          Colors.brown.shade700,
          // ── yellow-greens (~65–130°) ──────────────────────────────────────
          Colors.lime.shade900,
          Colors.lightGreen.shade900,
          Colors.green.shade800,
          // ── teals / cyans (~170–200°) ─────────────────────────────────────
          Colors.teal.shade700,
          Colors.teal.shade900,
          Colors.cyan.shade900,
          Colors.lightBlue.shade900,
          // ── blue-greys (desaturated ~200°) ────────────────────────────────
          Colors.blueGrey.shade700,
          Colors.blueGrey.shade900,
          // ── blues (~215°) ─────────────────────────────────────────────────
          Colors.blue.shade800,
          Colors.blue.shade900,
          // ── indigos (~230–245°) ───────────────────────────────────────────
          Colors.indigo.shade600,
          Colors.indigo.shade700,
          Colors.indigo.shade900,
          Colors.indigoAccent.shade700,
          // ── deep purples (~265–275°) ──────────────────────────────────────
          Colors.deepPurple.shade700,
          Colors.deepPurple.shade800,
          Colors.deepPurpleAccent.shade700,
          // ── purples (~285–295°) ───────────────────────────────────────────
          Colors.purple.shade700,
          Colors.purple.shade900,
          // ── pinks (~330–350°) ─────────────────────────────────────────────
          Colors.pink.shade800,
          Colors.pinkAccent.shade700,
        ];
  // Multiply by 11 (coprime with 26) so consecutive letters jump ~152° in hue.
  return colors[(initial.codeUnitAt(0) * 11) % colors.length];
}
