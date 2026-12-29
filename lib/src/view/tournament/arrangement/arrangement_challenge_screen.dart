import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/service/create_game_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/game/game_loading_board.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// Waits for the opponent to accept the [challenge] to a game of a tournament, then gives way to
/// the game.
class const ArrangementChallengeScreen({super.key, required final Challenge challenge})
    extends ConsumerStatefulWidget {
  static Route<void> buildRoute(Challenge challenge) =>
      buildScreenRoute(screen: ArrangementChallengeScreen(challenge: challenge));

  @override
  ConsumerState<ArrangementChallengeScreen> createState() => _ArrangementChallengeScreenState();
}

class _ArrangementChallengeScreenState() extends ConsumerState<ArrangementChallengeScreen> {
  late final CreateGameService _service;

  @override
  void initState() {
    super.initState();
    // Kept alive as long as this screen, with its connection to the challenge.
    _service = ref.listenManual(createGameServiceProvider, (_, _) {}).read();
    _waitForResponse();
  }

  Future<void> _waitForResponse() async {
    try {
      final response = await _service.waitForChallengeResponse(widget.challenge);
      if (!mounted) return;
      switch (response) {
        case ChallengeResponseAccepted(:final gameFullId):
          ref.invalidate(ongoingGamesProvider);
          Navigator.of(context).pushReplacementHidingTabBar(
            GameScreen.buildRoute(source: ExistingGameSource(gameFullId)),
          );
        case ChallengeResponseDeclined(:final declineReason):
          showSnackBar(
            context,
            declineReason?.label(context.l10n) ?? context.l10n.challengeDeclined,
          );
          Navigator.of(context).pop();
        // The button that cancels it leaves the screen.
        case ChallengeResponseCancelled():
      }
    } catch (_) {
      if (!mounted) return;
      showSnackBar(context, 'Could not send the challenge', type: SnackBarType.error);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Challenge(:destUser, :variant, :timeControl, :clock, :days, :rated, :sideChoice) =
        widget.challenge;
    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      resizeToAvoidBottomInset: false,
      appBar: PlatformAppBar(
        leading: const AppBarIndicator(child: SocketPingRatingIcon()),
        title: Text(context.l10n.challengeToPlay),
      ),
      body: PopScope(
        canPop: false,
        child: UserChallengeLoadingContent(
          ChallengeRequest(
            destUser: destUser?.user,
            variant: variant,
            timeControl: timeControl,
            clock: clock,
            days: days,
            rated: rated,
            sideChoice: sideChoice,
          ),
          _service.cancelChallenge,
        ),
      ),
    );
  }
}
