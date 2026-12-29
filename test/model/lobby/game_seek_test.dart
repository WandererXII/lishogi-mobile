import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/game_setup_preferences.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

import '../auth/fake_auth_storage.dart';

void main() {
  group('GameSeek.requestBody', () {
    test('sends one period without byoyomi, as the website does', () {
      const seek = GameSeek(clock: ClockConfig(600), rated: false);

      expect(seek.requestBody, containsPair('byoyomi', '0'));
      expect(seek.requestBody, containsPair('periods', '1'));
    });

    test('sends the periods of the byoyomi', () {
      const seek = GameSeek(clock: ClockConfig(600, byoyomi: 30, periods: 3), rated: false);

      expect(seek.requestBody, containsPair('byoyomi', '30'));
      expect(seek.requestBody, containsPair('periods', '3'));
    });
  });

  group('GameSeek.preset', () {
    final me = AuthUser(user: fakeAuthUser.user, token: 'token');

    test('is casual, for anybody, when logged out', () {
      expect(
        GameSeek.preset(clock: const ClockConfig(300)),
        const GameSeek(clock: ClockConfig(300), rated: false),
      );
    });

    test('is rated, for opponents around the rating of the user', () {
      User account(int rating) => User(
        id: me.user.id,
        username: me.user.name,
        perfs: IMap({
          Perf.realTime: UserPerf(rating: rating, ratingDeviation: 50, progression: 0),
          Perf.correspondence: const UserPerf(rating: 1900, ratingDeviation: 50, progression: 0),
        }),
      );

      final clock = GameSeek.preset(clock: const ClockConfig(300), me: me, account: account(1500));
      expect(clock.rated, isTrue);
      expect(clock.ratingRange, (1250, 1750));
      expect(GameSeek.preset(days: 3, me: me, account: account(1500)).ratingRange, (1650, 2150));
      expect(
        GameSeek.preset(clock: const ClockConfig(300), me: me, account: account(500)).ratingRange,
        (kMinRating, 750),
      );
    });
  });

  test('forgets the recent games with an increment, which the app no longer creates', () {
    const seeks = [
      GameSeek(clock: ClockConfig(180, increment: 2), rated: true),
      GameSeek(clock: ClockConfig(300), rated: true),
    ];
    final json = jsonDecode(jsonEncode(RecentGameSeekPrefs(seeks: seeks.lock)));

    expect(RecentGameSeekPrefs.fromJson(json as Map<String, dynamic>).seeks, [seeks.last]);
  });
}
