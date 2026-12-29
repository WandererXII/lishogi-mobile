import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/db/secure_storage.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_storage.dart';
import 'package:lichess_mobile/src/model/auth/parental_pin.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/account_service.dart';
import 'package:lichess_mobile/src/view/account/account_menu.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_app_auth.dart';
import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

const _bobby = AuthUser(
  token: 'bobbyToken',
  user: LightUser(id: UserId('bobby'), name: 'Bobby'),
  realName: 'Robert Smith',
);

final _accounts = {
  for (final a in [fakeAuthUser, _bobby]) a.token: a.user,
};

final _realNames = {fakeAuthUser.token: ('Test', 'User'), _bobby.token: ('Robert', 'Smith')};

/// Answers each request as the account owning the token it is signed with.
///
/// The accounts of the [kidTokens] are in kid mode. With a [parentalPin], it is set.
Future<Widget> _makeApp(
  WidgetTester tester, {
  Set<String> kidTokens = const {},
  String? parentalPin,
  AuthUser? authUser = fakeAuthUser,
  List<AuthUser> others = const [_bobby],
  FlutterAppAuth? appAuth,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    home: const AccountMenuScreen(),
    authUser: authUser,
    overrides: {
      if (appAuth != null) appAuthProvider: appAuthProvider.overrideWithValue(appAuth),
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(
          () => MockClient((request) {
            if (internetCheckUris.contains(request.url)) {
              return mockResponse('', 200);
            }
            switch (request.url.path) {
              case '/api/account':
                final authorization = request.headers['Authorization'] ?? '';
                final account = _accounts.entries.firstWhere((e) => authorization.contains(e.key));
                final user = account.value;
                return mockResponse(
                  '{"id":"${user.id}","username":"${user.name}","createdAt":1290415680000,'
                  '"seenAt":1290415680000,"perfs":{},"kid":${kidTokens.contains(account.key)},'
                  '"profile":{"firstName":"${_realNames[account.key]?.$1}","lastName":"${_realNames[account.key]?.$2}"}}',
                  200,
                );
              default:
                return mockResponse('', 404);
            }
          }),
        );
      }),
    },
  );
  await const AuthStorage().writeOthers(IList(others));
  if (parentalPin != null) {
    await SecureStorage.instance.write(
      key: kParentalPinStorageKey,
      value: jsonEncode(StoredParentalPin.create(parentalPin).toJson()),
    );
  }
  return app;
}

UserId? _activeUserId(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AccountMenuScreen)))
        .read(authControllerProvider)
        ?.user
        .id;

Future<void> _switchToBobby(WidgetTester tester) async {
  await tester.tap(find.text('testUser'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Bobby'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the account tile expands to show account switching and sign out', (tester) async {
    await tester.pumpWidget(await _makeApp(tester));
    await tester.pumpAndSettle();

    expect(find.text('testUser'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    // Always there, unlike the switching.
    expect(find.text('Sign out'), findsOneWidget);
    for (final label in ['Bobby', 'Add account']) {
      expect(find.text(label), findsNothing, reason: label);
    }

    await tester.tap(find.text('testUser'));
    await tester.pumpAndSettle();

    for (final label in ['Bobby', 'Add account']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }

    await tester.tap(find.text('testUser'));
    await tester.pumpAndSettle();

    expect(find.text('Add account'), findsNothing);
  });

  testWidgets('has the preferences of the account, not the settings of the app', (tester) async {
    await tester.pumpWidget(await _makeApp(tester));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.manage_accounts_outlined), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
  });

  group('signed out', () {
    final requests = <String?>[];
    setUp(requests.clear);

    Future<void> pumpSignedOut(
      WidgetTester tester, {
      required FlutterAppAuth appAuth,
      List<AuthUser> others = const [],
    }) async {
      await tester.pumpWidget(
        await _makeApp(tester, authUser: null, others: others, appAuth: appAuth),
      );
      await tester.pumpAndSettle();
    }

    /// Closes the registration page without coming back to the app, then signs in as Bobby.
    FakeFlutterAppAuth closedRegistration() => FakeFlutterAppAuth((request) async {
      final path = Uri.parse(request.serviceConfiguration!.authorizationEndpoint).path;
      requests.add(path);
      if (path == '/signup') throw userCancelled();
      return tokenResponse(accessToken: _bobby.token);
    });

    testWidgets('only offers to sign in and to register', (tester) async {
      await pumpSignedOut(tester, appAuth: closedRegistration());

      expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Register'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
    });

    testWidgets('still offers the other accounts', (tester) async {
      await pumpSignedOut(tester, appAuth: closedRegistration(), others: [_bobby]);
      await tester.tap(find.text('Bobby'));
      await tester.pumpAndSettle();

      expect(_activeUserId(tester), const UserId('bobby'));
    });

    testWidgets('registering signs in when the website comes back to the app', (tester) async {
      await pumpSignedOut(
        tester,
        appAuth: FakeFlutterAppAuth((request) async {
          requests.add(Uri.parse(request.serviceConfiguration!.authorizationEndpoint).path);
          return tokenResponse(accessToken: _bobby.token);
        }),
      );
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(requests, ['/signup']);
      expect(_activeUserId(tester), const UserId('bobby'));
    });

    testWidgets('offers to sign in when the registration page is closed', (tester) async {
      await pumpSignedOut(tester, appAuth: closedRegistration());
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Account created?'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      await tester.tap(find.widgetWithText(TextButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(requests, ['/signup', '/oauth']);
      expect(_activeUserId(tester), const UserId('bobby'));
    });

    testWidgets('does nothing more when the offer is refused', (tester) async {
      await pumpSignedOut(tester, appAuth: closedRegistration());
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(requests, ['/signup']);
      expect(_activeUserId(tester), isNull);
    });
  });

  testWidgets('tapping another account switches to it', (tester) async {
    await tester.pumpWidget(await _makeApp(tester));
    await tester.pumpAndSettle();

    await _switchToBobby(tester);

    expect(_activeUserId(tester), const UserId('bobby'));
  });

  testWidgets('the avatars of the accounts show the initials of their real name', (tester) async {
    await tester.pumpWidget(await _makeApp(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.text('testUser'));
    await tester.pumpAndSettle();

    expect(find.text('TU'), findsOneWidget);
    expect(find.text('RS'), findsOneWidget);
  });

  testWidgets('the account switched away from shows the real name of its profile', (tester) async {
    // A session stored without its real name, which only the profile of the account has.
    await tester.pumpWidget(await _makeApp(tester));
    // Started by the app: it gives the loaded profile to the auth controller.
    final service = ProviderScope.containerOf(tester.element(find.byType(AccountMenuScreen)))
        .read(accountServiceProvider);
    service.start();
    addTearDown(service.dispose);
    await tester.pumpAndSettle();
    expect(fakeAuthUser.realName, isNull);

    await _switchToBobby(tester);

    expect(find.text('TU'), findsOneWidget);
    expect((await const AuthStorage().readOthers()).map((a) => a.realName), ['Test User']);
  });

  group('parental PIN', () {
    testWidgets('is asked before switching away from a kid account', (tester) async {
      await tester.pumpWidget(
        await _makeApp(tester, kidTokens: {fakeAuthUser.token}, parentalPin: '1234'),
      );
      await tester.pumpAndSettle();

      await _switchToBobby(tester);
      expect(find.text('Enter the parental PIN'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '0000');
      await tester.pumpAndSettle();
      expect(find.text('Wrong PIN.'), findsOneWidget);
      expect(_activeUserId(tester), fakeAuthUser.user.id);

      await tester.enterText(find.byType(TextField), '1234');
      await tester.pumpAndSettle();
      expect(find.text('Enter the parental PIN'), findsNothing);
      expect(_activeUserId(tester), const UserId('bobby'));
    });

    testWidgets('cancelling the PIN does not switch', (tester) async {
      await tester.pumpWidget(
        await _makeApp(tester, kidTokens: {fakeAuthUser.token}, parentalPin: '1234'),
      );
      await tester.pumpAndSettle();

      await _switchToBobby(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(_activeUserId(tester), fakeAuthUser.user.id);
    });

    testWidgets('is not asked when the active account is not in kid mode', (tester) async {
      await tester.pumpWidget(await _makeApp(tester, parentalPin: '1234'));
      await tester.pumpAndSettle();

      await _switchToBobby(tester);

      expect(find.text('Enter the parental PIN'), findsNothing);
      expect(_activeUserId(tester), const UserId('bobby'));
    });

    testWidgets('is not asked without a PIN, even in kid mode', (tester) async {
      await tester.pumpWidget(await _makeApp(tester, kidTokens: {fakeAuthUser.token}));
      await tester.pumpAndSettle();

      await _switchToBobby(tester);

      expect(find.text('Enter the parental PIN'), findsNothing);
      expect(_activeUserId(tester), const UserId('bobby'));
    });
  });
}
