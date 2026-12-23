import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/puzzle/example_data.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  for (final (name, puzzleToPlay, pov, play, expected) in [
    (
      'a mating drop',
      puzzle,
      Side.gote,
      (WidgetTester tester) => playDrop(tester, .gote, .gold, '5h', orientation: .gote),
      {'5h': 'good', '5i': 'mate'},
    ),
    (
      'a promotion',
      Puzzle(
        puzzle: PuzzleData(
          id: const PuzzleId('promo'),
          initialSfen: 'lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL b - 3',
          plays: 1,
          rating: 1500,
          solution: IList(const ['8h2b+']),
          themes: ISet(const ['opening', 'oneMove']),
        ),
      ),
      Side.sente,
      (WidgetTester tester) async {
        await playMove(tester, '8h', '2b');
        await choosePromotion(tester, '2b', promote: true);
      },
      {'2b': 'good'},
    ),
  ]) {
    testWidgets('Board annotations follow $name through replay', (tester) async {
      final context = PuzzleContext(puzzle: puzzleToPlay, angle: PuzzleThemeKey.mix, userId: null);
      final app = await makeTestProviderScopeApp(
        tester,
        home: Center(
          child: PuzzleBoard(
            initialPuzzleContext: context,
            orientation: pov,
            layout: BoardLayout.fit(maxWidth: 360, maxHeight: 580, placement: .aboveAndBelow),
            settings: const ShogiboardSettings(),
          ),
        ),
      );
      await tester.pumpWidget(app);
      await tester.pump(const Duration(seconds: 1));
      final board = find.byType(Shogiboard);
      void expectGlyphs(Map<String, String> glyphs) {
        final boardRect = tester.getRect(board);
        final squareSize = Size(boardRect.width / 9, boardRect.height / 9);
        expect(
          tester.widget<Shogiboard>(board).shapes.whereType<CustomShape>(),
          hasLength(glyphs.length),
        );
        for (final MapEntry(:key, :value) in glyphs.entries) {
          final images = find.image(AssetImage('assets/images/board-glyphs/$value.webp'));
          final squareCenter = squareOffset(Square.parse(key)!, boardRect, orientation: pov);
          expect(
            [for (var i = 0; i < images.evaluate().length; i++) tester.getCenter(images.at(i))],
            contains(
              offsetMoreOrLessEquals(
                squareCenter + Offset(0.41 * squareSize.width, -0.42 * squareSize.height),
              ),
            ),
          );
        }
      }

      expectGlyphs({});
      await play(tester);
      expectGlyphs(expected);

      final controller = ProviderScope.containerOf(tester.element(board))
          .read(puzzleControllerProvider(context).notifier);
      controller.userPrevious();
      await tester.pump();
      expectGlyphs({});
      controller.userNext();
      await tester.pump();
      expectGlyphs(expected);
    });
  }
}
