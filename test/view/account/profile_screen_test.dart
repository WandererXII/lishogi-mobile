import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/account/edit_profile_screen.dart';
import 'package:lichess_mobile/src/view/account/game_bookmarks_screen.dart';
import 'package:lichess_mobile/src/view/account/profile_screen.dart';
import 'package:lichess_mobile/src/view/game/game_list_tile.dart';
import 'package:lichess_mobile/src/view/settings/account_preferences_screen.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

import '../../mock_server_responses.dart';
import '../../model/auth/fake_auth_storage.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  testWidgets('refetches account data when the screen regains focus', (tester) async {
    var location = 'Lille';
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/account') {
        return mockResponse(
          mockApiAccountResponse(fakeAuthUser.user.name).replaceFirst('Lille', location),
          200,
        );
      }
      return mockResponse('', 404);
    });

    final app = await makeTestProviderScopeApp(
      tester,
      home: const ProfileScreen(),
      authUser: fakeAuthUser,
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(mockClient, ref),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pump();
    await tester.pump();
    expect(find.text('Lille'), findsOneWidget);

    final navigator = Navigator.of(tester.element(find.byType(ProfileScreen)));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()));
    await tester.pumpAndSettle();

    location = 'Paris';
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.text('Paris'), findsOneWidget);
  });

  testWidgets('saves the profile with the fields of the server', (tester) async {
    Map<String, String>? saved;
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/account') {
        return mockResponse(mockApiAccountResponse(fakeAuthUser.user.name), 200);
      }
      if (request.method == 'POST' && request.url.path == '/account/profile') {
        saved = request.bodyFields;
        return mockResponse('', 200);
      }
      return mockResponse('', 404);
    });

    final app = await makeTestProviderScopeApp(
      tester,
      home: const EditProfileScreen(),
      authUser: fakeAuthUser,
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(mockClient, ref),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    Finder field(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
      matching: find.byType(TextField),
    );
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Surname'), 200, scrollable: scrollable);
    await tester.enterText(field('Given name'), 'Yoshiharu');
    await tester.enterText(field('Surname'), 'Habu');
    await tester.scrollUntilVisible(find.byType(FilledButton), 200, scrollable: scrollable);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();

    expect(saved?['firstName'], 'Yoshiharu');
    expect(saved?['lastName'], 'Habu');
    expect(
      saved?.keys,
      everyElement(isIn(['country', 'location', 'bio', 'firstName', 'lastName', 'links'])),
    );
  });

  testWidgets('the country is chosen in the account settings, and keeps the profile', (
    tester,
  ) async {
    var country = 'FR';
    var location = 'Lille';
    final saved = <Map<String, String>>[];
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/account') {
        return mockResponse(
          mockApiAccountResponse(fakeAuthUser.user.name)
              .replaceFirst('"country": "FR"', '"country": "$country"')
              .replaceFirst('http://test.com', r'My blog: https://a.b/c\r\nTwitter: @foo')
              .replaceFirst('"Lille"', '"$location"'),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path == '/account/profile') {
        saved.add(request.bodyFields);
        country = request.bodyFields['country'] ?? '';
        return mockResponse('', 200);
      }
      return mockResponse('', 404);
    });

    final app = await makeTestProviderScopeApp(
      tester,
      home: const AccountPreferencesScreen(),
      authUser: fakeAuthUser,
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(mockClient, ref),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('🇫🇷 France'), findsOneWidget);

    // Changed on the website meanwhile.
    location = 'Paris';
    await tester.tap(find.text('🇫🇷 France'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'japan');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japan (日本)'));
    await tester.pumpAndSettle();

    expect(find.text('🇯🇵 Japan (日本)'), findsOneWidget);
    expect(saved.single['country'], 'JP');
    expect(saved.single['location'], 'Paris');
    expect(saved.single['links'], 'My blog: https://a.b/c\r\nTwitter: @foo');

    await tester.tap(find.text('🇯🇵 Japan (日本)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('None'));
    await tester.pumpAndSettle();

    expect(saved.last.keys, isNot(contains('country')));
    expect(find.text('None'), findsOneWidget);
  });

  testWidgets('shows the first bookmarks, with a link to all of them', (tester) async {
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/account') {
        return mockResponse(
          mockApiAccountResponse(fakeAuthUser.user.name).replaceFirst(
            '"perfs": {',
            '"count": {"all": 20, "win": 10, "draw": 2, "loss": 8, "bookmark": 13}, "perfs": {',
          ),
          200,
        );
      }
      if (request.url.path == '/api/games/export/bookmarks') {
        return mockResponse(mockUserRecentGameResponse(fakeAuthUser.user.name), 200);
      }
      return mockResponse('', 404);
    });

    final app = await makeTestProviderScopeApp(
      tester,
      home: const ProfileScreen(),
      authUser: fakeAuthUser,
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(mockClient, ref),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pump();
    await tester.pump();

    final header = find.widgetWithText(ListSectionHeader, '13 bookmarks');
    await tester.scrollUntilVisible(
      header.hitTestable(),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final bookmarksSection = find.ancestor(of: header, matching: find.byType(ListSection));
    expect(
      find.descendant(of: bookmarksSection, matching: find.byType(GameListTile)),
      findsNWidgets(3),
    );

    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byType(GameBookmarksScreen), findsOneWidget);
  });
}
