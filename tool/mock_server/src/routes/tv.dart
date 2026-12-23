import '../http.dart';
import '../world.dart';

/// The watch tab: games on TV and streamers.
void addTvRoutes(Router router, World world) {
  Json channels() => {
    for (final MapEntry(key: channel, value: gameId) in world.tv.entries)
      if (world.rounds[gameId]?.game case final game?)
        channel: {
          'user': game.sente.user?.light,
          'rating': game.sente.rating,
          'gameId': game.id,
          'color': 'sente',
        },
  };

  final streamers = [
    {
      ...world.users['minori']!.light,
      'stream': {'service': 'twitch', 'status': 'Shogi for everyone'},
      'streamer': {
        'name': 'Minori plays shogi',
        'headline': 'Made up for the tests',
        'description': 'Nobody streams here.',
        'twitch': 'http://localhost/twitch',
      },
    },
  ];

  router
    ..get('/api/tv/channels', (request) => Reply.json(channels()))
    ..get('/streamer/live', (request) => Reply.json(streamers))
    ..get('/api/mobile/watch', (request) {
      return Reply.json({'tv': channels(), 'streamers': streamers});
    });
}
