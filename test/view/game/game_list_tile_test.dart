import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/view/game/game_list_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

LightExportedGame makeGame({required GameSource source, required Player sente, Player? gote}) {
  return LightExportedGame(
    id: const GameId('qVChCOTc'),
    source: source,
    rated: false,
    perf: Perf.realTime,
    createdAt: DateTime(2021, 1, 1),
    lastMoveAt: DateTime(2021, 1, 1),
    status: GameStatus.mate,
    sente: sente,
    gote: gote ?? const Player(name: 'Watanabe Akira'),
    variant: Variant.standard,
    winner: Side.sente,
  );
}

void main() {
  group('GameListTile', () {
    testWidgets('imported game shows both players and no result icon', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: GameListTile(
            item: (
              game: makeGame(
                source: GameSource.import,
                sente: const Player(name: 'Habu Yoshiharu'),
              ),
              pov: Side.gote,
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Habu Yoshiharu vs Watanabe Akira'), findsOneWidget);
      expect(find.text('January 1, 2021'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
      expect(find.textContaining('▲'), findsNothing);
      expect(find.textContaining('▼'), findsNothing);
    });

    testWidgets('regular game shows the opponent and the result icon', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: GameListTile(
            item: (
              game: makeGame(
                source: GameSource.lobby,
                sente: const Player(
                  user: LightUser(id: UserId('sente'), name: 'Sente'),
                ),
                gote: const Player(
                  user: LightUser(id: UserId('gote'), name: 'Gote'),
                ),
              ),
              pov: Side.sente,
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Gote'), findsOneWidget);
      expect(find.text('Sente vs Gote'), findsNothing);
      expect(find.byIcon(Icons.cloud_upload_outlined), findsNothing);
      // No rating change in a casual game: a symbol shows the result.
      expect(find.textContaining('▲'), findsOneWidget);
    });
  });
}
