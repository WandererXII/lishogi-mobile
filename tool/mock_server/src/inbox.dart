import 'dart:async';

import 'http.dart';
import 'sockets.dart';
import 'users.dart';
import 'world.dart';

typedef Message = ({User from, String text, DateTime date});

/// The messages between two users, newest first.
class Thread(final User one, final User other) {
  final messages = <Message>[];

  /// The users who have not read the last message.
  final unreadBy = <User>{};

  /// The users who deleted it, until there is another message.
  final deletedBy = <User>{};

  User contactOf(User user) => user == one ? other : one;
}

/// The private messages, as `MsgJson.scala`.
class Inbox(final World world) {
  this {
    final now = DateTime.now();
    final me = world.owner;
    final sora = world.users['sora']!;
    final minori = world.users['minori']!;
    final hayato = world.users['hayato']!;
    // More than two pages.
    final long = _thread(me, hayato);
    for (var i = 0; i < 230; i++) {
      long.messages.insert(0, (
        from: i % 3 == 0 ? me : hayato,
        text: 'Message ${i + 1}',
        date: now.subtract(Duration(hours: (230 - i) * 5)),
      ));
    }
    _thread(me, minori).messages.addAll([
      (from: me, text: 'Thank you for the lesson!', date: now.subtract(const Duration(days: 1))),
      (
        from: minori,
        text: 'Here is the study: http://localhost:9999/study/mockStu2',
        date: now.subtract(const Duration(days: 1, minutes: 5)),
      ),
    ]);
    _thread(me, sora)
      ..messages.add((
        from: sora,
        text: 'Hi, shall we play a game this evening?',
        date: now.subtract(const Duration(minutes: 12)),
      ))
      ..unreadBy.add(me);
  }

  final _threads = <Thread>[];

  static const _pageSize = 100;

  Thread _thread(User one, User other) {
    for (final thread in _threads) {
      if ((thread.one == one && thread.other == other) ||
          (thread.one == other && thread.other == one)) {
        return thread;
      }
    }
    final thread = Thread(one, other);
    _threads.add(thread);
    return thread;
  }

  List<Thread> _threadsOf(User user) =>
      _threads
          .where(
            (thread) =>
                (thread.one == user || thread.other == user) &&
                thread.messages.isNotEmpty &&
                !thread.deletedBy.contains(user),
          )
          .toList()
        ..sort((a, b) => b.messages.first.date.compareTo(a.messages.first.date));

  int unreadCount(User user) =>
      _threadsOf(user).where((thread) => thread.unreadBy.contains(user)).length;

  /// The contact has no `id` here, unlike in the other payloads.
  static Json _contactJson(User user) =>
      compact({...user.light, 'online': user.isOnline})..remove('id');

  static Json _messageJson(Message message) => {
    'text': message.text,
    'user': message.from.id,
    'date': message.date.millisecondsSinceEpoch,
  };

  Json _threadJson(Thread thread, User me) => {
    'user': _contactJson(thread.contactOf(me)),
    // Whoever has to read it.
    'lastMsg': {..._messageJson(thread.messages.first), 'read': thread.unreadBy.isEmpty},
  };

  Json json(User me) => {
    'me': me.light,
    'contacts': [for (final thread in _threadsOf(me)) _threadJson(thread, me)],
  };

  Json convoJson(User me, User contact, {DateTime? before}) {
    final thread = _thread(me, contact);
    if (before == null) thread.unreadBy.remove(me);
    final messages = thread.deletedBy.contains(me) ? const <Message>[] : thread.messages;
    bool? relation(User from, User to) => from.blocking.contains(to.id)
        ? false
        : from.following.contains(to.id)
        ? true
        : null;
    return {
      ...json(me),
      'convo': {
        'user': _contactJson(contact),
        'msgs': [
          for (final message
              in messages
                  .where((message) => before == null || message.date.isBefore(before))
                  .take(_pageSize))
            _messageJson(message),
        ],
        'relations': {'in': ?relation(contact, me), 'out': ?relation(me, contact)},
        'postable': !contact.blocking.contains(me.id) && !me.blocking.contains(contact.id),
      },
    };
  }

  Json search(User me, String query) {
    final term = query.toLowerCase();
    final found = world.users.values.where((user) => user != me && user.id.startsWith(term));
    return {
      'contacts': [
        for (final thread in _threadsOf(me))
          if (thread.contactOf(me).id.startsWith(term)) _threadJson(thread, me),
      ],
      'friends': [
        for (final user in found)
          if (me.following.contains(user.id)) user.light,
      ],
      'users': [for (final user in found.take(10)) user.light],
    };
  }

  void delete(User me, User contact) => _thread(me, contact).deletedBy.add(me);

  void send(User from, User to, String text) {
    if (to.blocking.contains(from.id)) return;
    final thread = _thread(from, to);
    final message = (from: from, text: text, date: DateTime.now());
    thread.messages.insert(0, message);
    thread.deletedBy.clear();
    thread.unreadBy
      ..clear()
      ..add(to);
    _tell(to, 'msgNew', _messageJson(message));
  }

  void type(User from, User to) => _tell(to, 'msgType', from.id);

  void _tell(User user, String type, Object data) {
    for (final client in world.clients) {
      if (client.user == user) client.send(type, data);
    }
  }

  /// Returns whether it was a message for the inbox.
  bool onMessage(Client client, String type, Object? data) {
    final me = client.user;
    switch (type) {
      case 'msgSend':
        final message = data! as Json;
        final {'dest': dest, 'text': text} = message;
        final contact = world.users[dest];
        if (me == null || contact == null) return true;
        if ('$text'.toLowerCase().contains('fail') || contact.blocking.contains(me.id)) {
          _tell(me, 'msgReject', {'dest': contact.id, 'reason': 'reject', 'id': ?message['id']});
          return true;
        }
        send(me, contact, '$text');
        final delay = world.bots.delay;
        Timer(delay, () => _thread(me, contact).unreadBy.remove(contact));
        if (!world.bots.isIdle) {
          Timer(delay * 2, () => this.type(contact, me));
          Timer(delay * 4, () => send(contact, me, 'You said: $text'));
        }
      case 'msgRead':
        final contact = world.users[data];
        if (me != null && contact != null) _thread(me, contact).unreadBy.remove(me);
      case 'msgType':
        break;
      default:
        return false;
    }
    return true;
  }
}
