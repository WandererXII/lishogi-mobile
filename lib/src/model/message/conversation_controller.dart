import 'dart:async';
import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/message/message.dart';
import 'package:lichess_mobile/src/model/message/message_repository.dart';
import 'package:lichess_mobile/src/model/relation/relation_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/model/user/user_repository.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:lichess_mobile/src/utils/string.dart';

part 'conversation_controller.freezed.dart';

const kMessagesPerPage = 100;

/// The largest socket frame the server reads, in bytes: it closes the connection on a larger one.
const kMaxMessageFrameSize = 8192;

final conversationControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ConversationController, ConversationState, UserId>(
      ConversationController.new,
      name: 'ConversationControllerProvider',
    );

class ConversationController(final UserId userId) extends AsyncNotifier<ConversationState> {
  late SocketClient _client;
  StreamSubscription<SocketEvent>? _socketSubscription;
  Timer? _setReadTimer;
  Timer? _contactTypingTimer;

  final Throttler _typingThrottler = Throttler(const Duration(seconds: 3));

  LightUser? get _me => ref.read(authControllerProvider)?.user;

  @override
  Future<ConversationState> build() async {
    _connectSocket();

    ref.onDispose(() {
      _socketSubscription?.cancel();
      _setReadTimer?.cancel();
      _typingThrottler.cancel();
      _contactTypingTimer?.cancel();
    });

    _setReadTimer?.cancel();
    _setReadTimer = Timer(const Duration(seconds: 1), markAsRead);

    final repo = ref.read(messageRepositoryProvider);
    final convoData = await repo.loadConvo(userId);
    final userRepo = ref.read(userRepositoryProvider);
    final userData = await userRepo.getUser(userId);

    return ConversationState(
      me: convoData.me,
      isBot: convoData.isBot,
      convo: convoData.convo,
      canGetMoreSince: _nextPageDate(convoData.convo.messages),
      isBlocked: userData.blocking ?? false,
    );
  }

  /// The date before which to ask for more messages after [page], null if it is the last one.
  DateTime? _nextPageDate(IList<Message> page) =>
      page.length >= kMessagesPerPage ? page.last.date : null;

  Future<void> getMore() async {
    if (!state.hasValue || state.requireValue.canGetMoreSince == null) {
      return;
    }
    final before = state.requireValue.canGetMoreSince!;

    final repo = ref.read(messageRepositoryProvider);
    final newConvoData = await repo.getMore(userId, before);

    if (!ref.mounted || state.value?.canGetMoreSince != before) return;

    final convo = state.requireValue.convo;
    final olderMessages = newConvoData.convo.messages;
    state = AsyncData(
      state.requireValue.copyWith(
        convo: convo.copyWith(messages: convo.messages.addAll(olderMessages)),
        canGetMoreSince: _nextPageDate(olderMessages),
      ),
    );
  }

  /// Sends a message, and shows it without waiting for the server.
  ///
  /// The server only answers when it refuses the message, with a `msgReject`: see
  /// [_handleRejectedMessage].
  ///
  /// Returns false if the message is too long to be sent.
  bool sendMessage(UserId destUserId, String text) {
    final me = _me;
    if (text.isEmpty || me == null) {
      return true;
    }
    // The server takes at most 16 characters.
    final id = genRandomString(9);
    final data = {'dest': '$destUserId', 'text': text, 'id': id};
    if (utf8.encode(jsonEncode({'t': 'msgSend', 'd': data})).length > kMaxMessageFrameSize) {
      return false;
    }
    _client.send('msgSend', data);
    final message = Message(userId: me.id, text: text, date: DateTime.now(), localId: id);
    _updateMessages((messages) => messages.insert(0, message));
    return true;
  }

  /// Sends again a message that the server refused, as a new one.
  void retryMessage(Message message) {
    if (!message.notSent || !state.requireValue.convo.messages.contains(message)) return;
    _updateMessages((messages) => messages.remove(message));
    sendMessage(userId, message.text);
  }

  void _updateMessages(IList<Message> Function(IList<Message> messages) update) {
    final value = state.requireValue;
    state = AsyncData(
      value.copyWith(convo: value.convo.copyWith(messages: update(value.convo.messages))),
    );
  }

  void markAsRead() {
    _client.send('msgRead', userId.toString());
  }

  void setTyping(UserId destUserId) {
    _typingThrottler(() {
      _client.send('msgType', destUserId.toString());
    });
  }

  Future<void> deleteThread() async {
    await ref.read(relationRepositoryProvider).deleteThread(userId);
  }

  void _connectSocket() {
    final pool = ref.read(socketPoolProvider);
    _client = pool.open(Uri(path: kDefaultSocketRoute));

    _socketSubscription?.cancel();
    _socketSubscription = _client.stream.listen(_onSocketEvent);
  }

  void _onSocketEvent(SocketEvent event) {
    if (!state.hasValue) {
      return;
    }
    switch (event.topic) {
      case 'msgNew':
        _handleIncomingMessage(event.data as Map<String, dynamic>);
      case 'msgType':
        _handleContactTyping(event.data);
      case 'msgReject':
        _handleRejectedMessage(event.data as Map<String, dynamic>);
    }
  }

  void _handleIncomingMessage(Map<String, dynamic> data) {
    final message = Message.fromServerJson(data);
    if (message.userId != userId) {
      return;
    }
    final convo = state.requireValue.convo;
    final newMessages = convo.messages.insert(0, message);
    markAsRead();
    state = AsyncData(
      state.requireValue.copyWith(
        convo: convo.copyWith(messages: newMessages),
        contactTyping: false,
      ),
    );
  }

  void _handleRejectedMessage(Map<String, dynamic> data) {
    // Absent if it was sent by another client that does not give one.
    final id = data['id'];
    if (id == null) return;
    _updateMessages(
      (messages) => messages.replaceFirstWhere(
        (message) => message.localId == id,
        (message) => message!.copyWith(notSent: true),
      ),
    );
  }

  void _handleContactTyping(dynamic data) {
    if (data is! String || UserId(data) != userId) {
      return;
    }
    state = AsyncData(state.requireValue.copyWith(contactTyping: true));

    _contactTypingTimer?.cancel();
    _contactTypingTimer = Timer(const Duration(seconds: 3), () {
      state = AsyncData(state.requireValue.copyWith(contactTyping: false));
    });
  }
}

@freezed
sealed class ConversationState with _$ConversationState {
  const factory({
    required LightUser me,
    required bool isBot,
    required Convo convo,
    DateTime? canGetMoreSince,
    bool? contactTyping,
    bool? isBlocked,
  }) = _ConversationState;
}
