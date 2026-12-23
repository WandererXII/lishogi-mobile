import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:logging/logging.dart';
import 'package:sound_effect/sound_effect.dart';

/// Maximum number of concurrent sounds that can be played.
const _kMaxConcurrentStreams = 2;

final _soundEffectPlugin = SoundEffect();

final _logger = Logger('SoundService');

/// The kinds of sounds, each with its own set of files.
enum _SoundCategory() {
  /// Sounds of the [SoundTheme] in use.
  system,

  /// Sounds of the [ClockSoundTheme] in use.
  clock,

  /// Sounds that are the same in all themes.
  misc,
}

/// The sounds of the app, with the names of their files in `assets/sounds`.
enum Sound(final _SoundCategory _category, final String _file) {
  move(.system, 'move'),
  capture(.system, 'capture'),
  notify(.system, 'generic-notify'),
  victory(.system, 'victory'),
  defeat(.system, 'defeat'),
  draw(.system, 'draw'),
  error(.system, 'error'),
  confirmation(.system, 'confirmation'),
  berserk(.system, 'berserk'),

  lowTime(.clock, 'low-time'),
  byoyomi(.clock, 'byoyomi'),

  /// The countdown of [ClockSoundTheme.system], the other sets speak.
  tick(.clock, 'tick'),
  count1(.clock, '1'),
  count2(.clock, '2'),
  count3(.clock, '3'),
  count4(.clock, '4'),
  count5(.clock, '5'),
  count6(.clock, '6'),
  count7(.clock, '7'),
  count8(.clock, '8'),
  count9(.clock, '9'),
  count10(.clock, '10'),
  seconds10(.clock, '10s'),
  seconds20(.clock, '20s'),
  seconds30(.clock, '30s'),
  seconds40(.clock, '40s'),
  seconds50(.clock, '50s'),

  clockPress(.misc, 'clock-press'),
  stormWrong(.misc, 'storm-wrong'),
  stormEnd(.misc, 'storm-end'),
  learnStageStart(.misc, 'learn-koto-start'),
  learnStageEnd(.misc, 'learn-koto-end'),
  learnLevelEnd(.misc, 'practice-victory'),
  learnFailure(.misc, 'practice-failure');

  static const _counts = [
    count1,
    count2,
    count3,
    count4,
    count5,
    count6,
    count7,
    count8,
    count9,
    count10,
  ];

  static const _tens = [seconds10, seconds20, seconds30, seconds40, seconds50];

  /// The sound to play when [secondsLeft] seconds are left in a byoyomi period of [period] seconds,
  /// like the web client.
  static Sound? countdown(ClockSoundTheme theme, {required int secondsLeft, required int period}) {
    if (secondsLeft >= period || secondsLeft < 0) return null;
    final seconds = theme.countsUp ? period - secondsLeft : secondsLeft;
    return switch (theme) {
      .silent => null,
      .system => secondsLeft >= 1 && secondsLeft <= 3 ? tick : null,
      _ when theme.countsUp && secondsLeft < 10 => _counts[9 - secondsLeft],
      _ when !theme.countsUp && secondsLeft <= 10 =>
        secondsLeft > 0 ? _counts[secondsLeft - 1] : null,
      _ => seconds % 10 == 0 && seconds <= 50 ? _tens[seconds ~/ 10 - 1] : null,
    };
  }

  /// The path of the sound in the assets, `null` if the clock theme does not have it.
  String? assetPath(SoundTheme theme, ClockSoundTheme clockTheme) {
    final directory = switch (_category) {
      .system => theme.path,
      .misc => 'misc',
      .clock when clockTheme == .silent => null,
      .clock when this == tick && clockTheme != .system => null,
      .clock when clockTheme == .system && (_counts.contains(this) || _tens.contains(this)) => null,
      .clock => clockTheme.path,
    };
    return directory == null ? null : 'assets/sounds/$directory/$_file.mp3';
  }
}

/// A provider for [SoundService].
final soundServiceProvider = Provider<SoundService>((Ref ref) {
  final service = SoundService(ref);
  ref.onDispose(() => service.release());
  return service;
}, name: 'SoundServiceProvider');

final _linuxSoundPlayer = _LinuxSoundPlayer();

/// Linux audio player using system audio backends (pw-play, paplay, or aplay).
class _LinuxSoundPlayer() {
  final Map<String, String> _soundPaths = {};
  String? _playerCmd;

  void initialize() {
    if (_hasCmd('pw-play')) {
      _playerCmd = 'pw-play';
    } else if (_hasCmd('paplay')) {
      _playerCmd = 'paplay';
    } else if (_hasCmd('aplay')) {
      _playerCmd = 'aplay';
    }
  }

  bool _hasCmd(String cmd) {
    if (File('/usr/bin/$cmd').existsSync() || File('/usr/local/bin/$cmd').existsSync()) {
      return true;
    }
    try {
      final res = Process.runSync('which', [cmd]);
      return res.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  Future<void> load(String soundId, String fullPath) async {
    try {
      final tmpDir = Directory('${Directory.systemTemp.path}/lishogi_sounds');
      if (!tmpDir.existsSync()) {
        tmpDir.createSync(recursive: true);
      }
      final destFile = File('${tmpDir.path}/${fullPath.replaceAll('/', '_')}');
      if (!destFile.existsSync()) {
        final byteData = await rootBundle.load(fullPath);
        await destFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      }
      _soundPaths[soundId] = destFile.path;
    } catch (e) {
      _logger.warning('Failed to cache Linux sound $soundId ($fullPath):', e);
    }
  }

  void play(String soundId, {double volume = 1.0}) {
    final filePath = _soundPaths[soundId];
    if (filePath == null || _playerCmd == null) return;

    final vol = volume.clamp(0.0, 1.0);
    if (_playerCmd == 'pw-play') {
      Process.start('pw-play', ['--volume=$vol', filePath]);
    } else if (_playerCmd == 'paplay') {
      final paVol = (vol * 65536).toInt();
      Process.start('paplay', ['--volume=$paVol', filePath]);
    } else {
      Process.start(_playerCmd!, [filePath]);
    }
  }

  void release() {
    _soundPaths.clear();
  }
}

/// Loads the sounds of the themes in [prefs].
Future<void> _loadSounds(GeneralPrefs prefs, Iterable<Sound> sounds) async {
  await Future.wait([
    for (final sound in sounds)
      if (sound.assetPath(prefs.soundTheme, prefs.clockSoundTheme) case final path?)
        if (Platform.isLinux)
          _linuxSoundPlayer.load(sound.name, path)
        else
          _soundEffectPlugin.load(sound.name, path),
  ]);
}

/// Service to play game sounds.
class SoundService(final Ref _ref) {
  /// Initialize the sound service.
  ///
  /// This will load the sounds from assets and make them ready to be played.
  /// This should be called once when the app starts.
  static Future<void> initialize() async {
    try {
      final stored = LichessBinding.instance.sharedPreferences.getString(
        PrefCategory.general.storageKey,
      );
      final prefs = stored != null
          ? GeneralPrefs.fromJson(jsonDecode(stored) as Map<String, dynamic>)
          : GeneralPrefs.defaults;
      if (Platform.isLinux) {
        _linuxSoundPlayer.initialize();
      } else {
        await _soundEffectPlugin.initialize(maxStreams: _kMaxConcurrentStreams);
      }
      await _loadSounds(prefs, Sound.values);
    } catch (e, st) {
      _logger.warning('Failed to initialize sound service:', e, st);
    }
  }

  /// Play the given sound if sound is enabled.
  Future<void> play(Sound sound, {double volume = 1.0}) async {
    assert((volume >= 0.0) && (volume <= 1.0));
    final prefs = _ref.read(generalPreferencesProvider);
    final finalVolume = prefs.masterVolume * volume;
    if (!prefs.isSoundEnabled ||
        finalVolume == 0.0 ||
        sound.assetPath(prefs.soundTheme, prefs.clockSoundTheme) == null) {
      return;
    }
    if (Platform.isLinux) {
      _linuxSoundPlayer.play(sound.name, volume: finalVolume);
    } else {
      _soundEffectPlugin.play(sound.name, volume: finalVolume);
    }
  }

  /// Plays the countdown of a byoyomi period of [period] seconds, when [secondsLeft] are left.
  Future<void> playCountdown({required int secondsLeft, required int period}) async {
    final theme = _ref.read(generalPreferencesProvider).clockSoundTheme;
    final sound = Sound.countdown(theme, secondsLeft: secondsLeft, period: period);
    if (sound != null) await play(sound);
  }

  /// Loads the sounds of the themes in the preferences again, once they have changed.
  ///
  /// The [preview] is loaded first, and played.
  Future<void> reload({required Sound preview}) async {
    final prefs = _ref.read(generalPreferencesProvider);
    if (Platform.isLinux) {
      _linuxSoundPlayer.release();
    } else {
      await _soundEffectPlugin.release();
      await _soundEffectPlugin.initialize(maxStreams: _kMaxConcurrentStreams);
    }
    await _loadSounds(prefs, [preview]);
    play(preview);
    await _loadSounds(prefs, Sound.values.where((sound) => sound != preview));
  }

  Future<void> release() async {
    if (Platform.isLinux) {
      _linuxSoundPlayer.release();
    } else {
      await _soundEffectPlugin.release();
    }
  }
}
