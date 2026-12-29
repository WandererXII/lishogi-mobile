import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/account/home_preferences.dart';
import 'package:lichess_mobile/src/model/account/home_widgets.dart';
import 'package:lichess_mobile/src/model/account/ongoing_game.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenges.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/correspondence/correspondence_game_storage.dart';
import 'package:lichess_mobile/src/model/correspondence/offline_correspondence_game.dart';
import 'package:lichess_mobile/src/model/game/game_history.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/model/message/message_repository.dart';
import 'package:lichess_mobile/src/model/relation/following_user.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_providers.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/account/account_menu.dart';
import 'package:lichess_mobile/src/view/account/profile_screen.dart';
import 'package:lichess_mobile/src/view/correspondence/offline_correspondence_game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/game/offline_correspondence_games_screen.dart';
import 'package:lichess_mobile/src/view/home/following_carousel.dart';
import 'package:lichess_mobile/src/view/home/games_carousel.dart';
import 'package:lichess_mobile/src/view/home/home_shortcuts.dart';
import 'package:lichess_mobile/src/view/lobby/lobby_presets.dart';
import 'package:lichess_mobile/src/view/lobby/lobby_tabs.dart';
import 'package:lichess_mobile/src/view/play/create_correspondence_game_bottom_sheet.dart';
import 'package:lichess_mobile/src/view/play/create_game_widget.dart';
import 'package:lichess_mobile/src/view/play/ongoing_games_screen.dart';
import 'package:lichess_mobile/src/view/play/play_bottom_sheet.dart';
import 'package:lichess_mobile/src/view/play/play_menu.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_list_screen.dart';
import 'package:lichess_mobile/src/view/user/challenge_requests_screen.dart';
import 'package:lichess_mobile/src/view/user/recent_games.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_tab_bar.dart';
import 'package:lichess_mobile/src/widgets/server_outage_display.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Number of cold app starts before hiding the home customization tip.
const kColdAppStartsHideCustomizationTipThreshold = 5;

class const HomeTabScreen({super.key, final bool editModeEnabled = false})
    extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute({bool editModeEnabled = false}) {
    return buildScreenRoute(
      screen: HomeTabScreen(editModeEnabled: editModeEnabled),
      // Editing the home widgets is a full screen task, closed with its OK button.
      fullscreenDialog: editModeEnabled,
    );
  }

  @override
  ConsumerState<HomeTabScreen> createState() => _HomeScreenState();
}

const String kHideHomeWidgetCustomizationTip = 'app_hide_home_widget_customization_tip';

class _HomeScreenState() extends ConsumerState<HomeTabScreen> with SingleTickerProviderStateMixin {
  static const _presetsTab = 0;
  static const _lobbyTab = 1;
  static const _correspondenceTab = 2;

  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  late final _tabController = TabController(length: 3, vsync: this);

  /// The tab where the user was when they offered a game, to go back to if that fails.
  int _tabBeforeOffer = _presetsTab;

  /// Whether the screen is visible, with the app in the foreground.
  bool _isFocused = false;

  bool _holdsWakelock = false;

  DateTime? _focusLostAt;

  bool wasOnline = true;
  bool hasRefreshed = false;

  @override
  void initState() {
    super.initState();
    _tabController.addListener(_onTabChanged);
    homeTabInteraction.addListener(_onHomeTabTapped);
  }

  @override
  void dispose() {
    if (_holdsWakelock) WakelockPlus.disable();
    homeTabInteraction.removeListener(_onHomeTabTapped);
    _tabController.dispose();
    super.dispose();
  }

  /// Shows the floating button of the new tab.
  void _onTabChanged() => setState(() {});

  void _onHomeTabTapped() {
    if (!widget.editModeEnabled) _tabController.animateTo(_presetsTab);
  }

  /// Stays in the lobby while this screen is visible: it feeds the lobby, and the presets that are
  /// ready to play.
  ///
  /// Leaving cancels the offer of the user, so a server that seems to be unavailable is not enough
  /// as long as the socket of the lobby works.
  void _updateLobby() {
    if (!mounted || widget.editModeEnabled) return;
    final lobby = ref.read(lobbyControllerProvider.notifier);
    if (!_isFocused) {
      lobby.leave();
    } else if (ref.read(lichessConnectionStatusProvider) == .online) {
      lobby.enter();
    } else if (!lobby.isConnected) {
      lobby.leave();
    }
    _updateWakelock();
  }

  /// Keeps the screen on while the user waits for an opponent: turning it off would cancel the
  /// offer.
  void _updateWakelock() {
    final isNeeded = _isFocused && ref.read(lobbyControllerProvider).hasRealTimeOffer;
    if (isNeeded == _holdsWakelock) return;
    _holdsWakelock = isNeeded;
    WakelockPlus.toggle(enable: isNeeded);
  }

  void _onLobbyChanged(LobbyState? previous, LobbyState lobby) {
    // Before the game opens, which has its own.
    _updateWakelock();

    if (previous?.pending == null && lobby.pending != null) {
      _tabBeforeOffer = _tabController.index;
      _tabController.animateTo(lobby.pending!.clock != null ? _lobbyTab : _correspondenceTab);
    } else if (previous?.pending == null && previous?.myHook == null && lobby.myHook != null) {
      // Offered from another screen: the server may have listed it before this one was back.
      _tabController.animateTo(_lobbyTab);
    }

    if (lobby.notice case final notice? when notice != previous?.notice) {
      switch (notice) {
        case LobbyOfferDropped():
          showSnackBar(context, 'Your game offer was cancelled');
          // Its game may also have started while the app was not connected.
          ref.invalidate(ongoingGamesProvider);
        case LobbyOfferFailed(:final reason):
          final detail =
              reason ?? (ref.read(isDeviceOnlineProvider) ? null : context.l10n.mobileNoInternet);
          showSnackBar(
            context,
            [context.l10n.gameWasNotCreated, ?detail].join(': '),
            type: SnackBarType.error,
          );
          if (previous?.pending != null) _tabController.animateTo(_tabBeforeOffer);
      }
      ref.read(lobbyControllerProvider.notifier).onNoticeShown();
    }

    if (lobby.startedGame case final fullId? when fullId != previous?.startedGame) {
      ref.read(lobbyControllerProvider.notifier).onGameOpened();
      // The sheet of the offer that the user joined.
      Navigator.of(context, rootNavigator: true).popUntil((route) => route is! PopupRoute);
      Navigator.of(context)
          .pushHidingTabBar(GameScreen.buildRoute(source: ExistingGameSource(fullId)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.editModeEnabled) {
      ref.listen(lobbyControllerProvider, _onLobbyChanged);
      ref.listen(lichessConnectionStatusProvider, (previous, status) {
        _updateLobby();
        // What was asked during the outage failed.
        if (status == .online && previous != null && previous.isServerUnavailable) {
          _refreshData(isOnline: true);
        }
      });
    }

    ref.listen(connectivityChangesProvider, (_, connectivity) {
      // Refresh the data only once if it was offline and is now online
      if (!connectivity.isRefreshing && connectivity.hasValue) {
        final isNowOnline = connectivity.value!.isOnline;

        if (!hasRefreshed && !wasOnline && isNowOnline) {
          hasRefreshed = true;
          _refreshData(isOnline: isNowOnline);
        }

        wasOnline = isNowOnline;
      }
    });

    // Watched directly rather than through [isDeviceOnlineProvider], because
    // this screen shows a spinner until the connectivity status is known.
    return ref
        .watch(connectivityChangesProvider)
        .when(
          skipLoadingOnReload: true,
          data: (connectivity) {
            final isOnline = connectivity.isOnline;
            final authUser = ref.watch(authControllerProvider);
            final ongoingGames = ref.watch(ongoingGamesProvider);
            final offlineCorresGames = ref.watch(offlineOngoingCorrespondenceGamesProvider);
            final recentGames = ref.watch(myRecentGamesProvider);
            final nbOfGames = ref.watch(userNumberOfGamesProvider(null)).value ?? 0;
            final isTablet = isTabletOrLarger(context);

            // Everything the lishogi server provides is unavailable both when the
            // device is offline and when the server itself is down. Widgets backed
            // by local data (recent games, offline correspondence games) keep
            // working in either case, so only the server-backed ones are hidden,
            // and a [ServerOutageDisplay] is shown in their place during an outage.
            final isServerUnavailable = ref
                .watch(lichessConnectionStatusProvider)
                .isServerUnavailable;
            final hasServerContent = isOnline && !isServerUnavailable;

            final featuredTournaments = hasServerContent
                ? ref.watch(featuredTournamentsProvider)
                : const AsyncValue.data(IListConst<LightTournament>([]));
            final followingAsync = authUser != null && hasServerContent
                ? ref.watch(followingCarouselProvider)
                : const AsyncValue.data(IListConst<FollowingUser>([]));

            final hasFeaturedTournaments = featuredTournaments.maybeWhen(
              data: (tournaments) => tournaments.isNotEmpty,
              orElse: () => true,
            );
            final hasFollowing = followingAsync.maybeWhen(
              data: (following) => following.isNotEmpty,
              orElse: () => true,
            );

            final hasOngoingGames =
                (hasServerContent &&
                    ongoingGames.maybeWhen(data: (data) => data.isNotEmpty, orElse: () => false)) ||
                (!hasServerContent &&
                    offlineCorresGames.maybeWhen(
                      data: (data) => data.isNotEmpty,
                      orElse: () => false,
                    ));
            final hasRecentGames = recentGames.maybeWhen(
              data: (data) => data.isNotEmpty,
              orElse: () => true,
            );

            // Show the welcome screen if not logged in and there are no recent games and no stored games
            // (i.e. first installation, or the user has never played a game)
            final shouldShowWelcomeScreen = authUser == null && !hasRecentGames;

            final presets = Padding(
              padding: Styles.bodySectionPadding,
              child: LobbyPresets(onShowOffer: () => _tabController.animateTo(_lobbyTab)),
            );

            List<Widget> widgets;

            if (widget.editModeEnabled) {
              final serverReason = hasServerContent
                  ? null
                  : isServerUnavailable
                  ? 'Needs the Lishogi server, which is down'
                  : 'Needs an internet connection';
              final accountReason = authUser == null ? 'Sign in to see it' : serverReason;

              widgets = [
                Padding(
                  padding: Styles.bodyPadding.copyWith(bottom: 0.0),
                  child: const Text('Choose what the home screen shows.'),
                ),
                ListSection(
                  children: [
                    for (final homeWidget in HomeEditableWidget.shown)
                      _HomeWidgetTile(
                        homeWidget,
                        hiddenReason: switch (homeWidget) {
                          .perfCards => accountReason,
                          .friends =>
                            accountReason ?? (hasFollowing ? null : 'You follow nobody yet'),
                          .quickPairing => serverReason,
                          .ongoingGames => hasOngoingGames ? null : 'No game in progress',
                          .offlinePlay => isTablet ? 'Already in the play menu on tablets' : null,
                          .featuredTournaments =>
                            serverReason ??
                                (hasFeaturedTournaments ? null : 'No open tournament right now'),
                          .recentGames => hasRecentGames ? null : 'No game played yet',
                          .training || .hello => null,
                        },
                      ),
                  ],
                ),
              ];
            } else if (shouldShowWelcomeScreen) {
              final welcomeWidgets = [
                if (isServerUnavailable) const ServerOutageDisplay(),
                if (hasServerContent) presets,
                Padding(
                  padding: Styles.bodySectionPadding,
                  child: LichessMessage(style: TextTheme.of(context).bodyLarge),
                ),
                // These buttons all open a page of the site.
                if (hasServerContent) ...[
                  const SizedBox(height: 8.0),
                  const Center(child: HomeSignInButton()),
                  const SizedBox(height: 16.0),
                  if (Theme.of(context).platform != TargetPlatform.iOS) ...[
                    Center(
                      child: FilledButton.tonal(
                        onPressed: () {
                          launchUrl(Uri.parse('https://lishogi.org/patron'));
                        },
                        child: Text(context.l10n.patronDonate),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                  ],
                  Center(
                    child: FilledButton.tonal(
                      onPressed: () {
                        launchUrl(Uri.parse('https://lishogi.org/about'));
                      },
                      child: Text(context.l10n.aboutX('Lishogi...')),
                    ),
                  ),
                ],
                const _HomeCustomizationTip(),
              ];

              widgets = [
                if (isTablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...welcomeWidgets,
                            const SizedBox(height: 32.0),
                            const PlayMenu(),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            _EditableWidget(
                              widget: HomeEditableWidget.training,
                              shouldShow: true,
                              forceShow: !hasServerContent,
                              child: TrainingShortcuts(hasServer: hasServerContent),
                            ),
                            _EditableWidget(
                              widget: HomeEditableWidget.featuredTournaments,
                              shouldShow: hasServerContent && hasFeaturedTournaments,
                              child: FeaturedTournamentsWidget(featured: featuredTournaments),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  ...welcomeWidgets,
                  _EditableWidget(
                    widget: HomeEditableWidget.offlinePlay,
                    shouldShow: true,
                    forceShow: !hasServerContent,
                    child: const OfflinePlayShortcuts(),
                  ),
                  _EditableWidget(
                    widget: HomeEditableWidget.training,
                    shouldShow: true,
                    forceShow: !hasServerContent,
                    child: TrainingShortcuts(hasServer: hasServerContent),
                  ),
                  _EditableWidget(
                    widget: HomeEditableWidget.featuredTournaments,
                    shouldShow: hasServerContent && hasFeaturedTournaments,
                    child: FeaturedTournamentsWidget(featured: featuredTournaments),
                  ),
                ],
              ];
            } else if (isTablet) {
              widgets = [
                const _HomeCustomizationTip(),
                if (isServerUnavailable) const ServerOutageDisplay(),
                if (hasServerContent)
                  _EditableWidget(
                    widget: HomeEditableWidget.perfCards,
                    shouldShow: authUser != null,
                    child: const AccountPerfCards(padding: Styles.bodySectionPadding),
                  ),
                _EditableWidget(
                  widget: HomeEditableWidget.friends,
                  shouldShow: authUser != null && hasServerContent && hasFollowing,
                  child: FollowingCarousel(followingAsync),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Column(
                        children: [
                          const SizedBox(height: 8.0),
                          if (hasServerContent) presets,
                          const PlayMenu(),
                          if (hasServerContent)
                            _OngoingGamesPreview(ongoingGames, maxGamesToShow: 5)
                          else
                            _OfflineCorrespondencePreview(offlineCorresGames, maxGamesToShow: 5),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8.0),
                          _EditableWidget(
                            widget: HomeEditableWidget.training,
                            shouldShow: true,
                            forceShow: !hasServerContent,
                            child: TrainingShortcuts(hasServer: hasServerContent),
                          ),
                          _EditableWidget(
                            widget: HomeEditableWidget.featuredTournaments,
                            shouldShow: hasServerContent && hasFeaturedTournaments,
                            child: FeaturedTournamentsWidget(featured: featuredTournaments),
                          ),
                          _EditableWidget(
                            widget: HomeEditableWidget.recentGames,
                            shouldShow: true,
                            child: RecentGamesWidget(
                              recentGames: recentGames,
                              nbOfGames: nbOfGames,
                              user: null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ];
            } else {
              widgets = [
                const _HomeCustomizationTip(),
                if (isServerUnavailable) const ServerOutageDisplay(),
                if (hasServerContent) presets,
                _EditableWidget(
                  widget: HomeEditableWidget.ongoingGames,
                  shouldShow: hasOngoingGames,
                  child: hasServerContent
                      ? _OngoingGamesCarousel(ongoingGames, maxGamesToShow: 20)
                      : _OfflineCorrespondenceCarousel(offlineCorresGames, maxGamesToShow: 20),
                ),
                _EditableWidget(
                  widget: HomeEditableWidget.perfCards,
                  shouldShow: authUser != null && hasServerContent,
                  child: const AccountPerfCards(padding: Styles.bodySectionPadding),
                ),
                _EditableWidget(
                  widget: HomeEditableWidget.friends,
                  shouldShow: authUser != null && hasServerContent && hasFollowing,
                  child: FollowingCarousel(followingAsync),
                ),
                _EditableWidget(
                  widget: HomeEditableWidget.offlinePlay,
                  shouldShow: true,
                  forceShow: !hasServerContent,
                  child: const OfflinePlayShortcuts(),
                ),
                _EditableWidget(
                  widget: HomeEditableWidget.training,
                  shouldShow: true,
                  forceShow: !hasServerContent,
                  child: TrainingShortcuts(hasServer: hasServerContent),
                ),
                _EditableWidget(
                  widget: HomeEditableWidget.featuredTournaments,
                  shouldShow: hasServerContent && hasFeaturedTournaments,
                  child: FeaturedTournamentsWidget(featured: featuredTournaments),
                ),
                _EditableWidget(
                  widget: HomeEditableWidget.recentGames,
                  shouldShow: true,
                  child: RecentGamesWidget(
                    recentGames: recentGames,
                    nbOfGames: nbOfGames,
                    user: null,
                  ),
                ),
              ];
            }

            final content = ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              controller: homeScrollController,
              children: widgets,
            );

            final home = HapticRefreshIndicator(
              key: _refreshKey,
              // Not gated on the connectivity status: the device may be marked offline while its
              // network is back, and the responses to these requests are what tell the
              // connectivity check to run again.
              onRefresh: () => _refreshData(isOnline: true),
              child: content,
            );

            return FocusDetector(
              onFocusGained: () {
                _isFocused = true;
                _updateLobby();
              },
              onFocusLost: () {
                _focusLostAt = DateTime.now();
                _isFocused = false;
                _updateLobby();
              },
              onFocusRegained: () {
                if (context.mounted && _focusLostAt != null) {
                  final duration = DateTime.now().difference(_focusLostAt!);
                  if (duration.inSeconds < 10) {
                    return;
                  }
                  _refreshData(isOnline: isOnline);
                }
              },
              child: PlatformScaffold(
                appBar: widget.editModeEnabled
                    ? PlatformAppBar(
                        title: Text(context.l10n.mobileSettingsHomeWidgets),
                        leading: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(context.l10n.mobileOkButton),
                        ),
                        leadingWidth: 80.0,
                        automaticallyImplyLeading: false,
                      )
                    : PlatformAppBar(
                        title: AppBarLichessTitle(
                          iconSize: Theme.of(context).platform == .iOS
                              ? CupertinoTheme.of(context)
                                        .textTheme
                                        .navLargeTitleTextStyle
                                        .fontSize ??
                                    34
                              : 24,
                        ),
                        centerTitle: false,
                        actions: const [_ChallengeScreenButton(), AccountMenuButton()],
                        bottom: hasServerContent
                            ? PlatformTabBar(
                                controller: _tabController,
                                tabs: [
                                  context.l10n.presets,
                                  context.l10n.lobby,
                                  context.l10n.correspondence,
                                ],
                              )
                            : null,
                      ),
                body: widget.editModeEnabled
                    ? content
                    : hasServerContent
                    ? TabBarView(
                        controller: _tabController,
                        children: [home, const LobbyTab(), const CorrespondenceTab()],
                      )
                    : home,
                // Without the server, what can be played is on the screen.
                floatingActionButton: widget.editModeEnabled || !hasServerContent
                    ? null
                    : switch (_tabController.index) {
                        // The play menu is on the screen on tablets.
                        _presetsTab => isTablet ? null : const FloatingPlayButton(),
                        _lobbyTab => _CreateGameButton(
                          builder: (_) => const BottomSheetScrollableContainer(
                            padding: EdgeInsets.all(16.0),
                            children: [CreateGameWidget()],
                          ),
                        ),
                        // The server only takes the correspondence games of its users.
                        _ =>
                          authUser == null
                              ? null
                              : _CreateGameButton(
                                  builder: (_) => const CreateCorrespondenceGameBottomSheet(),
                                ),
                      },
              ),
            );
          },
          error: (_, _) => const CenterLoadingIndicator(),
          loading: () => const CenterLoadingIndicator(),
        );
  }

  Future<void> _refreshData({required bool isOnline}) async {
    try {
      await Future.wait([
        ref.refresh(myRecentGamesProvider.future),
        if (isOnline) ref.refresh(challengesProvider.future),
        if (isOnline) ref.refresh(unreadMessagesProvider.future),
        if (isOnline) ref.refresh(accountProvider.future),
        if (isOnline) ref.refresh(ongoingGamesProvider.future),
        if (isOnline) ref.refresh(featuredTournamentsProvider.future),
        if (isOnline) ref.refresh(followingCarouselProvider.future),
      ]);
    } catch (_) {
      // Refreshing while the server is unavailable is expected to fail. Each
      // provider surfaces its own error, and the failed responses are what keep
      // the server status up to date, so there is nothing to do here.
    }
  }
}

/// A section of the home screen that the user can hide (see [homePreferencesProvider]).
///
/// [shouldShow] tells whether it has something to show: for example, the tournaments need the server.
class const _EditableWidget({
  required final Widget child,
  required final HomeEditableWidget widget,
  required final bool shouldShow,

  /// Shows the section even if the user hid it: for what still works when the rest is unavailable.
  final bool forceShow = false,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEnabled =
        forceShow ||
        widget.alwaysEnabled ||
        !ref.watch(homePreferencesProvider).disabledWidgets.contains(widget);

    return shouldShow && isEnabled ? child : const SizedBox.shrink();
  }
}

class const _HomeWidgetTile(
  final HomeEditableWidget widget, {

  /// Why the home screen does not show the widget at the moment, even if it is enabled.
  required final String? hiddenReason,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEnabled =
        widget.alwaysEnabled ||
        !ref.watch(homePreferencesProvider).disabledWidgets.contains(widget);

    return CheckboxListTile.adaptive(
      controlAffinity: .leading,
      value: isEnabled,
      onChanged: widget.alwaysEnabled
          ? null
          : (_) => ref.read(homePreferencesProvider.notifier).toggleWidget(widget),
      title: Text(widget.label(context.l10n)),
      subtitle: hiddenReason != null ? Text(hiddenReason!) : null,
    );
  }
}

class const _OngoingGamesCarousel(
  final AsyncValue<IList<OngoingGame>> games, {
  required final int maxGamesToShow,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (games) {
      case AsyncData(:final value):
        if (value.isEmpty) {
          return const SizedBox.shrink();
        }
        final realTime = value.where((game) => game.isRealTime);
        final correspondence = value.where((game) => !game.isRealTime);
        final list = [...realTime, ...correspondence].lock;
        return GamesCarousel<OngoingGame>(
          list: list,
          onTap: (index) {
            final game = list[index];
            Navigator.of(context).pushHidingTabBar(
              GameScreen.buildRoute(
                source: ExistingGameSource(game.fullId),
                loadingPosition: (
                  variant: game.variant,
                  sfen: game.sfen,
                  orientation: game.orientation,
                  lastMove: game.lastMove,
                ),
              ),
            );
          },
          builder: (game) => OngoingGameCarouselItem(game: game),
          moreScreenRouteBuilder: (context) => OngoingGamesScreen.buildRoute(),
          maxGamesToShow: maxGamesToShow,
        );
      case _:
        return const SizedBox.shrink();
    }
  }
}

class const _OfflineCorrespondenceCarousel(
  final AsyncValue<IList<(DateTime, OfflineCorrespondenceGame)>> offlineCorresGames, {
  required final int maxGamesToShow,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return offlineCorresGames.maybeWhen(
      data: (data) {
        if (data.isEmpty) {
          return const SizedBox.shrink();
        }
        return GamesCarousel(
          list: data,
          onTap: (index) {
            final el = data[index];
            Navigator.of(context).pushHidingTabBar(
              OfflineCorrespondenceGameScreen.buildRoute(initialGame: (el.$1, el.$2)),
            );
          },
          builder: (el) => OngoingGameCarouselItem(
            game: OngoingGame(
              id: el.$2.id,
              fullId: el.$2.fullId,
              orientation: el.$2.orientation,
              sfen: el.$2.lastPosition.sfen,
              perf: el.$2.perf,
              variant: el.$2.variant,
              opponent: el.$2.opponent!.user,
              isMyTurn: el.$2.isMyTurn,
              opponentRating: el.$2.opponent!.rating,
              opponentAiLevel: el.$2.opponent!.aiLevel,
              lastMove: el.$2.lastMove,
              secondsLeft: el.$2.myTimeLeft(el.$1)?.inSeconds,
            ),
          ),
          moreScreenRouteBuilder: (context) => OfflineCorrespondenceGamesScreen.buildRoute(),
          maxGamesToShow: maxGamesToShow,
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class const _OngoingGamesPreview(
  final AsyncValue<IList<OngoingGame>> games, {
  required final int maxGamesToShow,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (games) {
      case AsyncData(:final value):
        if (value.isEmpty) {
          return const SizedBox.shrink();
        }
        final realTime = value.where((game) => game.isRealTime);
        final correspondence = value.where((game) => !game.isRealTime);
        final list = [...realTime, ...correspondence].lock;

        return PreviewGameList(
          list: list,
          maxGamesToShow: maxGamesToShow,
          builder: (el) =>
              OngoingGamePreview(game: el, padding: const EdgeInsets.symmetric(vertical: 8.0)),
          moreScreenRouteBuilder: (context) => OngoingGamesScreen.buildRoute(),
        );
      case _:
        return const SizedBox.shrink();
    }
  }
}

class const _OfflineCorrespondencePreview(
  final AsyncValue<IList<(DateTime, OfflineCorrespondenceGame)>> offlineCorresGames, {
  required final int maxGamesToShow,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return offlineCorresGames.maybeWhen(
      data: (data) {
        return PreviewGameList(
          list: data,
          maxGamesToShow: maxGamesToShow,
          builder: (el) => OfflineCorrespondenceGamePreview(game: el.$2, lastModified: el.$1),
          moreScreenRouteBuilder: (context) => OfflineCorrespondenceGamesScreen.buildRoute(),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class const PreviewGameList<T>({
  required final IList<T> list,
  required final Widget Function(T data) builder,
  required final Route<dynamic> Function(BuildContext) moreScreenRouteBuilder,
  required final int maxGamesToShow,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: Styles.horizontalBodyPadding.add(Styles.sectionTopPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListSectionHeader(
            title: Text(context.l10n.nbGamesInPlay(list.length)),
            onTap: list.length > maxGamesToShow
                ? () {
                    Navigator.of(context).push(moreScreenRouteBuilder(context));
                  }
                : null,
          ),
          for (final data in list.take(maxGamesToShow)) builder(data),
        ],
      ),
    );
  }
}

class const _ChallengeScreenButton() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authControllerProvider);
    if (authUser == null) {
      return const SizedBox.shrink();
    }
    // The home tab shows the outage message, so it is clear why this is
    // disabled when the server is down.
    final connectionStatus = ref.watch(lichessConnectionStatusProvider);
    final challenges = ref.watch(challengesProvider);

    final inwardCount = challenges.value?.inward.length ?? 0;
    final outwardCount = challenges.value?.outward.length ?? 0;

    if (inwardCount == 0 && outwardCount == 0) {
      return const SizedBox.shrink();
    }

    return SemanticIconButton(
      icon: Badge.count(
        count: inwardCount,
        isLabelVisible: inwardCount > 0,
        child: const Icon(LichessIcons.challenge, size: 18.0),
      ),
      semanticsLabel: context.l10n.challenges,
      onPressed: connectionStatus != LichessConnectionStatus.online
          ? null
          : () {
              ref.invalidate(challengesProvider);
              Navigator.of(context).push(ChallengeRequestsScreen.buildRoute());
            },
    );
  }
}

/// The floating button of the lobby tabs, which opens the sheet to offer a game there.
class const _CreateGameButton({required final WidgetBuilder builder}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformFloatingActionButton(
    onPressed: () => showAdaptiveBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: builder,
    ),
    tooltip: context.l10n.createAGame,
    icon: const Icon(Icons.add),
    label: context.l10n.createAGame,
  );
}

class const _TipCard({required final Widget content, required final List<Widget> actions})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Styles.bodyPadding,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DefaultTextStyle.merge(
                style: Theme.of(context).textTheme.bodyLarge,
                child: Padding(padding: const EdgeInsets.all(8.0), child: content),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          ),
        ),
      ),
    );
  }
}

class const _HomeCustomizationTip() extends StatefulWidget {
  @override
  State<_HomeCustomizationTip> createState() => _HomeCustomizationTipState();
}

class _HomeCustomizationTipState() extends State<_HomeCustomizationTip> {
  bool _shouldDisplayHomeWidgetCustomizationTip() {
    final prefs = LichessBinding.instance.sharedPreferences;

    return prefs.getBool(kHideHomeWidgetCustomizationTip) != true &&
        LichessBinding.instance.numAppStarts <= kColdAppStartsHideCustomizationTipThreshold;
  }

  void _setHideHomeWidgetCustomizationTip() {
    LichessBinding.instance.sharedPreferences.setBool(kHideHomeWidgetCustomizationTip, true);

    // trigger rebuild to hide the tip
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldDisplayHomeWidgetCustomizationTip()) {
      return const SizedBox.shrink();
    }

    return _TipCard(
      content: Text(context.l10n.mobileCustomizeHomeTip),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(
              context,
              rootNavigator: true,
            ).push(HomeTabScreen.buildRoute(editModeEnabled: true));

            _setHideHomeWidgetCustomizationTip();
          },
          child: Text(context.l10n.mobileCustomizeButton),
        ),
        const SizedBox(width: 8.0),
        TextButton(
          onPressed: () {
            _setHideHomeWidgetCustomizationTip();
          },
          child: Text(context.l10n.mobileCustomizeHomeTipDismiss),
        ),
      ],
    );
  }
}
