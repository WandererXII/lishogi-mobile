import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/user/profile.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/user/countries.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:material_ui/material_ui.dart';

const _userNameStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w500);

class const UserProfileWidget({required final User user, final int bioMaxLines = 15})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userFullName = user.profile?.realName != null
        ? Text(user.profile!.realName!, style: _userNameStyle)
        : null;

    return Card(
      margin: Styles.horizontalBodyPadding.add(Styles.sectionTopPadding),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user.tosViolation == true)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    Icon(Icons.error, color: context.lichessColors.red),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        context.l10n.thisAccountViolatedTos,
                        style: TextStyle(
                          color: context.lichessColors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (userFullName != null)
              Padding(padding: const EdgeInsets.only(bottom: 5), child: userFullName),
            if (user.profile?.bio != null)
              RichLinkText(
                onOpen: (link) async =>
                    await ref.read(appLinksServiceProvider).onLinkifyOpen(context, link),
                linkifiers: AppLinksService.kLichessLinkifiers,
                text: user.profile!.bio!,
                maxLines: bioMaxLines,
                overflow: TextOverflow.ellipsis,
                linkStyle: Styles.linkStyle(context),
                embedImages: true,
              ),
            if (userFullName != null || user.profile?.bio != null) const SizedBox(height: 10),
            if (user.profile != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Location(profile: user.profile!),
              ),
            if (user.createdAt != null)
              Text('${context.l10n.memberSince} ${DateFormat.yMMMMd().format(user.createdAt!)}'),
            if (user.profile?.links != null) ...[
              const SizedBox(height: 10),
              Text(
                context.l10n.socialMediaLinks,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 16.0,
                children: [
                  for (final link in user.profile!.links!)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: InkWell(
                        onTap: () => ref
                            .read(appLinksServiceProvider)
                            .onLinkifyOpen(context, UrlElement(link.url.toString())),
                        child: Text(
                          link.site?.title ?? link.url.toString(),
                          style: Styles.linkStyle(context),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class const Location({required final Profile profile, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (profile.location != null) ...[
          Flexible(flex: 2, child: Text(profile.location!)),
          const SizedBox(width: 5),
        ],
        if (_flagEmoji(profile.country) case final flag?) ...[Text(flag), const SizedBox(width: 5)],
        if (countries[profile.country] != null)
          Expanded(flex: 3, child: Text(countries[profile.country]!)),
      ],
    );
  }
}

/// The flag of an ISO 3166 country, null for the other flags of lishogi, such as that of the earth.
String? _flagEmoji(String? code) {
  if (code == null || !RegExp(r'^[A-Z]{2}$').hasMatch(code)) return null;
  const regionalIndicatorA = 0x1F1E6;
  return String.fromCharCodes([
    for (final letter in code.codeUnits) regionalIndicatorA + letter - 'A'.codeUnitAt(0),
  ]);
}
