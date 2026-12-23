import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/message/message.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A provider that gets the conversation data for the current user.
final contactsProvider = FutureProvider.autoDispose<Contacts>((ref) {
  return ref.watch(messageRepositoryProvider).loadContacts();
}, name: 'ContactsProvider');

/// A provider for [MessageRepository].
final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  return MessageRepository(ref.watch(lichessClientProvider), ref.watch(aggregatorProvider));
}, name: 'MessageRepositoryProvider');

/// A provider that gets the number of unread conversations of the current user.
final unreadMessagesProvider = FutureProvider.autoDispose<int>((ref) {
  final authUser = ref.watch(authControllerProvider);
  if (authUser == null) return Future.value(0);
  return ref.watch(messageRepositoryProvider).unreadMessages();
}, name: 'UnreadMessagesProvider');

class const MessageRepository(final LichessClient client, final Aggregator aggregator) {
  Future<int> unreadMessages() => aggregator.readInt(Uri(path: '/inbox/unread-count'));

  Future<Contacts> loadContacts() {
    return client.readJson(
      Uri(path: '/inbox'),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => Contacts.fromServerJson(json),
    );
  }

  Future<ConversationData> loadConvo(UserId userId) {
    return client.readJson(
      Uri(path: '/inbox/$userId'),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => ConversationData.fromServerJson(json),
    );
  }

  Future<ConversationData> getMore(UserId userId, DateTime before) {
    return client.readJson(
      Uri(
        path: '/inbox/$userId',
        queryParameters: {'before': before.millisecondsSinceEpoch.toString()},
      ),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => ConversationData.fromServerJson(json),
    );
  }

  Future<SearchResult> search(String query) {
    return client.readJson(
      Uri(path: '/inbox/search', queryParameters: {'q': query}),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => SearchResult.fromJson(json),
    );
  }
}
