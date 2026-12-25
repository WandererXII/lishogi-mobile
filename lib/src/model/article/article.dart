import 'dart:ui' show Locale;

import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/json.dart';

part 'article.freezed.dart';

/// What an article is about. An article has up to three of them.
enum ArticleCategory() {
  official,
  analysis,
  culture,
  events,
  guides,
  lishogi,
  software,
  variants;

  String label(AppLocalizations l10n) => switch (this) {
    official => l10n.articleCategoryOfficial,
    analysis => l10n.articleCategoryAnalysis,
    culture => l10n.articleCategoryCulture,
    events => l10n.articleCategoryEvents,
    guides => l10n.articleCategoryGuides,
    lishogi => l10n.articleCategoryLishogi,
    software => l10n.articleCategorySoftware,
    variants => l10n.articleCategoryVariants,
  };
}

/// An article as it is in a list.
@freezed
sealed class const ArticlePreview._() with _$ArticlePreview {
  const factory({
    required String id,
    required String title,

    /// The address of the cover, null when there is none that can be loaded.
    String? image,
    DateTime? publishedAt,
    LightUser? author,
  }) = _ArticlePreview;

  factory fromPick(RequiredPick pick) => ArticlePreview(
    id: pick('id').asStringOrThrow(),
    title: pick('title').asStringOrThrow(),
    image: _imageUrl(pick('image')),
    publishedAt: pick('publishedAt').asDateTimeFromMillisecondsOrNull(),
    author: _author(pick('author')),
  );
}

/// An article in one of its languages.
@freezed
sealed class const Article._() with _$Article {
  const factory({
    required String id,
    required String title,

    /// The address of the cover, null when there is none that can be loaded.
    String? image,
    required String intro,

    /// The content, in markdown.
    required String body,

    /// The code of the language of this content, one of [langs].
    required String lang,

    /// The codes of all the languages the article can be read in.
    required IList<String> langs,
    LightUser? author,
    String? translator,
    required IList<ArticleCategory> categories,
    required int likes,
    required bool liked,
    required bool isPublished,

    /// When it was published, or last changed if it is not published.
    DateTime? date,
  }) = _Article;

  /// [requestedLang] is the language that was asked for, null if it was left to the server, and
  /// [appLang] is that of the app.
  factory fromServerJson(
    Map<String, dynamic> json, {
    required String? requestedLang,
    required String appLang,
  }) => Article.fromPick(pick(json).required(), requestedLang: requestedLang, appLang: appLang);

  factory fromPick(RequiredPick pick, {required String? requestedLang, required String appLang}) {
    final langs = pick('langs').asListOrEmpty((p) => p.asStringOrThrow()).toIList();
    return Article(
      id: pick('id').asStringOrThrow(),
      title: pick('title').asStringOrThrow(),
      image: _imageUrl(pick('image')),
      intro: pick('intro').asStringOrNull() ?? '',
      body: pick('body').asStringOrThrow(),
      lang: pick('lang').asStringOrNull() ?? requestedLang ?? resolveArticleLang(langs, appLang),
      langs: langs,
      author: _author(pick('author')),
      translator: pick('translator').asStringOrNull(),
      categories: pick('categories')
          .asListOrEmpty((p) => ArticleCategory.values.asNameMap()[p.asStringOrNull()])
          .nonNulls
          .toIList(),
      likes: pick('likes').asIntOrNull() ?? 0,
      liked: pick('liked').asBoolOrFalse(),
      isPublished: pick('state').asStringOrNull() == 'published',
      date:
          pick('publishedAt').asDateTimeFromMillisecondsOrNull() ??
          pick('updatedAt').asDateTimeFromMillisecondsOrNull(),
    );
  }

  /// Whether the user [userId] can like it: anyone signed in but its author.
  bool isLikeableBy(UserId? userId) => isPublished && userId != null && userId != author?.id;
}

/// The language that the server chooses among those of an article for a reader of [desired].
String resolveArticleLang(Iterable<String> available, String desired) =>
    available.contains(desired) || available.isEmpty
    ? desired
    : available.contains('en')
    ? 'en'
    : available.first;

/// The code that articles use for the language of [locale]: the language alone, or with the script
/// for Chinese.
String articleLangOf(Locale locale) => switch (locale) {
  Locale(languageCode: 'zh', countryCode: 'TW') => 'zh-Hant',
  Locale(languageCode: 'zh') => 'zh-Hans',
  Locale(:final languageCode) => languageCode,
};

/// The reverse of [articleLangOf].
Locale localeOfArticleLang(String lang) => switch (lang) {
  'zh-Hant' => const Locale('zh', 'TW'),
  'zh-Hans' => const Locale('zh'),
  _ => Locale(lang),
};

/// The server may send the key of the image in its storage, whose address the app cannot know.
String? _imageUrl(Pick pick) {
  final url = pick.asStringOrNull();
  if (url == null) return null;
  final uri = Uri.tryParse(url);
  return uri != null && uri.host.isNotEmpty && (uri.isScheme('https') || uri.isScheme('http'))
      ? url
      : null;
}

/// The server may send only the id of the user.
LightUser? _author(Pick pick) => switch (pick.value) {
  final String id when id.isNotEmpty => LightUser(id: UserId.fromUserName(id), name: id),
  _ => pick.asLightUserOrNull(),
};
