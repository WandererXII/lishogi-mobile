import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/localizations.dart';
import 'package:lichess_mobile/src/model/article/article.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A page of a list of articles.
typedef ArticleList = ({IList<ArticlePreview> articles, int? nextPage});

/// The code to give for a list of articles in any language.
const kAllArticleLangs = 'all';

/// A provider for [ArticleRepository].
final articleRepositoryProvider = Provider<ArticleRepository>((Ref ref) {
  return ArticleRepository(ref, ref.watch(lichessClientProvider));
}, name: 'ArticleRepositoryProvider');

class ArticleRepository(final Ref ref, final Client client) {
  /// The server chooses the language of a title, or of an article, from that of the request.
  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Accept-Language': ref.read(localizationsProvider).locale.toLanguageTag(),
  };

  /// The newest articles that can be read in [lang].
  Future<ArticleList> getRecent({
    String lang = kAllArticleLangs,
    ArticleCategory? category,
    int page = 1,
  }) => _getList('recent/$lang', category: category, page: page);

  /// The most liked articles that can be read in [lang].
  Future<ArticleList> getBest({
    String lang = kAllArticleLangs,
    ArticleCategory? category,
    int page = 1,
  }) => _getList('best/$lang', category: category, page: page);

  /// The articles that the signed in user likes.
  Future<ArticleList> getLiked({int page = 1}) => _getList('likes', page: page);

  /// The articles written by the user of this name.
  Future<ArticleList> getByAuthor(String username, {int page = 1}) =>
      _getList('author/$username', page: page);

  Future<ArticleList> _getList(String path, {ArticleCategory? category, required int page}) {
    return client.readJson(
      Uri(
        path: '/article/$path',
        queryParameters: {'category': ?category?.name, 'page': page.toString()},
      ),
      headers: _headers,
      mapper: (Map<String, dynamic> json) {
        final paginator = pick(json, 'paginator').required();
        return (
          articles: paginator('currentPageResults')
              .asListOrThrow(ArticlePreview.fromPick)
              .toIList(),
          nextPage: paginator('nextPage').asIntOrNull(),
        );
      },
    );
  }

  /// The article in the language [lang], or in the one that suits the user best.
  Future<Article> getArticle(String id, {String? lang}) {
    return client.readJson(
      Uri(path: lang == null ? '/article/$id' : '/article/$id/$lang'),
      headers: _headers,
      mapper: (json) => Article.fromServerJson(
        json,
        requestedLang: lang,
        appLang: articleLangOf(ref.read(localizationsProvider).locale),
      ),
    );
  }

  /// Likes the article, or stops liking it. Returns how many users like it.
  Future<int> like(String id, {required bool liked}) async {
    final body = await client.postRead(
      Uri(path: '/article/like/$id', queryParameters: {'v': liked.toString()}),
      headers: _headers,
    );
    return int.parse(body.trim());
  }

  /// The forum topic about the article. The server makes it if there is none yet.
  Future<({String categSlug, String topicSlug})> getDiscussion(String id) {
    return client.readJson(
      Uri(path: '/article/discuss/$id'),
      headers: _headers,
      mapper: (json) => (
        categSlug: pick(json, 'categ').asStringOrNull() ?? kArticlesForumCategory,
        topicSlug: pick(json, 'topic').asStringOrNull() ?? id,
      ),
    );
  }
}
