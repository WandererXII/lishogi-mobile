import 'dart:async';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/socket.dart';

typedef OnlineFriend = ({LightUser user, bool playing});

final onlineFriendsProvider = AsyncNotifierProvider.autoDispose<OnlineFriends, IList<OnlineFriend>>(
  OnlineFriends.new,
  name: 'OnlineFriendsProvider',
);

class OnlineFriends() extends AsyncNotifier<IList<OnlineFriend>> {
  StreamSubscription<SocketEvent>? _socketSubscription;
  StreamSubscription<void>? _socketOpenSubscription;

  late SocketClient _socketClient;

  @override
  FutureOr<IList<OnlineFriend>> build() {
    ref.onDispose(() {
      _socketSubscription?.cancel();
      _socketOpenSubscription?.cancel();
    });

    _socketClient = _socketPool.open(Uri(path: kDefaultSocketRoute));

    _socketSubscription?.cancel();
    _socketSubscription = _socketClient.stream.listen(_handleSocketTopic);

    _socketOpenSubscription?.cancel();
    _socketOpenSubscription = _socketClient.connectedStream.listen((_) {
      if (!ref.mounted) return;
      _socketClient.send('following_onlines', null);
    });

    if (_socketClient.isActive) {
      _socketClient.send('following_onlines', null);
    } else {
      _socketClient.connect();
    }

    return const IListConst([]);
  }

  void startWatchingFriends() {
    _socketSubscription?.cancel();
    _socketSubscription = _socketClient.stream.listen(_handleSocketTopic);
    _socketOpenSubscription?.cancel();
    _socketOpenSubscription = _socketClient.connectedStream.listen((_) {
      if (!ref.mounted) return;
      _socketClient.send('following_onlines', null);
    });
    if (!_socketClient.isActive) {
      _socketClient.connect();
    } else {
      _socketClient.send('following_onlines', null);
    }
  }

  void stopWatchingFriends() {
    _socketSubscription?.cancel();
    _socketOpenSubscription?.cancel();
  }

  void _handleSocketTopic(SocketEvent event) {
    if (!ref.mounted) return;
    final currentList = state.value ?? const IListConst([]);

    switch (event.topic) {
      case 'following_onlines':
        state = AsyncValue.data(_parseFriendsList(event));

      case 'following_enters':
        final user = _parseFriend(
          event.data.toString(),
          isPatron: event.json?['patron'] as bool? ?? false,
        );
        final playing = event.json?['playing'] as bool? ?? false;
        state = AsyncValue.data(currentList.add((user: user, playing: playing)));

      case 'following_leaves':
        final data = _parseFriend(event.data.toString());
        state = AsyncValue.data(currentList.removeWhere((v) => v.user.id == data.id));

      case 'following_playing':
        final data = _parseFriend(event.data.toString());
        state = AsyncValue.data(
          currentList
              .map((v) => v.user.id == data.id ? (user: v.user, playing: true) : v)
              .toIList(),
        );

      case 'following_stopped_playing':
        final data = _parseFriend(event.data.toString());
        state = AsyncValue.data(
          currentList
              .map((v) => v.user.id == data.id ? (user: v.user, playing: false) : v)
              .toIList(),
        );
    }
  }

  SocketPool get _socketPool => ref.read(socketPoolProvider);

  /// Reads a friend given as a name, with the title before it if there is one, or as an id.
  LightUser _parseFriend(String friend, {bool isPatron = false}) {
    final splitted = friend.split(' ');
    final name = splitted.length > 1 ? splitted[1] : splitted[0];
    final title = splitted.length > 1 ? splitted[0] : null;
    return LightUser(id: UserId.fromUserName(name), name: name, title: title, isPatron: isPatron);
  }

  IList<OnlineFriend> _parseFriendsList(SocketEvent event) {
    final friends = event.data as List<dynamic>;
    final patrons = event.json?['patrons'] as List<dynamic>? ?? [];
    final playing = event.json?['playing'] as List<dynamic>? ?? [];
    return friends.map((friend) {
      final user = _parseFriend(friend.toString());
      return (
        user: user.copyWith(isPatron: patrons.contains(user.id.toString())),
        playing: playing.contains(user.id.toString()),
      );
    }).toIList();
  }
}
