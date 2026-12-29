import 'dart:convert';
import 'dart:math' show min;

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:logging/logging.dart';

part 'puzzle_repository.freezed.dart';

final _logger = Logger('PuzzleRepository');

/// A provider for the [PuzzleRepository].
final puzzleRepositoryProvider = Provider<PuzzleRepository>((ref) {
  final client = ref.watch(lichessClientProvider);
  return PuzzleRepository(client);
}, name: 'PuzzleRepositoryProvider');

class PuzzleRepository(final LichessClient client) {
  /// Fetches puzzles of a theme, and the puzzle rating of the user.
  ///
  /// Asks for [kServerPuzzleBatchCap] puzzles at most, even if [nb] is more.
  Future<PuzzleBatchResponse> selectBatch({
    required int nb,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
    PuzzleDifficulty difficulty = PuzzleDifficulty.normal,
  }) {
    return client.readJson(
      Uri(
        path: '/training/mobile/${angle.name}',
        queryParameters: {
          'nb': min(nb, kServerPuzzleBatchCap).toString(),
          'difficulty': difficulty.name,
        },
      ),
      headers: {'Accept': 'application/json'},
      mapper: (json) => _decodeBatchResponse(json, nb: nb),
    );
  }

  /// Sends the results of puzzles, then fetches new ones.
  ///
  /// The response has no puzzle if only the results could be sent.
  Future<PuzzleBatchResponse> solveBatch({
    required int nb,
    required IList<PuzzleSolution> solved,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
    PuzzleDifficulty difficulty = PuzzleDifficulty.normal,
  }) async {
    final rounds = await sendSolutions(solved, angle: angle);
    try {
      final batch = await selectBatch(nb: nb, angle: angle, difficulty: difficulty);
      return batch.copyWith(rounds: rounds);
    } catch (e, st) {
      // The results must not be sent again.
      _logger.warning('Could not fetch puzzles after sending results', e, st);
      return PuzzleBatchResponse(puzzles: const IListConst([]), rounds: rounds);
    }
  }

  /// Sends the results of puzzles, of which the server takes the first 30. A result that it already has
  /// changes nothing.
  Future<IList<PuzzleRound>> sendSolutions(
    IList<PuzzleSolution> solved, {
    required PuzzleThemeKey angle,
  }) {
    return client.postReadJsonList(
      Uri(path: '/training/mobile-solve'),
      headers: {'Accept': 'application/json', 'Content-type': 'application/json'},
      body: jsonEncode({
        'solutions': [
          for (final solution in solved)
            {
              'id': solution.id.value,
              'theme': angle.name,
              'win': solution.win,
              'rated': solution.rated,
            },
        ],
      }),
      mapper: (json) => _puzzleRoundFromPick(pick(json).required()),
    );
  }

  Future<Puzzle> fetch(PuzzleId id) {
    return client.readJson(
      Uri(path: '/training/mobile/$id'),
      headers: {'Accept': 'application/json'},
      mapper: (json) => pick(json, 'puzzles', 0).letOrThrow(_puzzleFromMobilePick),
    );
  }

  /// Says whether the user liked a puzzle. The server only takes it once it has the result.
  Future<void> vote(PuzzleId id, {required bool isUp}) {
    return client.postRead(Uri(path: '/training/$id/vote'), body: {'vote': isUp.toString()});
  }

  Future<Puzzle> daily() {
    return client
        .readJson(Uri(path: '/api/puzzle/daily'), mapper: _puzzleFromJson)
        .then((puzzle) => puzzle.copyWith(isDailyPuzzle: true));
  }

  Future<PuzzleDashboard> puzzleDashboard(int days) {
    return client.readJson(
      Uri(path: '/api/puzzle/dashboard/$days'),
      mapper: _puzzleDashboardFromJson,
    );
  }

  Future<IList<PuzzleHistoryEntry>> puzzleActivity(int max, {DateTime? before}) {
    return client.readNdJsonList(
      Uri(
        path: '/api/puzzle/activity',
        queryParameters: {
          'max': max.toString(),
          if (before != null) 'before': before.millisecondsSinceEpoch.toString(),
        },
      ),
      mapper: _puzzleActivityFromJson,
    );
  }

  Future<IMap<PuzzleThemeKey, PuzzleThemeData>> puzzleThemes() {
    return client.readJson(
      Uri(path: '/training/themes'),
      headers: {'Accept': 'application/json'},
      mapper: _puzzleThemeFromJson,
    );
  }

  Future<IList<PuzzleId>> puzzleReplay(int days, String theme) {
    return client.readJson(
      Uri(path: '/api/puzzle/replay/$days/$theme'),
      mapper: _puzzleReplayFromJson,
    );
  }

  /// The server can send more puzzles than the [nb] asked for: the others are dropped.
  PuzzleBatchResponse _decodeBatchResponse(Map<String, dynamic> json, {required int nb}) =>
      PuzzleBatchResponse(
        puzzles: pick(json, 'puzzles').asListOrThrow(_puzzleFromMobilePick).take(nb).toIList(),
        userRating: pick(json, 'user').letOrNull(
          (user) => PuzzleUserRating(
            rating: user('rating').asIntOrThrow(),
            provisional: user('provisional').asBoolOrFalse(),
          ),
        ),
      );
}

@freezed
sealed class PuzzleBatchResponse with _$PuzzleBatchResponse {
  const factory({
    required IList<Puzzle> puzzles,
    PuzzleUserRating? userRating,
    IList<PuzzleRound>? rounds,
  }) = _PuzzleBatchResponse;
}

// --

IList<PuzzleId> _puzzleReplayFromJson(Map<String, dynamic> json) {
  return pick(
    json,
    'replay',
    'remaining',
  ).asListOrThrow((p) => PuzzleId(p.asStringOrThrow())).toIList();
}

PuzzleHistoryEntry _puzzleActivityFromJson(Map<String, dynamic> json) =>
    _historyPuzzleFromPick(pick(json).required());

Puzzle _puzzleFromJson(Map<String, dynamic> json) => _puzzleFromPick(pick(json).required());

PuzzleDashboard _puzzleDashboardFromJson(Map<String, dynamic> json) =>
    _puzzleDashboardFromPick(pick(json).required());

IMap<PuzzleThemeKey, PuzzleThemeData> _puzzleThemeFromJson(Map<String, dynamic> json) =>
    _puzzleThemeFromPick(pick(json).required());

/// Reads a puzzle with the details of its game, or of its source.
Puzzle _puzzleFromPick(RequiredPick pick) {
  final source = pick('game');
  final game = source('id').value != null ? source.letOrNull(_puzzleGameFromPick) : null;
  final puzzle = pick('puzzle').letOrThrow(_puzzleDatafromPick);
  return Puzzle(
    puzzle: puzzle.copyWith(
      gameId: game?.id,
      author: source('author').asStringOrNull(),
      description: source('description').asStringOrNull(),
    ),
    game: game,
  );
}

/// Reads a puzzle that comes without its game.
Puzzle _puzzleFromMobilePick(RequiredPick pick) => Puzzle(puzzle: _puzzleDatafromPick(pick));

PuzzleData _puzzleDatafromPick(RequiredPick pick) {
  return PuzzleData(
    id: pick('id').asPuzzleIdOrThrow(),
    rating: pick('rating').asIntOrThrow(),
    plays: pick('plays').asIntOrThrow(),
    initialSfen: pick('initialSfen').asStringOrThrow(),
    initialMove: pick('initialUsi').asUsiMoveOrNull(),
    solution: pick('solution').asListOrThrow((p0) => p0.asStringOrThrow()).lock,
    themes: pick('themes').asListOrThrow((p0) => p0.asStringOrThrow()).toSet().lock,
    gameId: pick('gameId').asGameIdOrNull(),
    author: pick('author').asStringOrNull(),
  );
}

PuzzleRound _puzzleRoundFromPick(RequiredPick pick) {
  return PuzzleRound(
    id: pick('id').asPuzzleIdOrThrow(),
    ratingDiff: pick('ratingDiff').asIntOrThrow(),
    win: pick('win').asBoolOrThrow(),
  );
}

PuzzleGame _puzzleGameFromPick(RequiredPick pick) {
  return PuzzleGame(
    id: pick('id').asGameIdOrThrow(),
    rated: pick('rated').asBoolOrThrow(),
    sente: pick('players').letOrThrow(
      (it) => it.asListOrThrow(_puzzlePlayerFromPick).firstWhere((p) => p.side == Side.sente),
    ),
    gote: pick('players').letOrThrow(
      (it) => it.asListOrThrow(_puzzlePlayerFromPick).firstWhere((p) => p.side == Side.gote),
    ),
    moves: pick('moves').asStringOrThrow(),
  );
}

PuzzleGamePlayer _puzzlePlayerFromPick(RequiredPick pick) {
  return PuzzleGamePlayer(
    name: pick('name').asStringOrNull(),
    side: pick('color').asSideOrThrow(),
    title: pick('title').asStringOrNull(),
    rating: pick('rating').asIntOrNull(),
    aiLevel: pick('ai').asIntOrNull(),
  );
}

PuzzleHistoryEntry _historyPuzzleFromPick(RequiredPick pick) {
  return PuzzleHistoryEntry(
    win: pick('win').asBoolOrThrow(),
    date: pick('date').asDateTimeFromMillisecondsOrThrow(),
    rating: pick('puzzleRating').asIntOrThrow(),
    id: pick('id').asPuzzleIdOrThrow(),
    sfen: pick('sfen').asStringOrThrow(),
    lastMove: pick('lastUsi').asUsiMoveOrNull(),
  );
}

PuzzleDashboard _puzzleDashboardFromPick(RequiredPick pick) => PuzzleDashboard(
  global: PuzzleDashboardData(
    nb: pick('global')('nb').asIntOrThrow(),
    firstWins: pick('global')('firstWins').asIntOrThrow(),
    replayWins: pick('global')('replayWins').asIntOrThrow(),
    performance: pick('global')('performance').asIntOrThrow(),
    theme: PuzzleThemeKey.mix,
  ),
  themes: pick('themes')
      .asMapOrThrow<String, Map<String, dynamic>>()
      .keys
      .map((key) => _puzzleDashboardDataFromPick(pick('themes')(key)('results').required(), key))
      .toIList(),
);

PuzzleDashboardData _puzzleDashboardDataFromPick(RequiredPick results, String themeKey) =>
    PuzzleDashboardData(
      nb: results('nb').asIntOrThrow(),
      firstWins: results('firstWins').asIntOrThrow(),
      replayWins: results('replayWins').asIntOrThrow(),
      performance: results('performance').asIntOrThrow(),
      theme: puzzleThemeNameMap.get(themeKey) ?? PuzzleThemeKey.mix,
    );

IMap<PuzzleThemeKey, PuzzleThemeData> _puzzleThemeFromPick(RequiredPick pick) {
  final themeMap = puzzleThemeNameMap;
  final Map<PuzzleThemeKey, PuzzleThemeData> result = {};
  pick('themes').asMapOrThrow<String, dynamic>().keys.forEach((name) {
    pick('themes', name)
        .asListOrThrow((listPick) {
          return PuzzleThemeData(
            count: listPick('count').asIntOrThrow(),
            desc: listPick('desc').asStringOrThrow(),
            key: themeMap[listPick('key').asStringOrThrow()] ?? PuzzleThemeKey.unsupported,
            name: listPick('name').asStringOrThrow(),
          );
        })
        .whereNot((e) => e.key == PuzzleThemeKey.unsupported)
        .forEach((e) {
          result[e.key] = e;
        });
  });

  return result.lock;
}
