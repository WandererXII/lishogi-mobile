import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/chat/chat_context_menu.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

/// A post of a topic.
class const ForumPostTile({
  required final ForumPost post,

  /// Whether its author opened the topic, who is set apart.
  required final bool isByTopicAuthor,

  /// Called with the reaction to add or remove, null if the user cannot react.
  required final void Function(ForumReaction reaction)? onReact,
  required final VoidCallback? onReply,
  required final VoidCallback? onEdit,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = ColorScheme.of(context);
    final detailStyle = TextStyle(
      fontSize: 12.0,
      color: colorScheme.onSurface.withValues(alpha: Styles.subtitleOpacity),
    );
    final user = post.user;
    final date = relativeDate(context.l10n, post.updatedAt ?? post.createdAt);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Material(
            type: .transparency,
            child: InkWell(
              onTap: user != null
                  ? () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(user))
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                child: Row(
                  children: [
                    if (user != null) ...[
                      UserAvatar(user, radius: 18.0),
                      const SizedBox(width: 10.0),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        spacing: 2.0,
                        children: [
                          if (!post.erased)
                            Container(
                              padding: isByTopicAuthor
                                  ? const EdgeInsets.symmetric(horizontal: 8.0, vertical: 1.0)
                                  : null,
                              decoration: isByTopicAuthor
                                  ? BoxDecoration(
                                      color: colorScheme.secondaryContainer,
                                      borderRadius: const BorderRadius.all(Radius.circular(12.0)),
                                    )
                                  : null,
                              child: Row(
                                mainAxisSize: .min,
                                spacing: 4.0,
                                children: [
                                  if (post.modIcon) const Icon(Icons.shield_outlined, size: 16.0),
                                  Flexible(
                                    child: UserFullNameWidget(
                                      user: user,
                                      name: post.author,
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        color: isByTopicAuthor
                                            ? colorScheme.onSecondaryContainer
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Text(
                            post.updatedAt != null ? '${context.l10n.postEdited} $date' : date,
                            style: detailStyle,
                          ),
                        ],
                      ),
                    ),
                    Text('#${post.number}', style: detailStyle),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: post.erased
                ? Text(
                    '<${context.l10n.postErased}>',
                    style: detailStyle.copyWith(fontSize: 14.0, fontStyle: .italic),
                  )
                : ChatBubbleContextMenu(
                    message: post.text,
                    child: RichLinkText(
                      text: post.text,
                      linkifiers: AppLinksService.kLichessLinkifiers,
                      style: DefaultTextStyle.of(context).style.copyWith(fontSize: 16.0),
                      embedImages: true,
                      onOpen: (link) =>
                          ref.read(appLinksServiceProvider).onLinkifyOpen(context, link),
                    ),
                  ),
          ),
          if (!post.erased)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _Reactions(
                reactions: post.reactions,
                onReact: onReact,
                actions: [
                  if (onEdit != null)
                    IconButton(
                      onPressed: onEdit,
                      tooltip: context.l10n.edit,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  if (onReply != null)
                    IconButton(
                      onPressed: onReply,
                      tooltip: context.l10n.reply,
                      icon: const Icon(Icons.reply),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The reactions to a post, with a button that shows those that nobody had yet.
class const _Reactions({
  required final ForumReactions reactions,
  required final void Function(ForumReaction reaction)? onReact,

  /// The other buttons of the post, which make room for the reactions when all are shown.
  required final List<Widget> actions,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Reactions> createState() => _ReactionsState();
}

class _ReactionsState() extends ConsumerState<_Reactions> {
  bool _showsAll = false;

  /// The most names told by a reaction.
  static const _maxNames = 8;

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider.select((authUser) => authUser?.user.id));
    final colorScheme = ColorScheme.of(context);
    final onReact = widget.onReact;

    final reactions = Wrap(
      crossAxisAlignment: .center,
      children: [
        for (final reaction in ForumReaction.values)
          if (widget.reactions[reaction] case final users
              when _showsAll || (users != null && users.isNotEmpty))
            Semantics(
              button: onReact != null,
              selected: users?.contains(me) ?? false,
              child: Tooltip(
                message: users == null || users.isEmpty
                    ? reaction.key
                    : context.l10n.xReactedWithY(
                        users.length > _maxNames
                            ? context.l10n.xAndNbOthers(
                                users.length - _maxNames,
                                users.take(_maxNames).join(', '),
                              )
                            : users.join(', '),
                        reaction.key,
                      ),
                child: Material(
                  type: .transparency,
                  child: InkWell(
                    onTap: onReact != null
                        ? () {
                            setState(() => _showsAll = false);
                            onReact(reaction);
                          }
                        : null,
                    borderRadius: const BorderRadius.all(Radius.circular(24.0)),
                    child: Padding(
                      // The tap area is larger than what is drawn.
                      padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 8.0),
                      child: Container(
                        height: 32.0,
                        constraints: const BoxConstraints(minWidth: 36.0),
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        decoration: BoxDecoration(
                          color: users?.contains(me) ?? false
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceContainerHighest,
                          borderRadius: const BorderRadius.all(Radius.circular(16.0)),
                        ),
                        child: Row(
                          mainAxisSize: .min,
                          mainAxisAlignment: .center,
                          spacing: 6.0,
                          children: [
                            Image.asset(reaction.asset, width: 20.0, height: 20.0),
                            if (users != null && users.isNotEmpty)
                              Text(
                                '${users.length}',
                                style: TextStyle(
                                  fontSize: 13.0,
                                  color: users.contains(me)
                                      ? colorScheme.onPrimaryContainer
                                      : colorScheme.onSurface,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        if (onReact != null)
          IconButton(
            onPressed: () => setState(() => _showsAll = !_showsAll),
            tooltip: _showsAll ? context.l10n.close : context.l10n.mobileReact,
            icon: Icon(_showsAll ? Icons.close : Icons.add_reaction_outlined),
          ),
      ],
    );

    return Row(
      crossAxisAlignment: .start,
      children: [
        Expanded(child: reactions),
        if (!_showsAll) ...widget.actions,
      ],
    );
  }
}
