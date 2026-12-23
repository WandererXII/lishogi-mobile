import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/notifications/notifications.dart';

void main() {
  group('FCM message to local notification mapping:', () {
    final displayable = <(RemoteMessage, Type)>[
      (
        const RemoteMessage(data: {'lishogi.type': 'newMessage', 'lishogi.threadId': 'thethread'}),
        NewMessageNotification,
      ),
      (
        const RemoteMessage(data: {'lishogi.type': 'gameMove', 'lishogi.fullId': '9wlmxmibr9gh'}),
        CorresGameUpdateNotification,
      ),
      (
        const RemoteMessage(
          data: {'lishogi.type': 'challengeCreate', 'lishogi.challengeId': 'challenging'},
        ),
        CorresChallengeCreatedNotification,
      ),
      (
        const RemoteMessage(
          data: {
            'lishogi.type': 'challengeAccept',
            'lishogi.challengeId': 'challenging',
            'lishogi.fullId': '9wlmxmibr9gh',
          },
        ),
        CorresChallengeAcceptedNotification,
      ),
    ];

    test('each displayable message maps to its local notification', () {
      for (final (message, expectedType) in displayable) {
        expect(
          FcmMessage.fromRemoteMessage(message).toLocalNotification().runtimeType,
          expectedType,
          reason: 'for $message',
        );
      }
    });

    test('unhandled and malformed messages have no local notification', () {
      final messages = <FcmMessage>[
        FcmMessage.fromRemoteMessage(const RemoteMessage(data: {'lishogi.type': 'unknown'})),
        FcmMessage.fromRemoteMessage(const RemoteMessage(data: {})),
        // a correspondence update without a game id cannot be parsed
        FcmMessage.fromRemoteMessage(const RemoteMessage(data: {'lishogi.type': 'gameMove'})),
      ];

      for (final message in messages) {
        expect(message.toLocalNotification(), isNull, reason: 'for $message');
      }
    });
  });
}
