import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the assets have the sounds of all themes', () async {
    final paths = {
      for (final theme in SoundTheme.values)
        for (final clockTheme in ClockSoundTheme.values)
          for (final sound in Sound.values) ?sound.assetPath(theme, clockTheme),
    };
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(manifest.listAssets().where((path) => path.startsWith('assets/sounds/')).toSet(), paths);
  });

  test('a silent clock has no sound', () {
    expect(Sound.byoyomi.assetPath(SoundTheme.shogi, ClockSoundTheme.silent), isNull);
    expect(Sound.move.assetPath(SoundTheme.shogi, ClockSoundTheme.silent), isNotNull);
  });

  group('countdown', () {
    /// The sounds of a whole period, by the seconds left.
    Map<int, Sound> sounds(ClockSoundTheme theme, int period) => {
      for (var left = period; left >= 0; left--)
        left: ?Sound.countdown(theme, secondsLeft: left, period: period),
    };

    test('ticks in the last three seconds', () {
      expect(sounds(ClockSoundTheme.system, 30), {3: Sound.tick, 2: Sound.tick, 1: Sound.tick});
      expect(sounds(ClockSoundTheme.silent, 30), isEmpty);
    });

    test('tells the seconds left in English', () {
      expect(sounds(ClockSoundTheme.english, 30), {
        20: Sound.seconds20,
        10: Sound.count10,
        9: Sound.count9,
        8: Sound.count8,
        7: Sound.count7,
        6: Sound.count6,
        5: Sound.count5,
        4: Sound.count4,
        3: Sound.count3,
        2: Sound.count2,
        1: Sound.count1,
      });
    });

    test('tells the seconds spent in Japanese', () {
      expect(sounds(ClockSoundTheme.shogiSage, 30), {
        20: Sound.seconds10,
        10: Sound.seconds20,
        9: Sound.count1,
        8: Sound.count2,
        7: Sound.count3,
        6: Sound.count4,
        5: Sound.count5,
        4: Sound.count6,
        3: Sound.count7,
        2: Sound.count8,
        1: Sound.count9,
        0: Sound.count10,
      });
    });

    test('has no words for more than fifty seconds', () {
      expect(sounds(ClockSoundTheme.english, 90)[60], isNull);
      expect(sounds(ClockSoundTheme.shogiSage, 90)[30], isNull);
      expect(sounds(ClockSoundTheme.shogiSage, 90)[40], Sound.seconds50);
    });
  });
}
