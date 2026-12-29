import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_history.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/duration.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/auth/sign_in_error.dart';
import 'package:lichess_mobile/src/view/chat/chat_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/tournament/arena/arena_games.dart';
import 'package:lichess_mobile/src/view/tournament/arena/arena_standing.dart';
import 'package:lichess_mobile/src/view/tournament/arena/team_battle.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_list.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_standing.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_faq.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_info.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_organizer.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_player_details.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:lichess_mobile/src/widgets/platform_tab_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class const TournamentScreen({required final TournamentId id, final UserId? initialPlayerId})
    extends ConsumerStatefulWidget {
  static const String routeName = '/tournament';

  static Route<void> buildRoute(TournamentId id, {UserId? initialPlayerId}) {
    return buildScreenRoute(
      screen: TournamentScreen(id: id, initialPlayerId: initialPlayerId),
      // The tournament id is carried in [RouteSettings.arguments] so that code
      // can identify which tournament a route in the navigation stack belongs to.
      settings: RouteSettings(name: routeName, arguments: id),
    );
  }

  @override
  ConsumerState<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState() extends ConsumerState<TournamentScreen> with RouteAware {
  RouteObserver<PageRoute<void>>? _pageRouteObserver;

  @override
  void initState() {
    super.initState();
    if (widget.initialPlayerId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showTournamentPlayerDetails(context, widget.id, widget.initialPlayerId!);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route is PageRoute) {
      _pageRouteObserver = pageRouteObserverOf(context)..subscribe(this, route);
    }
  }

  @override
  void dispose() {
    _pageRouteObserver?.unsubscribe(this);
    super.dispose();
  }

  /// Reopens the tournament socket if another screen took it.
  ///
  /// When another [TournamentScreen] for the same tournament is already in the route stack, the
  /// controller is kept alive and its `build` doesn't re-run, so this is what reopens the socket
  /// closed by the game we navigated through.
  void _reopenSocketIfNeeded() {
    if (mounted && ModalRoute.isCurrentOf(context) == true) {
      ref.read(tournamentControllerProvider(widget.id).notifier).reopenSocketIfNeeded();
    }
  }

  @override
  void didPush() {
    // Called by `subscribe`, from `didChangeDependencies`: not a time to invalidate a provider.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reopenSocketIfNeeded());
  }

  @override
  void didPopNext() {
    _reopenSocketIfNeeded();
  }

  @override
  void didPop() {
    if (mounted) {
      final joined = ref.read(tournamentControllerProvider(widget.id)).value?.hasJoined;
      if (joined == true) {
        ref.invalidate(myRecentGamesProvider);
        ref.invalidate(accountProvider);
      }
    }
    super.didPop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      tournamentControllerProvider(widget.id).select((value) => value.value?.currentGame),
      (prevGameId, currentGameId) {
        if (prevGameId != currentGameId && currentGameId != null) {
          // The dialogs over the game (e.g. its result) are on the root navigator.
          Navigator.of(context, rootNavigator: true).popUntil((route) => route is! PopupRoute);
          Navigator.of(context)
              .popUntil((route) => route.settings.name == TournamentScreen.routeName);
          Navigator.of(context)
              .pushHidingTabBar(GameScreen.buildRoute(source: ExistingGameSource(currentGameId)));
        }
      },
    );

    return switch (ref.watch(tournamentControllerProvider(widget.id))) {
      AsyncError(:final error) => PlatformScaffold(
        appBar: const PlatformAppBar(),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(child: Text('Could not load tournament: $error')),
        ),
      ),
      AsyncValue(:final value?) => _Body(id: widget.id, state: value),
      _ => const PlatformScaffold(
        appBar: PlatformAppBar(),
        body: Center(child: CircularProgressIndicator.adaptive()),
      ),
    };
  }
}

const _statusHeight = 35.0;

class const _Body({required final TournamentId id, required final TournamentState state})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authControllerProvider);
    // On iOS the app bar actions leave too little room for the title, so it heads the body.
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final timeLeft = state.tournament.timeToStart ?? state.tournament.timeToFinish;
    final status = authUser == null
        ? null
        : state.tournament.isCandidate
        ? (text: context.l10n.waitingForApproval, color: context.lichessColors.primary)
        : !state.isWaitingForPairing
        ? null
        : state.tournament.pairingsClosed
        ? (text: context.l10n.tournamentPairingsAreNowClosed, color: context.lichessColors.primary)
        : (state.tournament.nbActivePlayers ?? state.tournament.nbPlayers) > 1
        ? (text: context.l10n.standByX(authUser.user.name), color: context.lichessColors.green)
        : (text: context.l10n.waitingForPlayersToPair, color: context.lichessColors.green);

    final tournament = state.tournament;
    final isOver = tournament.isFinished == true;
    final isOrganizer = !isOver && tournament.isOrganizer(authUser?.user.id);

    final standingWidgets = [
      if (isOrganizer) TournamentOrganizerSection(tournament: tournament),
      if (tournament.teamStanding != null) ...[TeamStandingCard(state), const SizedBox(height: 16)],
      ArenaStandingCard(state),
    ];

    final tournamentSecondaryInfoWidgets = [
      if (isOver)
        TournamentCompleteCard(state: state)
      else if (tournament.isStarted != true)
        TournamentHelp(tournament: tournament)
      else if (tournament.featuredGame != null)
        ArenaFeaturedGame(
          tournament.featuredGame!,
          tournament.meta.variant.rule,
          state.isSpectator,
        ),
      if (tournament.duels.isNotEmpty && state.isSpectator) ...[
        const SizedBox(height: 16),
        ArenaTopGames(duels: tournament.duels),
      ],
    ];

    final bottomSheetSpacer = status != null
        ? const SizedBox(height: _statusHeight)
        : const SizedBox.shrink();

    final screen = FocusDetector(
      // Navigation is handled by the route callbacks of the screen state; this covers what they
      // don't see: switching back to this tab, or bringing the app back to the foreground.
      onFocusGained: () {
        // Visibility changes are reported up to 500ms late, and a route being covered by a push
        // may still be reported fully visible: only the top route may take the socket, or it
        // would take it from the screen pushed on top of it (e.g. the game of a pairing).
        if (context.mounted && ModalRoute.isCurrentOf(context) == true) {
          ref.read(tournamentControllerProvider(id).notifier).reopenSocketIfNeeded();
        }
      },
      child: PlatformScaffold(
        extendBody: isIOS,
        appBar: PlatformAppBar(
          // A long title, next to the actions.
          centerTitle: false,
          title: isIOS ? null : _Title(state: state),
          actions: [
            SemanticIconButton(
              icon: const PlatformShareIcon(),
              semanticsLabel: 'Share tournament',
              onPressed: () =>
                  launchShareDialog(context, ShareParams(uri: lichessUri('/tournament/$id'))),
            ),
            if (state.tournament.isFinished != true)
              SocketPingRatingIcon(socketUri: TournamentController.socketUri(id)),
            if (timeLeft != null)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state.tournament.timeToStart != null)
                      Text(context.l10n.mobileStartingIn, style: const TextStyle(fontSize: 14)),
                    CountdownClockBuilder(
                      timeLeft: timeLeft.$1,
                      clockUpdatedAt: timeLeft.$2,
                      active: true,
                      tickInterval: const Duration(seconds: 1),
                      builder: (BuildContext context, Duration timeLeft) => Text(
                        '${timeLeft.toCountdown(context.l10n)} ',
                        style: const TextStyle(
                          fontSize: 16.0,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          bottom: tournament.isArena
              ? null
              : PlatformTabBar(tabs: [context.l10n.games, context.l10n.standing, 'Info']),
        ),
        // The list scrolls under the glass bottom bar buttons.
        body: BottomBarScrollEdgeEffect(
          barHeight: BottomBar.heightOf(context),
          color: Theme.of(context).scaffoldBackgroundColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTabletLandscape =
                  constraints.maxWidth > constraints.maxHeight && isTabletOrLarger(context);
              final listPadding = Styles.verticalBodyPadding.add(MediaQuery.paddingOf(context));
              if (!tournament.isArena) {
                return TabBarView(
                  children: [
                    ArrangementList(
                      tournament: tournament,
                      padding: listPadding.add(
                        EdgeInsets.only(bottom: status != null ? _statusHeight : 0.0),
                      ),
                    ),
                    ListView(
                      padding: Styles.horizontalBodyPadding.add(listPadding),
                      children: [
                        ArrangementStanding(state: state),
                        bottomSheetSpacer,
                      ],
                    ),
                    ListView(
                      padding: Styles.horizontalBodyPadding.add(listPadding),
                      children: [
                        if (isIOS) _BodyTitle(state: state),
                        if (isOrganizer) TournamentOrganizerSection(tournament: tournament),
                        TournamentInfoCard(tournament: tournament),
                        const SizedBox(height: 16),
                        if (isOver)
                          TournamentCompleteCard(state: state)
                        else
                          TournamentFaq(format: tournament.meta.format, tournament: tournament),
                        bottomSheetSpacer,
                      ],
                    ),
                  ],
                );
              }
              return isTabletLandscape
                  ? Padding(
                      padding: Styles.horizontalBodyPadding,
                      child: Row(
                        spacing: 16.0,
                        children: [
                          Expanded(
                            flex: 1,
                            child: ListView(
                              padding: listPadding,
                              children: [
                                if (isIOS) _BodyTitle(state: state),
                                TournamentInfoCard(tournament: state.tournament),
                                const SizedBox(height: 16),
                                ...tournamentSecondaryInfoWidgets,
                                bottomSheetSpacer,
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: ListView(
                              padding: listPadding,
                              children: [...standingWidgets, bottomSheetSpacer],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: Styles.horizontalBodyPadding.add(listPadding),
                      children: [
                        if (isIOS) _BodyTitle(state: state),
                        TournamentInfoCard(tournament: state.tournament),
                        const SizedBox(height: 16),
                        ...standingWidgets,
                        const SizedBox(height: 16),
                        ...tournamentSecondaryInfoWidgets,
                        bottomSheetSpacer,
                      ],
                    );
            },
          ),
        ),
        bottomSheet: status != null
            ? Material(
                child: Container(
                  height: _statusHeight,
                  width: double.infinity,
                  color: status.color,
                  child: Padding(
                    padding: Styles.horizontalBodyPadding,
                    child: Center(
                      child: Text(
                        status.text,
                        style: const TextStyle(color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
        bottomNavigationBar: _BottomBar(state),
      ),
    );
    if (tournament.isArena) return screen;

    // Before the start there is only the description to see, except for the players, who can
    // already agree on the times of their games.
    return DefaultTabController(
      length: 3,
      initialIndex: tournament.me != null && !isOver
          ? 0
          : tournament.isStarted == true || isOver
          ? 1
          : 2,
      child: screen,
    );
  }
}

class const _Title({required final TournamentState state}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppBarTitleText(state.tournament.meta.fullName, maxLines: 2);
  }
}

class const _BodyTitle({required final TournamentState state}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        state.tournament.meta.fullName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Styles.title,
      ),
    );
  }
}

class const _BottomBar(final TournamentState state) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState() extends ConsumerState<_BottomBar> {
  bool joinOrLeaveInProgress = false;

  /// Joins the tournament, after a question about the team or the password if needed, or leaves.
  Future<void> _joinOrLeave() async {
    final TournamentState(:tournament, :canLeave, :hasJoined) = widget.state;
    TeamId? teamId;
    String? entryCode;
    if (!canLeave) {
      final teamBattle = tournament.meta.teamBattle;
      if (teamBattle?.joinWith case final teams?) {
        if (teams.isEmpty) {
          showSnackBar(
            context,
            'None of your teams are participating in this tournament',
            type: SnackBarType.error,
          );
          return;
        }
        // The team cannot be changed afterwards.
        teamId = teams.length == 1 || hasJoined
            ? teams.first
            : await _showTeamSelectionDialog(context, teamBattle!);
        if (teamId == null) return;
      } else if (tournament.private && !hasJoined) {
        entryCode = await _showEntryCodeDialog(context);
        if (entryCode == null || entryCode.isEmpty) return;
      }
    }
    if (!mounted) return;
    // Until the server says over the socket that the players changed.
    setState(() => joinOrLeaveInProgress = true);
    try {
      await ref
          .read(tournamentControllerProvider(widget.state.id).notifier)
          .joinOrLeave(teamId: teamId, entryCode: entryCode);
    } catch (e) {
      if (!mounted) return;
      setState(() => joinOrLeaveInProgress = false);
      showSnackBar(
        context,
        entryCode != null && e is ServerException && e.statusCode == 400
            ? context.l10n.incorrectPassword
            : canLeave
            ? 'Could not leave the tournament'
            : 'Could not join the tournament',
        type: SnackBarType.error,
      );
    }
  }

  String _joinLabel(AppLocalizations l10n) {
    final TournamentState(:tournament, :hasJoined) = widget.state;
    if (tournament.isDenied) return l10n.denied;
    if (hasJoined) return l10n.join;
    if (tournament.isFull) return l10n.tourFull;
    if (tournament.isClosed) return l10n.tourClosed;
    return tournament.candidatesOnly ? l10n.askToJoin : l10n.join;
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authControllerProvider);
    final signInState = ref.watch(signInMutation);
    final kidModeAsync = ref.watch(kidModeProvider);
    final isPause =
        widget.state.tournament.isStarted == true && !widget.state.tournament.isCandidate;

    ref.listen(signInMutation, (_, next) => showSignInErrorSnackBar(context, next));

    ref.listen(
      tournamentControllerProvider(widget.state.id)
          .select((value) => (value.value?.joined, value.value?.tournament.isCandidate)),
      (previous, current) {
        if (previous != current) {
          setState(() {
            joinOrLeaveInProgress = false;
          });
        }
      },
    );

    return BottomBar(
      cupertinoGlass: true,
      children: [
        if (widget.state.chatOptions != null && kidModeAsync.value == false)
          ChatBottomBarButton(options: widget.state.chatOptions!),

        if (widget.state.tournament.isFinished != true && authUser != null)
          if (joinOrLeaveInProgress)
            const Center(child: CircularProgressIndicator.adaptive())
          else if (widget.state.canLeave)
            BottomBarButton(
              label: isPause ? context.l10n.pause : context.l10n.withdraw,
              icon: isPause ? Icons.pause : Icons.logout,
              showLabel: true,
              onTap: _joinOrLeave,
            )
          else if (!widget.state.joined)
            BottomBarButton(
              label: _joinLabel(context.l10n),
              icon: Icons.play_arrow,
              showLabel: true,
              prominent: true,
              onTap: widget.state.canJoin ? _joinOrLeave : null,
            )
          else
            const SizedBox.shrink()
        else if (widget.state.tournament.isFinished != true)
          BottomBarButton(
            label: context.l10n.signIn,
            showLabel: true,
            icon: Icons.login,
            onTap: switch (signInState) {
              MutationPending() => null,
              _ => () => startSignIn(ref),
            },
          ),
      ],
    );
  }
}

Future<TeamId?> _showTeamSelectionDialog(BuildContext context, TeamBattleData teamBattle) {
  return showDialog<TeamId>(
    context: context,
    builder: (context) {
      return PlatformAlertDialog(
        title: Text(context.l10n.teamPickYourTeam),
        content: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                context.l10n.teamWhichTeam,
                style: TextStyle(fontSize: 14, color: textShade(context, 0.7)),
              ),
            ),
            ...teamBattle.joinWith!.map((teamId) {
              final teamName = teamBattle.teams[teamId];
              return ListTile(
                title: Text(teamName ?? teamId.value),
                onTap: () => Navigator.of(context).pop(teamId),
              );
            }),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
        ],
      );
    },
  );
}

Future<String?> _showEntryCodeDialog(BuildContext context) {
  final TextEditingController controller = TextEditingController();

  return showDialog<String>(
    context: context,
    builder: (context) {
      return PlatformAlertDialog(
        title: Text(context.l10n.password),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(context.l10n.join),
          ),
        ],
      );
    },
  );
}
