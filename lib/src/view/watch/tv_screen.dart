import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/tv/tv_controller.dart';
import 'package:lichess_mobile/src/model/tv/tv_game_controller.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/model/user/user_repository_providers.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chat/chat_screen.dart';
import 'package:lichess_mobile/src/view/game/game_loading_board.dart';
import 'package:lichess_mobile/src/view/game/game_player.dart';
import 'package:lichess_mobile/src/view/settings/sound_toggle_button.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:lichess_mobile/src/widgets/variant_title.dart';
import 'package:material_ui/material_ui.dart';

class const TvScreen({
  final TvChannel? channel,
  final (GameId id, Side orientation)? initialGame,
  final LightUser? user,
  super.key,
}) extends ConsumerStatefulWidget {
  this : assert(channel != null || user != null, 'Either channel or user must be provided');

  static Route<dynamic> buildRoute({
    TvChannel? channel,
    GameId? gameId,
    LightUser? user,
    Side? orientation,
  }) {
    return buildScreenRoute(
      screen: TvScreen(
        channel: channel,
        initialGame: gameId != null ? (gameId, orientation ?? Side.sente) : null,
        user: user,
      ),
    );
  }

  @override
  ConsumerState<TvScreen> createState() => _TvScreenState();
}

class _TvScreenState() extends ConsumerState<TvScreen> {
  TvControllerParams get _tvControllerParams =>
      (channel: widget.channel, initialGame: widget.initialGame, userId: widget.user?.id);

  AsyncNotifierProvider<TvController, TvGameControllerParams> get _tvCtrl =>
      tvControllerProvider(_tvControllerParams);

  final _senteClockKey = GlobalKey(debugLabel: 'senteClockOnTvScreen');
  final _goteClockKey = GlobalKey(debugLabel: 'goteClockOnTvScreen');

  @override
  Widget build(BuildContext context) {
    final asyncGameParams = ref.watch(_tvCtrl);
    final gameParams = asyncGameParams.value;
    final gameVariant = gameParams != null
        ? ref.watch(tvGameControllerProvider(gameParams).select((s) => s.value?.game.meta.variant))
        : null;
    final userTitle = Row(
      mainAxisSize: .min,
      children: [
        const Icon(Icons.live_tv),
        const SizedBox(width: 4.0),
        Flexible(child: UserFullNameWidget(user: widget.user)),
      ],
    );

    return FocusDetector(
      onFocusRegained: () {
        ref.read(_tvCtrl.notifier).resolveCurrentGame();
        if (gameParams != null) {
          ref.read(tvGameControllerProvider(gameParams).notifier).onFocusRegained();
        }
      },
      onForegroundLost: () {
        if (context.mounted && gameParams != null) {
          ref.read(tvGameControllerProvider(gameParams).notifier).onForegroundLost();
        }
      },
      child: WakelockWidget(
        child: PlatformScaffold(
          extendBodyBehindAppBar: false,
          appBar: PlatformAppBar(
            title: VariantTitle(
              variant:
                  gameVariant ?? Variant.nameMap[widget.channel?.name ?? ''] ?? Variant.standard,
              title: widget.channel != null
                  ? Text('${widget.channel!.label(context.l10n)} TV')
                  : userTitle,
              subtitle: widget.channel != null
                  ? Text(
                      widget.channel == TvChannel.computer
                          ? '${widget.channel!.label(context.l10n)} TV'
                          : 'Lishogi TV',
                    )
                  : UserFullNameWidget(user: widget.user),
            ),
            actionsBuilder: (context, ref) => [soundToggleButton(ref)],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: asyncGameParams.when(
                    data: (gameParams) => _TvGameBody(
                      channel: widget.channel,
                      gameParams: gameParams,
                      senteClockKey: _senteClockKey,
                      goteClockKey: _goteClockKey,
                    ),
                    loading: () => _TvLoadingBoard(widget.channel?.rule ?? Rule.shogi),
                    error: (err, stackTrace) {
                      debugPrint('SEVERE: [TvScreen] could not load stream; $err\n$stackTrace');
                      return const _TvErrorBoard();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The clock of [side] in the watched game.
class const _TvClock({
  required final TvGameState gameState,
  required final Side side,
  required final ClockTenths? clockTenths,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final clock = gameState.game.clock!;
    final active = gameState.activeClockSide == side;
    final byoyomi = Duration(seconds: gameState.game.meta.clock?.config.byoyomi ?? 0);
    final totalPeriods = gameState.game.playerOf(side).berserk == true
        ? 0
        : gameState.game.meta.clock?.config.totalPeriods ?? 0;

    return CountdownSideClockBuilder(
      clock: clock.forSide(side),
      byoyomi: byoyomi,
      totalPeriods: totalPeriods,
      delay: clock.lag ?? const Duration(milliseconds: 10),
      clockUpdatedAt: clock.at,
      active: active,
      builder: (context, sideClock) => Clock.side(
        sideClock,
        byoyomi: byoyomi,
        totalPeriods: totalPeriods,
        active: active,
        clockTenths: clockTenths,
      ),
    );
  }
}

/// Displays the watched game once [TvController] has resolved which game to
/// watch.
class const _TvGameBody({
  required final TvChannel? channel,
  required final TvGameControllerParams gameParams,
  required final GlobalKey senteClockKey,
  required final GlobalKey goteClockKey,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameCtrl = tvGameControllerProvider(gameParams);
    final asyncGame = ref.watch(gameCtrl);

    return asyncGame.when(
      data: (gameState) {
        final game = gameState.game;
        final position = gameState.game.positionAt(gameState.stepCursor);
        final clockTenths = ref.watch(
          accountPreferencesProvider.select((prefs) => prefs.value?.clockTenths),
        );

        final kidModeAsync = ref.watch(kidModeProvider);
        final canShowChat = channel == null && gameState.chatEnabled && kidModeAsync.value == false;

        final authUser = ref.watch(authControllerProvider);
        final chatOptions = TvChatOptions(gameParams, writeable: authUser != null);

        // If the computer is playing, user is null
        final crosstable = game.sente.user != null && game.gote.user != null
            ? ref.watch(
                crosstableProvider((
                  userId1: game.sente.user!.id,
                  userId2: game.gote.user!.id,
                  matchup: true,
                )),
              )
            : null;

        final crosstableData = crosstable?.value;
        final matchupData = crosstableData?.matchup;
        final gotePlayerWidget = GamePlayer(
          game: game.copyWith(gote: game.gote.setOnGame(true)),
          side: Side.gote,
          matchupScore: matchupData?.users[game.gote.user!.id],
          clock: gameState.game.clock != null
              ? _TvClock(
                  key: goteClockKey,
                  gameState: gameState,
                  side: .gote,
                  clockTenths: clockTenths,
                )
              : null,
        );
        final sentePlayerWidget = GamePlayer(
          game: game.copyWith(sente: game.sente.setOnGame(true)),
          side: Side.sente,
          matchupScore: matchupData?.users[game.sente.user!.id],
          clock: gameState.game.clock != null
              ? _TvClock(
                  key: senteClockKey,
                  gameState: gameState,
                  side: .sente,
                  clockTenths: clockTenths,
                )
              : null,
        );

        return GameLayout(
          orientation: gameState.orientation,
          boardParams: GameBoardParams.readonly(
            position: position,
            lastMove: game.moveAt(gameState.stepCursor),
          ),
          boardSettingsOverrides: const BoardSettingsOverrides(animationDuration: Duration.zero),
          topTable: gameState.orientation == Side.sente ? gotePlayerWidget : sentePlayerWidget,
          bottomTable: gameState.orientation == Side.sente ? sentePlayerWidget : gotePlayerWidget,
          moves: game.movesText(ref.watch(moveNotationProvider)),
          firstMoveNumber: game.initialPosition.moveNumber,
          currentMoveIndex: gameState.stepCursor,
          onSelectMove: (index) {
            ref.read(gameCtrl.notifier).goToMove(index);
          },
          userActionsBar: BottomBar(
            cupertinoGlass: true,
            children: [
              BottomBarButton(
                label: context.l10n.menu,
                icon: Icons.menu,
                onTap: () => showAdaptiveActionSheet<void>(
                  context: context,
                  actions: [
                    BottomSheetAction(
                      leading: const Icon(Icons.swap_vert),
                      makeLabel: (context) => Text(context.l10n.flipBoard),
                      onPressed: () => ref.read(gameCtrl.notifier).toggleBoard(),
                    ),
                    if (game.meta.tournament case final tournament?)
                      BottomSheetAction(
                        leading: const Icon(Icons.emoji_events_outlined),
                        makeLabel: (context) => Text(context.l10n.viewTournament),
                        onPressed: () =>
                            Navigator.of(context)
                                .pushHidingTabBar(TournamentScreen.buildRoute(tournament.id)),
                      ),
                  ],
                ),
              ),
              if (canShowChat) ChatBottomBarButton(options: chatOptions),
              BottomBarGroup(
                navigation: true,
                children: [
                  RepeatButton(
                    onLongPress: ref.read(gameCtrl.notifier).canGoBack()
                        ? () => ref.read(gameCtrl.notifier).cursorBackward()
                        : null,
                    child: BottomBarButton(
                      key: const ValueKey('goto-previous'),
                      onTap: ref.read(gameCtrl.notifier).canGoBack()
                          ? () => ref.read(gameCtrl.notifier).cursorBackward()
                          : null,
                      label: context.l10n.prev,
                      icon: CupertinoIcons.chevron_back,
                      showTooltip: false,
                    ),
                  ),
                  RepeatButton(
                    onLongPress: ref.read(gameCtrl.notifier).canGoForward()
                        ? () => ref.read(gameCtrl.notifier).cursorForward()
                        : null,
                    child: BottomBarButton(
                      key: const ValueKey('goto-next'),
                      icon: CupertinoIcons.chevron_forward,
                      label: context.l10n.next,
                      onTap: ref.read(gameCtrl.notifier).canGoForward()
                          ? () => ref.read(gameCtrl.notifier).cursorForward()
                          : null,
                      showTooltip: false,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => _TvLoadingBoard(channel?.rule ?? Rule.shogi),
      error: (err, stackTrace) {
        debugPrint('SEVERE: [TvScreen] could not load stream; $err\n$stackTrace');
        return const _TvErrorBoard();
      },
    );
  }
}

class const _TvLoadingBoard(final Rule rule) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: GameLayout(
        topTable: const LoadingPlayerWidget(),
        bottomTable: const LoadingPlayerWidget(),
        orientation: Side.sente,
        boardParams: GameBoardParams.empty(rule: rule),
        moves: const [],
        userActionsBar: const BottomBar.empty(),
      ),
    );
  }
}

class const _TvErrorBoard() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const GameLayout(
      orientation: Side.sente,
      boardParams: GameBoardParams.emptyBoard,
      errorMessage: 'Could not load TV stream.',
      moves: [],
    );
  }
}
