import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/article/article.dart';
import 'package:lichess_mobile/src/model/article/article_controller.dart';
import 'package:lichess_mobile/src/model/article/article_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/article/article_cover.dart';
import 'package:lichess_mobile/src/view/article/article_markdown.dart';
import 'package:lichess_mobile/src/view/forum/forum_topic_screen.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_choice_chip.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

/// Widest the text gets, on a tablet.
const _kMaxContentWidth = 680.0;

/// An article to read.
class const ArticleScreen({
  required final String id,

  /// The code of the language to open it in, null for the one that suits the user best.
  final String? lang,

  /// The title to show while the article is loading.
  final String? title,
  super.key,
}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute(String id, {String? lang, String? title}) {
    return buildScreenRoute(
      screen: ArticleScreen(id: id, lang: lang, title: title),
    );
  }

  @override
  ConsumerState<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState() extends ConsumerState<ArticleScreen> {
  /// The language that is being loaded.
  String? _pendingLang;
  bool _isOpeningDiscussion = false;

  ArticleParams get _params => (id: widget.id, lang: widget.lang);

  Future<void> _changeLang(String lang) async {
    setState(() => _pendingLang = lang);
    try {
      await ref.read(articleControllerProvider(_params).notifier).changeLang(lang);
    } on Exception {
      if (!mounted) return;
      showSnackBar(context, context.l10n.mobileSomethingWentWrong, type: .error);
    } finally {
      if (mounted) setState(() => _pendingLang = null);
    }
  }

  Future<void> _toggleLike() async {
    try {
      await ref.read(articleControllerProvider(_params).notifier).toggleLike();
    } on Exception {
      if (!mounted) return;
      showSnackBar(context, context.l10n.articleFailedToSaveLike, type: .error);
    }
  }

  Future<void> _openDiscussion(Article article) async {
    setState(() => _isOpeningDiscussion = true);
    try {
      final topic = await ref.read(articleRepositoryProvider).getDiscussion(article.id);
      if (!mounted) return;
      Navigator.of(context).push(
        ForumTopicScreen.buildRoute(
          categSlug: topic.categSlug,
          topicSlug: topic.topicSlug,
          title: article.title,
        ),
      );
    } on Exception {
      if (!mounted) return;
      showSnackBar(context, context.l10n.mobileSomethingWentWrong, type: .error);
    } finally {
      if (mounted) setState(() => _isOpeningDiscussion = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = articleControllerProvider(_params);
    final articleAsync = ref.watch(provider);
    final article = articleAsync.value;
    final userId = ref.watch(authControllerProvider.select((authUser) => authUser?.user.id));
    // Until it is known, the discussion stays hidden.
    final isKidMode = ref.watch(kidModeProvider).value ?? true;

    final width = MediaQuery.widthOf(context);
    final sidePadding = math.max(16.0, (width - _kMaxContentWidth) / 2);
    final contentWidth = width - 2 * sidePadding;
    // The cover goes from edge to edge on a phone.
    final coverPadding = sidePadding > 16.0 ? sidePadding : 0.0;
    final padding = EdgeInsets.symmetric(horizontal: sidePadding);

    final title = article?.title ?? widget.title;
    final subtitleStyle = TextStyle(color: ColorScheme.of(context).onSurfaceVariant);

    return PlatformScaffold(
      // The title is in the page, below the cover.
      appBar: PlatformAppBar(routeTitle: title),
      body: Builder(
        // The padding under the app bar is known only inside of the scaffold.
        builder: (context) => ListView(
          padding: MediaQuery.paddingOf(context).add(const EdgeInsets.only(bottom: 32.0)),
          children: [
            if (article != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: coverPadding),
                child: ArticleCover(
                  articleId: article.id,
                  image: article.image,
                  width: width - 2 * coverPadding,
                ),
              ),
            if (title != null)
              Padding(
                padding: padding.copyWith(top: 20.0, bottom: 4.0),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 26.0, height: 1.25, fontWeight: .bold),
                  ),
                ),
              ),
            if (article == null)
              SizedBox(
                height: 300.0,
                child: articleAsync is AsyncError
                    ? FullScreenRetryRequest(onRetry: () => ref.invalidate(provider))
                    : const CenterLoadingIndicator(),
              )
            else ...[
              Padding(
                padding: padding,
                child: Row(
                  spacing: 12.0,
                  children: [
                    if (article.author case final author?)
                      Flexible(
                        child: InkWell(
                          borderRadius: Styles.cardBorderRadius,
                          onTap: () =>
                              Navigator.of(context).push(UserOrProfileScreen.buildRoute(author)),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
                            child: Row(
                              mainAxisSize: .min,
                              spacing: 8.0,
                              children: [
                                UserAvatar(author, radius: 14.0),
                                Flexible(child: UserFullNameWidget(user: author)),
                                const SizedBox.shrink(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (article.date case final date?)
                      Text(DateFormat.yMMMd().format(date), style: subtitleStyle),
                  ],
                ),
              ),
              if (article.translator case final translator?)
                Padding(
                  padding: padding,
                  child: Text(
                    '${context.l10n.articleTranslator}: $translator',
                    style: subtitleStyle,
                  ),
                ),
              if (article.categories.isNotEmpty)
                Padding(
                  padding: padding.copyWith(top: 4.0),
                  child: Text(
                    article.categories.map((category) => category.label(context.l10n)).join(' • '),
                    style: subtitleStyle,
                  ),
                ),
              if (article.langs.length > 1)
                Padding(
                  padding: padding.copyWith(top: 12.0),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: [
                      for (final lang in article.langs)
                        PlatformChoiceChip(
                          label: Text(localeToLocalizedName(localeOfArticleLang(lang))),
                          showCheckmark: false,
                          selected: lang == (_pendingLang ?? article.lang),
                          onSelected: (_) {
                            if (_pendingLang == null && lang != article.lang) _changeLang(lang);
                          },
                        ),
                    ],
                  ),
                ),
              if (article.intro.isNotEmpty)
                Padding(
                  padding: padding.copyWith(top: 20.0),
                  child: Text(
                    article.intro,
                    style: const TextStyle(fontSize: 18.0, height: 1.5, fontWeight: .w600),
                  ),
                ),
              Padding(
                padding: padding.copyWith(top: 20.0, bottom: 32.0),
                child: ArticleMarkdown(data: article.body, maxWidth: contentWidth),
              ),
              if (article.isPublished)
                Padding(
                  padding: padding,
                  child: Row(
                    spacing: 12.0,
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 48.0)),
                          onPressed: article.isLikeableBy(userId) ? _toggleLike : null,
                          icon: Icon(
                            article.liked ? Icons.favorite : Icons.favorite_outline,
                            color: article.liked ? context.lichessColors.red : null,
                            semanticLabel: article.liked
                                ? context.l10n.mobileUnlike
                                : context.l10n.studyLike,
                          ),
                          label: Text('${article.likes}'),
                        ),
                      ),
                      if (!isKidMode)
                        Expanded(
                          child: FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(minimumSize: const Size(0, 48.0)),
                            onPressed: _isOpeningDiscussion ? null : () => _openDiscussion(article),
                            icon: const Icon(Icons.forum_outlined),
                            label: Text(
                              context.l10n.articleDiscuss,
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
