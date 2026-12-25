import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/article/article.dart';
import 'package:lichess_mobile/src/model/article/article_list_paginator.dart';
import 'package:lichess_mobile/src/model/article/article_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/article/article_cover.dart';
import 'package:lichess_mobile/src/view/article/article_screen.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_choice_chip.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:material_ui/material_ui.dart';

/// Widest a card gets, on a tablet.
const _kCoverWidth = 128.0;

const _kMaxCardWidth = 560.0;

enum _Section() {
  recent,
  best,
  liked,
}

/// The articles of the site, or only those of an author.
class const ArticleListScreen({
  /// The name of the user whose articles are listed, null for the articles of everyone.
  final String? author,
  super.key,
}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute({String? author}) {
    return buildScreenRoute(screen: ArticleListScreen(author: author));
  }

  @override
  ConsumerState<ArticleListScreen> createState() => _ArticleListScreenState();
}

class _ArticleListScreenState() extends ConsumerState<ArticleListScreen> {
  _Section _section = .recent;
  ArticleCategory? _category;

  /// The language chosen in the menu, null for the default one.
  String? _chosenLang;

  @override
  Widget build(BuildContext context) {
    final isSignedIn = ref.watch(authControllerProvider.select((user) => user != null));
    // The list of liked articles is only there while signed in.
    final section = _section == .liked && !isSignedIn ? _Section.recent : _section;

    final appLang = articleLangOf(Localizations.localeOf(context));
    // Like the site, which only shows the articles in Japanese to those who read it in Japanese.
    final lang = _chosenLang ?? (appLang == 'ja' ? appLang : kAllArticleLangs);

    final author = widget.author;
    final ArticleListFilter filter = author != null
        ? AuthorArticles(author)
        : section == .liked
        ? const LikedArticles()
        : PublicArticles(best: section == .best, lang: lang, category: _category);
    final provider = articleListPaginatorProvider(filter);
    final list = ref.watch(provider);
    final articles = list.value?.articles;
    final nextPage = list.value?.nextPage;

    String sectionLabel(_Section section) => switch (section) {
      .recent => context.l10n.articleRecentArticles,
      .best => context.l10n.articleBestArticles,
      .liked => context.l10n.articleLikedArticles,
    };

    final sidePadding = math.max(16.0, (MediaQuery.widthOf(context) - _kMaxCardWidth) / 2);

    return PlatformScaffold(
      appBar: PlatformAppBar(
        routeTitle: context.l10n.articleArticles,
        title: author != null
            ? AppBarTitleText(context.l10n.articleArticlesWrittenByX(author))
            : ContextMenuTitleButton(
                semanticsLabel: sectionLabel(section),
                title: AppBarTitleText(sectionLabel(section)),
                actions: [
                  ContextMenuSection(
                    actions: [
                      for (final choice in _Section.values)
                        if (choice != .liked || isSignedIn)
                          ContextMenuAction(
                            label: sectionLabel(choice),
                            selected: choice == section,
                            onPressed: () => setState(() => _section = choice),
                          ),
                    ],
                  ),
                  // The liked articles are listed whatever their language.
                  if (section != .liked)
                    ContextMenuSection(
                      actions: [
                        for (final (code, label) in [
                          (kAllArticleLangs, context.l10n.allLanguages),
                          (appLang, localeToLocalizedName(localeOfArticleLang(appLang))),
                        ])
                          ContextMenuAction(
                            label: label,
                            selected: code == lang,
                            onPressed: () => setState(() => _chosenLang = code),
                          ),
                      ],
                    ),
                ],
              ),
      ),
      body: HapticRefreshIndicator(
        onRefresh: () async {
          try {
            ref.invalidate(provider);
            await ref.read(provider.future);
          } on Exception {
            // The list shows that it could not be loaded.
          }
        },
        child: Builder(
          // The padding under the app bar is known only inside of the scaffold.
          builder: (context) => ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: MediaQuery.paddingOf(context).add(const EdgeInsets.only(bottom: 16.0)),
            // The chips, the articles or what stands for them, and what loads the next page.
            itemCount: 1 + math.max<int>(1, articles?.length ?? 0) + (nextPage != null ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == 0) {
                if (filter is! PublicArticles) return const SizedBox(height: 8.0);
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    spacing: 8.0,
                    children: [
                      for (final category in [null, ...ArticleCategory.values])
                        PlatformChoiceChip(
                          label: Text(
                            category?.label(context.l10n) ?? context.l10n.articleCategoryAll,
                          ),
                          showCheckmark: false,
                          selected: category == _category,
                          onSelected: (_) => setState(() => _category = category),
                        ),
                    ],
                  ),
                );
              }
              if (articles == null || articles.isEmpty) {
                return SizedBox(
                  height: 300.0,
                  child: articles != null
                      ? Center(
                          child: Text(
                            context.l10n.articleNoneYet,
                            style: Styles.noResultTextStyle,
                            textAlign: TextAlign.center,
                          ),
                        )
                      : list is AsyncError
                      ? FullScreenRetryRequest(onRetry: () => ref.invalidate(provider))
                      : const CenterLoadingIndicator(),
                );
              }
              if (index > articles.length) {
                return _NextPageLoader(
                  key: ValueKey((filter, nextPage)),
                  onLoad: () => ref.read(provider.notifier).next(),
                );
              }
              final article = articles[index - 1];
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: sidePadding, vertical: 4.0),
                child: ArticleCard(
                  article: article,
                  onTap: () => Navigator.of(context).push(
                    ArticleScreen.buildRoute(
                      article.id,
                      // All of them can be read in the language of the list.
                      lang: filter is PublicArticles && lang != kAllArticleLangs ? lang : null,
                      title: article.title,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// An article in a list: its cover and title, who wrote it and when.
class const ArticleCard({
  required final ArticlePreview article,
  required final VoidCallback onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: TapRipple(
        foreground: true,
        borderRadius: Styles.cardBorderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            spacing: 12.0,
            children: [
              SizedBox(
                width: _kCoverWidth,
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                  child: ArticleCover(
                    articleId: article.id,
                    image: article.image,
                    width: _kCoverWidth,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 4.0,
                  children: [
                    Text(article.title, style: Styles.callout, maxLines: 3, overflow: .ellipsis),
                    Text(
                      [
                        ?article.author?.name,
                        if (article.publishedAt case final date?) DateFormat.yMMMd().format(date),
                      ].join(' • '),
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontSize: 12.0,
                        color: ColorScheme.of(context).onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The end of a list that has another page, which it loads as soon as it is about to be seen.
class const _NextPageLoader({required final Future<void> Function() onLoad, super.key})
    extends StatefulWidget {
  @override
  State<_NextPageLoader> createState() => _NextPageLoaderState();
}

class _NextPageLoaderState() extends State<_NextPageLoader> {
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    // Not while the list is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    if (_hasFailed) setState(() => _hasFailed = false);
    try {
      await widget.onLoad();
    } on Exception {
      if (mounted) setState(() => _hasFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80.0,
      child: Center(
        child: _hasFailed
            ? FilledButton.tonal(onPressed: _load, child: Text(context.l10n.retry))
            : const CircularProgressIndicator.adaptive(),
      ),
    );
  }
}
