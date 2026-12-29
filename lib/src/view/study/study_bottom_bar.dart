import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/study/study_controller.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/game_share_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_actions.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/analysis/board_size.dart';
import 'package:lichess_mobile/src/view/chat/chat_screen.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:lichess_mobile/src/view/study/study_chapters_sheet.dart';
import 'package:lichess_mobile/src/view/study/study_settings.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class const StudyBottomBar({
  required final StudyOptions options,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gamebook = ref.watch(
      studyControllerProvider(options).select((s) => s.requireValue.gamebookActive),
    );

    final menuButton = _StudyMenuButton(
      options: options,
      smallBoard: smallBoard,
      onToggleSmallBoard: onToggleSmallBoard,
    );
    return gamebook
        ? _GamebookBottomBar(options: options, menuButton: menuButton)
        : _AnalysisBottomBar(options: options, menuButton: menuButton);
  }
}

class const _AnalysisBottomBar({
  required final StudyOptions options,
  required final Widget menuButton,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studyControllerProvider(options)).value;
    if (state == null) {
      return const BottomBar.empty(cupertinoGlass: true);
    }

    final onGoForward = state.canGoNext
        ? ref.read(studyControllerProvider(options).notifier).userNext
        : null;
    final onGoBack = state.canGoBack
        ? ref.read(studyControllerProvider(options).notifier).userPrevious
        : null;

    return BottomBar(
      cupertinoGlass: true,
      children: [
        menuButton,
        if (state.isComputerAnalysisAllowed)
          EngineToggleButton(
            filters: (context: state.evaluationContext, path: state.currentPath),
            savedEval: state.currentNode.eval,
            onToggle: () => ref.read(studyControllerProvider(options).notifier).toggleEngine(),
            onGoDeeper: () =>
                ref.read(studyControllerProvider(options).notifier).requestEval(goDeeper: true),
          ),
        _NextChapterButton(
          options: options,
          chapterId: state.study.chapter.id,
          hasNextChapter: state.hasNextChapter,
          prominent: state.isAtEndOfChapter && state.hasNextChapter,
        ),
        BottomBarGroup(
          navigation: true,
          children: [
            RepeatButton(
              onLongPress: state.canGoBack
                  ? () => ref
                        .read(studyControllerProvider(options).notifier)
                        .userPrevious(fastSeek: true)
                  : null,
              child: BottomBarButton(
                key: const ValueKey('goto-previous'),
                onTap: onGoBack,
                label: context.l10n.prev,
                icon: CupertinoIcons.chevron_back,
                showTooltip: false,
              ),
            ),
            RepeatButton(
              onLongPress: state.canGoNext
                  ? () =>
                        ref.read(studyControllerProvider(options).notifier).userNext(fastSeek: true)
                  : null,
              child: BottomBarButton(
                key: const ValueKey('goto-next'),
                icon: CupertinoIcons.chevron_forward,
                onTap: onGoForward,
                label: context.l10n.next,
                showTooltip: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class const _GamebookBottomBar({
  required final StudyOptions options,
  required final Widget menuButton,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studyControllerProvider(options)).requireValue;

    return BottomBar(
      cupertinoGlass: true,
      children: [
        menuButton,
        ...switch (state.gamebookState) {
          GamebookState.findTheMove => [
            BottomBarButton(
              onTap: !state.currentNode.isRoot
                  ? ref.read(studyControllerProvider(options).notifier).reset
                  : null,
              icon: Icons.skip_previous,
              label: context.l10n.back,
            ),
            BottomBarButton(
              icon: Icons.flag_outlined,
              label: context.l10n.viewTheSolution,
              onTap: ref.read(studyControllerProvider(options).notifier).showGamebookSolution,
            ),
          ],
          GamebookState.startLesson || GamebookState.correctMove => [
            BottomBarButton(
              onTap: !state.currentNode.isRoot
                  ? ref.read(studyControllerProvider(options).notifier).reset
                  : null,
              icon: Icons.skip_previous,
              label: context.l10n.back,
            ),
            BottomBarButton(
              onTap: ref.read(studyControllerProvider(options).notifier).userNext,
              icon: Icons.play_arrow,
              label: context.l10n.studyNext,
              prominent: state.gamebookComment != null && !state.isIntroductoryChapter,
            ),
          ],
          GamebookState.incorrectMove => [
            BottomBarButton(
              onTap: !state.currentNode.isRoot
                  ? ref.read(studyControllerProvider(options).notifier).reset
                  : null,
              icon: Icons.skip_previous,
              label: context.l10n.back,
            ),
            BottomBarButton(
              onTap: ref.read(studyControllerProvider(options).notifier).userPrevious,
              label: context.l10n.retry,
              icon: Icons.refresh,
              prominent: state.gamebookComment != null,
            ),
          ],
          GamebookState.lessonComplete => [
            if (!state.isIntroductoryChapter)
              BottomBarButton(
                onTap: () => Navigator.of(context).pushHidingTabBar(
                  AnalysisScreen.buildRoute(
                    AnalysisOptions.line(
                      id: options.id,
                      orientation: state.pov,
                      usiLine: ref
                          .read(studyControllerProvider(options).notifier)
                          .makeUsiLine(state.currentPath),
                      isComputerAnalysisAllowed: true,
                      variant: state.variant,
                    ),
                  ),
                ),
                icon: Icons.biotech,
                label: context.l10n.analysis,
              ),
            if (!state.isIntroductoryChapter)
              BottomBarButton(
                onTap: ref.read(studyControllerProvider(options).notifier).reset,
                icon: Icons.refresh,
                label: context.l10n.stormPlayAgain,
              ),
            _NextChapterButton(
              options: options,
              chapterId: state.study.chapter.id,
              hasNextChapter: state.hasNextChapter,
              prominent: !state.isIntroductoryChapter && state.hasNextChapter,
            ),
          ],
        },
      ],
    );
  }
}

class const _NextChapterButton({
  required final StudyOptions options,
  required final StudyChapterId chapterId,
  required final bool hasNextChapter,
  required final bool prominent,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_NextChapterButton> createState() => _NextChapterButtonState();
}

class _NextChapterButtonState() extends ConsumerState<_NextChapterButton> {
  bool isLoading = false;

  @override
  void didUpdateWidget(_NextChapterButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chapterId != widget.chapterId) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator.adaptive())
        : BottomBarButton(
            onTap: widget.hasNextChapter
                ? () {
                    ref.read(studyControllerProvider(widget.options).notifier).nextChapter();
                    setState(() => isLoading = true);
                  }
                : null,
            icon: Icons.play_arrow,
            label: context.l10n.mobileNextChapter,
            prominent: widget.prominent,
          );
  }
}

/// Menu holding the study actions that don't fit in the bottom bar.
class const _StudyMenuButton({
  required final StudyOptions options,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BottomBarButton(
      label: context.l10n.menu,
      icon: Icons.menu,
      onTap: () => _showStudyMenu(context, ref),
    );
  }

  Future<void> _showStudyMenu(BuildContext context, WidgetRef ref) {
    final state = ref.read(studyControllerProvider(options)).requireValue;
    final evalPrefs = ref.read(engineEvaluationPreferencesProvider);
    final isKidMode = ref.read(kidModeProvider).value == true;

    final chatOptions = state.study.chat != null
        ? StudyChatOptions(options: options, writeable: state.study.chat!.writeable)
        : null;

    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          leading: const Icon(Icons.swap_vert),
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: () => ref.read(studyControllerProvider(options).notifier).toggleBoard(),
        ),
        if (canToggleBoardSize(context))
          makeBoardSizeAction(smallBoard: smallBoard, onToggle: onToggleSmallBoard),
        if (chatOptions != null && !isKidMode)
          BottomSheetAction(
            leading: const Icon(Icons.chat_bubble_outline),
            makeLabel: (context) => Text(context.l10n.chatRoom),
            onPressed: () =>
                Navigator.of(context).push(ChatScreen.buildRoute(options: chatOptions)),
          ),
        BottomSheetAction(
          leading: const Icon(Icons.group_outlined),
          makeLabel: (context) => Text(context.l10n.studyMembers),
          onPressed: () => showStudySheet(
            context,
            builder: (context, scrollController) =>
                _StudyMembersSheet(options: options, scrollController: scrollController),
          ),
        ),
        if (state.isEngineAvailable(evalPrefs) && state.canShowThreat)
          BottomSheetAction(
            leading: const Icon(Icons.crisis_alert),
            makeLabel: (context) => Text(
              state.engineInThreatMode
                  ? context.l10n.mobileStopShowingThreat
                  : context.l10n.showThreat,
            ),
            onPressed: () =>
                ref.read(studyControllerProvider(options).notifier).toggleEngineThreatMode(),
          ),
        if ((state.isComputerAnalysisAllowed || !state.variant.hasEngine) &&
            state.currentPosition != null) ...[
          BottomSheetAction(
            leading: const Icon(Icons.edit_outlined),
            makeLabel: (context) => Text(context.l10n.boardEditor),
            onPressed: () =>
                openBoardEditor(context, state.variant, state.currentPosition!.sfen, state.pov),
          ),
          BottomSheetAction(
            leading: const Icon(Icons.play_circle_outline),
            makeLabel: (context) => Text(context.l10n.continueFromHere),
            onPressed: () =>
                showContinueFromHereMenu(context, state.variant, state.currentPosition!.sfen),
          ),
        ],
        if (ref.read(authControllerProvider) != null)
          BottomSheetAction(
            leading: Icon(state.study.liked ? Icons.favorite : Icons.favorite_border),
            makeLabel: (context) =>
                Text(state.study.liked ? context.l10n.mobileUnlike : context.l10n.studyLike),
            onPressed: () => ref.read(studyControllerProvider(options).notifier).toggleLike(),
          ),
        BottomSheetAction(
          leading: const Icon(Icons.share_outlined),
          makeLabel: (context) => Text(context.l10n.mobileShare),
          onPressed: () => _showShareSheet(context, ref),
        ),
        BottomSheetAction(
          leading: const Icon(Icons.settings_outlined),
          makeLabel: (context) => Text(context.l10n.settingsSettings),
          onPressed: () => Navigator.of(context).push(StudySettingsScreen.buildRoute(options)),
        ),
      ],
    );
  }

  Future<void> _showShareSheet(BuildContext context, WidgetRef ref) {
    final state = ref.read(studyControllerProvider(options)).requireValue;
    return showShareActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          leading: const Icon(Icons.link),
          makeLabel: (context) => Text(context.l10n.studyStudyUrl),
          onPressed: () =>
              launchShareDialog(context, ShareParams(uri: lichessUri('/study/${state.study.id}'))),
        ),
        BottomSheetAction(
          leading: const Icon(Icons.link),
          makeLabel: (context) => Text(context.l10n.studyCurrentChapterUrl),
          onPressed: () => launchShareDialog(
            context,
            ShareParams(uri: lichessUri('/study/${state.study.id}/${state.study.chapter.id}')),
          ),
        ),
        if (!state.gamebookActive) ...[
          BottomSheetAction(
            leading: const Icon(Icons.gif_box_outlined),
            makeLabel: (_) => const Text('GIF'),
            onPressed: () async {
              try {
                final gif = await ref
                    .read(gameShareServiceProvider)
                    .chapterGif(state.study.id, state.study.chapter.id);
                if (context.mounted) {
                  launchShareDialog(
                    context,
                    ShareParams(
                      files: [gif],
                      subject: context.l10n.studyChapterX(state.study.currentChapterMeta.name),
                    ),
                  );
                }
              } catch (e) {
                debugPrint(e.toString());
                if (context.mounted) {
                  showSnackBar(context, 'Failed to get GIF', type: SnackBarType.error);
                }
              }
            },
          ),
          BottomSheetAction(
            leading: const Icon(Icons.description_outlined),
            makeLabel: (context) => Text('KIF: ${context.l10n.studyMenu}'),
            onPressed: () async {
              try {
                final kif = await ref.read(studyRepositoryProvider).getStudyKif(state.study.id);
                if (context.mounted) launchShareDialog(context, ShareParams(text: kif));
              } catch (e) {
                if (context.mounted) {
                  showSnackBar(context, 'Failed to get KIF', type: SnackBarType.error);
                }
              }
            },
          ),
          BottomSheetAction(
            leading: const Icon(Icons.format_list_numbered),
            makeLabel: (context) => Text(context.l10n.mobileChapterMoves),
            onPressed: () => launchShareDialog(
              context,
              ShareParams(
                text: ref
                    .read(studyControllerProvider(options).notifier)
                    .makeUsiLine(state.currentPath),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class const _StudyMembersSheet({
  required final StudyOptions options,
  required final ScrollController scrollController,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studyControllerProvider(options)).requireValue;

    return BottomSheetScrollableContainer(
      scrollController: scrollController,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            context.l10n.teamNbMembers(state.study.members.length),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        for (final member in state.study.members.values)
          ListTile(
            title: UserFullNameWidget(user: member.user),
            onTap: () {
              Navigator.of(context).push(UserOrProfileScreen.buildRoute(member.user));
            },
          ),
      ],
    );
  }
}
