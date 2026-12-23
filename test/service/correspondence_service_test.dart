import 'package:dartshogi/dartshogi.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/correspondence/correspondence_game_storage.dart';
import 'package:lichess_mobile/src/model/correspondence/offline_correspondence_game.dart';
import 'package:lichess_mobile/src/service/correspondence_service.dart';
import 'package:lichess_mobile/src/service/notification_service.dart';
import 'package:mocktail/mocktail.dart';

import '../binding.dart';
import '../example_data.dart';
import '../model/auth/fake_auth_storage.dart';
import '../model/game/round_example_data.dart';
import '../test_container.dart';

class NotificationDisplayMock() extends Mock implements FlutterLocalNotificationsPlugin;

class CorrespondenceGameStorageMock() extends Mock implements CorrespondenceGameStorage;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final notificationDisplayMock = NotificationDisplayMock();
  final correspondenceGameStorageMock = CorrespondenceGameStorageMock();

  setUpAll(() {
    registerFallbackValue(offlineCorrespondenceGame);
  });

  tearDown(() {
    reset(notificationDisplayMock);
    reset(correspondenceGameStorageMock);
  });

  const fullId = GameFullId('Fn9UvVKFHSeW');
  final round = makeRoundJson(
    fullId.gameId,
    '7g7f',
    senteUserName: 'Dr-Alaakour',
    goteUserName: 'testUser',
    youAre: Side.gote,
    clock: null,
    correspondenceClock: (
      daysPerTurn: 2,
      sente: const Duration(days: 2),
      gote: const Duration(days: 2),
    ),
  );

  test('FCM game data message will update the game', () async {
    when(
      () => notificationDisplayMock.show(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        notificationDetails: any(named: 'notificationDetails'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) => Future.value());

    when(() => correspondenceGameStorageMock.save(any())).thenAnswer((_) => Future.value());

    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        correspondenceGameStorageProvider: correspondenceGameStorageProvider.overrideWith(
          (_) => correspondenceGameStorageMock,
        ),
        notificationDisplayProvider: notificationDisplayProvider.overrideWithValue(
          notificationDisplayMock,
        ),
      },
    );

    final notificationService = container.read(notificationServiceProvider);
    final correspondenceService = container.read(correspondenceServiceProvider);

    fakeAsync((async) {
      notificationService.start();
      correspondenceService.start();
      async.flushMicrotasks();

      testBinding.firebaseMessaging.onMessage.add(
        RemoteMessage(
          data: {
            'lishogi.type': 'gameMove',
            'lishogi.fullId': 'Fn9UvVKFHSeW',
            'lishogi.round': round,
          },
          notification: const RemoteNotification(
            title: 'It is your turn!',
            body: 'Dr-Alaakour played a move',
          ),
        ),
      );

      async.flushMicrotasks();

      verify(
        () => notificationDisplayMock.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
          payload: any(named: 'payload'),
        ),
      ).called(1);

      verify(
        () => correspondenceGameStorageMock.save(
          any(that: isA<OfflineCorrespondenceGame>().having((g) => g.fullId, 'fullId', fullId)),
        ),
      ).called(1);
    });
  });

  test('FCM game data message without notification', () async {
    when(() => correspondenceGameStorageMock.save(any())).thenAnswer((_) => Future.value());

    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        correspondenceGameStorageProvider: correspondenceGameStorageProvider.overrideWith(
          (_) => correspondenceGameStorageMock,
        ),
        notificationDisplayProvider: notificationDisplayProvider.overrideWith(
          (_) => notificationDisplayMock,
        ),
      },
    );

    final notificationService = container.read(notificationServiceProvider);
    final correspondenceService = container.read(correspondenceServiceProvider);

    FakeAsync().run((async) {
      notificationService.start();
      correspondenceService.start();

      async.flushMicrotasks();

      testBinding.firebaseMessaging.onMessage.add(
        RemoteMessage(
          data: {
            'lishogi.type': 'gameMove',
            'lishogi.fullId': 'Fn9UvVKFHSeW',
            'lishogi.round': round,
          },
        ),
      );

      async.flushMicrotasks();

      verify(
        () => correspondenceGameStorageMock.save(
          any(that: isA<OfflineCorrespondenceGame>().having((g) => g.fullId, 'fullId', fullId)),
        ),
      ).called(1);

      verifyNever(
        () => notificationDisplayMock.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
          payload: any(named: 'payload'),
        ),
      );
    });
  });
}
