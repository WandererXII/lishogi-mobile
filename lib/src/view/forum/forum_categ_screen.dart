import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_paginators.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/forum/forum_editor_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_topic_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_widgets.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// The topics of a category of the forum.
class const ForumCategoryScreen({
  required final String categSlug,

  /// The name of the category, shown while it loads.
  final String? name,
  super.key,
}) extends ConsumerWidget {
  static Route<dynamic> buildRoute(String categSlug, {String? name}) => buildScreenRoute(
    screen: ForumCategoryScreen(categSlug: categSlug, name: name),
  );

  Future<void> _createTopic(BuildContext context, WidgetRef ref) async {
    String? topicSlug;
    String? topicName;
    await Navigator.of(context).pushHidingTabBar(
      ForumEditorScreen.buildRoute(
        title: context.l10n.createANewTopic,
        hasSubject: true,
        onSubmit: (subject, text, captcha) async {
          topicSlug = await ref
              .read(forumRepositoryProvider)
              .createTopic(categSlug, name: subject, text: text, captcha: captcha!);
          topicName = subject;
        },
      ),
    );
    if (topicSlug == null || !context.mounted) return;
    ref.invalidate(forumCategProvider(categSlug));
    Navigator.of(context).push(
      ForumTopicScreen.buildRoute(categSlug: categSlug, topicSlug: topicSlug!, title: topicName),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = forumCategProvider(categSlug);
    final categ = ref.watch(provider);

    return PlatformScaffold(
      plainList: true,
      appBar: PlatformAppBar(
        title: AppBarTitleText(categ.value?.categ.name ?? name ?? context.l10n.forum),
      ),
      floatingActionButton: categ.value?.canWrite == true
          ? PlatformFloatingActionButton(
              onPressed: () => _createTopic(context, ref),
              icon: const Icon(Icons.edit_outlined),
              label: context.l10n.createANewTopic,
            )
          : null,
      body: switch (categ) {
        AsyncValue(value: ForumCategState(sticky: [], topics: [], nextPage: null)) => Center(
          child: Text(context.l10n.studyNoneYet, style: Styles.noResultTextStyle),
        ),
        AsyncValue(:final value?) => HapticRefreshIndicator(
          onRefresh: () => ref.refresh(provider.future),
          child: Builder(
            // The padding under the app bar is known only inside of the scaffold.
            builder: (context) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: MediaQuery.paddingOf(context)
                  .add(EdgeInsets.only(bottom: value.canWrite ? kForumFloatingButtonPadding : 0.0)),
              itemCount:
                  value.sticky.length + value.topics.length + (value.nextPage != null ? 1 : 0),
              separatorBuilder: (_, _) => const PlatformDivider(height: 1.0),
              itemBuilder: (context, index) {
                final topicIndex = index - value.sticky.length;
                if (topicIndex == value.topics.length) {
                  return ForumPageLoader(
                    key: ValueKey(value.nextPage),
                    onLoad: () => ref.read(provider.notifier).next(),
                  );
                }
                return _TopicTile(
                  categSlug: categSlug,
                  topic: topicIndex < 0 ? value.sticky[index] : value.topics[topicIndex],
                  isSticky: topicIndex < 0,
                );
              },
            ),
          ),
        ),
        _ => ForumLoading(value: categ, onRetry: () => ref.invalidate(provider)),
      },
    );
  }
}

/// A topic, which opens at its start, or at its last post from the end of the tile.
class const _TopicTile({
  required final String categSlug,
  required final ForumTopic topic,
  required final bool isSticky,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = ColorScheme.of(context).onSurface.withValues(alpha: Styles.subtitleOpacity);
    final detailStyle = TextStyle(fontSize: 12.0, color: color);

    void open({ForumLastPost? at}) => Navigator.of(context).push(
      ForumTopicScreen.buildRoute(
        categSlug: categSlug,
        topicSlug: topic.slug,
        title: topic.name,
        page: at?.page,
        postNumber: at?.number,
      ),
    );

    return Material(
      type: .transparency,
      // Both parts are as high as the tile.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: .stretch,
          children: [
            Expanded(
              child: InkWell(
                onTap: open,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 12.0, 8.0, 12.0),
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .center,
                    spacing: 4.0,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            for (final icon in [
                              if (isSticky) Icons.push_pin,
                              if (topic.closed) Icons.lock,
                            ])
                              WidgetSpan(
                                alignment: .middle,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 4.0),
                                  child: Icon(icon, size: 16.0, color: color),
                                ),
                              ),
                            TextSpan(text: topic.name),
                          ],
                        ),
                        maxLines: 3,
                        overflow: .ellipsis,
                        style: Styles.subtitle,
                      ),
                      Text('${context.l10n.replies}: ${topic.nbReplies}', style: detailStyle),
                    ],
                  ),
                ),
              ),
            ),
            if (topic.lastPost case final post?)
              Semantics(
                button: true,
                label: context.l10n.lastPost,
                child: InkWell(
                  onTap: () => open(at: post),
                  child: Container(
                    width: 112.0,
                    padding: const EdgeInsets.fromLTRB(8.0, 12.0, 16.0, 12.0),
                    child: Column(
                      crossAxisAlignment: .end,
                      mainAxisAlignment: .center,
                      spacing: 4.0,
                      children: [
                        Text(
                          relativeDate(context.l10n, post.createdAt),
                          textAlign: .end,
                          maxLines: 2,
                          overflow: .ellipsis,
                          style: detailStyle.copyWith(color: ColorScheme.of(context).primary),
                        ),
                        Text(
                          post.user?.name ?? context.l10n.anonymous,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: detailStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
