import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'users.dart';

typedef Json = Map<String, Object?>;

/// A request, with its body read and its user found.
class MockRequest(
  final HttpRequest raw, {
  required final String body,

  /// The user of the bearer token.
  required final User? user,
  required final String? token,
}) {
  /// The values of the `:names` in the pattern of the route.
  late final Map<String, String> params;

  String get method => raw.method;
  Uri get uri => raw.uri;
  Map<String, String> get query => uri.queryParameters;
  String param(String name) => params[name]!;
  int? queryInt(String name) => int.tryParse(query[name] ?? '');

  late final Map<String, String> form = Uri.splitQueryString(body);
  int? formInt(String name) => int.tryParse(form[name] ?? '');

  bool accepts(String mimeType) =>
      raw.headers.value(HttpHeaders.acceptHeader)?.startsWith(mimeType) ?? false;
  bool get acceptsJson => accepts('application/json');
  bool get isXhr => raw.headers.value('x-requested-with') == 'XMLHttpRequest';

  /// The user, or a 401.
  User get me => user ?? (throw const Reply.error(401, 'Missing or invalid token'));
}

/// The answer to a request. Can be thrown to leave a handler early.
class const Reply(
  final int status, {
  final String contentType = 'application/json',
  final String body = '',

  /// Sent in place of [body], for what is not text.
  final List<int>? bytes,
  final Map<String, String> headers = const {},
}) implements Exception {
  new json(Object? json, {int status = 200, Map<String, String> headers = const {}})
    : this(status, body: jsonEncode(json), headers: headers);

  new ndjson(Iterable<Object?> lines)
    : this(
        200,
        contentType: 'application/x-ndjson',
        body: lines.map((line) => '${jsonEncode(line)}\n').join(),
      );

  new html(String html) : this(200, contentType: 'text/html; charset=utf-8', body: html);

  const new text(String text) : this(200, contentType: 'text/plain; charset=utf-8', body: text);

  const new bytes(List<int> bytes, {required String contentType})
    : this(200, contentType: contentType, bytes: bytes);

  const new error(int status, String message) : this(status, body: '{"error":"$message"}');

  const new empty() : this(204);

  static const ok = Reply(200, body: '{"ok":true}');
  static const notFound = Reply.error(404, 'Not found');
}

typedef Handler = FutureOr<Reply> Function(MockRequest request);

/// Finds the handler of a request: the first route added that matches wins.
class Router() {
  final _routes = <(String method, List<String> pattern, Handler handler)>[];

  void get(String pattern, Handler handler) => _add('GET', pattern, handler);
  void post(String pattern, Handler handler) => _add('POST', pattern, handler);
  void delete(String pattern, Handler handler) => _add('DELETE', pattern, handler);

  /// For the routes of the mock itself, simpler to call from a shell or a browser.
  void any(String pattern, Handler handler) {
    get(pattern, handler);
    post(pattern, handler);
  }

  void _add(String method, String pattern, Handler handler) =>
      _routes.add((method, Uri.parse(pattern).pathSegments, handler));

  (Handler, Map<String, String>)? find(String method, Uri uri) {
    final segments = uri.pathSegments;
    for (final (routeMethod, pattern, handler) in _routes) {
      if (routeMethod == method) {
        if (match(pattern, segments) case final params?) return (handler, params);
      }
    }
    return null;
  }

  /// The values of the `:names` of [pattern], null if [segments] do not match it.
  static Map<String, String>? match(List<String> pattern, List<String> segments) {
    if (pattern.length != segments.length) return null;
    final params = <String, String>{};
    for (final (i, part) in pattern.indexed) {
      if (part.startsWith(':')) {
        params[part.substring(1)] = segments[i];
      } else if (part != segments[i]) {
        return null;
      }
    }
    return params;
  }
}

/// Without the entries whose value is null or false, as the server leaves them out.
Json compact(Json json) => {
  for (final MapEntry(:key, :value) in json.entries)
    if (value != null && value != false) key: value,
};
