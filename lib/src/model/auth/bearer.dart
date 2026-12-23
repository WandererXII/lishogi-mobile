import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:lichess_mobile/src/constants.dart';

final hmacSha1 = Hmac(sha1, utf8.encode(kLichessWSSecret));

/// Signs a bearer token with [kLichessWSSecret], if there is one.
String signBearerToken(String token) {
  if (kLichessWSSecret.isEmpty) return token;
  final digest = hmacSha1.convert(utf8.encode(token));
  return '$token:$digest';
}
