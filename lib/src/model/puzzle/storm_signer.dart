import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/network/socket.dart';

/// Gets the signatures of the puzzle storm runs.
final stormSignerProvider = Provider<StormSigner>(StormSigner.new, name: 'StormSignerProvider');

/// Has the key of a puzzle storm run signed by the server, over the socket.
///
/// The server only saves the runs that carry this signature, which shows that a client was there
/// during the run.
class StormSigner(final Ref _ref) {
  static const _padLength = 64;

  /// Asks for the signature of [key], and completes with it once the server has answered.
  Future<String> sign(String key) {
    final random = Random.secure();
    // The characters come after `!`, which separates the key from the pad.
    final pad = String.fromCharCodes([
      for (var i = 0; i < _padLength; i++) 34 + random.nextInt(92),
    ]);
    // Over the socket that is open: another route would close that of the current screen.
    final client = _ref.read(socketPoolProvider).currentClient;
    final answer = client.stream.firstWhere((event) => event.topic == 'sk1');
    client.send('sk1', '$key!$pad');
    return answer.then((event) => _xor(event.data as String, pad));
  }

  static String _xor(String text, String pad) => String.fromCharCodes([
    for (var i = 0; i < text.length; i++) text.codeUnitAt(i) ^ pad.codeUnitAt(i),
  ]);
}
