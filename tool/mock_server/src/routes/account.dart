import '../http.dart';
import '../world.dart';

/// Sign in, the account and its preferences, the relations with others.
void addAccountRoutes(Router router, World world) {
  router
    // The app registers here, with the parameters of `/oauth` (docs/port/server-tickets/02).
    ..get(
      '/signup',
      (request) => Reply.html('''
<!DOCTYPE html>
<meta name="viewport" content="width=device-width">
<title>Mock server</title>
<body style="font: 20px sans-serif; text-align: center">
<h1>Register</h1>
<p><a style="display: inline-block; padding: 1em 2em; background: #1b78d0; color: white" href="/oauth?${Uri(queryParameters: request.query).query}">Create an account</a></p>
'''),
    )
    ..get('/oauth', (request) {
      final redirect = Uri.parse(request.query['redirect_uri'] ?? '');
      final back = redirect.replace(
        queryParameters: {
          'code': 'mock_code_${world.ids.next(8)}',
          'state': ?request.query['state'],
        },
      );
      if (world.authorizesAlone) return Reply(302, headers: {'Location': '$back'});
      return Reply.html('''
<!DOCTYPE html>
<meta name="viewport" content="width=device-width">
<title>Mock server</title>
<body style="font: 20px sans-serif; text-align: center">
<h1>Mock server</h1>
<p>Sign in as ${world.owner.name} (made up)</p>
<p><a style="display: inline-block; padding: 1em 2em; background: #1b78d0; color: white" href="$back">Authorize</a></p>
''');
    })
    ..post('/api/token', (request) {
      if (request.form['grant_type'] != 'authorization_code' ||
          !(request.form['code'] ?? '').startsWith('mock_code_') ||
          (request.form['code_verifier'] ?? '').isEmpty) {
        return const Reply(400, body: '{"error":"invalid_grant"}');
      }
      final token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
      return Reply.json({
        'token_type': 'Bearer',
        'access_token': token,
        'expires_in': const Duration(days: 365).inSeconds,
      });
    })
    ..delete('/api/token', (request) {
      request.me;
      world.revokedTokens.add(request.token!);
      return const Reply.empty();
    })
    ..get('/api/account', (request) {
      final me = request.me;
      return Reply.json({
        ...world.userJson(me, viewer: me),
        'nowPlaying': _playing(world, request)['nowPlaying'],
      });
    })
    ..get('/api/account/playing', (request) => Reply.json(_playing(world, request)))
    ..get('/api/account/preferences', (request) => Reply.json({'prefs': request.me.preferences}))
    ..post('/api/account/preferences/:key', (request) {
      final preferences = request.me.preferences;
      final key = request.param('key');
      final value = request.form[key];
      if (value == null || !preferences.containsKey(key)) {
        return const Reply.error(400, 'Invalid preference');
      }
      // The forms of the website have 0 and 1 for the booleans.
      preferences[key] = preferences[key] is bool
          ? value == '1' || value == 'true'
          : int.parse(value);
      return const Reply.empty();
    })
    ..post('/account/profile', (request) {
      final me = request.me;
      me.profile = compact({
        for (final MapEntry(:key, :value) in request.form.entries)
          key: value.isEmpty ? null : value,
      });
      return Reply.ok;
    })
    ..post('/mobile/register/:platform/:token', (request) => Reply.ok)
    ..post('/mobile/unregister', (request) => Reply.ok);

  for (final (action, change) in [
    (
      'follow',
      (Set<String> following, Set<String> blocking, String id) {
        blocking.remove(id);
        following.add(id);
      },
    ),
    ('unfollow', (Set<String> following, Set<String> _, String id) => following.remove(id)),
    (
      'block',
      (Set<String> following, Set<String> blocking, String id) {
        following.remove(id);
        blocking.add(id);
      },
    ),
    ('unblock', (Set<String> _, Set<String> blocking, String id) => blocking.remove(id)),
  ]) {
    router.post('/rel/$action/:userId', (request) {
      final user = world.users[request.param('userId').toLowerCase()];
      if (user == null) return Reply.notFound;
      change(request.me.following, request.me.blocking, user.id);
      return Reply.ok;
    });
  }
}

Json _playing(World world, MockRequest request) {
  final me = request.me;
  final games = world.currentGamesOf(me);
  return {
    'nowPlaying': [
      for (final game in games.take(request.queryInt('nb') ?? 9))
        game.playingJson(game.sideOf(me)!),
    ],
    'nbNowPlaying': games.length,
  };
}
