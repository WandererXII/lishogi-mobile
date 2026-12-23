import 'package:lichess_mobile/src/model/clock/side_clock.dart';

/// How long before a second is over it is announced, for the sound to be heard in time.
const _announcementLead = Duration(milliseconds: 400);

/// Tells when to announce the seconds left in a byoyomi period, like the web client.
class ByoyomiCountdown() {
  int? _period;
  int? _secondsLeft;

  /// Returns the seconds left in the byoyomi period of the running [clock], or `null` if the player
  /// is not in byoyomi or if they were announced already.
  int? update(SideClock clock) {
    if (!clock.isInByoyomi) return null;
    if (clock.spentPeriods != _period) {
      reset();
      _period = clock.spentPeriods;
    }
    final secondsLeft =
        ((clock.timeLeft - _announcementLead).inMicroseconds / Duration.microsecondsPerSecond)
            .floor() +
        1;
    if (_secondsLeft case final announced? when secondsLeft >= announced) return null;
    return _secondsLeft = secondsLeft;
  }

  /// Starts over, when another player starts to think.
  void reset() {
    _period = null;
    _secondsLeft = null;
  }
}
