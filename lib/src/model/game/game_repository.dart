import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_filter.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/game_storage.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A provider for the [GameRepository].
final gameRepositoryProvider = Provider<GameRepository>((ref) {
  final client = ref.watch(lichessClientProvider);
  final aggregator = ref.watch(aggregatorProvider);
  final gameStorage = ref.watch(gameStorageProvider.future);
  return GameRepository(client, aggregator, gameStorage);
}, name: 'GameRepositoryProvider');

class const GameRepository(
  final LichessClient client,
  final Aggregator aggregator,
  final Future<GameStorage> storage,
) {
  /// Fetches the data of a round for the player with that id.
  Future<RoundData> getRound(GameFullId id) {
    return client.readJson(
      Uri(path: '/$id'),
      headers: {'Accept': 'application/json'},
      mapper: RoundData.fromJson,
    );
  }

  /// Fetches the data of a round as a spectator, seen from [side].
  Future<RoundData> watchRound(GameId id, Side side) {
    return client.readJson(
      Uri(path: '/$id/${side.name}'),
      headers: {'Accept': 'application/json'},
      mapper: RoundData.fromJson,
    );
  }

  /// Finds the id that lets the current user play the game [id].
  ///
  /// The server only gives the id of the game in some cases, like a rematch: it knows the player
  /// from the session.
  Future<GameFullId> getFullId(GameId id) {
    return client.readJson(
      Uri(path: '/$id'),
      headers: {'Accept': 'application/json'},
      mapper: (json) => gameFullIdFromRound(pick(json).required()),
    );
  }

  /// Fetches a game from the server API, or from local storage if there is no connectivity.
  Future<ExportedGame> getGame(GameId id, {bool withBookmarked = false}) async {
    try {
      return await client.readJson(
        Uri(
          path: '/game/export/$id',
          queryParameters: {'clocks': '1', if (withBookmarked) 'withBookmarked': '1'},
        ),
        headers: {'Accept': 'application/json'},
        mapper: (json) => ExportedGame.fromServerJson(json, withBookmarked: withBookmarked),
      );
    } on ServerException {
      rethrow;
      // Catches other exceptions like no connectivity
    } on Exception {
      final storedGame = await (await storage).fetch(gameId: id);
      if (storedGame != null) {
        return storedGame;
      }
      throw Exception('Game $id cannot be found in local storage.');
    }
  }

  Future<void> requestServerAnalysis(GameId id) async {
    await client.postRead(Uri(path: '/$id/request-analysis'));
  }

  Future<IList<LightExportedGameWithPov>> getUserGames(
    UserId userId, {
    int max = 20,
    DateTime? until,
    GameFilterState filter = const GameFilterState(),
    bool withBookmarked = false,
    bool withMoves = false,
  }) {
    assert(!filter.perfs.contains(Perf.puzzle));
    assert(!filter.perfs.contains(Perf.storm));
    return aggregator
        .readNdJsonList(
          Uri(
            path: '/api/games/user/$userId',
            queryParameters: {
              'max': max.toString(),
              if (until != null) 'until': until.millisecondsSinceEpoch.toString(),
              'moves': withMoves ? 'true' : 'false',
              'lastSfen': 'true',
              if (filter.perfs.isNotEmpty)
                'perfType': filter.perfs.map((perf) => perf.name).join(','),
              if (filter.side != null) 'color': filter.side!.name,
              if (filter.opponent != null) 'vs': filter.opponent!.id.value,
              if (withBookmarked) 'withBookmarked': 'true',
            },
          ),
          headers: {'Accept': 'application/x-ndjson'},
          mapper: (json) => LightExportedGame.fromServerJson(json, withBookmarked: withBookmarked),
        )
        .then(
          (value) => value
              .map(
                (e) => (
                  game: e,
                  // we know here user is not null for at least one of the players
                  pov: e.sente.user?.id == userId ? Side.sente : Side.gote,
                ),
              )
              .toIList(),
        );
  }

  Future<IList<LightExportedGameWithPov>> getBookmarkedGames(
    AuthUser authUser, {
    int max = 20,
    DateTime? until,
  }) {
    return client
        .readNdJsonList(
          Uri(
            path: '/api/games/export/bookmarks',
            queryParameters: {
              'max': max.toString(),
              if (until != null) 'until': until.millisecondsSinceEpoch.toString(),
              'moves': 'false',
              'lastSfen': 'true',
            },
          ),
          headers: {'Accept': 'application/x-ndjson'},
          mapper: (json) => LightExportedGame.fromServerJson(json, isBookmarked: true),
        )
        .then(
          (value) => value
              .map(
                (e) => (
                  game: e,
                  // we know here user is not null for at least one of the players
                  pov: e.sente.user?.id == authUser.user.id ? Side.sente : Side.gote,
                ),
              )
              .toIList(),
        );
  }

  /// Returns the games of the current user, given a list of ids.
  Future<IList<PlayableGame>> getMyGamesByIds(ISet<GameId> ids) {
    if (ids.isEmpty) {
      return Future.value(IList<PlayableGame>());
    }
    return client.readJsonList(
      Uri(path: '/api/mobile/my-games', queryParameters: {'ids': ids.join(',')}),
      mapper: PlayableGame.fromServerJson,
    );
  }

  Future<IList<LightExportedGame>> getGamesByIds(ISet<GameId> ids) {
    return client.postReadNdJsonList(
      Uri(path: '/games/export/_ids', queryParameters: {'moves': 'false', 'lastSfen': 'true'}),
      headers: {'Accept': 'application/x-ndjson'},
      body: ids.join(','),
      mapper: LightExportedGame.fromServerJson,
    );
  }

  Future<void> saveForecast({
    required GameFullId gameId,
    required String forecast,
    MoveOrDrop? moveToPlay,
  }) async {
    final path = '/${gameId.gameId}/forecasts';
    final uri = Uri(path: moveToPlay != null ? '$path/${moveToPlay.usi}' : path);
    await client.postRead(uri, body: forecast, headers: {'Content-type': 'application/json'});
  }

  Future<PlayableGame> getActiveCorrespondenceGame(GameFullId id) {
    return client.readJson(
      Uri(path: '/$id'),
      headers: {'Accept': 'application/json'},
      mapper: PlayableGame.fromServerJson,
    );
  }
}

/// The full id of the player whose round is in [round], as the server gives it to that player.
GameFullId gameFullIdFromRound(RequiredPick round) => GameFullId(
  '${round('game', 'id').asStringOrThrow()}${round('player', 'id').asStringOrThrow()}',
);
