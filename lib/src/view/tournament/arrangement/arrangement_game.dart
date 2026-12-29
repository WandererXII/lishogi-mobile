import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_screen.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// Whether there is something to see in [arrangement] for this user: a game, or the plan of one.
bool canOpenArrangement(Tournament tournament, Arrangement arrangement, {required UserId? myId}) =>
    arrangement.gameId != null ||
    arrangement.scheduledAt != null ||
    arrangement.annulledGameIds.isNotEmpty ||
    tournament.isFinished != true && arrangement.isPlayer(myId);

/// Opens the game of [arrangement], or its plan when there is none yet.
///
/// The organizer always gets the arrangement, where they can annul the result.
Future<void> openArrangement(
  BuildContext context,
  WidgetRef ref,
  Tournament tournament,
  Arrangement arrangement,
) async {
  final myId = ref.read(authControllerProvider)?.user.id;
  if (arrangement.gameId == null || tournament.isOrganizer(myId)) {
    Navigator.of(context).pushHidingTabBar(
      ArrangementScreen.buildRoute(tournamentId: tournament.id, arrangementId: arrangement.id),
    );
  } else {
    await openArrangementGame(context, ref, tournament, arrangement);
  }
}

/// Opens the game of [arrangement]: to play it, to watch it, or to look at it afterwards.
Future<void> openArrangementGame(
  BuildContext context,
  WidgetRef ref,
  Tournament tournament,
  Arrangement arrangement,
) async {
  final Arrangement(:gameId, :user1, :isOngoing) = arrangement;
  if (gameId == null) return;
  final navigator = Navigator.of(context);
  final myId = ref.read(authControllerProvider)?.user.id;
  final isMine = arrangement.isPlayer(myId);
  final orientation = (isMine ? arrangement.sideOf(myId!) : arrangement.side) ?? Side.sente;
  final player = tournament.playerOf(user1)?.user;
  if (isOngoing && isMine) {
    try {
      final fullId = await ref.read(gameRepositoryProvider).getFullId(gameId);
      if (!context.mounted) return;
      navigator.pushHidingTabBar(GameScreen.buildRoute(source: ExistingGameSource(fullId)));
    } catch (_) {
      if (!context.mounted) return;
      showSnackBar(context, 'Could not load the game', type: SnackBarType.error);
    }
  } else if (isOngoing && player != null) {
    navigator.pushHidingTabBar(
      TvScreen.buildRoute(gameId: gameId, orientation: orientation, user: player),
    );
  } else {
    navigator.pushHidingTabBar(
      AnalysisScreen.buildRoute(
        AnalysisOptions.archivedGame(orientation: orientation, gameId: gameId),
      ),
    );
  }
}
