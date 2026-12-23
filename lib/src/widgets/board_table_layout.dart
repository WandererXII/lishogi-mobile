import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The smallest width of what is next to a board in landscape.
const kMinSideTableWidth = 282.0;

/// The layout of a screen with a board that is not a game: a puzzle, a lesson...
///
/// In portrait, the [top] and the [bottom] share the height that the board leaves. In landscape, the
/// [side] is next to the board.
class const BoardTableLayout({
  /// Builds the board and its hands.
  required final Widget Function(BoardLayout layout) boardBuilder,

  /// Shown above the board, if there is something.
  final Widget? top,

  /// Shown below the board.
  required final Widget bottom,

  /// Shown next to the board in landscape.
  required final Widget side,

  /// Shown at the bottom of the screen in portrait, and at the bottom of the [side] in landscape.
  final Widget? bottomBar,

  /// The smallest height of the [top].
  final double minTopHeight = 56.0,

  /// The smallest height of the [bottom].
  final double minBottomHeight = 44.0,

  /// Whether the board has pieces in hand.
  final bool hasHands = true,
  final Rule rule = Rule.shogi,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (borderWidth, textDirection) = ref.watch(
      boardPreferencesProvider.select(
        (prefs) => (prefs.borderWidth, prefs.landscapeBoardPosition.textDirection),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > constraints.maxHeight) {
          const padding = kTabletBoardTableSidePadding;
          final layout = BoardLayout.fit(
            rule: rule,
            maxWidth: math.max(
              constraints.maxWidth / kGoldenRatio,
              constraints.maxWidth - kMinSideTableWidth,
            ),
            maxHeight: constraints.maxHeight - 2 * padding,
            placement: hasHands ? .beside : .none,
            borderWidth: borderWidth,
          );
          return Padding(
            padding: const EdgeInsets.all(padding),
            child: Row(
              textDirection: textDirection,
              children: [
                boardBuilder(layout),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      Expanded(child: side),
                      ?bottomBar,
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTablet = isTabletOrLarger(context);
                  final sidePadding = isTablet ? kTabletBoardTableSidePadding : 0.0;
                  final layout = BoardLayout.fit(
                    rule: rule,
                    maxWidth: constraints.maxWidth - 2 * sidePadding,
                    maxHeight:
                        constraints.maxHeight -
                        (top != null ? minTopHeight : 0.0) -
                        minBottomHeight,
                    placement: hasHands ? .aboveAndBelow : .none,
                    borderWidth: borderWidth,
                  );
                  final tablePadding = EdgeInsets.symmetric(
                    horizontal: isTablet ? kTabletBoardTableSidePadding : 12.0,
                  );
                  // What is left is shared in proportion to the smallest heights.
                  return Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      if (top != null)
                        Expanded(
                          flex: minTopHeight.round(),
                          child: Padding(padding: tablePadding, child: top),
                        ),
                      Center(heightFactor: 1.0, child: boardBuilder(layout)),
                      Expanded(
                        flex: math.max(1, minBottomHeight.round()),
                        child: Padding(padding: tablePadding, child: bottom),
                      ),
                    ],
                  );
                },
              ),
            ),
            ?bottomBar,
          ],
        );
      },
    );
  }
}
