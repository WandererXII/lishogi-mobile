import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/message/conversation_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';

import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_container.dart';
import '../../test_helpers.dart';
import '../auth/fake_auth_storage.dart';

const _userId = UserId('opponent');

// Minimal /inbox/{userId} response — not blocked, not a bot, postable.
const _inboxResponse = '''
{
  "me": {"name": "me", "id": "me"},
  "bot": false,
  "convo": {
    "user": {"name": "opponent", "id": "opponent"},
    "msgs": [],
    "postable": true
  }
}
''';

// /inbox response where the conversation is not postable.
// This happens when the contact has set their message preference to "Only existing conversations"
// and there is no prior conversation.
const _inboxNotPostableResponse = '''
{
  "me": {"name": "me", "id": "me"},
  "bot": false,
  "convo": {
    "user": {"name": "opponent", "id": "opponent"},
    "msgs": [],
    "postable": false
  }
}
''';

// /inbox response where the conversation is postable because a prior conversation already exists.
// When the contact has set their message preference to "Only existing conversations",
// posting is allowed if there are already messages.
const _inboxPostableWithExistingConvoResponse = '''
{
  "me": {"name": "me", "id": "me"},
  "bot": false,
  "convo": {
    "user": {"name": "opponent", "id": "opponent"},
    "msgs": [{"text": "hello", "user": "opponent", "date": 1621533013388}],
    "postable": true
  }
}
''';

// /inbox response for a bot account.
const _inboxBotResponse = '''
{
  "me": {"name": "me", "id": "me"},
  "bot": true,
  "convo": {
    "user": {"name": "opponent", "id": "opponent"},
    "msgs": [],
    "postable": false
  }
}
''';

// /api/user/{userId} response — user is not blocked.
const _userNotBlockedResponse = '''
{
  "id": "opponent",
  "username": "opponent",
  "blocking": false
}
''';

// /api/user/{userId} response — you have blocked this user.
const _userBlockedResponse = '''
{
  "id": "opponent",
  "username": "opponent",
  "blocking": true
}
''';

// /api/user/{userId} response — no blocking field (treated as not blocked).
const _userNoBlockingFieldResponse = '''
{
  "id": "opponent",
  "username": "opponent"
}
''';

Future<ProviderContainer> _makeContainer(String inboxJson, String userJson) {
  final mockClient = MockClient((request) {
    if (request.url.path == '/inbox/$_userId') {
      return mockResponse(inboxJson, 200);
    }
    if (request.url.path == '/api/user/$_userId') {
      return mockResponse(userJson, 200);
    }
    return mockResponse('', 200);
  });
  return makeContainer(
    overrides: {
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(() => mockClient);
      }),
      webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith((ref) {
        return FakeWebSocketChannelFactory((uri) => FakeWebSocketChannel(uri));
      }),
    },
  );
}

void main() {
  group('ConversationController blocking logic', () {
    test('isBlocked is false for a normal user that is not blocked', () async {
      final container = await _makeContainer(_inboxResponse, _userNotBlockedResponse);
      container.listen(conversationControllerProvider(_userId), (_, _) {});
      final state = await container.read(conversationControllerProvider(_userId).future);
      expect(state.isBlocked, isFalse);
      expect(state.isBot, isFalse);
      expect(state.convo.postable, isTrue);
    });

    test('isBlocked is true when you have blocked the user', () async {
      final container = await _makeContainer(_inboxResponse, _userBlockedResponse);
      container.listen(conversationControllerProvider(_userId), (_, _) {});
      final state = await container.read(conversationControllerProvider(_userId).future);
      expect(state.isBlocked, isTrue);
    });

    test('isBlocked is false when blocking field is absent from user response', () async {
      final container = await _makeContainer(_inboxResponse, _userNoBlockingFieldResponse);
      container.listen(conversationControllerProvider(_userId), (_, _) {});
      final state = await container.read(conversationControllerProvider(_userId).future);
      expect(state.isBlocked, isFalse);
    });

    test('isBot is true for a bot account', () async {
      final container = await _makeContainer(_inboxBotResponse, _userNotBlockedResponse);
      container.listen(conversationControllerProvider(_userId), (_, _) {});
      final state = await container.read(conversationControllerProvider(_userId).future);
      expect(state.isBot, isTrue);
    });

    test('postable is false when contact does not accept new messages', () async {
      final container = await _makeContainer(_inboxNotPostableResponse, _userNotBlockedResponse);
      container.listen(conversationControllerProvider(_userId), (_, _) {});
      final state = await container.read(conversationControllerProvider(_userId).future);
      expect(state.convo.postable, isFalse);
      expect(state.isBlocked, isFalse);
      expect(state.isBot, isFalse);
    });

    test('postable is true when existing conversation allows further messages', () async {
      final container = await _makeContainer(
        _inboxPostableWithExistingConvoResponse,
        _userNotBlockedResponse,
      );
      container.listen(conversationControllerProvider(_userId), (_, _) {});
      final state = await container.read(conversationControllerProvider(_userId).future);
      expect(state.convo.postable, isTrue);
      expect(state.isBlocked, isFalse);
      expect(state.isBot, isFalse);
    });
  });

  group('ConversationController socket events', () {
    Future<ConversationState> loadState(ProviderContainer container) async {
      container.listen(conversationControllerProvider(_userId), (_, _) {});
      return await container.read(conversationControllerProvider(_userId).future);
    }

    test('adds incoming message from open contact', () async {
      final container = await _makeContainer(_inboxResponse, _userNotBlockedResponse);
      await loadState(container);

      sendServerSocketMessages(Uri(path: kDefaultSocketRoute), [
        '{"t":"msgNew","d":{"user":"opponent","text":"hello","date":1621533013388}}',
      ]);
      await Future<void>.delayed(.zero);

      final state = container.read(conversationControllerProvider(_userId)).requireValue;
      expect(state.convo.messages.length, 1);
      expect(state.convo.messages[0].text, 'hello');
      expect(state.convo.messages[0].userId, _userId);
    });

    test('ignores incoming message from other contact', () async {
      final container = await _makeContainer(_inboxResponse, _userNotBlockedResponse);
      await loadState(container);

      sendServerSocketMessages(Uri(path: kDefaultSocketRoute), [
        '{"t":"msgNew","d":{"user":"other","text":"wrong thread","date":1621533013388}}',
      ]);
      await Future<void>.delayed(.zero);

      final state = container.read(conversationControllerProvider(_userId)).requireValue;
      expect(state.convo.messages, isEmpty);
    });

    test('shows typing indicator for open contact', () async {
      final container = await _makeContainer(_inboxResponse, _userNotBlockedResponse);
      await loadState(container);

      sendServerSocketMessages(Uri(path: kDefaultSocketRoute), ['{"t":"msgType","d":"opponent"}']);
      await Future<void>.delayed(.zero);

      final state = container.read(conversationControllerProvider(_userId)).requireValue;
      expect(state.contactTyping, isTrue);
    });

    test('ignores typing indicator from other contact', () async {
      final container = await _makeContainer(_inboxResponse, _userNotBlockedResponse);
      await loadState(container);

      sendServerSocketMessages(Uri(path: kDefaultSocketRoute), ['{"t":"msgType","d":"other"}']);
      await Future<void>.delayed(.zero);

      final state = container.read(conversationControllerProvider(_userId)).requireValue;
      expect(state.contactTyping, isNot(true));
    });
  });

  group('ConversationController sending', () {
    final provider = conversationControllerProvider(_userId);

    /// Loads the conversation, and returns with it the data of each `msgSend` the server gets.
    Future<(ProviderContainer, List<Map<String, dynamic>>)> loadConvo() async {
      final sent = <Map<String, dynamic>>[];
      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient(
                (request) => mockResponse(
                  request.url.path == '/inbox/$_userId'
                      ? _inboxPostableWithExistingConvoResponse
                      : _userNotBlockedResponse,
                  200,
                ),
              ),
            );
          }),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith((ref) {
            return FakeWebSocketChannelFactory((uri) {
              final channel = FakeWebSocketChannel(uri);
              channel.sentMessagesExceptPing.listen((message) {
                final json = jsonDecode(message as String) as Map<String, dynamic>;
                if (json['t'] == 'msgSend') sent.add(json['d'] as Map<String, dynamic>);
              });
              return channel;
            });
          }),
        },
      );
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      return (container, sent);
    }

    Future<void> receive(String topic, Map<String, dynamic> data) async {
      sendServerSocketMessages(Uri(path: kDefaultSocketRoute), [
        jsonEncode({'t': topic, 'd': data}),
      ]);
      await Future<void>.delayed(.zero);
    }

    /// The text of the messages, newest first, and whether each one is marked as not sent.
    List<(String, bool)> messages(ProviderContainer container) => [
      for (final message in container.read(provider).requireValue.convo.messages)
        (message.text, message.notSent),
    ];

    test('shows the message at once, and sends it with an id the server takes', () async {
      final (container, sent) = await loadConvo();
      expect(container.read(provider.notifier).sendMessage(_userId, 'hi'), isTrue);
      expect(messages(container), [('hi', false), ('hello', false)]);

      await Future<void>.delayed(.zero);
      expect(sent, [
        {'dest': 'opponent', 'text': 'hi', 'id': isA<String>()},
      ]);
      expect((sent.single['id'] as String).length, inInclusiveRange(8, 16));
    });

    test('marks only the refused one of two identical messages', () async {
      final (container, sent) = await loadConvo();
      container.read(provider.notifier)
        ..sendMessage(_userId, 'hi')
        ..sendMessage(_userId, 'hi');
      await receive('msgNew', {'user': 'opponent', 'text': 'yes?', 'date': 1621533013388});
      expect(sent, hasLength(2));

      await receive('msgReject', {'dest': 'opponent', 'reason': 'limit', 'id': sent.first['id']});
      expect(messages(container), [('yes?', false), ('hi', false), ('hi', true), ('hello', false)]);
    });

    test('ignores the refusal of a message sent from elsewhere', () async {
      final (container, _) = await loadConvo();
      container.read(provider.notifier).sendMessage(_userId, 'hi');
      await receive('msgReject', {'dest': 'opponent', 'reason': 'reject'});
      await receive('msgReject', {'dest': 'opponent', 'reason': 'reject', 'id': 'unknown'});
      expect(messages(container), [('hi', false), ('hello', false)]);
    });

    test('retries a refused message once, as a new one', () async {
      final (container, sent) = await loadConvo();
      final controller = container.read(provider.notifier)..sendMessage(_userId, 'hi');
      await Future<void>.delayed(.zero);
      await receive('msgReject', {'dest': 'opponent', 'reason': 'limit', 'id': sent.single['id']});
      await receive('msgNew', {'user': 'opponent', 'text': 'yes?', 'date': 1621533013388});

      final refused = container.read(provider).requireValue.convo.messages[1];
      expect(refused.notSent, isTrue);
      controller
        ..retryMessage(refused)
        ..retryMessage(refused);
      await Future<void>.delayed(.zero);
      expect(messages(container), [('hi', false), ('yes?', false), ('hello', false)]);
      expect(sent, hasLength(2));
      expect(sent.last['text'], 'hi');
      expect(sent.last['id'], isNot(sent.first['id']));

      await receive('msgReject', {'dest': 'opponent', 'reason': 'limit', 'id': sent.last['id']});
      expect(messages(container), [('hi', true), ('yes?', false), ('hello', false)]);
    });

    test('does not send a message larger than a socket frame', () async {
      final (container, sent) = await loadConvo();
      // Three bytes each.
      final tooLong = '\u6b69' * 2800;
      expect(container.read(provider.notifier).sendMessage(_userId, tooLong), isFalse);
      await Future<void>.delayed(.zero);
      expect(sent, isEmpty);
      expect(messages(container), [('hello', false)]);
    });
  });

  test('loads one page of older messages after the other', () async {
    // The date of each message is its number.
    String page(int newest, int count) =>
        [for (var i = 0; i < count; i++) '{"text": "a", "user": "opponent", "date": ${newest - i}}']
            .join(',');
    final befores = <String?>[];
    final client = MockClient((request) {
      if (request.url.path != '/inbox/$_userId') {
        return mockResponse(_userNotBlockedResponse, 200);
      }
      final before = request.url.queryParameters['before'];
      befores.add(before);
      final messages = switch (before) {
        null => page(250, 100),
        '151' => page(150, 100),
        '51' => page(50, 50),
        _ => '',
      };
      return mockResponse(_inboxResponse.replaceFirst('"msgs": []', '"msgs": [$messages]'), 200);
    });
    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => client),
        ),
      },
    );
    final provider = conversationControllerProvider(_userId);
    container.listen(provider, (_, _) {});
    ConversationState state() => container.read(provider).requireValue;

    await container.read(provider.future);
    await container.read(provider.notifier).getMore();
    expect(state().convo.messages, hasLength(200));
    expect(state().canGetMoreSince, isNotNull);

    await container.read(provider.notifier).getMore();
    expect(state().convo.messages, hasLength(250));
    expect(state().canGetMoreSince, isNull);
    expect(befores, [null, '151', '51']);
  });
}
