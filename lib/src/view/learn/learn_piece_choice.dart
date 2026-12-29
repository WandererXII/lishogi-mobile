import 'dart:async';
import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/shogiboard.dart';
import 'package:lichess_mobile/src/widgets/board_theme_thumbnail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// The piece sets shown first: with pictures, with the moves drawn on the pieces, and the traditional
/// one that the app starts with.
const _kRecommendedPieceSets = [
  StandardPieceSet.ryoko1Kanji,
  StandardPieceSet.intlColored2d,
  StandardPieceSet.international,
  StandardPieceSet.shogiCz,
  StandardPieceSet.valdivia,
  StandardPieceSet.dobutsu,
];

/// Lets a beginner pick the pieces and the board, which are those of the settings.
class const LearnPieceChoice({
  required final String goal,
  required final VoidCallback onDone,
  super.key,
}) extends ConsumerWidget {
  static const _maxWidth = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (pieceSet, boardTheme) = ref.watch(
      boardPreferencesProvider.select((prefs) => (prefs.pieceSet, prefs.boardTheme)),
    );
    final notifier = ref.read(boardPreferencesProvider.notifier);
    final pieceSets = {..._kRecommendedPieceSets, ...StandardPieceSet.values}.toList();
    final boardThemes = [
      for (final theme in BoardTheme.values)
        if (theme != .system || getSystemCorePalettes() != null) theme,
    ];

    final text = Text(
      goal,
      textAlign: .center,
      style: const TextStyle(fontSize: 16.0, height: 1.25, fontWeight: .w500),
    );
    final preview = _Preview(pieceSet: pieceSet, boardTheme: boardTheme);
    final choices = Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        _ChoiceStrip(
          title: context.l10n.pieceSet,
          itemExtent: 108.0,
          selectedIndex: pieceSets.indexOf(pieceSet),
          children: [
            for (final set in pieceSets)
              _ChoiceCard(
                label: set.label,
                isSelected: set == pieceSet,
                onTap: () {
                  notifier.setPieceSet(set);
                  // The board of the next levels draws the images that are loaded.
                  unawaited(precachePieceImages(set));
                },
                child: Row(
                  mainAxisAlignment: .center,
                  children: [
                    for (final role in const [Role.king, Role.rook])
                      _PieceImage(pieceSet: set, role: role, size: 44.0),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12.0),
        _ChoiceStrip(
          title: context.l10n.board,
          itemExtent: 92.0,
          selectedIndex: boardThemes.indexOf(boardTheme),
          children: [
            for (final theme in boardThemes)
              _ChoiceCard(
                label: theme.label,
                isSelected: theme == boardTheme,
                onTap: () => notifier.setBoardTheme(theme),
                child: BoardThemeThumbnail(theme: theme, squares: 2, height: 36.0),
              ),
          ],
        ),
      ],
    );
    final button = Padding(
      padding: Styles.horizontalBodyPadding,
      child: FilledButton(onPressed: onDone, child: Text(context.l10n.learnNext)),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final BoxConstraints(:maxWidth, :maxHeight) = constraints;
        if (maxWidth > maxHeight) {
          return Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: preview,
                ),
              ),
              Expanded(
                // Only scrolls on a small screen.
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: .stretch,
                      spacing: 12.0,
                      children: [
                        Padding(padding: Styles.horizontalBodyPadding, child: text),
                        choices,
                        button,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        // What the text, the choices and the button take, with the smallest preview that is legible.
        final canFit = maxHeight >= 260.0 + 216.0 * textScale;
        if (!canFit) {
          return Column(
            crossAxisAlignment: .stretch,
            spacing: 12.0,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: 12.0,
                    children: [
                      Padding(padding: Styles.horizontalBodyPadding, child: text),
                      SizedBox(
                        height: 120.0 + 40.0 * textScale,
                        child: Padding(padding: Styles.horizontalBodyPadding, child: preview),
                      ),
                      choices,
                    ],
                  ),
                ),
              ),
              button,
            ],
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Padding(padding: Styles.horizontalBodyPadding, child: text),
                const SizedBox(height: 12.0),
                Expanded(
                  child: Padding(padding: Styles.horizontalBodyPadding, child: preview),
                ),
                const SizedBox(height: 12.0),
                choices,
                const SizedBox(height: 12.0),
                button,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// All the pieces on the board, as large as possible, with their names.
class const _Preview({
  required final StandardPieceSet pieceSet,
  required final BoardTheme boardTheme,
}) extends StatelessWidget {
  static const _columns = 4;
  static const List<Role> _roles = [.king, .rook, .bishop, .gold, .silver, .knight, .lance, .pawn];

  @override
  Widget build(BuildContext context) {
    final rows = _roles.length ~/ _columns;
    final nameStyle = TextTheme.of(context).labelMedium;
    final nameHeight = MediaQuery.textScalerOf(context).scale(20.0);
    final colors = boardTheme.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(
          0.0,
          math.min(
            constraints.maxWidth / _columns,
            (constraints.maxHeight / rows - nameHeight) * kSquareAspectRatio,
          ),
        );
        return Center(
          child: Column(
            mainAxisSize: .min,
            children: [
              for (var row = 0; row < rows; row++) ...[
                Container(
                  decoration: BoxDecoration(
                    color: colors.board,
                    image: colors.boardImage != null
                        ? DecorationImage(image: colors.boardImage!, fit: .cover)
                        : null,
                  ),
                  // Over the squares, so that it takes no room.
                  foregroundDecoration: BoxDecoration(border: Border.all(color: colors.grid)),
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      for (final role in _roles.skip(row * _columns).take(_columns))
                        Container(
                          foregroundDecoration: BoxDecoration(
                            border: Border.all(color: colors.grid, width: 0.5),
                          ),
                          child: _PieceImage(
                            pieceSet: pieceSet,
                            role: role,
                            size: width / kSquareAspectRatio,
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: .min,
                  children: [
                    for (final role in _roles.skip(row * _columns).take(_columns))
                      SizedBox(
                        width: width,
                        height: nameHeight,
                        child: Center(
                          child: FittedBox(
                            fit: .scaleDown,
                            child: Text(context.l10n.roleName(role), style: nameStyle),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// A piece that points up, in a square of the board with a height of [size].
class const _PieceImage({
  required final StandardPieceSet pieceSet,
  required final Role role,
  required final double size,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PieceWidget(
    piece: Piece(side: Side.sente, role: role),
    size: Size(size * kSquareAspectRatio, size),
    pieceAssets: pieceSet.assets,
  );
}

/// A row of cards that scrolls sideways, from the selected one.
class const _ChoiceStrip({
  required final String title,
  required final double itemExtent,
  required final int selectedIndex,
  required final List<Widget> children,
}) extends StatefulWidget {
  @override
  State<_ChoiceStrip> createState() => _ChoiceStripState();
}

class _ChoiceStripState() extends State<_ChoiceStrip> {
  /// With a part of the previous card, to show that there are more.
  late final _controller = ScrollController(
    initialScrollOffset: math.max(0.0, (widget.selectedIndex - 0.5) * widget.itemExtent),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: Styles.horizontalBodyPadding,
          child: Text(widget.title, style: TextTheme.of(context).titleSmall),
        ),
        const SizedBox(height: 6.0),
        SizedBox(
          height: 60.0 + MediaQuery.textScalerOf(context).scale(32.0),
          child: ListView(
            clipBehavior: .none,
            controller: _controller,
            scrollDirection: .horizontal,
            itemExtent: widget.itemExtent,
            padding: Styles.horizontalBodyPadding,
            children: widget.children,
          ),
        ),
      ],
    );
  }
}

class const _ChoiceCard({
  required final String label,
  required final bool isSelected,
  required final VoidCallback onTap,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return Semantics(
      button: true,
      selected: isSelected,
      child: Card(
        margin: const EdgeInsets.only(right: 8.0),
        clipBehavior: .antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12.0)),
          side: isSelected ? BorderSide(color: colorScheme.primary, width: 2.0) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
            child: Column(
              mainAxisAlignment: .spaceEvenly,
              children: [
                child,
                Text(
                  label,
                  maxLines: 2,
                  overflow: .ellipsis,
                  textAlign: .center,
                  style: TextTheme.of(context).labelSmall?.copyWith(height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
