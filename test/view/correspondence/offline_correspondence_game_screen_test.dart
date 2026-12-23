import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/view/correspondence/offline_correspondence_game_screen.dart';

import '../../example_data.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('Offline correspondence game', () {
    testWidgets('Last move is highlighted when loading a game', (tester) async {
      // Regression test: interactive boards read the last move from
      // InteractiveBoardParams.lastMove.
      // The last move of a loaded game must be highlighted on the board.
      final app = await makeTestProviderScopeApp(
        tester,
        home: OfflineCorrespondenceGameScreen(
          initialGame: (DateTime(2021, 1, 1), offlineCorrespondenceGame),
        ),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(getBoardLastMove(tester), offlineCorrespondenceGame.lastMove);
    });

    testWidgets('Last move is highlighted after playing a move', (tester) async {
      // A game where it's the user's (sente's) turn from the initial position.
      final game = offlineCorrespondenceGame.copyWith(
        steps: [GameStep(position: Variant.standard.initialPosition)].lock,
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: OfflineCorrespondenceGameScreen(initialGame: (DateTime(2021, 1, 1), game)),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // No last move highlight before any move is played.
      expect(getBoardLastMove(tester), isNull);

      await playMove(tester, '7g', '7f');
      await tester.pumpAndSettle();

      expect(getBoardLastMove(tester), MoveOrDrop.parse('7g7f'));
    });
  });
}
