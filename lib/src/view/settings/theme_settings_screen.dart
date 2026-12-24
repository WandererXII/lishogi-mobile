import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/settings/background_theme_choice_screen.dart';
import 'package:lichess_mobile/src/view/settings/board_choice_screen.dart';
import 'package:lichess_mobile/src/view/settings/piece_set_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:lichess_mobile/src/widgets/shogi_piece_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

class const ThemeSettingsScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const ThemeSettingsScreen());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.mobileTheme)),
      body: const _Body(),
    );
  }
}

class const _Body() extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  /// Whether the user has selected a custom background, even if none is set yet.
  bool customBackgroundSelected = false;

  /// Opens the custom background selection screen.
  ///
  /// Only an actual background color or image makes the background custom, so any transient
  /// selection is discarded when the user comes back without having picked one.
  Future<void> pickCustomBackground() async {
    await Navigator.of(context).push(BackgroundChoiceScreen.buildRoute());
    if (mounted) {
      setState(() {
        customBackgroundSelected = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final generalPrefs = ref.watch(generalPreferencesProvider);
    final boardPrefs = ref.watch(boardPreferencesProvider);

    final bool isCustomBackground = generalPrefs.isForcedDarkMode || customBackgroundSelected;
    final BackgroundColor? backgroundColor = generalPrefs.backgroundColor?.$1;

    final boardSize = isTabletOrLarger(context) ? 350.0 : 200.0;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: _BoardPreview(size: boardSize, boardPrefs: boardPrefs),
          ),
          Expanded(
            child: ListView(
              children: [
                ListSection(
                  hasLeading: true,
                  children: [
                    if (getSystemCorePalettes() != null)
                      SwitchSettingTile(
                        leading: const Icon(Icons.colorize_outlined),
                        title: Text(context.l10n.mobileSystemColors),
                        value: generalPrefs.systemColors,
                        onChanged: (value) {
                          ref.read(generalPreferencesProvider.notifier).toggleSystemColors();
                        },
                      ),
                    SettingsListTile(
                      icon: const Icon(Icons.brightness_medium_outlined),
                      settingsLabel: Text(context.l10n.background),
                      settingsValue: isCustomBackground
                          ? backgroundColor?.label ??
                                (generalPrefs.backgroundImage != null
                                    ? context.l10n.mobileBackgroundImage
                                    : context.l10n.mobileCustomizeButton)
                          : generalPrefs.themeMode.title(context.l10n),
                      trailing: backgroundColor != null
                          ? _ColorCircle(color: backgroundColor.darker)
                          : null,
                      onTap: () async {
                        // The picker outlives this screen when switching away from a custom
                        // background, so the labels must not depend on this context.
                        final l10n = context.l10n;
                        bool newlyCustom = false;
                        await showChoicePicker<BackgroundThemeMode?>(
                          context,
                          // A null choice means a custom background.
                          choices: const [...BackgroundThemeMode.values, null],
                          selectedItem: isCustomBackground ? null : generalPrefs.themeMode,
                          labelBuilder: (t) => Text(t?.title(l10n) ?? l10n.mobileCustomizeButton),
                          onSelectedItemChanged: (BackgroundThemeMode? value) {
                            newlyCustom = value == null && !isCustomBackground;
                            if (mounted) {
                              setState(() {
                                customBackgroundSelected = value == null;
                              });
                            }
                            if (value != null) {
                              final notifier = ref.read(generalPreferencesProvider.notifier);
                              if (generalPrefs.isForcedDarkMode) {
                                // Preferences are only applied to the state once they are
                                // written, so the two updates must be sequenced, or the second
                                // one would overwrite the first with a stale state.
                                notifier
                                    .setBackground(backgroundColor: null, backgroundImage: null)
                                    .then((_) => notifier.setBackgroundThemeMode(value));
                              } else {
                                notifier.setBackgroundThemeMode(value);
                              }
                            }
                          },
                        );
                        // Let the user pick their background right away.
                        if (newlyCustom && context.mounted) {
                          await pickCustomBackground();
                        }
                      },
                    ),
                    if (isCustomBackground)
                      ListTile(
                        leading: const Icon(Icons.wallpaper),
                        title: Text(context.l10n.mobileChooseCustomBackground),
                        trailing: Theme.of(context).platform == TargetPlatform.iOS
                            ? const CupertinoListTileChevron()
                            : null,
                        onTap: pickCustomBackground,
                      ),
                    SettingsListTile(
                      icon: const Icon(Icons.grid_on),
                      settingsLabel: Text(context.l10n.board),
                      settingsValue: boardPrefs.boardTheme.label,
                      onTap: () {
                        Navigator.of(context).push(BoardChoiceScreen.buildRoute());
                      },
                    ),
                    SettingsListTile(
                      icon: const ShogiPieceIcon(),
                      settingsLabel: Text(context.l10n.pieceSet),
                      settingsValue: boardPrefs.pieceSet.label,
                      onTap: () {
                        Navigator.of(context).push(PieceSetScreen.buildRoute());
                      },
                    ),
                    SwitchSettingTile(
                      leading: const Icon(Icons.location_on),
                      title: Text(context.l10n.preferencesBoardCoordinates),
                      value: boardPrefs.coordinates,
                      onChanged: (value) {
                        ref.read(boardPreferencesProvider.notifier).toggleCoordinates();
                      },
                    ),
                    SwitchSettingTile(
                      leading: const Icon(Icons.border_outer),
                      title: Text(context.l10n.mobileSettingsShowBorder),
                      value: boardPrefs.showBorder,
                      onChanged: (value) {
                        ref.read(boardPreferencesProvider.notifier).toggleBorder();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small circle filled with [color], to preview a color setting.
class const _ColorCircle({required final Color color}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.0,
      height: 20.0,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: ColorScheme.of(context).outlineVariant),
      ),
    );
  }
}

class const _BoardPreview({required final double size, required final BoardPrefs boardPrefs})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: StaticShogiboard(
        width: size,
        orientation: Side.sente,
        lastMove: MoveOrDrop.parse('2g2f'),
        sfen: 'lnsgkgsnl/1r5b1/ppppppppp/9/9/7P1/PPPPPPP1P/1B5R1/LNSGKGSNL w - 2',
        settings: StaticShogiboardSettings.fromBoardSettings(
          boardPrefs.toBoardSettings().copyWith(
            borderRadius: Styles.boardBorderRadius,
            boxShadow: boardShadows,
          ),
        ),
      ),
    );
  }
}
