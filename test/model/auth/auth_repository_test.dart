import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/auth/auth_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_container.dart';
import '../../test_helpers.dart';
import 'fake_app_auth.dart';

const _accountResponse =
    '{"id":"test","username":"test","createdAt":1290415680000,"seenAt":1290415680000,"perfs":{}}';

MockClient accountClient() => MockClient((request) {
  switch (request.url.path) {
    case '/api/account':
      return mockResponse(_accountResponse, 200);
    default:
      return mockResponse('', 404);
  }
});

Future<ProviderContainer> appAuthContainer(MockClient mockClient, FlutterAppAuth appAuth) {
  return makeContainer(
    overrides: {
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(() => mockClient);
      }),
      appAuthProvider: appAuthProvider.overrideWith((ref) => appAuth),
    },
  );
}

void main() {
  group('AuthRepository.signIn', () {
    test('returns the authenticated user on success', () async {
      final container = await appAuthContainer(
        accountClient(),
        FakeFlutterAppAuth((request) async => tokenResponse()),
      );
      final authUser = await container.read(authRepositoryProvider).signIn();

      expect(authUser.token, 'test-token');
      expect(authUser.user.name, 'test');
    });

    test('requests the custom-scheme redirect URI', () async {
      String? redirectUrl;
      final container = await appAuthContainer(
        accountClient(),
        FakeFlutterAppAuth((request) async {
          redirectUrl = request.redirectUrl;
          return tokenResponse();
        }),
      );
      await container.read(authRepositoryProvider).signIn();

      expect(redirectUrl, kOAuthRedirectUri);
      expect(redirectUrl, startsWith('org.lishogi.mobile://'));
    });

    test('registers on the page of the website, with the parameters of the sign in', () async {
      final endpoints = <String?>[];
      final redirects = <String>{};
      final container = await appAuthContainer(
        accountClient(),
        FakeFlutterAppAuth((request) async {
          endpoints.add(request.serviceConfiguration?.authorizationEndpoint);
          redirects.add(request.redirectUrl);
          return tokenResponse();
        }),
      );
      final repository = container.read(authRepositoryProvider);
      await repository.signIn(register: true);
      await repository.signIn();

      expect(endpoints, [lichessUri('/signup').toString(), lichessUri('/oauth').toString()]);
      expect(redirects, {kOAuthRedirectUri});
    });

    test('throws SignInCancelledException when the user cancels the auth session', () async {
      final container = await appAuthContainer(
        accountClient(),
        FakeFlutterAppAuth((request) async => throw userCancelled()),
      );

      await expectLater(
        container.read(authRepositoryProvider).signIn(),
        throwsA(isA<SignInCancelledException>()),
      );
    });

    test('rethrows non-cancellation errors', () async {
      final container = await appAuthContainer(
        accountClient(),
        FakeFlutterAppAuth((request) async => throw Exception('authorization failed')),
      );

      await expectLater(
        container.read(authRepositoryProvider).signIn(),
        throwsA(
          isA<Exception>().having(
            (e) => e,
            'is not a cancellation',
            isNot(isA<SignInCancelledException>()),
          ),
        ),
      );
    });

    test('throws when no access token is returned', () async {
      final container = await appAuthContainer(
        accountClient(),
        FakeFlutterAppAuth((request) async => tokenResponse(accessToken: null)),
      );

      await expectLater(container.read(authRepositoryProvider).signIn(), throwsA(isA<Exception>()));
    });
  });
}
