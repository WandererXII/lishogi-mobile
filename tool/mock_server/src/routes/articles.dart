import 'dart:io';

import '../articles.dart';
import '../http.dart';
import '../world.dart';

/// Lists of articles, their content, their likes and their images.
void addArticleRoutes(Router router, World world) {
  final articles = world.articles;

  Article articleOf(MockRequest request) =>
      articles.byId(request.param('id')) ?? (throw Reply.notFound);

  /// The images are on the host that the app uses for the mock.
  String originOf(MockRequest request) => 'http://${request.raw.headers.value('host')}';

  String langOf(MockRequest request) {
    final accepted = request.raw.headers.value(HttpHeaders.acceptLanguageHeader) ?? 'en';
    return accepted.split(RegExp('[-,;]')).first.trim();
  }

  Reply pager(MockRequest request, List<Article> found) {
    const perPage = 10;
    final page = request.queryInt('page') ?? 1;
    final nbPages = (found.length / perPage).ceil();
    return Reply.json({
      'paginator': {
        'currentPage': page,
        'maxPerPage': perPage,
        'currentPageResults': [
          for (final article in found.skip((page - 1) * perPage).take(perPage))
            article.previewJson(langOf(request), originOf(request)),
        ],
        'nbResults': found.length,
        'previousPage': page > 1 ? page - 1 : null,
        'nextPage': page < nbPages ? page + 1 : null,
        'nbPages': nbPages,
      },
    });
  }

  /// Without a language in the address, a reader of Japanese only gets what is in Japanese.
  Reply list(MockRequest request, {String? lang, bool best = false}) => pager(
    request,
    articles.list(
      lang: lang ?? (langOf(request) == 'ja' ? 'ja' : 'all'),
      category: request.query['category'],
      best: best,
    ),
  );

  Reply show(MockRequest request) {
    final article = articleOf(request);
    final lang = request.param('lang');
    if (!article.translations.containsKey(lang)) return Reply.notFound;
    return Reply.json(article.json(lang, originOf(request), request.user));
  }

  router
    ..get('/article', list)
    ..get('/article/best', (request) => list(request, best: true))
    ..get('/article/recent/:lang', (request) => list(request, lang: request.param('lang')))
    ..get(
      '/article/best/:lang',
      (request) => list(request, lang: request.param('lang'), best: true),
    )
    ..get('/article/likes', (request) {
      final me = request.me;
      return pager(request, [
        for (final article in articles.all)
          if (article.likers.contains(me.id)) article,
      ]);
    })
    ..get('/article/author/:username', (request) {
      final author = world.users[request.param('username').toLowerCase()];
      if (author == null) return Reply.notFound;
      return pager(request, [
        for (final article in articles.all)
          if (article.author == author) article,
      ]);
    })
    ..post('/article/like/:id', (request) {
      final me = request.me;
      final article = articleOf(request);
      if (article.author == me) return Reply.notFound;
      if (request.query['v'] == 'true') {
        article.likers.add(me.id);
      } else {
        article.likers.remove(me.id);
      }
      return Reply.json(article.likes);
    })
    ..get('/article/discuss/:id', (request) {
      return Reply.json({'categ': 'articles', 'topic': articleOf(request).id});
    })
    ..get('/article/:id', (request) {
      final article = articleOf(request);
      final lang = article.resolveLang(langOf(request));
      final slug = article.translations[lang]!.slug;
      return Reply(
        303,
        headers: {'location': '/article/${article.id}/$lang${slug.isEmpty ? '' : '/$slug'}'},
      );
    })
    ..get('/article/:id/:lang', show)
    ..get('/article/:id/:lang/:slug', show)
    ..get('/image/article/:file', (request) {
      final [name, ...] = request.param('file').split('.');
      if (name == 'missing') return Reply.notFound;
      return Reply.bytes(articles.image(name), contentType: 'image/png');
    });
}
