import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('ChallengeRepository', () {
    test('list', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/challenge') {
          return mockResponse(challengesList, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(challengeRepositoryProvider);
      final result = await repo.list();

      expect(result.inward, isA<IList<Challenge>>());
      expect(result.outward, isA<IList<Challenge>>());
      expect(result.inward.single.direction, ChallengeDirection.inward);
      expect(result.outward.single.direction, ChallengeDirection.outward);
    });

    test('show', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/challenge/H9fIRZUk') {
          return mockResponse(challenge, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(challengeRepositoryProvider);
      final result = await repo.show(const ChallengeId('H9fIRZUk'));

      expect(result.clock, const ClockConfig(600, byoyomi: 30, periods: 2));
      expect(result.variant, Variant.standard);
      expect(result.challenger?.user.name, 'Bot1');
      expect(result.destUser?.user.countryCode, 'JP');
      expect(result.socketVersion, 3);
    });

    test('create open challenge', () async {
      var acceptCalled = false;
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/challenge/open') {
          return mockResponse(challenge, 200);
        }

        // When creating an open challenge, request should be immediately accepted with the chosen color.
        if (request.url.path == '/challenge/H9fIRZUk/accept') {
          expect(request.url.queryParameters['color'], equals('gote'));
          acceptCalled = true;
          return mockResponse('', 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(challengeRepositoryProvider);
      final result = await repo.create(
        const ChallengeRequest(
          destUser: null,
          variant: Variant.standard,
          timeControl: ChallengeTimeControlType.clock,
          rated: false,
          sideChoice: SideChoice.gote,
        ),
      );

      expect(result, isA<Challenge>());
      expect(acceptCalled, isTrue);
    });

    test('accept gives the id to play the game', () async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/challenge/H9fIRZUk/accept') {
          expect(request.headers['Accept'], 'application/json');
          return mockResponse('{"game": {"id": "H9fIRZUk"}, "player": {"id": "abcd"}}', 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final fullId = await container
          .read(challengeRepositoryProvider)
          .accept(const ChallengeId('H9fIRZUk'));

      expect(fullId, const GameFullId('H9fIRZUkabcd'));
    });

    test('tells the side of the reader, whoever sent the challenge', () async {
      final mockClient = MockClient((request) {
        return mockResponse(challengesList.replaceAll('"color": "random"', '"color": "gote"'), 200);
      });

      final container = await lichessClientContainer(mockClient);
      final result = await container.read(challengeRepositoryProvider).list();

      expect(result.inward.single.mySide, Side.sente);
      expect(result.outward.single.mySide, Side.gote);
    });

    test('reads why a challenge was declined', () async {
      final mockClient = MockClient((request) {
        return mockResponse(
          challenge
              .replaceFirst('"created"', '"declined"')
              .replaceFirst('"rated"', '"declineReasonKey": "tooFast", "rated"'),
          200,
        );
      });

      final container = await lichessClientContainer(mockClient);
      final result = await container
          .read(challengeRepositoryProvider)
          .show(const ChallengeId('H9fIRZUk'));

      expect(result.status, ChallengeStatus.declined);
      expect(result.declineReason, ChallengeDeclineReason.tooFast);
    });
  });
}

String _challengeJson({String? direction}) =>
    '''
{ "id": "H9fIRZUk", "url": "https://lishogi.org/H9fIRZUk", "status": "created", "challenger": { "id": "bot1", "name": "Bot1", "title": "BOT", "rating": 1500, "provisional": true, "online": true, "lag": 4 }, "destUser": { "id": "bobby", "name": "Bobby", "title": null, "rating": 1635, "countryCode": "JP" }, "variant": { "key": "standard", "name": "Standard" }, "rated": true, "timeControl": { "type": "clock", "limit": 600, "increment": 0, "byoyomi": 30, "periods": 2, "show": "10|30(2x)" }, "color": "random", "perf": { "icon": "C", "name": "realTime" }${direction != null ? ', "direction": "$direction"' : ''} }
''';

final challengesList =
    '{"in": [${_challengeJson(direction: 'in')}], "out": [${_challengeJson(direction: 'out')}]}';

final challenge = '{"challenge": ${_challengeJson()}, "socketVersion": 3}';
