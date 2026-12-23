import 'package:flutter_appauth/flutter_appauth.dart';

/// Fake [FlutterAppAuth] that returns a canned token response (or throws) instead of opening a real
/// browser session and performing the OAuth code exchange.
class FakeFlutterAppAuth(
  final Future<AuthorizationTokenResponse> Function(AuthorizationTokenRequest request) onAuthorize,
) implements FlutterAppAuth {
  @override
  Future<AuthorizationTokenResponse> authorizeAndExchangeCode(AuthorizationTokenRequest request) =>
      onAuthorize(request);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthorizationTokenResponse tokenResponse({String? accessToken = 'test-token'}) =>
    AuthorizationTokenResponse(accessToken, null, null, null, 'Bearer', null, null, null);

FlutterAppAuthUserCancelledException userCancelled() => FlutterAppAuthUserCancelledException(
  code: 'user_cancelled',
  platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
);
