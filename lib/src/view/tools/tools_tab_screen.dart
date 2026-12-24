import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/account/account_menu.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/clock/clock_tool_screen.dart';
import 'package:lichess_mobile/src/view/coordinate_training/coordinate_training_screen.dart';
import 'package:lichess_mobile/src/view/tools/import_game_screen.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The tab of the tools, which all work offline.
class const ToolsTabScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) {
          ref.read(currentBottomTabProvider.notifier).state = BottomTab.home;
        }
      },
      child: PlatformScaffold(
        appBar: PlatformAppBar(
          title: Text(context.l10n.tools),
          centerTitle: false,
          actions: const [AccountMenuButton()],
        ),
        body: ListTileTheme.merge(
          iconColor: ColorScheme.of(context).primary,
          child: ListView(
            controller: toolsScrollController,
            children: [
              ListSection(
                hasLeading: true,
                children: [
                  _ToolTile(
                    icon: Icons.biotech_outlined,
                    title: context.l10n.analysis,
                    onTap: () => Navigator.of(context).pushHidingTabBar(
                      AnalysisScreen.buildRoute(
                        const AnalysisOptions.standalone(variant: Variant.standard),
                      ),
                    ),
                  ),
                  _ToolTile(
                    icon: Icons.edit_outlined,
                    title: context.l10n.boardEditor,
                    onTap: () => Navigator.of(context).pushHidingTabBar(
                      BoardEditorScreen.buildRoute((
                        initialVariant: Variant.standard,
                        initialSfen: null,
                        initialOrientation: null,
                      )),
                    ),
                  ),
                  _ToolTile(
                    icon: Icons.upload_file_outlined,
                    title: context.l10n.importGame,
                    onTap: () => Navigator.of(context).push(ImportGameScreen.buildRoute()),
                  ),
                  _ToolTile(
                    icon: Icons.alarm_outlined,
                    title: context.l10n.clock,
                    onTap: () =>
                        Navigator.of(context).pushHidingTabBar(ClockToolScreen.buildRoute()),
                  ),
                  _ToolTile(
                    icon: Symbols.where_to_vote,
                    title: context.l10n.coordinatesCoordinateTraining,
                    onTap: () =>
                        Navigator.of(context)
                            .pushHidingTabBar(CoordinateTrainingScreen.buildRoute()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _ToolTile({
  required final IconData icon,
  required final String title,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      trailing: Theme.of(context).platform == TargetPlatform.iOS
          ? const CupertinoListTileChevron()
          : null,
      title: Text(title),
      onTap: onTap,
    );
  }
}
