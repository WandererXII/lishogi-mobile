import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/article/article.dart';
import 'package:lichess_mobile/src/model/article/article_repository.dart';

/// An article, and the language to open it in, null for the one that suits the user best.
typedef ArticleParams = ({String id, String? lang});

/// A provider for the article that is being read.
final articleControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ArticleController, Article, ArticleParams>(
      ArticleController.new,
      name: 'ArticleControllerProvider',
    );

class ArticleController(final ArticleParams params) extends AsyncNotifier<Article> {
  bool _isSavingLike = false;

  @override
  Future<Article> build() =>
      ref.watch(articleRepositoryProvider).getArticle(params.id, lang: params.lang);

  /// Shows the article in another of its languages. Throws if it cannot be loaded, the article then
  /// stays in the language it was in.
  Future<void> changeLang(String lang) async {
    final article = await ref.read(articleRepositoryProvider).getArticle(params.id, lang: lang);
    if (!ref.mounted) return;
    // A like that is being saved is newer than what was just loaded.
    final current = state.value;
    state = AsyncData(
      _isSavingLike && current != null
          ? article.copyWith(liked: current.liked, likes: current.likes)
          : article,
    );
  }

  /// Likes the article, or stops liking it, at once. Throws if it cannot be saved, after undoing it.
  ///
  /// Called again while it is being saved, it only changes what will be saved next.
  Future<void> toggleLike() async {
    final Article(:liked, :likes) = state.requireValue;
    _setLike(liked: !liked, likes: likes + (liked ? -1 : 1));
    if (_isSavingLike) return;

    _isSavingLike = true;
    var saved = (liked: liked, likes: likes);
    try {
      while (ref.mounted && state.requireValue.liked != saved.liked) {
        final wanted = state.requireValue.liked;
        final count = await ref.read(articleRepositoryProvider).like(params.id, liked: wanted);
        saved = (liked: wanted, likes: count);
      }
    } finally {
      _isSavingLike = false;
      if (ref.mounted) _setLike(liked: saved.liked, likes: saved.likes);
    }
  }

  void _setLike({required bool liked, required int likes}) {
    state = AsyncData(state.requireValue.copyWith(liked: liked, likes: likes));
  }
}
