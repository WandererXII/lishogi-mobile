import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/puzzle/example_data.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  Future<ProviderContainer> openSettings(
    WidgetTester tester, {
    AuthUser? authUser,
    MockClient? client,
    bool isOnline = true,
  }) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleSettingsScreen(),
      authUser: authUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) =>
              FakeHttpClientFactory(() => client ?? MockClient((request) => mockResponse('', 404))),
        ),
        isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(isOnline),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(PuzzleSettingsScreen)));
  }

  /// A server with as many different puzzles as asked for, which keeps the requests.
  (MockClient, List<Uri>) puzzleServer() {
    final requests = <Uri>[];
    var nextId = 0;
    final client = MockClient((request) {
      if (request.url.path != '/training/mobile/mix') return mockResponse('', 404);
      requests.add(request.url);
      return mockResponse(
        makePuzzleBatchJson([for (var i = 0; i < 50; i++) makePuzzle(PuzzleId('p${nextId++}'))]),
        200,
      );
    });
    return (client, requests);
  }

  testWidgets('a larger number of offline puzzles fills the queue', variant: kPlatformVariant, (
    tester,
  ) async {
    final (client, requests) = puzzleServer();
    final container = await openSettings(tester, authUser: fakeAuthUser, client: client);

    final tile = find.widgetWithText(SettingsListTile, 'Offline puzzles');
    expect(tester.widget<SettingsListTile>(tile).settingsValue, '100');
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('200').last);
    await tester.pumpAndSettle();

    expect(tester.widget<SettingsListTile>(tile).settingsValue, '200');
    expect(requests, hasLength(4));
    final storage = await container.read(puzzleBatchStorageProvider.future);
    expect((await storage.fetch(userId: fakeAuthUser.user.id))!.unsolved, hasLength(200));
  });

  testWidgets('another difficulty is saved and asked for', (tester) async {
    final (client, requests) = puzzleServer();
    final container = await openSettings(tester, authUser: fakeAuthUser, client: client);

    await tester.tap(find.widgetWithText(SettingsListTile, 'Difficulty level'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hardest').last);
    await tester.pumpAndSettle();

    expect(container.read(puzzlePreferencesProvider).difficulty, PuzzleDifficulty.hardest);
    expect(requests, isNotEmpty);
    expect(requests.map((uri) => uri.queryParameters['difficulty']).toSet(), {'hardest'});
  });

  testWidgets('the switches are saved', (tester) async {
    final container = await openSettings(tester, authUser: fakeAuthUser);
    final PuzzlePrefs(:autoNext, :rated) = container.read(puzzlePreferencesProvider);

    for (final title in ['Jump to next puzzle immediately', 'Rated']) {
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(SwitchSettingTile, title),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();
    }

    expect(container.read(puzzlePreferencesProvider).autoNext, !autoNext);
    expect(container.read(puzzlePreferencesProvider).rated, !rated);
  });

  testWidgets('without a network, the difficulty cannot change', (tester) async {
    await openSettings(tester, authUser: fakeAuthUser, isOnline: false);
    final tile = find.widgetWithText(SettingsListTile, 'Difficulty level');
    expect(tester.widget<SettingsListTile>(tile).enabled, isFalse);
  });

  testWidgets('an anonymous user only chooses when the next puzzle comes', (tester) async {
    await openSettings(tester);
    expect(
      find.widgetWithText(SwitchSettingTile, 'Jump to next puzzle immediately'),
      findsOneWidget,
    );
    expect(find.widgetWithText(SwitchSettingTile, 'Rated'), findsNothing);
    expect(find.byType(SettingsListTile), findsNothing);
  });
}
