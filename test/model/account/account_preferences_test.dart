import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../binding.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_container.dart';
import '../../test_helpers.dart';
import '../auth/fake_auth_storage.dart';

/// Builds a valid `/api/account/preferences` server response, with a `zen` value that tests can change
/// to assert parsing and refetching.
String prefsResponse({int zen = 0}) =>
    '''
{
  "prefs": {
    "takeback": 3,
    "moretime": 3,
    "clockTenths": 1,
    "clockSound": true,
    "premove": true,
    "follow": true,
    "challenge": 4,
    "message": 3,
    "submitMove": 4,
    "confirmResign": 1,
    "studyInvite": 3,
    "notation": 1,
    "zen": $zen
  }
}
''';

void main() {
  group('AccountPrefState serialization', () {
    test('round-trips local preferences through JSON storage', () {
      final prefs = defaultAccountPreferences.copyWith(
        notation: MoveNotation.japanese,
        clockSound: const BooleanPref(false),
      );

      // Encode the way local storage does, then inspect the primitive JSON.
      final json = jsonDecode(jsonEncode(prefs.toJson())) as Map<String, dynamic>;

      // Enums serialize to their integer value, booleans to JSON booleans.
      expect(json['notation'], MoveNotation.japanese.name);
      expect(json['clockSound'], isFalse);

      final decoded = AccountPrefState.fromJson(json);

      expect(decoded.notation, MoveNotation.japanese);
      expect(decoded.clockSound.value, isFalse);
    });

    test('falls back to defaults on malformed json', () {
      expect(AccountPrefState.fromJson({'zen': 'not-an-int'}), defaultAccountPreferences);
    });
  });

  group('AccountPreferences when signed out', () {
    test('uses local defaults when nothing is stored', () async {
      final container = await makeContainer();

      final prefs = await container.read(accountPreferencesProvider.future);

      expect(prefs, defaultAccountPreferences);
    });

    test('loads persisted local preferences', () async {
      final binding = TestLichessBinding.ensureInitialized();
      final stored = defaultAccountPreferences.copyWith(
        takeback: Takeback.casual,
        notation: MoveNotation.japanese,
        clockSound: const BooleanPref(false),
        submitMove: SubmitMove.correspondenceAndUnlimited,
      );
      await binding.setInitialSharedPreferencesValues({
        PrefCategory.account.storageKey: jsonEncode(stored.toJson()),
      });

      final container = await makeContainer();

      final prefs = await container.read(accountPreferencesProvider.future);

      expect(prefs.takeback, Takeback.casual);
      expect(prefs.notation, MoveNotation.japanese);
      expect(prefs.clockSound.value, isFalse);
      expect(prefs.submitMove, SubmitMove.correspondenceAndUnlimited);
    });

    test('falls back to defaults when stored local preferences are corrupt', () async {
      final binding = TestLichessBinding.ensureInitialized();
      await binding.setInitialSharedPreferencesValues({
        PrefCategory.account.storageKey: 'not valid json {',
      });

      final container = await makeContainer();

      final prefs = await container.read(accountPreferencesProvider.future);

      expect(prefs, defaultAccountPreferences);
    });

    test('setting a preference updates the in-memory state without any network call', () async {
      final requests = <http.BaseRequest>[];
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() {
              return MockClient((request) async {
                requests.add(request);
                return http.Response('', 200);
              });
            });
          }),
        },
      );

      await container.read(accountPreferencesProvider.future);
      await container.read(accountPreferencesProvider.notifier).setNotation(MoveNotation.japanese);

      final prefs = await container.read(accountPreferencesProvider.future);
      expect(prefs.notation, MoveNotation.japanese);
      expect(requests, isEmpty);
    });

    test('setting a preference persists it to local storage', () async {
      final container = await makeContainer();

      await container.read(accountPreferencesProvider.future);
      await container.read(accountPreferencesProvider.notifier).setClockTenths(ClockTenths.always);

      final stored = testBinding.sharedPreferences.getString(PrefCategory.account.storageKey);
      expect(stored, isNotNull);

      final decoded = AccountPrefState.fromJson(jsonDecode(stored!) as Map<String, dynamic>);
      expect(decoded.clockTenths, ClockTenths.always);
    });

    test('local settings feed public preference providers', () async {
      final container = await makeContainer();

      await container.read(accountPreferencesProvider.notifier).setNotation(MoveNotation.japanese);
      await container
          .read(accountPreferencesProvider.notifier)
          .setClockSound(const BooleanPref(false));
      await container.read(accountPreferencesProvider.notifier).setClockTenths(ClockTenths.always);

      expect(container.read(moveNotationProvider), MoveNotation.japanese);
      expect(await container.read(clockSoundProvider.future), isFalse);
      expect(await container.read(clockTenthsProvider.future), ClockTenths.always);
    });
  });

  group('AccountPreferences when signed in', () {
    test('fetches preferences from the server', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/account/preferences') {
          return mockResponse(prefsResponse(), 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );

      final prefs = await container.read(accountPreferencesProvider.future);

      expect(prefs.notation, MoveNotation.kawasaki);
      expect(prefs.challenge, Challenge.always);
      expect(prefs.submitMove, SubmitMove.correspondence);
    });

    test('falls back to defaults when the server request fails', () async {
      final mockClient = MockClient((request) => mockResponse('', 500));

      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );

      final prefs = await container.read(accountPreferencesProvider.future);

      expect(prefs, defaultAccountPreferences);
    });

    test('setting a preference posts it to the server and refetches', () async {
      final requests = <http.Request>[];
      var storedZen = 0;
      final mockClient = MockClient((request) {
        if (request.method == 'GET' && request.url.path == '/api/account/preferences') {
          return mockResponse(prefsResponse(zen: storedZen), 200);
        }
        if (request.method == 'POST' && request.url.path == '/api/account/preferences/zen') {
          requests.add(request);
          // The server now reflects the new value on the next fetch.
          storedZen = Zen.yes.value;
          return mockResponse('{"ok": true}', 200);
        }
        return mockResponse('', 404);
      });

      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );

      final initial = await container.read(accountPreferencesProvider.future);
      expect(initial.zenMode, Zen.no);

      await container.read(accountPreferencesProvider.notifier).setZen(Zen.yes);

      // The setter posted the form-encoded value to the server.
      expect(requests, hasLength(1));
      expect(requests.single.bodyFields['zen'], Zen.yes.toFormData);

      // invalidateSelf triggered a refetch that now returns the updated value.
      final updated = await container.read(accountPreferencesProvider.future);
      expect(updated.zenMode, Zen.yes);
    });

    test('sends the notation by its id', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) {
        if (request.method == 'POST') requests.add(request);
        return mockResponse(request.method == 'GET' ? prefsResponse() : '', 200);
      });

      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );
      await container.read(accountPreferencesProvider.future);
      await container.read(accountPreferencesProvider.notifier).setNotation(MoveNotation.yorozuya);

      expect(requests.single.url.path, '/api/account/preferences/notation');
      expect(requests.single.bodyFields, {'notation': '6'});
    });
  });

  group('SubmitMove', () {
    test('applies to the time controls the server names', () {
      bool isEnabled(SubmitMove pref, {bool isRealTime = false, bool hasDaysPerTurn = false}) =>
          pref.isEnabledFor(isRealTime: isRealTime, hasDaysPerTurn: hasDaysPerTurn);

      expect(isEnabled(SubmitMove.never, hasDaysPerTurn: true), isFalse);
      expect(isEnabled(SubmitMove.correspondence, hasDaysPerTurn: true), isTrue);
      expect(isEnabled(SubmitMove.correspondence), isFalse);
      expect(isEnabled(SubmitMove.correspondenceAndUnlimited), isTrue);
      expect(isEnabled(SubmitMove.correspondenceAndUnlimited, isRealTime: true), isFalse);
      expect(isEnabled(SubmitMove.always, isRealTime: true), isTrue);
    });
  });
}
