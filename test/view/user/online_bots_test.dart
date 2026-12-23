import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/user/player_screen.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  testWidgets('the players screen lists the first online bots', (tester) async {
    final client = MockClient((request) {
      if (request.url.path == '/api/bot/online') {
        return mockResponse(
          [
            for (var i = 1; i <= 7; i++)
              '{"id":"bot$i","username":"Bot$i","title":"BOT","perfs":{}}',
          ].join('\n'),
          200,
        );
      }
      return mockResponse('', 404);
    });

    await tester.pumpWidget(
      await makeTestProviderScopeApp(
        tester,
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
        home: const PlayerScreen(),
      ),
    );
    // The leaderboard keeps loading.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Bot1', findRichText: true), findsWidgets);
    expect(find.textContaining('Bot5', findRichText: true), findsWidgets);
    expect(find.textContaining('Bot6', findRichText: true), findsNothing);
  });
}
