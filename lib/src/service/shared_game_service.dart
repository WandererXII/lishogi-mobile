import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/tools/import_game_screen.dart';
import 'package:logging/logging.dart';

final _logger = Logger('SharedGame');

const _methods = MethodChannel('mobile.lichess.org/share');
const _events = EventChannel('mobile.lichess.org/share/events');

final sharedGameServiceProvider = Provider<SharedGameService>((ref) {
  final service = SharedGameService(ref);
  ref.onDispose(() => service.dispose());
  return service;
});

/// Handles the games and positions (KIF, CSA, USI or SFEN) shared into the app from other apps, routing them
/// to the import screen.
///
/// The native side delivers them as a plain [String], either as the initial value the app was
/// cold-started with or through an event stream while the app is already running.
class SharedGameService(final Ref ref) {
  StreamSubscription<dynamic>? _subscription;

  Future<void> start() async {
    // Only the Android and iOS hosts implement the native share channels.
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    // Handle the text the app was cold-started with (if any) after the first
    // frame so the navigator is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final text = await _methods.invokeMethod<String>('getInitialText');
        if (text != null) _handleText(text);
      } on MissingPluginException {
        // The native share implementation is not registered in this engine:
        // nothing to handle, the app keeps working without shared games.
      } catch (e, st) {
        _logger.severe('Error handling initial shared text:', e, st);
      }
    });

    // Text shared while the app is already running.
    _subscription = _events.receiveBroadcastStream().listen((event) {
      if (event is String) _handleText(event);
    }, onError: (Object e, StackTrace st) => _logger.severe('Error in shared text stream:', e, st));
  }

  void _handleText(String text) {
    final context = ref.read(currentNavigatorKeyProvider).currentContext;
    if (context == null || !context.mounted) return;
    ImportGameScreen.handleText(context, text);
  }

  void dispose() {
    _subscription?.cancel();
  }
}
