import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'article_data.dart';
import 'http.dart';
import 'users.dart';

/// The text of an article in one language.
class const ArticleContent({
  required final String title,
  required final String intro,
  required final String body,
  final String? translator,
}) {
  String get slug {
    final slug = title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
    return slug.replaceAll(RegExp(r'^-|-$'), '');
  }
}

/// A published article.
class Article({
  required final String id,
  required final User author,
  required final Map<String, ArticleContent> translations,
  required final List<String> categories,
  required final DateTime publishedAt,
  required final bool hasCover,
  required var int _otherLikes,
}) {
  /// The ids of the users who like it, among those of the mock.
  final likers = <String>{};

  int get likes => _otherLikes + likers.length;

  /// The language to show to a reader of [desired].
  String resolveLang(String desired) => translations.containsKey(desired)
      ? desired
      : translations.containsKey('en')
      ? 'en'
      : translations.keys.first;

  Json _common(String lang, String origin) => {
    'id': id,
    'title': translations[lang]!.title,
    'slug': translations[lang]!.slug,
    'image': hasCover ? '$origin/image/article/$id.png' : null,
    'publishedAt': publishedAt.millisecondsSinceEpoch,
    'author': author.light,
    'langs': [...translations.keys],
    'categories': categories,
  };

  Json previewJson(String readerLang, String origin) => _common(resolveLang(readerLang), origin);

  Json json(String lang, String origin, User? reader) {
    final content = translations[lang]!;
    return {
      ..._common(lang, origin),
      'lang': lang,
      'translator': ?content.translator,
      'intro': content.intro,
      'body': content.body.replaceAll('{origin}', origin),
      'likes': likes,
      'liked': reader != null && likers.contains(reader.id),
      'state': 'published',
      'createdAt': publishedAt.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
      'updatedAt': publishedAt.millisecondsSinceEpoch,
    };
  }
}

/// All the articles, newest first.
class Articles(Map<String, User> users) {
  this {
    final now = DateTime.now();
    for (final (i, seed) in articleSeeds.indexed) {
      all.add(
        Article(
          id: 'mockArt${i + 1}',
          author: users[seed.author]!,
          translations: seed.translations,
          categories: seed.categories,
          publishedAt: now.subtract(Duration(days: 1 + i * 9, hours: i)),
          hasCover: seed.hasCover,
          otherLikes: (i * 37 + 11) % 64,
        ),
      );
    }
    all[2].likers.add('kaede');
  }

  final all = <Article>[];

  Article? byId(String id) => all.where((article) => article.id == id).firstOrNull;

  List<Article> list({String lang = 'all', String? category, bool best = false}) {
    final found = [
      for (final article in all)
        if ((lang == 'all' || article.translations.containsKey(lang)) &&
            (category == null || article.categories.contains(category)))
          article,
    ];
    if (best) found.sort((a, b) => b.likes.compareTo(a.likes));
    return found;
  }

  final _images = <String, Uint8List>{};

  /// A made-up picture, different for each [name].
  Uint8List image(String name) => _images[name] ??= _draw(name);
}

/// Draws shogi pieces on a coloured background.
Uint8List _draw(String name) {
  const width = 640;
  const height = 360;
  final random = Random(name.codeUnits.fold<int>(7, (hash, unit) => (hash * 31 + unit) & 0xffffff));
  int channel() => 40 + random.nextInt(130);
  final from = [channel(), channel(), channel()];
  final to = [channel(), channel(), channel()];
  final pieces = [
    for (var i = 0; i < 5; i++)
      (x: 80 + i * 120, y: 90 + random.nextInt(180), size: 40 + random.nextInt(50)),
  ];

  final rows = BytesBuilder(copy: false);
  for (var y = 0; y < height; y++) {
    // Each row begins with its filter: none.
    final row = Uint8List(1 + width * 3);
    for (var x = 0; x < width; x++) {
      // A piece is narrower at the top, with a point.
      final isPiece = pieces.any((piece) {
        final down = (y - piece.y) / piece.size + 0.5;
        if (down < 0 || down > 1) return false;
        final halfWidth = down < 0.2 ? down * 1.6 : 0.32 + (down - 0.2) * 0.15;
        return (x - piece.x).abs() < halfWidth * piece.size;
      });
      final t = (x + y) / (width + height);
      for (var c = 0; c < 3; c++) {
        row[1 + x * 3 + c] = isPiece
            ? const [235, 200, 140][c]
            : (from[c] + (to[c] - from[c]) * t).round();
      }
    }
    rows.add(row);
  }

  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    // 8 bits for each of red, green and blue.
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  final png = BytesBuilder()
    ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
    ..add(_chunk('IHDR', header.buffer.asUint8List()))
    ..add(_chunk('IDAT', zlib.encode(rows.takeBytes())))
    ..add(_chunk('IEND', const []));
  return png.takeBytes();
}

/// A chunk of a PNG file: its length, its type, its data and their CRC-32.
List<int> _chunk(String type, List<int> data) {
  final content = [...type.codeUnits, ...data];
  var crc = 0xffffffff;
  for (final byte in content) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xedb88320 : crc >> 1;
    }
  }
  List<int> uint32(int value) => (ByteData(4)..setUint32(0, value)).buffer.asUint8List();
  return [...uint32(data.length), ...content, ...uint32(crc ^ 0xffffffff)];
}
