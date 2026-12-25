import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';
import 'package:lichess_mobile/src/model/forum/forum_topic_controller.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/forum/forum_editor_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_post_tile.dart';
import 'package:lichess_mobile/src/view/forum/forum_widgets.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// The posts of a topic of the forum.
class const ForumTopicScreen({
  required final ForumTopicParams params,

  /// The name of the topic, shown while it loads.
  final String? title,
  super.key,
}) extends ConsumerWidget {
  /// Opens at [postNumber] on [page], or at the start of [page], or of the topic.
  static Route<dynamic> buildRoute({
    required String categSlug,
    required String topicSlug,
    String? title,
    int? page,
    int? postNumber,
  }) => buildScreenRoute(
    screen: ForumTopicScreen(
      params: (categSlug: categSlug, topicSlug: topicSlug, page: page, postNumber: postNumber),
      title: title,
    ),
  );

  void _reply(BuildContext context, WidgetRef ref, {ForumPost? to}) {
    Navigator.of(context).pushHidingTabBar(
      ForumEditorScreen.buildRoute(
        title: context.l10n.replyToThisTopic,
        initialText: to != null ? forumQuote(to) : '',
        onSubmit: (_, text, captcha) =>
            ref.read(forumTopicControllerProvider(params).notifier).reply(text, captcha: captcha!),
      ),
    );
  }

  void _edit(BuildContext context, WidgetRef ref, ForumPost post) {
    Navigator.of(context).pushHidingTabBar(
      ForumEditorScreen.buildRoute(
        title: context.l10n.edit,
        initialText: post.text,
        hasCaptcha: false,
        onSubmit: (_, text, _) =>
            ref.read(forumTopicControllerProvider(params).notifier).edit(post.id, text),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = forumTopicControllerProvider(params);
    final topic = ref.watch(provider);
    final canReply = switch (topic) {
      AsyncData(:final value) => value.canWrite && !value.topic.closed && !value.topic.archived,
      _ => false,
    };

    return PlatformScaffold(
      plainList: true,
      appBar: PlatformAppBar(
        title: AppBarTitleText(topic.value?.topic.name ?? title ?? '', maxLines: 2),
      ),
      floatingActionButton: canReply
          ? PlatformFloatingActionButton(
              onPressed: () => _reply(context, ref),
              icon: const Icon(Icons.reply),
              label: context.l10n.reply,
            )
          : null,
      body: switch (topic) {
        AsyncData(:final value) => _Posts(
          key: ValueKey(value.openingId),
          params: params,
          state: value,
          onReply: canReply ? (post) => _reply(context, ref, to: post) : null,
          onEdit: (post) => _edit(context, ref, post),
        ),
        _ => ForumLoading(value: topic, onRetry: () => ref.read(provider.notifier).retry()),
      },
    );
  }
}

/// The start of a reply to [post]: who wrote it, for the server to tell them, and what.
@visibleForTesting
String forumQuote(ForumPost post) {
  const maxLength = 200;
  // Without the quotes in the post.
  final text = post.text.split('\n').where((line) => !line.startsWith('>')).join('\n').trim();
  final characters = text.characters;
  final excerpt = characters.length > maxLength ? '${characters.take(maxLength)}…' : text;
  final author = post.user != null ? '@${post.user!.name} ' : '';
  return [
    '$author#${post.number}',
    for (final line in excerpt.split('\n')) '> $line'.trimRight(),
    '\n',
  ].join('\n');
}

/// The posts loaded so far.
///
/// Those that were there first are at the center of the scroll view, so that the pages added before
/// them do not move them.
class const _Posts({
  required final ForumTopicParams params,
  required final ForumTopicState state,
  required final void Function(ForumPost post)? onReply,
  required final void Function(ForumPost post) onEdit,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Posts> createState() => _PostsState();
}

class _PostsState() extends ConsumerState<_Posts> {
  final _scrollController = ScrollController();
  final _centerKey = GlobalKey();
  final _focusedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.state.focusedNumber != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showFocusedPost());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showFocusedPost() {
    final post = _focusedKey.currentContext?.findRenderObject();
    if (!mounted || post == null) return;
    final position = _scrollController.position;
    // Below the app bar, where the body extends behind it.
    final offset =
        RenderAbstractViewport.of(post).getOffsetToReveal(post, 0.0).offset -
        MediaQuery.paddingOf(context).top;
    position.jumpTo(clampDouble(offset, position.minScrollExtent, position.maxScrollExtent));
  }

  Future<void> _react(ForumPost post, ForumReaction reaction) async {
    try {
      await ref
          .read(forumTopicControllerProvider(widget.params).notifier)
          .toggleReaction(post.id, reaction);
    } catch (e) {
      if (!mounted) return;
      showSnackBar(
        context,
        forumErrorMessage(e) ?? context.l10n.failedToReact,
        type: SnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final controller = ref.read(forumTopicControllerProvider(widget.params).notifier);
    final isSignedIn = ref.watch(authControllerProvider.select((authUser) => authUser != null));
    final padding = MediaQuery.paddingOf(context);

    final actions = (
      onReact: isSignedIn && state.canReact ? _react : null,
      onReply: widget.onReply,
      onEdit: widget.onEdit,
    );

    final earlier = state.earlierPosts;
    final later = state.laterPosts;

    return HapticRefreshIndicator(
      onRefresh: controller.refresh,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        center: _centerKey,
        slivers: [
          // Before the center, the slivers grow upwards.
          SliverToBoxAdapter(child: SizedBox(height: padding.top)),
          if (state.previousPage case final page?)
            _LazyPageLoader(key: ValueKey(page), onLoad: controller.loadPrevious),
          SliverList.builder(
            itemCount: earlier.length,
            itemBuilder: (_, index) => _TopicPost(
              post: earlier[earlier.length - 1 - index],
              topic: state.topic,
              actions: actions,
            ),
          ),
          SliverToBoxAdapter(
            key: _centerKey,
            // All are laid out, to find the focused one.
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                for (final post in state.openedPosts)
                  _TopicPost(
                    key: post.number == state.focusedNumber ? _focusedKey : null,
                    post: post,
                    topic: state.topic,
                    actions: actions,
                  ),
              ],
            ),
          ),
          SliverList.builder(
            itemCount: later.length,
            itemBuilder: (_, index) =>
                _TopicPost(post: later[index], topic: state.topic, actions: actions),
          ),
          if (state.nextPage case final page?)
            _LazyPageLoader(key: ValueKey(page), onLoad: controller.loadNext)
          else
            SliverToBoxAdapter(
              child: _Notice(state: state, isSignedIn: isSignedIn),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: padding.bottom + (widget.onReply != null ? kForumFloatingButtonPadding : 0.0),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the user can do with the posts, null where they cannot.
typedef _PostActions = ({
  void Function(ForumPost post, ForumReaction reaction)? onReact,
  void Function(ForumPost post)? onReply,
  void Function(ForumPost post) onEdit,
});

/// A post of the list, with the line below it.
class const _TopicPost({
  required final ForumPost post,
  required final ForumTopic topic,
  required final _PostActions actions,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (:onReact, :onReply, :onEdit) = actions;
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        ForumPostTile(
          post: post,
          isByTopicAuthor: post.user != null && post.user!.id == topic.opId,
          onReact: onReact != null ? (reaction) => onReact(post, reaction) : null,
          onReply: onReply != null ? () => onReply(post) : null,
          onEdit: post.canEdit ? () => onEdit(post) : null,
        ),
        const PlatformDivider(height: 1.0),
      ],
    );
  }
}

/// A [ForumPageLoader] that is built only once it is about to be scrolled into view.
class const _LazyPageLoader({required final Future<void> Function() onLoad, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: constraints.remainingCacheExtent > 0.0
            ? ForumPageLoader(onLoad: onLoad)
            : const SizedBox(height: ForumPageLoader.height),
      ),
    );
  }
}

/// Why the user cannot reply, after the last post.
class const _Notice({required final ForumTopicState state, required final bool isSignedIn})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = state.topic.archived
        ? l10n.thisTopicIsArchived
        : state.topic.closed
        ? l10n.thisTopicIsNowClosed
        : state.canWrite || !isSignedIn
        ? null
        // Whoever cannot react there is not in the team.
        : state.categ.team != null && !state.canReact
        ? l10n.joinTheTeamXToPost(l10n.teamNamedX(state.categ.name))
        : l10n.youCannotPostYetPlaySomeGames;

    if (text == null && isSignedIn) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: text != null ? Text(text, textAlign: .center) : const ForumSignInButton(),
      ),
    );
  }
}
