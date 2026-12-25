import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The answer to a request about the captcha, null for the others. Its mate is `2c2a`.
http.Response? captchaAnswer(http.Request request) => switch (request.url.path) {
  '/captcha' => http.Response(
    '{"gameId": "abcd1234", "sfen": "4k/4p/3R1/GG3/KG1R1 b - 1", "hint": "2c"}',
    200,
  ),
  '/captcha/abcd1234' => http.Response(
    request.url.queryParameters['solution'] == '2c2a' ? '1' : '0',
    200,
  ),
  _ => null,
};

/// Answers the requests of one topic, `/forum/general/castles`, in the shape asked for in
/// `docs/port/SERVER_ENDPOINTS.md`.
class FakeForumServer({
  int nbPosts = 35,
  final Map<String, Object?> topic = const {},
  final Map<String, Object?> categ = const {},
  final bool canWrite = true,
  final bool canReact = true,

  /// More fields of some posts, by number.
  final Map<int, Map<String, Object?>> posts = const {},
}) {
  /// The numbers of the posts there are. Those that are missing were deleted.
  final List<int> numbers = [for (var i = 1; i <= nbPosts; i++) i];
  final Map<int, String> texts = {};
  final requests = <String>[];

  /// The next answer to a request that is not a GET, instead of the usual one.
  http.Response? refusal;

  /// The captcha sent with the last reply.
  (String?, String?)? postedCaptcha;

  /// Whether the pages cannot be loaded.
  bool isDown = false;

  late final client = MockClient(_answer);

  Map<String, Object?> _post(int number) => {
    'id': 'post$number',
    'number': number,
    'user': number.isOdd ? {'id': 'sora', 'name': 'Sora'} : {'id': 'hayato', 'name': 'Hayato'},
    'text': texts[number] ?? 'Text of post $number',
    'createdAt': DateTime(2026, 12).millisecondsSinceEpoch,
    ...?posts[number],
  };

  int _pageOf(int number) => numbers.indexOf(number) ~/ 10 + 1;

  Future<http.Response> _answer(http.Request request) async {
    final path = request.url.path;
    requests.add(
      '${request.method} ${request.url.path}${request.url.hasQuery ? '?' : ''}${request.url.query}',
    );
    if (captchaAnswer(request) case final answer?) return answer;
    if (request.method == 'POST') {
      if (refusal case final response?) {
        refusal = null;
        return response;
      }
      if (path == '/forum/general/castles/new') {
        postedCaptcha = (request.bodyFields['gameId'], request.bodyFields['move']);
        final number = numbers.last + 1;
        numbers.add(number);
        texts[number] = request.bodyFields['text']!;
        return _json({'post': _post(number), 'page': _pageOf(number)});
      }
      if (RegExp(r'^/forum/post/post(\d+)$').firstMatch(path) case final match?) {
        final number = int.parse(match[1]!);
        texts[number] = request.bodyFields['changes']!;
        return _json({
          'post': {..._post(number), 'updatedAt': DateTime(2026, 12, 2).millisecondsSinceEpoch},
        });
      }
      if (path.contains('/react/')) {
        return _json({
          'reactions': {
            'heart': ['sora', if (path.endsWith('true')) 'testuser'],
          },
        });
      }
    }
    if (path == '/forum/general/castles' && !isDown) {
      final page = int.parse(request.url.queryParameters['page']!);
      final nbPages = (numbers.length / 10).ceil();
      return _json({
        'categ': {'slug': 'general', 'name': 'General', 'desc': '', ...categ},
        'topic': {
          'id': 'topic1',
          'slug': 'castles',
          'name': 'Which castle?',
          'nbReplies': numbers.length - 1,
          'opId': 'sora',
          ...topic,
        },
        'posts': {
          'currentPage': page,
          'maxPerPage': 10,
          'currentPageResults': [
            for (final number in numbers.skip((page - 1) * 10).take(10)) _post(number),
          ],
          'nbResults': numbers.length,
          'previousPage': page > 1 ? page - 1 : null,
          'nextPage': page < nbPages ? page + 1 : null,
          'nbPages': nbPages,
        },
        'canWrite': canWrite,
        'canReact': canReact,
      });
    }
    return http.Response('', isDown ? 500 : 404);
  }

  static http.Response _json(Object json) => http.Response.bytes(
    utf8.encode(jsonEncode(json)),
    200,
    headers: {'content-type': 'application/json'},
  );
}
