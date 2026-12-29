import 'dart:convert';

import 'package:dartshogi/dartshogi.dart' show Rule;
import 'package:dynamic_system_colors/test_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/init.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

import 'binding.dart';

// ignore: deprecated_member_use
final _corePalette = CorePalette.of(0xFF6750A4);

BoardPrefs? _storedBoardPrefs() {
  final stored = testBinding.sharedPreferences.getString(PrefCategory.board.storageKey);
  return stored != null ? BoardPrefs.fromJson(jsonDecode(stored) as Map<String, dynamic>) : null;
}

void main() {
  TestLichessBinding.ensureInitialized();

  setUp(() {
    addTearDown(testBinding.reset);
    addTearDown(() async {
      DynamicColorTestingUtils.setMockDynamicColors();
      await loadSystemColors();
    });
  });

  test('a failure of the secure storage does not break its warm-up', () async {
    const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var reads = 0;
    messenger.setMockMethodCallHandler(channel, (_) {
      reads++;
      throw PlatformException(code: 'keystore');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await warmUpSecureStorage();

    expect(reads, 1);
  });

  group('initializePreferences', () {
    test('sets the system board theme on first run when system colors are available', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      DynamicColorTestingUtils.setMockDynamicColors(corePalette: _corePalette);
      await loadSystemColors();

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isTrue);
      expect(_storedBoardPrefs()?.boardTheme, BoardTheme.system);
    });

    test('keeps the default board theme on first run without system colors', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      DynamicColorTestingUtils.setMockDynamicColors();
      await loadSystemColors();

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isTrue);
      expect(_storedBoardPrefs(), isNull);
    });

    test('board preferences stored with settings that were removed still load', () {
      final prefs = BoardPrefs.fromJson({
        ...BoardPrefs.defaults.copyWith(boardTheme: BoardTheme.blue).toJson(),
        'dimInDarkMode': true,
        'brightness': 0.5,
        'contrast': 1.5,
        'hue': 90.0,
      });
      expect(prefs, BoardPrefs.defaults.copyWith(boardTheme: BoardTheme.blue));
    });

    test('board preferences stored before the zoom are migrated', () {
      final old = {...BoardPrefs.defaults.toJson(), 'showBorder': false, 'coordinates': false}
        ..remove('twoFingerZoom');

      // The border was hidden by default, while hiding the coordinates was a choice.
      final prefs = BoardPrefs.fromJson({...old, 'moveOnRelease': false});
      expect(prefs, BoardPrefs.defaults.copyWith(coordinates: false));
      expect(prefs.twoFingerZoom, TwoFingerZoom.chushogi);
      // The boards that can be zoomed play the moves on release.
      expect(BoardPrefs.fromJson({...old, 'moveOnRelease': true}).twoFingerZoom, TwoFingerZoom.all);
      // Then the choices of the user are kept.
      final hidden = prefs.copyWith(showBorder: false);
      expect(BoardPrefs.fromJson(hidden.toJson()), hidden);
    });

    test('the border and the coordinates are shown by default, for all the variants', () {
      for (final rule in Rule.values) {
        final settings = BoardPrefs.fromJson(const {
          'hapticFeedback': true,
          'showLegalMoves': true,
          'boardHighlights': true,
          'coordinates': true,
          'pieceAnimation': true,
        }).toBoardSettings(rule: rule);
        expect(settings.enableBorder, isTrue);
        expect(settings.enableCoordinates, isTrue);
        expect(BoardPrefs.defaults.toBoardSettings(rule: rule), settings);
      }
    });

    test('leaves the stored board preferences of existing installs untouched', () async {
      final stored = jsonEncode(BoardPrefs.defaults.copyWith(boardTheme: BoardTheme.blue).toJson());
      await testBinding.setInitialSharedPreferencesValues({
        'first_run': false,
        PrefCategory.board.storageKey: stored,
      });
      // System colors must not override a board theme chosen by the user.
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      DynamicColorTestingUtils.setMockDynamicColors(corePalette: _corePalette);
      await loadSystemColors();

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isFalse);
      expect(testBinding.sharedPreferences.getString(PrefCategory.board.storageKey), stored);
    });
  });
}
