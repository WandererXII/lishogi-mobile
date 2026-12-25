import 'dart:io';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart' hide File;
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_history.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_providers.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/duration.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/auth/sign_in_error.dart';
import 'package:lichess_mobile/src/view/chat/chat_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_l10n.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:lichess_mobile/src/widgets/side_indicator.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart' show getTemporaryDirectory;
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
          _showPlayerDetails(context, widget.id, widget.initialPlayerId!);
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

    final standingWidgets = [
      if (state.tournament.teamStanding != null) ...[
        _TeamStanding(state),
        const SizedBox(height: 16),
      ],
      _Standing(state),
    ];

    final tournamentSecondaryInfoWidgets = [
      if (!state.tournament.isArena)
        _Arrangements(state: state)
      else if (state.tournament.isStarted != true && state.tournament.isFinished != true)
        _TournamentHelp(state: state)
      else if (state.tournament.isFinished == true)
        _TournamentCompleteWidget(state: state)
      else if (state.tournament.featuredGame != null)
        _FeaturedGame(
          state.tournament.featuredGame!,
          state.tournament.meta.variant.rule,
          state.isSpectator,
        ),
    ];

    final bottomSheetSpacer = status != null ? const SizedBox(height: 35) : const SizedBox.shrink();

    return FocusDetector(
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
              return Padding(
                padding: Styles.horizontalBodyPadding,
                child: isTabletLandscape
                    ? Row(
                        spacing: 16.0,
                        children: [
                          Expanded(
                            flex: 1,
                            child: ListView(
                              padding: listPadding,
                              children: [
                                if (isIOS) _BodyTitle(state: state),
                                _TournamentInfoCard(tournament: state.tournament),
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
                      )
                    : ListView(
                        padding: listPadding,
                        children: [
                          if (isIOS) _BodyTitle(state: state),
                          _TournamentInfoCard(tournament: state.tournament),
                          const SizedBox(height: 16),
                          ...standingWidgets,
                          const SizedBox(height: 16),
                          ...tournamentSecondaryInfoWidgets,
                          bottomSheetSpacer,
                        ],
                      ),
              );
            },
          ),
        ),
        bottomSheet: status != null
            ? Material(
                child: Container(
                  height: 35,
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
  }
}

class const _TournamentInfoCard({required final Tournament tournament}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: Styles.bodySectionPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TournamentInfo(tournament),
            if (tournament.meta.teamBattle != null) ...[
              const SizedBox(height: 10),
              _TeamInfo(tournament.meta.teamBattle!),
            ],
            if (tournament.verdicts.list.isNotEmpty) ...[
              const SizedBox(height: 10),
              _Verdicts(tournament.verdicts),
            ],
            if (tournament.isArena && !tournament.berserkable) ...[
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  children: [
                    const WidgetSpan(child: Icon(LichessIcons.berserk, size: 16)),
                    TextSpan(text: ' ${context.l10n.arenaNoBerserkAllowed}'),
                  ],
                ),
              ),
            ],
            if (tournament.description case final description?
                when description.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _ExpandableDescription(description: description),
            ],
          ],
        ),
      ),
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

class const _TournamentHelp({required final TournamentState state}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Styles.bodySectionPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // show a saying about shogi if available
          if (state.tournament.proverb != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Theme.of(context).dividerColor, width: 1),
                        bottom: BorderSide(color: Theme.of(context).dividerColor, width: 1),
                      ),
                    ),
                    child: Text(
                      state.tournament.proverb!.japanese,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      state.tournament.proverb!.english,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: Styles.verticalBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.arenaIsItRated, style: Styles.sectionTitle),
                const SizedBox(height: 10),
                if (state.tournament.meta.rated)
                  Text(context.l10n.arenaIsRated)
                else
                  Text(context.l10n.arenaIsNotRated),
              ],
            ),
          ),
          Padding(
            padding: Styles.verticalBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.arenaHowAreScoresCalculated, style: Styles.sectionTitle),
                const SizedBox(height: 10),
                Text(context.l10n.arenaHowAreScoresCalculatedAnswer),
              ],
            ),
          ),
          if (state.tournament.berserkable)
            Padding(
              padding: Styles.verticalBodyPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.arenaBerserk, style: Styles.sectionTitle),
                  const SizedBox(height: 10),
                  Text(context.l10n.arenaBerserkAnswer),
                ],
              ),
            ),
          Padding(
            padding: Styles.verticalBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.arenaHowIsTheWinnerDecided, style: Styles.sectionTitle),
                const SizedBox(height: 10),
                Text(context.l10n.arenaHowIsTheWinnerDecidedAnswer),
              ],
            ),
          ),
          Padding(
            padding: Styles.verticalBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.arenaHowDoesPairingWork, style: Styles.sectionTitle),
                const SizedBox(height: 10),
                Text(context.l10n.arenaHowDoesPairingWorkAnswer),
              ],
            ),
          ),
          Padding(
            padding: Styles.verticalBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.arenaHowDoesItEnd, style: Styles.sectionTitle),
                const SizedBox(height: 10),
                Text(context.l10n.arenaHowDoesItEndAnswer),
              ],
            ),
          ),
          Padding(
            padding: Styles.verticalBodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.arenaOtherRules, style: Styles.sectionTitle),
                const SizedBox(height: 10),
                Text(context.l10n.arenaThereIsACountdown),
                const SizedBox(height: 6),
                Text(context.l10n.arenaDrawingWithinNbMoves(10)),
                const SizedBox(height: 6),
                Text(context.l10n.arenaDrawStreak('30')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class const _ExpandableDescription({required final String description}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ExpansionTile(
      leading: const Icon(Icons.info_outline),
      title: Text(context.l10n.description),
      tilePadding: EdgeInsets.zero,
      shape: LinearBorder.none,
      collapsedShape: LinearBorder.none,
      expandedCrossAxisAlignment: .start,
      expandedAlignment: .centerLeft,
      children: [
        MarkdownBody(
          data: description,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
              .copyWith(a: Styles.linkStyle(context)),
          softLineBreak: true,
          onTapLink: (text, url, title) {
            if (url != null) {
              ref.read(appLinksServiceProvider).onLinkifyOpen(context, UrlElement(url));
            }
          },
        ),
      ],
    );
  }
}

class const _TeamStanding(final TournamentState state) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamStanding = state.tournament.teamStanding;
    if (teamStanding == null) {
      return const SizedBox.shrink();
    }

    final teamBattle = state.tournament.meta.teamBattle;
    if (teamBattle == null) {
      return const SizedBox.shrink();
    }
    final totalTeams = teamBattle.teams.length;

    return Card(
      clipBehavior: .hardEdge,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(context.l10n.mobileTeamStandings, style: Styles.sectionTitle),
          ),
          ...teamStanding.map(
            (team) => _TeamStandingTile(
              team: team,
              teamName: teamBattle.teams[team.id],
              nbLeaders: teamBattle.nbLeaders,
              tournamentId: state.id,
            ),
          ),
          if (totalTeams > 10)
            ListTile(
              title: Text(
                context.l10n.arenaViewAllXTeams(totalTeams),
                textAlign: .center,
                style: TextStyle(color: context.lichessColors.primary),
              ),
              onTap: () {
                Navigator.of(context).push(_AllTeamsScreen.buildRoute(state.id, teamBattle));
              },
            ),
        ],
      ),
    );
  }
}

class const _TeamStandingTile({
  required final TeamStanding team,
  required final String? teamName,
  required final int nbLeaders,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: .compact,
      tileColor: team.rank.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      leading: Text(team.rank.toString().padLeft(2).padRight(3), textAlign: .center),
      title: Text(
        teamName ?? team.id.value,
        style: const TextStyle(fontWeight: .bold),
        overflow: .ellipsis,
      ),
      subtitle: team.players.isNotEmpty
          ? Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 14, color: textShade(context, 0.6)),
                children: [
                  WidgetSpan(
                    alignment: .middle,
                    child: UserFullNameWidget(
                      user: team.players.first.user,
                      style: TextStyle(fontSize: 14, color: textShade(context, 0.6)),
                      showPatron: false,
                    ),
                  ),
                  TextSpan(
                    text:
                        '  ${team.players.take(nbLeaders).map((p) => p.score.toString()).join(' + ')}',
                  ),
                ],
              ),
              overflow: .ellipsis,
              maxLines: 3,
            )
          : null,
      trailing: Text(
        team.score.toString().padLeft(2),
        style: const TextStyle(fontWeight: .bold, fontSize: 14),
      ),
      onTap: () {
        _showTeamDetails(context, tournamentId, team.id);
      },
    );
  }
}

class const _Standing(final TournamentState state) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standing = state.tournament.standing;
    if (standing == null) {
      return const SizedBox.shrink();
    }
    return Card(
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          if (state.tournament.isArena) _StandingControls(state: state),
          // The other formats have only one page, with all the players.
          for (final player
              in state.tournament.isArena
                  ? standing.players.take(kStandingsPageSize)
                  : standing.players)
            _StandingPlayer(player: player, state: state),
        ],
      ),
    );
  }
}

class const _StandingPlayer({
  required final StandingPlayer player,
  required final TournamentState state,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentId = state.id;
    final isMe = ref.watch(authControllerProvider)?.user.id == player.user.id;
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: VisualDensity.compact,
      selected: isMe,
      tileColor: player.rank.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      leading: player.withdraw
          ? Icon(Icons.pause, color: textShade(context, 0.3), size: 20)
          : Text(player.rank.toString().padLeft(2).padRight(3), textAlign: TextAlign.center),
      title: UserFullNameWidget(
        user: player.user,
        rating: player.rating,
        provisional: player.provisional,
        shouldShowOnline: false,
      ),
      subtitle: player.sheet.scores.isNotEmpty ? _Scores(player.sheet.scores) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Visibility.maintain(
            visible: player.sheet.fire,
            child: Icon(LichessIcons.streak, size: 15, color: context.lichessColors.brag),
          ),
          Text(
            player.score.toString().padLeft(2),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
      onTap: () {
        _showPlayerDetails(context, tournamentId, player.user.id);
      },
    );
  }
}

class const _Scores(final IList<int> scores) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: scores.reversed
          .map(
            (score) => Text(
              softWrap: false,
              '$score',
              style: TextStyle(
                color: score >= 4
                    ? context.lichessColors.brag
                    : score > 1
                    ? context.lichessColors.green
                    : textShade(context, 0.5),
                letterSpacing: 0.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class const _StandingControls({required final TournamentState state}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        SemanticIconButton(
          onPressed: state.hasPreviousPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadPreviousStandingsPage
              : null,
          onLongPress: state.hasPreviousPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadFirstStandingsPage
              : null,
          semanticsLabel: context.l10n.mobilePreviousPage,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            '${state.firstRankOfPage}-${min(state.firstRankOfPage + kStandingsPageSize - 1, state.tournament.nbPlayers)} / ${state.tournament.nbPlayers}',
            style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
            textAlign: TextAlign.center,
          ),
        ),
        SemanticIconButton(
          onPressed: state.hasNextPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadNextStandingsPage
              : null,
          onLongPress: state.hasNextPage
              ? ref.read(tournamentControllerProvider(state.id).notifier).loadLastStandingsPage
              : null,
          semanticsLabel: context.l10n.studyNext,
          icon: const Icon(Icons.chevron_right),
        ),
        if (state.tournament.me != null)
          SemanticIconButton(
            onPressed: ref.read(tournamentControllerProvider(state.id).notifier).jumpToMyPage,
            icon: const Icon(Icons.person_pin_circle_outlined),
            semanticsLabel: context.l10n.mobileTournamentJumpToMyPage,
          ),
      ],
    );
  }
}

class const _TournamentInfo(final Tournament tournament) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(tournament.meta.perf.icon, size: 36),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${tournament.meta.timeControlLabel(context.l10n)} • ${tournament.meta.perf.label(context.l10n)} • ${tournament.meta.durationLabel(context.l10n)}',
              ),
              Text(
                '${tournament.meta.rated ? context.l10n.rated : context.l10n.casual} • ${tournament.meta.format.label}',
              ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      ],
    );
  }
}

class const _TeamInfo(final TeamBattleData teamBattle) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.group, size: 30.0),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                context.l10n.teamBattleOfXTeamsYLeaders(
                  teamBattle.teams.length.toString(),
                  teamBattle.nbLeaders.toString(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class const _Verdicts(final Verdicts verdicts) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(authControllerProvider)?.user.id != null;

    if (verdicts.list.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Icon(
          isLoggedIn && verdicts.accepted ? Icons.check : Icons.lock,
          color: isLoggedIn
              ? verdicts.accepted
                    ? context.lichessColors.green
                    : context.lichessColors.red
              : null,
          size: 30.0,
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final verdict in verdicts.list)
                Text(
                  verdict.condition,
                  style: TextStyle(
                    color: isLoggedIn
                        ? verdict.ok
                              ? context.lichessColors.green
                              : context.lichessColors.red
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The games to play in a tournament that is not an arena.
class const _Arrangements({required final TournamentState state}) extends ConsumerWidget {
  /// Opens the game of [arrangement]: to play it, to watch it, or to look at it afterwards.
  Future<void> _openGame(
    BuildContext context,
    WidgetRef ref,
    Arrangement arrangement, {
    required LightUser? player,
  }) async {
    final Arrangement(:gameId, :side, :user1, :user2, :isOngoing) = arrangement;
    if (gameId == null) return;
    final navigator = Navigator.of(context);
    final myId = ref.read(authControllerProvider)?.user.id;
    if (isOngoing && myId != null && (myId == user1 || myId == user2)) {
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
        TvScreen.buildRoute(gameId: gameId, orientation: side ?? Side.sente, user: player),
      );
    } else {
      navigator.pushHidingTabBar(
        AnalysisScreen.buildRoute(
          AnalysisOptions.archivedGame(orientation: side ?? Side.sente, gameId: gameId),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arrangements = state.tournament.arrangements;
    if (arrangements.isEmpty) return const SizedBox.shrink();
    final players = {
      for (final player in state.tournament.standing?.players ?? const <StandingPlayer>[])
        player.user.id: player.user,
    };
    String nameOf(UserId? id) => players[id]?.name ?? id?.value ?? '?';

    return Card(
      clipBehavior: .hardEdge,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(context.l10n.games, style: Styles.sectionTitle),
          ),
          for (final arrangement in arrangements)
            if (arrangement case Arrangement(
              :final user1,
              :final user2,
              :final name,
              :final winner,
              :final gameId,
              :final scheduledAt,
              :final isOngoing,
            ))
              ListTile(
                title: Text('${nameOf(user1)} – ${nameOf(user2)}'),
                subtitle: switch ([
                  ?name,
                  if (isOngoing)
                    context.l10n.playingRightNow
                  else if (scheduledAt != null && gameId == null)
                    DateFormat.yMMMd().add_Hm().format(scheduledAt.toLocal()),
                ]) {
                  [] => null,
                  final details => Text(details.join(' • ')),
                },
                trailing: gameId != null && !isOngoing
                    ? Text(switch (winner) {
                        null => '½–½',
                        final winner => winner == user1 ? '1–0' : '0–1',
                      })
                    : null,
                onTap: gameId != null
                    ? () => _openGame(context, ref, arrangement, player: players[user1])
                    : null,
              ),
        ],
      ),
    );
  }
}

class const _FeaturedGame(final FeaturedGame featuredGame, final Rule rule, final bool isSpectator)
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return BoardThumbnail(
          width: constraints.maxWidth,
          orientation: featuredGame.orientation,
          sfen: featuredGame.sfen,
          rule: rule,
          header: _FeaturedGamePlayer(game: featuredGame, side: featuredGame.orientation.opposite),
          footer: _FeaturedGamePlayer(game: featuredGame, side: featuredGame.orientation),
          lastMove: featuredGame.lastMove,
          onTap: isSpectator
              ? () {
                  Navigator.of(context).pushHidingTabBar(
                    TvScreen.buildRoute(
                      gameId: featuredGame.id,
                      orientation: featuredGame.orientation,
                      user: featuredGame.playerOf(featuredGame.orientation).user,
                    ),
                  );
                }
              : null,
        );
      },
    );
  }
}

class const _FeaturedGamePlayer({required final FeaturedGame game, required final Side side})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final player = game.playerOf(side);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Text('#${player.rank} ', style: const TextStyle(fontWeight: FontWeight.bold)),
                Flexible(
                  child: UserFullNameWidget(
                    user: player.user,
                    showPatron: false,
                    rating: player.rating,
                    provisional: player.provisional,
                  ),
                ),
              ],
            ),
          ),
          if (player.berserk == true) ...[
            const SizedBox(width: 5),
            const Icon(LichessIcons.berserk, size: 16),
          ],
        ],
      ),
    );
  }
}

class const _TournamentCompleteWidget({required final TournamentState state})
    extends ConsumerWidget {
  static const _headerStyle = TextStyle();
  static const _valueStyle = TextStyle(fontWeight: FontWeight.bold);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authControllerProvider);

    final stats = state.tournament.stats;
    if (stats == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: Styles.bodySectionPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.tournamentComplete, style: Styles.sectionTitle),
            const SizedBox(height: 10),
            DataTable(
              headingRowHeight: 0,
              dividerThickness: 0,
              horizontalMargin: 0,
              columns: const [
                DataColumn(label: SizedBox.shrink()),
                DataColumn(label: SizedBox.shrink()),
              ],
              rows: [
                DataRow(
                  cells: [
                    DataCell(Text(context.l10n.averageElo, style: _headerStyle)),
                    DataCell(Text(stats.averageRating.toString(), style: _valueStyle)),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text(context.l10n.gamesPlayed, style: _headerStyle)),
                    DataCell(Text(stats.nbGames.toString(), style: _valueStyle)),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text(context.l10n.movesPlayed, style: _headerStyle)),
                    DataCell(Text(stats.nbMoves.toString(), style: _valueStyle)),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text(context.l10n.xWins(context.l10n.sente), style: _headerStyle)),
                    DataCell(Text('${stats.senteWinRate}%', style: _valueStyle)),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text(context.l10n.xWins(context.l10n.gote), style: _headerStyle)),
                    DataCell(Text('${stats.goteWinRate}%', style: _valueStyle)),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text(context.l10n.mobileDrawRate, style: _headerStyle)),
                    DataCell(Text('${stats.drawRate}%', style: _valueStyle)),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text(context.l10n.berserkRate, style: _headerStyle)),
                    DataCell(Text('${stats.berserkRate}%', style: _valueStyle)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            LoadingButtonBuilder<File>(
              fetchData: () => _downloadGames(ref),
              builder: (context, isLoading, fetchData) {
                return ListTile(
                  leading: const Icon(Icons.download),
                  title: Text(context.l10n.exportGames),
                  enabled: !isLoading,
                  onTap: () async {
                    final file = await fetchData();
                    if (context.mounted) {
                      launchShareDialog(
                        context,
                        ShareParams(
                          fileNameOverrides: [
                            'lishogi_tournament_${state.tournament.startsAt}.${state.tournament.id}.kif',
                          ],
                          files: [XFile(file.path, mimeType: 'text/plain')],
                        ),
                      );
                    }
                  },
                );
              },
            ),
            if (authUser != null)
              LoadingButtonBuilder<File>(
                fetchData: () => _downloadGames(ref, authUser.user),
                builder: (context, isLoading, fetchData) {
                  return ListTile(
                    leading: const Icon(Icons.download),
                    title: Text(context.l10n.mobileDownloadMyGames),
                    enabled: !isLoading,
                    onTap: () async {
                      final file = await fetchData();
                      if (context.mounted) {
                        launchShareDialog(
                          context,
                          ShareParams(
                            fileNameOverrides: [
                              'lishogi_tournament_${state.tournament.startsAt}.${state.tournament.id}_${authUser.user.name}.kif',
                            ],
                            files: [XFile(file.path, mimeType: 'text/plain')],
                          ),
                        );
                      }
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  static final _dateFormat = DateFormat('yyyy-MM-dd');

  Future<File> _downloadGames(WidgetRef ref, [LightUser? player]) async {
    final tempDir = await getTemporaryDirectory();
    final file = File(
      '${tempDir.path}/lishogi_tournament${state.tournament.startsAt != null ? '_${_dateFormat.format(state.tournament.startsAt!)}' : ''}_${state.tournament.id}${player?.name != null ? '_${player?.name}' : ''}.kif',
    );
    final res = await ref
        .read(tournamentRepositoryProvider)
        .downloadTournamentGames(state.tournament.id, file, userId: player?.id);
    if (res) {
      return file;
    } else {
      throw Exception('Failed to download tournament games');
    }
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

void _showPlayerDetails(BuildContext context, TournamentId tournamentId, UserId userId) {
  showAdaptiveNavigationSheet<void>(
    context: context,
    builder: (_) => _TournamentPlayerDetailsScreen(tournamentId: tournamentId, userId: userId),
  );
}

/// The details of a player of the tournament: the first page of the player details sheet, or a
/// page pushed in the team details sheet.
class const _TournamentPlayerDetailsScreen({
  required final TournamentId tournamentId,
  required final UserId userId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerAsync = ref.watch(tournamentPlayerProvider((tournamentId, userId)));
    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: _TournamentPlayerDetailsTitle(tournamentId: tournamentId, userId: userId),
      ),
      body: WhenRouteSettled(
        ready: playerAsync.hasValue || playerAsync.hasError,
        placeholder: const Center(child: CircularProgressIndicator.adaptive()),
        builder: (context) => switch (playerAsync) {
          AsyncData(value: final player) => _TournamentPlayerDetails(
            player: player,
            tournamentId: tournamentId,
          ),
          AsyncError(:final error) => Center(child: Text('Error loading player data: $error')),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }
}

/// The title of the player details sheet: the rank and name of the player, once loaded and the
/// sheet open.
class const _TournamentPlayerDetailsTitle({
  required final TournamentId tournamentId,
  required final UserId userId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(tournamentPlayerProvider((tournamentId, userId))).value;
    final isSpectator = ref.watch(
      tournamentControllerProvider(tournamentId).select((s) => s.value?.isSpectator == true),
    );
    return WhenRouteSettled(
      ready: player != null,
      placeholder: const SizedBox.shrink(),
      builder: (context) => Row(
        mainAxisSize: .min,
        children: [
          Text('#${player!.rank}'),
          const SizedBox(width: 8),
          Flexible(
            child: UserFullNameWidget(
              user: player.user,
              rating: player.rating,
              onTap: isSpectator
                  ? () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(player.user))
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class const _TournamentPlayerDetails({
  required final TournamentPlayer player,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentState = ref.watch(tournamentControllerProvider(tournamentId));
    final teamName = player.teamId != null
        ? tournamentState.value?.tournament.meta.teamBattle?.teams[player.teamId!]
        : null;
    return ListView(
      padding: const EdgeInsets.all(16).add(MediaQuery.paddingOf(context)),
      children: [
        if (teamName != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              teamName,
              textAlign: .center,
              style: const TextStyle(fontWeight: .w500, fontSize: 14),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            child: Column(
              children: [
                _StatRow(
                  label: context.l10n.stormScore,
                  value: '${player.score}',
                  prefix: player.fire
                      ? Icon(LichessIcons.streak, size: 15, color: context.lichessColors.brag)
                      : null,
                ),
                if (player.performance != null)
                  _StatRow(
                    label: context.l10n.performance,
                    value: player.performance.toString() + (player.stats.game < 3 ? '?' : ''),
                  ),
                if (player.stats.game > 0) ...[
                  _StatRow(label: context.l10n.gamesPlayed, value: '${player.stats.game}'),
                  if (player.stats.win > 0)
                    _StatRow(
                      label: context.l10n.winRate,
                      value: '${((player.stats.win / player.stats.game) * 100).round()}%',
                    ),
                  _StatRow(
                    label: context.l10n.berserkRate,
                    value: '${((player.stats.berserk / player.stats.game) * 100).round()}%',
                  ),
                ],
                if (player.pairings.isNotEmpty)
                  _StatRow(
                    label: context.l10n.averageOpponent,
                    value: '${_calculateAverageOpponentRating(player)}',
                  ),
              ],
            ),
          ),
        ),

        if (player.pairings.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(context.l10n.games, style: Styles.sectionTitle),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.hardEdge,
            child: Column(
              children: [
                ...player.pairings.asMap().entries.map(
                  (entry) => _PairingTile(
                    pairing: entry.value,
                    tournamentId: tournamentId,
                    player: player.user,
                    index: entry.key,
                    nbGames: max(player.stats.game, player.pairings.length),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class const _StatRow({
  required final String label,
  required final String value,
  final Widget? prefix,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: textShade(context, 0.6))),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?prefix,
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

class const _PairingTile({
  required final TournamentPairing pairing,
  required final LightUser player,
  required final int index,
  required final int nbGames,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentState = ref.watch(tournamentControllerProvider(tournamentId));

    final resultColor = pairing.score != null && pairing.score! >= 4
        ? context.lichessColors.brag
        : pairing.win == true
        ? context.lichessColors.green
        : pairing.status == GameStatus.draw || pairing.status == GameStatus.repetition
        ? null
        : context.lichessColors.red;

    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: VisualDensity.compact,
      tileColor: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      onTap: tournamentState.value?.isSpectator == true
          ? () {
              // If game is finished (status neither started nor created), go to analysis board
              if (pairing.status != GameStatus.started && pairing.status != GameStatus.created) {
                Navigator.of(context).pushHidingTabBar(
                  AnalysisScreen.buildRoute(
                    AnalysisOptions.archivedGame(
                      orientation: pairing.color,
                      gameId: pairing.gameId,
                    ),
                  ),
                );
              } else {
                // If game is still in progress, go to TV view
                Navigator.of(context).pushHidingTabBar(
                  TvScreen.buildRoute(
                    gameId: pairing.gameId,
                    orientation: pairing.color,
                    user: player,
                  ),
                );
              }
            }
          : null,

      leading: Text((nbGames - index).toString().padLeft(2)),

      title: UserFullNameWidget(user: pairing.opponent, rating: pairing.opponentRating),

      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pairing.berserk)
            const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Icon(LichessIcons.berserk, size: 20),
            ),
          SideIndicator(side: pairing.color, size: 20),
          SizedBox(
            width: 24,
            height: 24,
            child: Center(
              child: Text(
                pairing.score?.toString() ?? '*',
                style: TextStyle(fontWeight: FontWeight.bold, color: resultColor, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

int _calculateAverageOpponentRating(TournamentPlayer player) {
  if (player.pairings.isEmpty) {
    return 0;
  }
  final totalRating = player.pairings.fold(
    0,
    (sum, pairing) => sum + (pairing.opponentRating ?? 0),
  );
  return (totalRating / player.pairings.length).round();
}

void _showTeamDetails(BuildContext context, TournamentId tournamentId, TeamId teamId) {
  showAdaptiveNavigationSheet<void>(
    context: context,
    builder: (context) => PlatformScaffold(
      appBar: PlatformAppBar(
        title: _TournamentTeamDetailsTitle(tournamentId: tournamentId, teamId: teamId),
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final teamAsync = ref.watch(tournamentTeamProvider((tournamentId, teamId)));

          return WhenRouteSettled(
            ready: teamAsync.hasValue || teamAsync.hasError,
            placeholder: const Center(child: CircularProgressIndicator.adaptive()),
            builder: (context) => switch (teamAsync) {
              AsyncData(value: final team) => _TournamentTeamDetails(
                team: team,
                tournamentId: tournamentId,
              ),
              AsyncError(:final error) => Center(child: Text('Error loading team data: $error')),
              _ => const Center(child: CircularProgressIndicator.adaptive()),
            },
          );
        },
      ),
    ),
  );
}

/// The title of the team details sheet: the name of the team.
class const _TournamentTeamDetailsTitle({
  required final TournamentId tournamentId,
  required final TeamId teamId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamName = ref.watch(
      tournamentControllerProvider(tournamentId)
          .select((s) => s.value?.tournament.meta.teamBattle?.teams[teamId]),
    );
    return Text(teamName ?? teamId.value, overflow: .ellipsis);
  }
}

class const _TournamentTeamDetails({
  required final TournamentTeam team,
  required final TournamentId tournamentId,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentState = ref.watch(tournamentControllerProvider(tournamentId));
    final nbLeaders = tournamentState.value?.tournament.meta.teamBattle?.nbLeaders;

    return ListView(
      padding: const EdgeInsets.all(16).add(MediaQuery.paddingOf(context)),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            child: Column(
              children: [
                _StatRow(label: context.l10n.players, value: '${team.nbPlayers}'),

                _StatRow(label: context.l10n.averageElo, value: '${team.rating}'),
                if (team.performance != null)
                  _StatRow(
                    label: context.l10n.arenaAveragePerformance,
                    value: '${team.performance}',
                  ),
                _StatRow(label: context.l10n.arenaAverageScore, value: '${team.score}'),
              ],
            ),
          ),
        ),
        if (team.topPlayers.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(context.l10n.players, style: Styles.sectionTitle),
          const SizedBox(height: 8),
          Card(
            clipBehavior: .hardEdge,
            child: Column(
              children: [
                ...team.topPlayers.asMap().entries.map(
                  (entry) => _TeamPlayerTile(
                    player: entry.value,
                    index: entry.key,
                    tournamentId: tournamentId,
                    nbLeaders: nbLeaders,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class const _TeamPlayerTile({
  required final TeamPlayerDetailed player,
  required final int index,
  required final TournamentId tournamentId,
  required final int? nbLeaders,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16.0, end: 16.0),
      visualDensity: .compact,
      tileColor: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
      leading: Row(mainAxisSize: .min, children: [Text((index + 1).toString().padLeft(2))]),
      title: Row(
        children: [
          if (nbLeaders != null && index < nbLeaders!)
            Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: Icon(LichessIcons.crown, size: 16, color: context.lichessColors.brag),
            ),
          Flexible(
            child: UserFullNameWidget(
              user: player.user,
              rating: player.rating,
              shouldShowOnline: false,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: .min,
        children: [
          if (player.fire)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Icon(LichessIcons.streak, size: 15, color: context.lichessColors.brag),
            ),
          Text(
            player.score.toString().padLeft(2),
            style: const TextStyle(fontWeight: .bold, fontSize: 14),
          ),
        ],
      ),
      // In the team details sheet.
      onTap: () => Navigator.of(context).push(
        buildScreenRoute<void>(
          screen: _TournamentPlayerDetailsScreen(
            tournamentId: tournamentId,
            userId: player.user.id,
          ),
        ),
      ),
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

class const _AllTeamsScreen({
  required final TournamentId tournamentId,
  required final TeamBattleData teamBattle,
}) extends ConsumerWidget {
  static Route<void> buildRoute(TournamentId tournamentId, TeamBattleData teamBattle) {
    return buildScreenRoute(
      screen: _AllTeamsScreen(tournamentId: tournamentId, teamBattle: teamBattle),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTeams = ref.watch(allTeamStandingsProvider(tournamentId));
    final tournamentFullName =
        ref.watch(tournamentControllerProvider(tournamentId)).value?.tournament.meta.fullName ??
        'Team Standings';

    return PlatformScaffold(
      appBar: PlatformAppBar(title: AppBarTitleText(tournamentFullName, maxLines: 2)),
      body: allTeams.when(
        data: (teams) => ListView.builder(
          itemCount: teams.length,
          itemBuilder: (context, index) {
            final team = teams[index];
            return _TeamStandingTile(
              team: team,
              teamName: teamBattle.teams[team.id],
              nbLeaders: teamBattle.nbLeaders,
              tournamentId: tournamentId,
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, _) => Center(child: Text('Error loading teams: $error')),
      ),
    );
  }
}
