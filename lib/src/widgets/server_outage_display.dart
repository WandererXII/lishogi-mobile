import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/network/server_status.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Message shown in place of the content that needs the server, when
/// that server is unavailable.
///
/// Like the website, which serves a different page in each case, this
/// distinguishes planned maintenance from an outage.
///
/// This is laid out as a plain column so it can either be embedded among other
/// widgets, as on the home tab where offline content is kept around it, or fill
/// a whole screen.
class const ServerOutageDisplay({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logo = isDark ? 'assets/images/logo-white.webp' : 'assets/images/logo-black.webp';
    final discordLogo = isDark
        ? 'assets/images/discord-logo-white.webp'
        : 'assets/images/discord-logo-black.webp';

    final isMaintenance = ref.watch(serverStatusProvider) == ServerStatus.maintenance;
    final textStyle = Theme.of(context).textTheme.bodyLarge;

    return Padding(
      padding: Styles.bodyPadding,
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Image.asset(logo, width: 150),
          const SizedBox(height: 16),
          Text(
            isMaintenance ? context.l10n.mobileServerMaintenance : context.l10n.mobileServerDown,
            textAlign: TextAlign.center,
            style: textStyle,
          ),
          const SizedBox(height: 16),
          Text(context.l10n.mobileFollowUs, textAlign: TextAlign.center, style: textStyle),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: .center,
            children: [
              IconButton(
                icon: const Icon(Icons.campaign_outlined, size: 32),
                tooltip: 'X (Twitter)',
                onPressed: () => launchUrl(Uri.parse(kLishogiTwitterUrl)),
              ),
              IconButton(
                icon: Image.asset(discordLogo, width: 32),
                tooltip: 'Discord',
                onPressed: () => launchUrl(Uri.parse(kLishogiDiscordUrl)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
