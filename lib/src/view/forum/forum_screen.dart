import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/forum/forum_categ_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_search_screen.dart';
import 'package:lichess_mobile/src/view/forum/forum_widgets.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_search_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The categories of the forum.
class const ForumScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const ForumScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categs = ref.watch(forumCategsProvider);

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: Text(context.l10n.forum),
        actions: [
          SearchHeroButton(
            heroTag: ForumSearchScreen.heroTag,
            onPressed: () => Navigator.of(context).push(ForumSearchScreen.buildRoute()),
          ),
        ],
      ),
      body: switch (categs) {
        AsyncValue(:final value?) => HapticRefreshIndicator(
          onRefresh: () => ref.refresh(forumCategsProvider.future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _CategSection(
                // The topics about articles are opened from the articles.
                categs: value
                    .where((categ) => categ.team == null && categ.slug != kArticlesForumCategory)
                    .toIList(),
              ),
              if (value.where((categ) => categ.team != null).toIList() case final boards
                  when boards.isNotEmpty)
                _CategSection(header: context.l10n.yourTeamBoards, categs: boards),
            ],
          ),
        ),
        _ => ForumLoading(value: categs, onRetry: () => ref.invalidate(forumCategsProvider)),
      },
    );
  }
}

class const _CategSection({final String? header, required final IList<ForumCateg> categs})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListSection(
      header: header != null ? Text(header!) : null,
      children: [
        for (final categ in categs)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            title: Text(categ.name),
            subtitle: Column(
              crossAxisAlignment: .start,
              spacing: 4.0,
              children: [
                if (categ.desc.isNotEmpty) Text(categ.desc),
                if (categ.lastPost case final post?)
                  Text(
                    [
                      relativeDate(context.l10n, post.createdAt),
                      ?post.user?.name,
                      ?post.topicName,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontSize: 12.0,
                      color: ColorScheme.of(context).onSurface
                          .withValues(alpha: Styles.subtitleOpacity),
                    ),
                  ),
              ],
            ),
            onTap: () =>
                Navigator.of(context)
                    .push(ForumCategoryScreen.buildRoute(categ.slug, name: categ.name)),
          ),
      ],
    );
  }
}
