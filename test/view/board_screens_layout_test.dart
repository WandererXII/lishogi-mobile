import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/learn/learn_stage_screen.dart';
import 'package:lichess_mobile/src/view/offline_computer/offline_computer_game_screen.dart';
import 'package:lichess_mobile/src/view/over_the_board/over_the_board_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../network/fake_http_client_factory.dart';
import '../test_provider_scope.dart';

const _sizes = [
  // Phones
  Size(360, 640),
  Size(360, 780),
  Size(390, 844),
  // Tablets
  Size(600, 1024),
  Size(800, 1280),
  Size(1280, 800),
  Size(1024, 600),
  // An unfolded phone
  Size(701, 841),
  Size(841, 701),
];

final Map<String, Widget Function()> _screens = {
  'over the board': () => const OverTheBoardScreen(),
  'computer game': () => OfflineComputerGameScreen(initialSfen: kInitialSfen),
  'analysis': () => const AnalysisScreen(
    options: AnalysisOptions.line(
      id: StringId('layout'),
      orientation: Side.sente,
      usiLine: 'startpos moves 7g7f 3c3d 8h2b+ 3a2b',
      variant: Variant.standard,
      isComputerAnalysisAllowed: true,
    ),
  ),
  'board editor': () => const BoardEditorScreen(),
  'learn': () => LearnStageScreen(stage: learnCategories.last.stages.last),
};

void main() {
  for (final MapEntry(key: name, value: buildScreen) in _screens.entries) {
    for (final size in _sizes) {
      testWidgets('$name fits ${size.width.round()}x${size.height.round()}', (tester) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: buildScreen(),
          surfaceSize: size,
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (ref) => FakeHttpClientFactory(() => offlineClient),
            ),
          },
        );
        final errors = <String>[];
        final onError = FlutterError.onError;
        FlutterError.onError = (details) {
          final error = details.exceptionAsString();
          // The letters of the test font are much wider than those of the app.
          if (!error.contains(RegExp('overflowed by .* on the right'))) errors.add(error);
        };

        await tester.pumpWidget(app);
        await tester.pump(const Duration(seconds: 1));
        // Closes the sheet or dialog over the board, if there is one.
        final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
        navigator.popUntil((route) => route is PageRoute);
        await tester.pump(const Duration(seconds: 1));

        FlutterError.onError = onError;
        expect(errors, isEmpty);

        final screen = Offset.zero & size;
        final board = tester.getRect(
          find.byWidgetPredicate((w) => w is Shogiboard || w is ShogiboardEditor),
        );
        final hands = find.byWidgetPredicate((w) => w is ShogiHand || w is StaticShogiHand);
        expect(hands, findsNWidgets(2));
        expect(screen.expandToInclude(board), screen);
        for (final hand in hands.evaluate()) {
          final box = hand.renderObject! as RenderBox;
          final rect = box.localToGlobal(Offset.zero) & box.size;
          expect(screen.expandToInclude(rect), screen);
          expect(rect.overlaps(board), isFalse);
          // The pieces must be large enough to touch.
          expect(rect.longestSide / handRoles(Rule.shogi).length, greaterThan(24.0));
        }
        final isPhone = size.shortestSide < 600;
        expect(board.width, greaterThan(isPhone ? 0.6 * size.width : 0.45 * size.shortestSide));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
