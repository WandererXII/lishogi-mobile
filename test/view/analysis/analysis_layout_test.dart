import 'dart:convert';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

Future<void> _pumpLayout(
  WidgetTester tester,
  Size surface, {
  LandscapeBoardPosition? landscapeBoardPosition,
}) async {
  await tester.pumpWidget(
    await makeTestProviderScope(
      key: ValueKey((surface, landscapeBoardPosition)),
      tester,
      child: MaterialApp(
        home: DefaultTabController(
          length: 1,
          child: AnalysisLayout(
            pov: Side.sente,
            boardBuilder: (context, layout, boardRadius) => StaticBoardWidget(
              layout: layout,
              sfen: kInitialSfen,
              orientation: Side.sente,
              settings: const ShogiboardSettings(),
            ),
            bottomBar: const SizedBox(height: kBottomBarHeight),
            children: const [Center(child: Text('Analysis tab'))],
          ),
        ),
      ),
      defaultPreferences: {
        if (landscapeBoardPosition != null)
          PrefCategory.board.storageKey: jsonEncode(
            BoardPrefs.defaults.copyWith(landscapeBoardPosition: landscapeBoardPosition).toJson(),
          ),
      },
      surfaceSize: surface,
    ),
  );
}

void main() {
  testWidgets('board background size should match board size on all surfaces', (
    WidgetTester tester,
  ) async {
    for (final surface in kTestSurfaces) {
      await _pumpLayout(tester, surface);

      final boardSize = tester.getSize(find.byType(StaticShogiboard));
      expect(
        tester.getSize(find.byType(ShogiboardBackground)),
        boardSize,
        reason: 'Board size should match background size on $surface',
      );
      expect(
        boardSize.width / boardSize.height,
        closeTo(kSquareAspectRatio, 0.001),
        reason: 'The squares have the shape of shogi boards on $surface',
      );
    }
  }, variant: kPlatformVariant);

  testWidgets('board, hands and side sizes should be harmonious on all surfaces', (
    WidgetTester tester,
  ) async {
    for (final surface in kTestSurfaces) {
      await _pumpLayout(tester, surface);

      final isPortrait = surface.aspectRatio < 1.0;
      final isTablet = surface.shortestSide > 600;
      final layout = tester.widget<StaticBoardWidget>(find.byType(StaticBoardWidget)).layout;
      final boardRect = tester.getRect(find.byType(StaticBoardWidget));
      final tabBarViewSize = tester.getSize(find.byType(TabBarView));

      expect(layout.boardWidth, tester.getSize(find.byType(StaticShogiboard)).width);
      expect(
        (Offset.zero & surface).expandToInclude(boardRect),
        Offset.zero & surface,
        reason: 'The board and the hands are on the screen on $surface',
      );
      // Small enough to leave room to the board, big enough to be touched.
      expect(layout.handSquareWidth, inInclusiveRange(30, 64), reason: 'Hands on $surface');

      if (isPortrait) {
        final maxBoardWidth =
            surface.width - (isTablet ? kTabletBoardTableSidePadding : kPhoneBoardSideMargin) * 2;
        expect(layout.placement, HandsPlacement.aboveAndBelow);
        expect(layout.boardWidth, lessThanOrEqualTo(maxBoardWidth));
        // On tablets with the shape of a sheet of paper the height is what limits the board.
        expect(
          layout.boardWidth >= maxBoardWidth * 0.85 ||
              tabBarViewSize.height <= surface.height * 0.3,
          isTrue,
          reason: 'The board should take the space that the moves do not need on $surface',
        );
        expect(
          tabBarViewSize.height,
          greaterThanOrEqualTo(110),
          reason: 'There should be room for the moves on $surface',
        );
      } else {
        expect(layout.placement, HandsPlacement.beside);
        expect(
          layout.boardWidth,
          greaterThanOrEqualTo(surface.width * 0.4),
          reason: 'Board size on $surface',
        );
        expect(
          tabBarViewSize.width,
          greaterThanOrEqualTo(min(240, surface.width * 0.26)),
          reason: 'Tab bar view width on $surface',
        );
      }
    }
  }, variant: kPlatformVariant);

  testWidgets('Landscape board position', (WidgetTester tester) async {
    for (final boardPosition in LandscapeBoardPosition.values) {
      await _pumpLayout(tester, const Size(1280, 800), landscapeBoardPosition: boardPosition);

      final boardTopLeft = tester.getTopLeft(find.byType(StaticShogiboard));
      final tabBarTopLeft = tester.getTopLeft(find.byType(TabBarView));

      expect(
        tabBarTopLeft.dx,
        boardPosition == LandscapeBoardPosition.left
            ? greaterThan(boardTopLeft.dx)
            : lessThan(boardTopLeft.dx),
      );
    }
  }, variant: kPlatformVariant);
}
