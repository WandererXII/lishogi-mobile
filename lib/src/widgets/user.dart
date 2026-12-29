import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/engine/opponent_level.dart';
import 'package:lichess_mobile/src/model/user/rank.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/user/countries.dart';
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

/// The color of a [rank], of the theme of the website.
Color _rankColor(UserRank rank, Brightness brightness) {
  final (dark, light) = switch (rank) {
    .kyu15 || .kyu14 || .kyu13 || .kyu12 || .kyu11 || .kyu10 => (0xFF84868C, 0xFF6A6865),
    .kyu9 || .kyu8 || .kyu7 => (0xFFB0713F, 0xFF96562A),
    .kyu6 || .kyu5 || .kyu4 => (0xFFDCE6F2, 0xFF6B819C),
    .kyu3 || .kyu2 || .kyu1 => (0xFFE6B422, 0xFFB28300),
    .dan1 || .dan2 || .dan3 => (0xFF3FC1B5, 0xFF14958C),
    .dan4 || .dan5 || .dan6 => (0xFFB079F2, 0xFF8A45D6),
    .dan7 || .dan8 => (0xFFE5484D, 0xFFC8282F),
  };
  return Color(brightness == .dark ? dark : light);
}

/// The [rank] of a player, or a question mark if it is null.
///
/// Shows nothing if the user hides the ranks.
class const RankTag(
  final UserRank? rank, {
  final TextStyle? style,
  final EdgeInsetsGeometry padding = EdgeInsets.zero,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(showRanksProvider)) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Text(
        rank?.label(Localizations.localeOf(context).languageCode) ?? '?',
        maxLines: 1,
        style: (style ?? const TextStyle()).copyWith(
          color: switch (rank) {
            final rank? => _rankColor(rank, Theme.of(context).brightness),
            null => textShade(context, Styles.subtitleOpacity),
          },
          fontWeight: .bold,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

/// What the website shows before the name of a player: BOT, or the [UserRank] of their [rating], if it
/// is known and not [provisional].
class const UserNamePrefix({
  required final LightUser? user,
  final int? rating,
  final bool? provisional,
  final TextStyle? style,
  super.key,
}) extends StatelessWidget {
  static const _padding = EdgeInsets.only(right: 5.0);

  @override
  Widget build(BuildContext context) {
    if (user?.isBot == true) {
      return Padding(
        padding: _padding,
        child: Text(
          'BOT',
          style: (style ?? const TextStyle()).copyWith(color: context.lichessColors.fancy),
        ),
      );
    }
    return switch (UserRank.of(user, rating: rating, provisional: provisional)) {
      final rank? => RankTag(rank, style: style, padding: _padding),
      null => const SizedBox.shrink(),
    };
  }
}

/// The title of a user, as the website writes it out on their profile.
///
/// It is not shown before the name, where the website has the rank. Nothing for a bot, which is
/// called BOT there, or without a title.
class const OfficialTitle({required final String? title, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final title = this.title;
    if (title == null || title == 'BOT') return const SizedBox.shrink();
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    return Text(switch (title) {
      'PRO' => isJapanese ? 'プロ棋士' : 'Professional',
      'LP' => isJapanese ? '女流棋士' : 'Ladies Pro',
      'LM' => isJapanese ? 'Lishogi マスター' : 'Lishogi Master',
      'ADMIN' when isJapanese => '管理者',
      _ => title,
    }, style: TextStyle(color: context.lichessColors.brag, fontWeight: .bold));
  }
}

/// The flag shown after the name of a player, nothing if they chose none.
class const UserFlag({required final LightUser? user, final double? fontSize, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = user?.countryCode;
    final flag = countryFlagEmoji(code);
    if (flag == null || !ref.watch(showFlagsProvider)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 5.0),
      child: Text(
        flag,
        semanticsLabel: countries[code],
        // Not the style of the name, whose color and weight would change the emoji on some devices.
        style: TextStyle(fontSize: fontSize),
      ),
    );
  }
}

/// Displays the name of a user, with their rank, their flag and an optional rating, in the order of
/// the website.
class UserFullNameWidget extends StatelessWidget {
  const new({
    required this.user,
    this.name,
    this.aiLevel,
    this.rating,
    this.showRating = true,
    this.showRank = true,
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
    this.showRating = true,
    this.showRank = true,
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

  /// The rating of the player, which also gives the rank before their name.
  final int? rating;

  /// Whether [rating] is shown, and not only the rank. Defaults to `true`.
  final bool showRating;

  /// Whether the rank that [rating] gives is shown. Defaults to `true`.
  final bool showRank;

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
    final ratingStr = showRating && rating != null ? '$rating$provisionalStr' : null;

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
        UserNamePrefix(
          user: user,
          rating: showRank ? rating : null,
          provisional: provisional,
          style: style,
        ),
        Flexible(
          child: Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
        UserFlag(user: user, fontSize: contextTextStyle.fontSize),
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
