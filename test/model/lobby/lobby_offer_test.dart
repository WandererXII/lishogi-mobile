import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_offer.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

void main() {
  const me = UserId('me');

  User account(int rating) => User(
    id: me,
    username: 'Me',
    perfs: IMap({Perf.realTime: UserPerf(rating: rating, ratingDeviation: 50, progression: 0)}),
  );

  LobbyOffer hook([Map<String, Object> json = const {}]) => LobbyOffer.fromHookJson({
    'id': 'abcdefgh',
    'clock': '10|30',
    't': 900,
    'i': 0,
    'b': 30,
    'p': 1,
    'perf': 'realTime',
    ...json,
  });

  group('fromHookJson', () {
    test('reads an anonymous hook', () {
      final offer = hook();
      expect(offer.clock, '10|30');
      expect(offer.user, isNull);
      expect(offer.rated, isFalse);
      expect(offer.variant, Variant.standard);
      expect(offer.side, isNull);
      expect(offer.isMyHook, isFalse);
    });

    test('reads a hook with everything', () {
      final offer = hook({
        'sri': 'test-sri',
        'u': 'Veloce',
        'cc': 'JP',
        'rating': 1600,
        'prov': true,
        'ra': 1,
        'rr': '1350-1850',
        'c': 'gote',
        'variant': 'minishogi',
        'perf': 'minishogi',
      });
      expect(offer.user, const LightUser(id: UserId('veloce'), name: 'Veloce', countryCode: 'JP'));
      expect(offer.rating, 1600);
      expect(offer.provisional, isTrue);
      expect(offer.rated, isTrue);
      expect(offer.ratingRange, (1350, 1850));
      expect(offer.side, Side.gote);
      expect(offer.variant, Variant.minishogi);
      expect(offer.isMyHook, isTrue);
    });

    test('reads a hook with an increment, created on the website', () {
      expect(hook({'clock': '3+2', 'i': 2, 'b': 0}).clock, '3+2');
    });
  });

  group('actionFor', () {
    test('cancels my hook', () {
      expect(hook({'sri': 'test-sri'}).actionFor(null, null), LobbyOfferAction.cancel);
      expect(hook({'sri': 'test-sri', 'u': 'Me'}).actionFor(me, null), LobbyOfferAction.cancel);
    });

    test('cannot join my hook from another device', () {
      expect(hook({'u': 'Me'}).actionFor(me, null), LobbyOfferAction.unjoinable);
    });

    test('anonymous users only join each other', () {
      expect(hook().actionFor(null, null), LobbyOfferAction.join);
      expect(hook({'u': 'Veloce'}).actionFor(null, null), LobbyOfferAction.unjoinable);
    });

    test('depends on the rating range', () {
      final offer = hook({'u': 'Veloce', 'rr': '1400-1600'});
      expect(offer.actionFor(me, account(1500)), LobbyOfferAction.join);
      expect(offer.actionFor(me, account(1700)), LobbyOfferAction.unjoinable);
    });

    test('correspondence seeks', () {
      LobbyOffer seek(String user) => LobbyOffer.fromSeekJson({
        'id': 'abcdefgh',
        'username': user,
        'rating': 1500,
        'mode': 1,
        'days': 3,
        'perf': 'correspondence',
      });
      expect(seek('Me').actionFor(me, account(1500)), LobbyOfferAction.cancel);
      expect(seek('Veloce').actionFor(me, account(1500)), LobbyOfferAction.join);
      expect(seek('Veloce').actionFor(null, null), LobbyOfferAction.unjoinable);
    });
  });

  group('isReadyFor', () {
    const anonymousPreset = GameSeek(clock: ClockConfig.defaultSetup, rated: false);
    const preset = GameSeek(
      clock: ClockConfig.defaultSetup,
      rated: true,
      ratingRange: (1250, 1750),
    );
    final rated = {'u': 'Veloce', 'ra': 1, 'rating': 1600};

    test('anonymous', () {
      expect(hook().isReadyFor(anonymousPreset, null, null), isTrue);
      expect(hook({'clock': '10|0'}).isReadyFor(anonymousPreset, null, null), isFalse);
      expect(hook({'sri': 'test-sri'}).isReadyFor(anonymousPreset, null, null), isFalse);
      expect(hook({'c': 'sente'}).isReadyFor(anonymousPreset, null, null), isFalse);
      expect(hook({'handicap': 'x'}).isReadyFor(anonymousPreset, null, null), isFalse);
      expect(
        hook({'variant': 'minishogi', 'perf': 'minishogi'}).isReadyFor(anonymousPreset, null, null),
        isFalse,
      );
    });

    test('signed in', () {
      final user = account(1500);
      expect(hook(rated).isReadyFor(preset, me, user), isTrue);
      expect(hook().isReadyFor(preset, me, user), isFalse);
      expect(hook({...rated, 'ra': 0}).isReadyFor(preset, me, user), isFalse);
      expect(hook({...rated, 'rating': 1800}).isReadyFor(preset, me, user), isFalse);
      expect(hook({...rated, 'rr': '1550-1700'}).isReadyFor(preset, me, user), isFalse);
      expect(hook({...rated, 'u': 'Me'}).isReadyFor(preset, me, user), isFalse);
    });
  });
}
