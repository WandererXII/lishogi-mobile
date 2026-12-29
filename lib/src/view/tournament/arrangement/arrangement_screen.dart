import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/challenge/challenges.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_challenge_screen.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_game.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_tile.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_l10n.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// A game of a round-robin or organized tournament: its players agree on a time here, and start it.
class const ArrangementScreen({
  super.key,
  required final TournamentId tournamentId,
  required final String arrangementId,
}) extends ConsumerWidget {
  static Route<void> buildRoute({
    required TournamentId tournamentId,
    required String arrangementId,
  }) => buildScreenRoute(
    screen: ArrangementScreen(tournamentId: tournamentId, arrangementId: arrangementId),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentAsync = ref.watch(tournamentControllerProvider(tournamentId));
    final tournament = tournamentAsync.value?.tournament;
    final arrangement = tournament?.arrangementById(arrangementId);

    return FocusDetector(
      // The game and the challenge pushed from here take the socket.
      onFocusGained: () {
        if (context.mounted && ModalRoute.isCurrentOf(context) == true) {
          ref.read(tournamentControllerProvider(tournamentId).notifier).reopenSocketIfNeeded();
        }
      },
      child: PlatformScaffold(
        appBar: PlatformAppBar(title: Text(arrangement?.name ?? 'Game scheduling')),
        body: switch ((tournament, arrangement)) {
          (final tournament?, final arrangement?) => _ArrangementBody(
            tournament: tournament,
            arrangement: arrangement,
          ),
          // The organizer deleted it.
          (_?, null) => Center(child: Text(context.l10n.noGameFound)),
          _ when tournamentAsync.hasError => const Center(
            child: Text('Could not load the tournament'),
          ),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }
}

class const _ArrangementBody({
  required final Tournament tournament,
  required final Arrangement arrangement,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ArrangementBody> createState() => _ArrangementBodyState();
}

class _ArrangementBodyState() extends ConsumerState<_ArrangementBody> {
  /// Whether a challenge is being sent, accepted or cancelled.
  bool _isBusy = false;

  TournamentController get _controller =>
      ref.read(tournamentControllerProvider(widget.tournament.id).notifier);

  /// Runs [action], with the message of the server if it fails.
  Future<void> _run(Future<void> Function() action, {required String errorMessage}) async {
    setState(() => _isBusy = true);
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      final serverMessage = switch (e) {
        ServerException(jsonError: {'error': final String error}) => error,
        _ => null,
      };
      showSnackBar(context, serverMessage ?? errorMessage, type: SnackBarType.error);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _openGame(GameFullId fullId) {
    ref.invalidate(ongoingGamesProvider);
    Navigator.of(context)
        .pushHidingTabBar(GameScreen.buildRoute(source: ExistingGameSource(fullId)));
  }

  Future<void> _accept(ChallengeId id) async {
    final fullId = await ref.read(challengeRepositoryProvider).accept(id);
    if (!mounted || fullId == null) return;
    _openGame(fullId);
  }

  /// Challenges the opponent, or begins the game if they did it first.
  Future<void> _challenge(Arrangement arrangement) async {
    final id = await ref
        .read(tournamentRepositoryProvider)
        .challengeToArrangement(widget.tournament.id, arrangement.id);
    final challenge = await ref.read(challengeRepositoryProvider).show(id);
    if (!mounted) return;
    if (challenge.status == .accepted) {
      final fullId = await ref.read(gameRepositoryProvider).getFullId(GameId(id.value));
      if (mounted) _openGame(fullId);
    } else if (challenge.destUser?.user.id == ref.read(authControllerProvider)?.user.id) {
      await _accept(id);
    } else if (challenge.timeControl == .clock) {
      Navigator.of(context).pushHidingTabBar(ArrangementChallengeScreen.buildRoute(challenge));
    } else {
      // The opponent has days to answer.
      ref.invalidate(challengesProvider);
    }
  }

  Future<void> _pickTime(Tournament tournament, Arrangement arrangement, DateTime? current) async {
    final now = DateTime.now();
    final startsAt = tournament.startsAt?.toLocal() ?? now;
    final first = startsAt.isAfter(now) ? startsAt : now;
    final last = startsAt.add(tournament.meta.duration);
    if (!last.isAfter(first)) return;
    final initial = current != null && current.isAfter(first) && current.isBefore(last)
        ? current
        : first;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay.fromDateTime(current)
          : TimeOfDay(hour: math.min(first.hour + 1, 23), minute: 0),
    );
    if (time == null || !mounted) return;
    final date = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (date.isBefore(first) || date.isAfter(last)) {
      showSnackBar(
        context,
        'Choose a time between ${formatTournamentDate(context, first)} and '
        '${formatTournamentDate(context, last)}',
        type: SnackBarType.error,
      );
      return;
    }
    _controller.suggestTime(arrangement, date);
  }

  /// Why the user cannot play this game now, null if they can.
  String? _obstacle(UserId myId) {
    final _ArrangementBody(:tournament, :arrangement) = widget;
    if (tournament.isStarted != true) return context.l10n.tourNotInProgress;
    final opponentId = arrangement.opponentOf(myId);
    if (opponentId == null) return 'The opponent is not decided yet.';
    for (final id in [myId, opponentId]) {
      final player = tournament.playerOf(id);
      if (player == null || player.isKicked || player.withdraw) {
        return id == myId
            ? 'You are no longer in the tournament.'
            : 'The opponent is no longer in the tournament.';
      }
    }
    // The server only allows several games at once in correspondence.
    if (tournament.meta.clockConfig != null &&
        tournament.arrangements.any((other) => other.isOngoing && other.isPlayer(myId))) {
      return 'Finish your other game first.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final _ArrangementBody(:tournament, :arrangement) = widget;
    final myId = ref.watch(authControllerProvider)?.user.id;
    final isMine = arrangement.isPlayer(myId);
    final isPlannable = isMine && arrangement.gameId == null && tournament.isFinished != true;
    final opponentId = isMine ? arrangement.opponentOf(myId!) : null;
    final canSuggest = isPlannable && opponentId != null && !arrangement.isTimeLocked;
    final myTime = isMine ? arrangement.suggestedBy(myId!) : null;
    final opponentTime = opponentId != null ? arrangement.suggestedBy(opponentId) : null;
    final (:win, :draw, :loss) = arrangement.points;
    final obstacle = isPlannable ? _obstacle(myId!) : null;

    final challenges = isPlannable ? ref.watch(challengesProvider).value : null;
    bool isForThis(Challenge challenge) => challenge.arrangementId == arrangement.id;
    final received = challenges?.inward.firstWhereOrNull(isForThis);
    // The opponent has to be there for a game with a clock: those are sent again.
    final sent = challenges?.outward
        .where((challenge) => challenge.timeControl != .clock)
        .firstWhereOrNull(isForThis);

    return ListView(
      padding: Styles.verticalBodyPadding.add(MediaQuery.paddingOf(context)),
      children: [
        ListSection(
          margin: Styles.bodySectionBottomPadding,
          children: [
            for (final userId in [arrangement.user1, arrangement.user2])
              ListTile(
                title: ArrangementPlayer(
                  tournament: tournament,
                  arrangement: arrangement,
                  userId: userId,
                ),
              ),
          ],
        ),
        ListSection(
          margin: Styles.bodySectionBottomPadding,
          hasLeading: true,
          children: [
            ListTile(
              leading: Icon(tournament.meta.perf.icon),
              title: Text(tournament.meta.timeControlLabel(context.l10n)),
              subtitle: Text(
                '${tournament.meta.perf.label(context.l10n)} • '
                '${tournament.meta.rated ? context.l10n.rated : context.l10n.casual}',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard_outlined),
              title: Text('$win / $draw / $loss'),
              subtitle: const Text('Points (W/D/L)'),
            ),
            if (arrangement.startedAt case final startedAt?)
              ListTile(
                leading: const Icon(Icons.event_available),
                title: Text(formatTournamentDate(context, startedAt)),
                subtitle: const Text('Started at'),
              )
            else if (arrangement.scheduledAt case final scheduledAt?)
              ListTile(
                leading: Icon(Icons.event_available, color: context.lichessColors.green),
                title: Text(formatTournamentDate(context, scheduledAt)),
                subtitle: const Text('Scheduled at'),
              )
            else if (canSuggest) ...[
              if (opponentTime != null)
                ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(formatTournamentDate(context, opponentTime)),
                  subtitle: Text(
                    'Suggested by ${tournament.playerOf(opponentId)?.user.name ?? opponentId}',
                  ),
                  trailing: opponentTime.isAfter(DateTime.now())
                      ? FilledButton.tonal(
                          onPressed: () => _controller.suggestTime(arrangement, opponentTime),
                          child: Text(context.l10n.accept),
                        )
                      : null,
                ),
              if (myTime != null)
                ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(formatTournamentDate(context, myTime)),
                  subtitle: const Text('Suggested by you'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: context.l10n.cancel,
                    onPressed: () => _controller.suggestTime(arrangement, null),
                  ),
                ),
            ],
            if (canSuggest)
              ListTile(
                leading: const Icon(Icons.edit_calendar_outlined),
                title: Text(
                  (arrangement.scheduledAt ?? myTime ?? opponentTime) != null
                      ? 'Suggest different time'
                      : 'Suggest time',
                ),
                onTap: () => _pickTime(
                  tournament,
                  arrangement,
                  arrangement.scheduledAt ?? myTime ?? opponentTime,
                ),
              ),
          ],
        ),
        Padding(
          padding: Styles.horizontalBodyPadding,
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 8.0,
            children: [
              if (arrangement.gameId != null)
                FilledButton(
                  style: _buttonStyle,
                  onPressed: _isBusy
                      ? null
                      : () => _run(
                          () => openArrangementGame(context, ref, tournament, arrangement),
                          errorMessage: 'Could not load the game',
                        ),
                  child: const Text('Go to game'),
                )
              else if (sent != null) ...[
                Text(context.l10n.waitingForOpponent, textAlign: .center),
                FilledButton.tonal(
                  style: _buttonStyle,
                  onPressed: _isBusy
                      ? null
                      : () => _run(() async {
                          await ref.read(challengeRepositoryProvider).cancel(sent.id);
                          ref.invalidate(challengesProvider);
                        }, errorMessage: 'Error cancelling challenge'),
                  child: Text(context.l10n.cancel),
                ),
              ] else if (isPlannable) ...[
                FilledButton(
                  style: _buttonStyle,
                  onPressed: obstacle != null || _isBusy
                      ? null
                      : () => _run(
                          () => received != null ? _accept(received.id) : _challenge(arrangement),
                          errorMessage: 'Could not start the game',
                        ),
                  child: Text(
                    received != null ? 'Accept the challenge' : context.l10n.challengeToPlay,
                  ),
                ),
                Text(
                  obstacle ?? 'Game will not start automatically!',
                  textAlign: .center,
                  style: TextStyle(color: textShade(context, Styles.subtitleOpacity)),
                ),
              ],
              if (arrangement.isFinished &&
                  tournament.isStarted == true &&
                  tournament.isOrganizer(myId))
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48.0),
                    foregroundColor: context.lichessColors.red,
                  ),
                  onPressed: () => showConfirmDialog<void>(
                    context,
                    title: const Text('Annul results'),
                    isDestructiveAction: true,
                    onConfirm: () => _controller.annulResult(arrangement),
                  ),
                  child: const Text('Annul results'),
                ),
            ],
          ),
        ),
        if (arrangement.annulledGameIds.isNotEmpty)
          ListSection(
            header: const Text('Annulled games'),
            children: [
              for (final gameId in arrangement.annulledGameIds)
                ListTile(
                  title: Text(gameId.value),
                  onTap: () => Navigator.of(context).pushHidingTabBar(
                    AnalysisScreen.buildRoute(
                      AnalysisOptions.archivedGame(orientation: .sente, gameId: gameId),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  static final _buttonStyle = FilledButton.styleFrom(minimumSize: const Size.fromHeight(48.0));
}
