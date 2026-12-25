import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/forum/forum_paginators.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/forum/forum_topic_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_widgets.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_search_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Searches the posts of the forum.
class const ForumSearchScreen({super.key}) extends ConsumerStatefulWidget {
  /// Hero tag of the search field, for a [SearchHeroButton] opening this screen.
  static const heroTag = 'forum-search-field';

  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const ForumSearchScreen());

  @override
  ConsumerState<ForumSearchScreen> createState() => _ForumSearchScreenState();
}

class _ForumSearchScreenState() extends ConsumerState<ForumSearchScreen> {
  final _controller = TextEditingController();

  /// What is searched. The server limits the searches, so there is none while typing.
  String? _text;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      plainList: true,
      appBar: PlatformAppBar(
        title: SearchFieldHero(
          tag: ForumSearchScreen.heroTag,
          child: PlatformSearchBar(
            hintText: context.l10n.searchSearch,
            controller: _controller,
            autoFocus: true,
            inAppBar: true,
            onClear: () {
              _controller.clear();
              setState(() => _text = null);
            },
            onSubmitted: (text) => setState(() => _text = text.trim().isEmpty ? null : text.trim()),
          ),
        ),
        // The search field fills the bar.
        centerTitle: false,
      ),
      body: _text != null ? _Results(text: _text!) : null,
    );
  }
}

class const _Results({required final String text}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = forumSearchProvider(text);
    final found = ref.watch(provider);
    final detailStyle = TextStyle(
      fontSize: 12.0,
      color: ColorScheme.of(context).onSurface.withValues(alpha: Styles.subtitleOpacity),
    );

    return switch (found) {
      AsyncValue(value: (nbResults: 0, results: _, nextPage: _)) => Center(
        child: Text(context.l10n.mobileNoSearchResults, style: Styles.noResultTextStyle),
      ),
      AsyncValue(:final value?) => ListView.separated(
        itemCount: 1 + value.results.length + (value.nextPage != null ? 1 : 0),
        separatorBuilder: (_, index) =>
            index == 0 ? const SizedBox.shrink() : const PlatformDivider(height: 1.0),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 4.0),
              child: Text(context.l10n.nbForumPosts(value.nbResults), style: detailStyle),
            );
          }
          if (index > value.results.length) {
            return ForumPageLoader(
              key: ValueKey(value.nextPage),
              onLoad: () => ref.read(provider.notifier).next(),
            );
          }
          final result = value.results[index - 1];
          final post = result.post;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            title: Text(result.topicName, maxLines: 2, overflow: .ellipsis),
            subtitle: Column(
              crossAxisAlignment: .start,
              spacing: 4.0,
              children: [
                Text(post.text.replaceAll('\n', ' '), maxLines: 2, overflow: .ellipsis),
                Text(
                  [
                    post.user?.name ?? post.author ?? context.l10n.anonymous,
                    relativeDate(context.l10n, post.createdAt),
                    result.categName,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: detailStyle,
                ),
              ],
            ),
            onTap: () => Navigator.of(context).push(
              ForumTopicScreen.buildRoute(
                categSlug: result.categSlug,
                topicSlug: result.topicSlug,
                title: result.topicName,
                page: result.page,
                postNumber: post.number,
              ),
            ),
          );
        },
      ),
      _ => ForumLoading(value: found, onRetry: () => ref.invalidate(provider)),
    };
  }
}
