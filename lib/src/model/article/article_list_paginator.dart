import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/article/article.dart';
import 'package:lichess_mobile/src/model/article/article_repository.dart';

/// Which articles a list has.
sealed class const ArticleListFilter();

/// The newest articles, or with [best] the most liked ones, that can be read in [lang].
final class const PublicArticles({
  final bool best = false,
  final String lang = kAllArticleLangs,
  final ArticleCategory? category,
}) extends ArticleListFilter {
  @override
  bool operator ==(Object other) =>
      other is PublicArticles &&
      other.best == best &&
      other.lang == lang &&
      other.category == category;

  @override
  int get hashCode => Object.hash(best, lang, category);
}

/// The articles that the signed in user likes.
final class const LikedArticles() extends ArticleListFilter {
  @override
  bool operator ==(Object other) => other is LikedArticles;

  @override
  int get hashCode => (LikedArticles).hashCode;
}

/// The articles written by the user [username].
final class const AuthorArticles(final String username) extends ArticleListFilter {
  @override
  bool operator ==(Object other) => other is AuthorArticles && other.username == username;

  @override
  int get hashCode => username.hashCode;
}

/// A provider that gets a list of articles from the paginated API.
final articleListPaginatorProvider = AsyncNotifierProvider.autoDispose
    .family<ArticleListPaginatorNotifier, ArticleList, ArticleListFilter>(
      ArticleListPaginatorNotifier.new,
      name: 'ArticleListPaginatorProvider',
    );

class ArticleListPaginatorNotifier(final ArticleListFilter filter)
    extends AsyncNotifier<ArticleList> {
  @override
  Future<ArticleList> build() => _getPage(1);

  /// Adds the next page to the list. Throws if it cannot be loaded, the list stays as it is.
  Future<void> next() async {
    final current = state.requireValue;
    final page = current.nextPage;
    if (page == null) return;

    final next = await _getPage(page);

    // The list may have been loaded again in the meantime.
    if (!ref.mounted || !identical(state.value, current)) return;

    // An article published since the last page was loaded moves the others to the next one.
    final ids = {for (final article in current.articles) article.id};
    state = AsyncData((
      articles: current.articles.addAll(
        next.articles.where((article) => !ids.contains(article.id)),
      ),
      nextPage: next.nextPage,
    ));
  }

  Future<ArticleList> _getPage(int page) {
    final repository = ref.read(articleRepositoryProvider);
    return switch (filter) {
      PublicArticles(best: false, :final lang, :final category) => repository.getRecent(
        lang: lang,
        category: category,
        page: page,
      ),
      PublicArticles(:final lang, :final category) => repository.getBest(
        lang: lang,
        category: category,
        page: page,
      ),
      LikedArticles() => repository.getLiked(page: page),
      AuthorArticles(:final username) => repository.getByAuthor(username, page: page),
    };
  }
}
