import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// What the organizer can do from the app: answer the users who ask to join, and close the
/// tournament to new players. The rest is on the website.
class const TournamentOrganizerSection({super.key, required final Tournament tournament})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Tournament(:id, :isClosed, :candidates, :denied) = tournament;
    final controller = ref.read(tournamentControllerProvider(id).notifier);
    return Column(
      children: [
        if (candidates.isNotEmpty)
          ListSection(
            margin: Styles.sectionBottomPadding,
            header: Text(context.l10n.tournamentCandidates),
            children: [
              for (final user in candidates)
                ListTile(
                  title: UserFullNameWidget(user: user),
                  onTap: () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(user)),
                  trailing: Row(
                    mainAxisSize: .min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.close, color: context.lichessColors.red),
                        tooltip: context.l10n.decline,
                        onPressed: () => controller.answerCandidate(user.id, accept: false),
                      ),
                      IconButton(
                        icon: Icon(Icons.check, color: context.lichessColors.green),
                        tooltip: context.l10n.accept,
                        onPressed: () => controller.answerCandidate(user.id, accept: true),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        if (denied.isNotEmpty)
          ListSection(
            margin: Styles.sectionBottomPadding,
            header: Text(context.l10n.kickedAndDeniedPlayers),
            children: [
              for (final user in denied)
                ListTile(
                  title: UserFullNameWidget(user: user),
                  onTap: () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(user)),
                  trailing: IconButton(
                    icon: Icon(Icons.check, color: context.lichessColors.green),
                    tooltip: context.l10n.accept,
                    onPressed: () => controller.answerCandidate(user.id, accept: true),
                  ),
                ),
            ],
          ),
        ListSection(
          margin: Styles.sectionBottomPadding,
          hasLeading: true,
          children: [
            ListTile(
              leading: Icon(isClosed ? Icons.lock_open_outlined : Icons.lock_outlined),
              title: Text(isClosed ? context.l10n.openJoining : context.l10n.closeJoining),
              onTap: () => controller.setJoiningClosed(!isClosed),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Manage on lishogi.org'),
              trailing: const OpenInNewIcon(),
              onTap: () => launchUrl(lichessUri('/tournament/$id')),
            ),
          ],
        ),
      ],
    );
  }
}
