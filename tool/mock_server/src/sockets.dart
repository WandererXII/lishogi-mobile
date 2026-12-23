import 'dart:convert';
import 'dart:io';

import 'package:dartshogi/dartshogi.dart';

import 'users.dart';

/// A socket of the app.
class Client(
  final WebSocket socket, {
  required final String path,
  required final String sri,
  required final User? user,
}) {
  /// Games whose moves are to be sent, for the thumbnails.
  final watchedGames = <String>{};
  bool watchesTv = false;

  void send(String type, [Object? data, Map<String, Object?> more = const {}]) =>
      sendRaw(jsonEncode({'t': type, 'd': ?data, ...more}));

  void sendRaw(String text) {
    if (socket.readyState == WebSocket.open) socket.add(text);
  }
}

/// Someone in a [Room]: a player if there is a [side].
typedef Member = ({Client client, Side? side});

typedef _Event = ({int version, String type, Object? data, Side? only, bool playersOnly});

/// A channel whose events have versions, so that a client that comes back gets those it missed.
class Room() {
  static const _historySize = 20;

  final members = <Member>[];
  final _history = <_Event>[];
  int version = 0;

  bool hasPlayer(Side side) => members.any((member) => member.side == side);

  /// Sends an event to everyone, or only to the player of a side, or only to the players.
  ///
  /// The others get its version alone.
  void emit(String type, Object? data, {Side? only, bool playersOnly = false}) {
    version++;
    final event = (version: version, type: type, data: data, only: only, playersOnly: playersOnly);
    _history.add(event);
    if (_history.length > _historySize) _history.removeAt(0);
    for (final member in members) {
      _send(member, event);
    }
  }

  /// Sends a message without version.
  void tell(String type, Object? data, {Side? only}) {
    for (final member in members) {
      if (only == null || member.side == only) member.client.send(type, data);
    }
  }

  void _send(Member member, _Event event) {
    final isHidden =
        (event.only != null && event.only != member.side) ||
        (event.playersOnly && member.side == null);
    member.client.sendRaw(
      jsonEncode(
        isHidden ? {'v': event.version} : {'t': event.type, 'v': event.version, 'd': event.data},
      ),
    );
  }

  /// Adds [member], who has seen the events up to [since].
  void join(Member member, {int? since}) {
    members.add(member);
    if (since == null || since == version) {
      if (since == null) {
        for (final event in _history.skip(_history.length > 5 ? _history.length - 5 : 0)) {
          _send(member, event);
        }
      }
      return;
    }
    final missed = _history.where((event) => event.version > since).toList();
    if (since < version && missed.length == version - since) {
      for (final event in missed) {
        _send(member, event);
      }
    } else {
      member.client.send('resync');
    }
  }

  void leave(Client client) => members.removeWhere((member) => member.client == client);
}
