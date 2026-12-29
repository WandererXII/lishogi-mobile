import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_offer.dart';
import 'package:lichess_mobile/src/network/http.dart';

class LobbyRepository(final LichessClient client) {
  /// Creates a seek: a hook in the real time lobby, removed when the socket of [sri] leaves it, or a
  /// correspondence seek.
  Future<void> createSeek(GameSeek seek, {required String sri}) async {
    final uri = Uri(path: '/setup/hook/$sri');
    await client.postRead(uri, body: seek.requestBody);
  }

  /// Fetches the current correspondence seeks.
  ///
  /// The server sends this response with a `Cache-Control` max-age, so the platform HTTP cache
  /// serves a stale list right after a seek is created or removed. With [bypassCache], a unique
  /// query parameter bypasses it.
  Future<IList<LobbyOffer>> getCorrespondenceSeeks({bool bypassCache = false}) {
    return client.readJsonList(
      Uri(
        path: '/lobby/seeks',
        queryParameters: bypassCache
            ? {'_': DateTime.now().millisecondsSinceEpoch.toString()}
            : null,
      ),
      headers: {'Accept': 'application/json'},
      mapper: LobbyOffer.fromSeekJson,
    );
  }
}
