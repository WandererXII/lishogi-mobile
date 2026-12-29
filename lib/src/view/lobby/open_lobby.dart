import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/play/playban.dart';
import 'package:material_ui/material_ui.dart';

/// Offers the game of [seek] in the lobby, unless the user is banned from playing.
///
/// The home screen follows the offer: it shows it in the lobby, then opens the game.
void offerGame(BuildContext context, GameSeek seek) {
  final container = ProviderScope.containerOf(context, listen: false);
  final playban = container.read(accountProvider).value?.playban;
  if (playban != null) {
    showPlaybanDialog(context, playban);
    return;
  }
  unawaited(container.read(lobbyControllerProvider.notifier).create(seek));
}

/// Goes from any screen to the lobby, in the home tab, to offer the game of [seek] there.
void openLobbyWith(BuildContext context, GameSeek seek) {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);
  Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
  // The screen may be in another tab, where it would stay.
  if (navigator.mounted) navigator.popUntilTabBarShown();
  homeNavigatorKey.currentState?.popUntil((route) => route.isFirst);
  container.read(currentBottomTabProvider.notifier).state = .home;
  final homeContext = homeNavigatorKey.currentContext;
  if (homeContext != null) offerGame(homeContext, seek);
}
