import 'dart:async';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_preferences.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/lobby/game_setup_preferences.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/service/create_game_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/clock_config_setting.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/start_position_setting.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

class const CreateChallengeBottomSheet({
  final LightUser? user,
  final String? positionSfen,

  /// The navigator where the game is pushed, by default the navigator of the sheet: for a sheet on
  /// the root navigator, the navigator of the screen that presents it, so that the game is pushed
  /// in the current tab and hides the tab bar there.
  final NavigatorState? navigator,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<CreateChallengeBottomSheet> createState() => _CreateChallengeBottomSheetState();
}

class _CreateChallengeBottomSheetState() extends ConsumerState<CreateChallengeBottomSheet> {
  Future<ChallengeDeclineReason?>? _pendingCorrespondenceChallenge;

  late String? _initialSfen = widget.positionSfen;

  @override
  Widget build(BuildContext context) {
    final accountAsync = ref.watch(accountProvider);
    final preferences = ref.watch(challengePreferencesProvider);
    final createGameService = ref.watch(createGameServiceProvider);

    final isValidTimeControl =
        preferences.timeControl != ChallengeTimeControlType.clock || !preferences.clock.isInfinite;

    final initialSfen = _initialSfen;
    final isValidPosition = isValidStartPosition(initialSfen);
    final isRatedAllowed = preferences.isRatedAllowed(fromPosition: initialSfen != null);

    switch (accountAsync) {
      case AsyncError():
        return const Center(child: Text('Could not load account data'));
      case AsyncData(value: final account):
        final timeControl = preferences.timeControl;
        return BottomSheetScrollableContainer(
          padding: Styles.verticalBodyPadding,
          children: [
            ListTile(
              title: Text(context.l10n.timeControl),
              trailing: TextButton(
                onPressed: () {
                  showChoicePicker(
                    context,
                    choices: [
                      ChallengeTimeControlType.clock,
                      ChallengeTimeControlType.correspondence,
                      ChallengeTimeControlType.unlimited,
                    ],
                    selectedItem: preferences.timeControl,
                    labelBuilder: (ChallengeTimeControlType timeControl) =>
                        Text(timeControl.label(context.l10n)),
                    onSelectedItemChanged: (ChallengeTimeControlType value) {
                      ref.read(challengePreferencesProvider.notifier).setTimeControl(value);
                    },
                  );
                },
                child: Text(preferences.timeControl.label(context.l10n)),
              ),
            ),
            if (timeControl == ChallengeTimeControlType.clock) ...[
              ClockConfigSetting(
                value: preferences.clock,
                onChanged: ref.read(challengePreferencesProvider.notifier).setClock,
              ),
            ] else if (timeControl == ChallengeTimeControlType.correspondence) ...[
              SliderSetting(
                title: context.l10n.daysPerTurn,
                value: preferences.days,
                values: kAvailableDaysPerTurn,
                onChanged: ref.read(challengePreferencesProvider.notifier).setDays,
              ),
            ],
            StartPositionSetting(
              sfen: initialSfen,
              onChanged: (sfen) => setState(() => _initialSfen = sfen),
              orientation: preferences.sideChoice == SideChoice.gote ? Side.gote : Side.sente,
            ),
            ListTile(
              title: Text(context.l10n.side),
              trailing: TextButton(
                onPressed: () {
                  showChoicePicker<SideChoice>(
                    context,
                    choices: SideChoice.values,
                    selectedItem: preferences.sideChoice,
                    labelBuilder: (SideChoice side) => Text(side.label(context.l10n)),
                    onSelectedItemChanged: (SideChoice side) {
                      ref.read(challengePreferencesProvider.notifier).setSideChoice(side);
                    },
                  );
                },
                child: Text(preferences.sideChoice.label(context.l10n)),
              ),
            ),
            if (account != null)
              ListTile(
                title: Text(context.l10n.rated),
                trailing: Switch.adaptive(
                  value: isRatedAllowed && preferences.rated,
                  onChanged: isRatedAllowed
                      ? (bool value) {
                          ref.read(challengePreferencesProvider.notifier).setRated(value);
                        }
                      : null,
                ),
              ),
            const SizedBox(height: 20),
            FutureBuilder(
              future: _pendingCorrespondenceChallenge,
              builder: (context, snapshot) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: FilledButton(
                    onPressed: timeControl == ChallengeTimeControlType.clock || widget.user == null
                        ? isValidTimeControl && isValidPosition
                              ? () {
                                  final source = UserChallengeSource(
                                    preferences.makeRequest(account, widget.user, initialSfen),
                                  );
                                  // Invalidate any stale provider state from a previous game
                                  // with the same source (same opponent + settings), so the
                                  // new GameScreen always runs build() and creates a fresh
                                  // challenge instead of showing the old GameCreatedState.
                                  ref.invalidate(gameScreenLoaderProvider(source));
                                  final navigator = widget.navigator ?? Navigator.of(context);
                                  Navigator.of(context).popUntil((route) => route is! PopupRoute);
                                  // Use pushAndRemoveUntil to clear any old GameScreen from
                                  // the navigation stack without removing unrelated routes.
                                  navigator.pushAndRemoveUntilHidingTabBar(
                                    GameScreen.buildRoute(source: source),
                                    (route) => route is! ScreenRoute || route.screen is! GameScreen,
                                  );
                                }
                              : null
                        : snapshot.connectionState != ConnectionState.waiting
                        ? () async {
                            setState(() {
                              _pendingCorrespondenceChallenge = createGameService
                                  .newCorrespondenceChallenge(
                                    preferences.makeRequest(account, widget.user, initialSfen),
                                  );
                            });

                            try {
                              final maybeDeclined = await _pendingCorrespondenceChallenge;

                              if (!context.mounted) return;

                              Navigator.of(context).popUntil((route) => route is! PopupRoute);

                              if (maybeDeclined != null &&
                                  Theme.of(context).platform == TargetPlatform.iOS) {
                                // A glass toast holds a text message only.
                                showSnackBar(
                                  context,
                                  '${context.l10n.challengeDeclined}\n${maybeDeclined.label(context.l10n)}',
                                  duration: const Duration(seconds: 5),
                                );
                              } else if (maybeDeclined != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Text(context.l10n.challengeDeclined),
                                        const SizedBox(height: 8.0),
                                        const Divider(height: 26.0, thickness: 0.0),
                                        Text(
                                          maybeDeclined.label(context.l10n),
                                          style: const TextStyle(fontStyle: FontStyle.italic),
                                        ),
                                        const Divider(height: 26.0, thickness: 0.0),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text(' — '),
                                              Flexible(
                                                fit: FlexFit.loose,
                                                child: UserFullNameWidget(user: widget.user),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    duration: const Duration(seconds: 5),
                                  ),
                                );
                              } else {
                                showSnackBar(context, context.l10n.mobileChallengeCreated);
                              }
                            } catch (e) {
                              if (context.mounted) {
                                showSnackBar(
                                  context,
                                  context.l10n.mobileSomethingWentWrong,
                                  type: SnackBarType.error,
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() {
                                  _pendingCorrespondenceChallenge = null;
                                });
                              }
                            }
                          }
                        : null,
                    child: Text(
                      widget.user != null
                          ? context.l10n.mobileChallengeX(widget.user!.name)
                          : context.l10n.playWithAFriend,
                    ),
                  ),
                );
              },
            ),
          ],
        );
      case _:
        return const Center(child: CircularProgressIndicator.adaptive());
    }
  }
}
