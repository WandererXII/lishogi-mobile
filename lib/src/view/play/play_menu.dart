import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/offline_computer/offline_computer_game_screen.dart';
import 'package:lichess_mobile/src/view/over_the_board/over_the_board_screen.dart';
import 'package:lichess_mobile/src/view/play/create_challenge_bottom_sheet.dart';
import 'package:lichess_mobile/src/view/play/create_game_widget.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_list_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

class const PlayMenu({
  /// The navigator where the screens are pushed, by default the navigator of the menu.
  ///
  /// In a sheet on the root navigator, the navigator of the screen that presents it, so that the
  /// screens are pushed in the current tab and hide the tab bar there.
  final NavigatorState? navigator,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(lichessConnectionStatusProvider) == .online;
    final navigator = this.navigator ?? Navigator.of(context);

    return Column(
      children: [
        // Offline, only what can be played offline.
        if (isOnline)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: CreateGameWidget(),
          ),
        _Section(
          children: [
            if (isOnline)
              ListTile(
                onTap: () {
                  // Pops the play bottom sheet
                  Navigator.of(context).popUntil((route) => route is! PopupRoute);
                  showAdaptiveBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useRootNavigator: true,
                    builder: (_) => CreateChallengeBottomSheet(navigator: navigator),
                  );
                },
                leading: const Icon(Icons.person),
                title: Text(context.l10n.playWithAFriend),
              ),
            if (isOnline)
              ListTile(
                onTap: () {
                  // Pops the play bottom sheet
                  Navigator.of(context).popUntil((route) => route is! PopupRoute);
                  navigator.push(TournamentListScreen.buildRoute());
                },
                leading: const Icon(LichessIcons.trophy),
                title: Text(context.l10n.tournaments),
              ),
            ListTile(
              onTap: () {
                // Pops the play bottom sheet
                Navigator.of(context).popUntil((route) => route is! PopupRoute);
                navigator.pushHidingTabBar(OfflineComputerGameScreen.buildRoute());
              },
              leading: const Icon(Icons.memory),
              title: Text(context.l10n.playWithTheMachine),
            ),
            ListTile(
              onTap: () {
                // Pops the play bottom sheet
                Navigator.of(context).popUntil((route) => route is! PopupRoute);
                navigator.pushHidingTabBar(OverTheBoardScreen.buildRoute());
              },
              leading: const Icon(Icons.table_restaurant_outlined),
              title: Text(context.l10n.mobileOverTheBoard),
            ),
          ],
        ),
      ],
    );
  }
}

class const _Section({required final List<Widget> children}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListSection(hasLeading: true, materialFilledCard: true, children: children);
  }
}
