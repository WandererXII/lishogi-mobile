import 'package:lichess_mobile/src/service/sound_service.dart';

class FakeSoundService() implements SoundService {
  @override
  Future<void> play(Sound sound, {double? volume}) async {}

  @override
  Future<void> playCountdown({required int secondsLeft, required int period}) async {}

  @override
  Future<void> reload({required Sound preview}) async {}

  @override
  Future<void> release() async {}
}
