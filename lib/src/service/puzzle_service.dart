import 'dart:math' show max;

import 'package:async/async.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_solve_limit.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';
import 'package:result_extensions/result_extensions.dart';

part 'puzzle_service.freezed.dart';

/// Maximum number of solutions sent in a single solve batch request.
///
/// The server ignores those after the first 30 (`maxOfflineBatch` in its `Puzzle` controller), so a
/// larger backlog of offline solves is sent over several syncs.
const kMaxSolvedPerBatch = 30;

/// A provider for [PuzzleServiceFactory].
final puzzleServiceFactoryProvider = Provider<PuzzleServiceFactory>((Ref ref) {
  return PuzzleServiceFactory(ref);
}, name: 'PuzzleServiceFactoryProvider');

class PuzzleServiceFactory(final Ref _ref) {
  Future<PuzzleService> call({required int queueLength}) async {
    return PuzzleService(
      _ref,
      batchStorage: await _ref.read(puzzleBatchStorageProvider.future),
      puzzleStorage: await _ref.read(puzzleStorageProvider.future),
      queueLength: queueLength,
    );
  }
}

@freezed
sealed class PuzzleContext with _$PuzzleContext {
  const factory({
    required Puzzle puzzle,
    required PuzzleThemeKey angle,
    required UserId? userId,

    /// Current rating of the user if available.
    PuzzleUserRating? userRating,

    /// List of solved puzzle results if available.
    IList<PuzzleRound>? rounds,

    /// If true, the result won't be recorded on the server for this puzzle.
    bool? casual,

    /// Remaining puzzle IDs to replay after the current one.
    IList<PuzzleId>? replayRemaining,
  }) = _PuzzleContext;
}

class PuzzleService(
  final Ref _ref, {
  required final PuzzleBatchStorage batchStorage,
  required final PuzzleStorage puzzleStorage,
  required final int queueLength,
}) {
  final Logger _log = Logger('PuzzleService');

  /// Loads the next puzzle from database and the rating of the user if available.
  ///
  /// Will sync with server if necessary. When there is no puzzle for a theme, for example without a
  /// network, those of the mix of all themes that have the theme are played.
  /// This future should never fail on network errors.
  Future<PuzzleContext?> nextPuzzle({
    required UserId? userId,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
  }) async {
    final next = await _nextOfQueue(userId, angle);
    if (next != null || angle == PuzzleThemeKey.mix) return next;

    final mix = await batchStorage.fetch(userId: userId);
    final puzzle = mix?.unsolved.where((p) => p.puzzle.themes.contains(angle.name)).firstOrNull;
    return puzzle != null ? PuzzleContext(puzzle: puzzle, angle: angle, userId: userId) : null;
  }

  Future<PuzzleContext?> _nextOfQueue(UserId? userId, PuzzleThemeKey angle) {
    return Result.release(
      _syncAndLoadData(userId, angle).map(
        (data) => data.$1 != null && data.$1!.unsolved.isNotEmpty
            ? PuzzleContext(
                puzzle: data.$1!.unsolved[0],
                angle: angle,
                userId: userId,
                userRating: data.$2,
                rounds: data.$3,
              )
            : null,
      ),
    );
  }

  /// Update puzzle queue with the solved puzzle, sync with server and returns
  /// the next puzzle with the rating of the user if available.
  ///
  /// This future should never fail on network errors.
  Future<PuzzleContext?> solve({
    required UserId? userId,
    required PuzzleSolution solution,
    required Puzzle puzzle,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
  }) async {
    puzzleStorage.save(puzzle: puzzle);
    const emptyBatch = PuzzleBatch(solved: IListConst([]), unsolved: IListConst([]));
    bool isIn(PuzzleBatch? batch) => batch?.unsolved.any((e) => e.puzzle.id == solution.id) == true;
    final ofAngle = await batchStorage.fetch(userId: userId, angle: angle);
    final mix = angle != PuzzleThemeKey.mix && !isIn(ofAngle)
        ? await batchStorage.fetch(userId: userId)
        : null;
    // The puzzle of a theme may come from the mix of all themes, see [nextPuzzle].
    final isFromMix = isIn(mix);
    final data = (isFromMix ? mix : ofAngle) ?? emptyBatch;
    await batchStorage.save(
      userId: userId,
      angle: isFromMix ? PuzzleThemeKey.mix : angle,
      data: PuzzleBatch(
        solved: IList([...data.solved, solution]),
        unsolved: data.unsolved.removeWhere((e) => e.puzzle.id == solution.id),
      ),
    );
    return await nextPuzzle(userId: userId, angle: angle);
  }

  /// Replaces the puzzles to solve with new ones, and returns the next puzzle.
  ///
  /// The results that are not sent yet are kept, and so are the puzzles if there are no new ones, for
  /// example without a network.
  Future<PuzzleContext?> resetBatch({
    required UserId? userId,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
  }) async {
    final old = await batchStorage.fetch(userId: userId, angle: angle);
    if (old == null || old.unsolved.isEmpty) return await nextPuzzle(userId: userId, angle: angle);

    await batchStorage.save(
      userId: userId,
      angle: angle,
      data: old.copyWith(unsolved: IList(const [])),
    );
    final next = await _nextOfQueue(userId, angle);
    if (next != null) return next;

    final current = await batchStorage.fetch(userId: userId, angle: angle) ?? old;
    await batchStorage.save(
      userId: userId,
      angle: angle,
      data: current.copyWith(unsolved: old.unsolved),
    );
    return PuzzleContext(puzzle: old.unsolved.first, angle: angle, userId: userId);
  }

  /// Synchronize offline puzzle queue with server and gets latest data.
  ///
  /// This task will fetch missing puzzles so the queue length is always equal to
  /// `queueLength`.
  /// It will call [PuzzleRepository.solveBatch] if necessary.
  ///
  /// This method should never fail, as if the network is down it will fallback
  /// to the local database.
  FutureResult<(PuzzleBatch?, PuzzleUserRating?, IList<PuzzleRound>?)> _syncAndLoadData(
    UserId? userId,
    PuzzleThemeKey angle,
  ) async {
    final data = await batchStorage.fetch(userId: userId, angle: angle);

    final unsolved = data?.unsolved ?? IList(const []);
    final solved = data?.solved ?? IList(const []);

    // Send at most [kMaxSolvedPerBatch] solves per sync; the rest stay in storage and go out with
    // the next syncs, one per puzzle played.
    final solvedChunk = solved.take(kMaxSolvedPerBatch).toIList();
    final unsentSolved = solved.skip(kMaxSolvedPerBatch).toIList();

    final deficit = max(0, queueLength - unsolved.length);

    // anonymous users can't solve puzzles, so their sync only ever downloads
    final isSolving = solved.isNotEmpty && userId != null;

    // Back off while the server is rate-limiting solves: keep serving from the
    // local unsolved queue instead of firing another solveBatch that will 429
    // again. This also stops the queue from refilling (solveBatch is the only
    // refill path once there are pending solves), so the solved backlog can't
    // grow past the current unsolved queue.
    if (isSolving && _ref.read(puzzleSolveLimiterProvider.notifier).isLimited) {
      return Result.value((data, null, null));
    }

    if (deficit > 0 || solved.isNotEmpty) {
      _log.fine('Will sync puzzles with the server (deficit: $deficit, solved: ${solved.length})');

      final difficulty = _ref.read(puzzlePreferencesProvider).difficulty;

      final batchResponse = _ref.withClient(
        (client) => Result.capture(
          isSolving
              ? PuzzleRepository(
                  client,
                ).solveBatch(nb: deficit, solved: solvedChunk, angle: angle, difficulty: difficulty)
              : PuzzleRepository(client)
                    .selectBatch(nb: deficit, angle: angle, difficulty: difficulty),
        ),
      );

      return await batchResponse
          .fold(
            (value) => Result.value((
              PuzzleBatch(
                solved: isSolving ? unsentSolved : IList(const []),
                // The server does not know which puzzles are already in the queue.
                unsolved: IList([
                  ...unsolved,
                  ...value.puzzles.where(
                    (p) => !unsolved.any((other) => other.puzzle.id == p.puzzle.id),
                  ),
                ]),
              ),
              value.userRating,
              value.rounds,
              true, // should save the batch
            )),

            // we don't need to save the batch if the request failed
            (error, _) {
              // Arm the back-off when the server rejects a solve flush with 429,
              // so later solves stop hammering it and the UI can warn the user.
              if (isSolving && error is ServerException && error.statusCode == 429) {
                _ref.read(puzzleSolveLimiterProvider.notifier).markLimited(solved.length);
              }
              return Result.value((data, null, null, false));
            },
          )
          .flatMap((tuple) async {
            final (newBatch, userRating, rounds, shouldSave) = tuple;
            if (newBatch != null && shouldSave) {
              await batchStorage.save(userId: userId, angle: angle, data: newBatch);
            }
            return Result.value((newBatch, userRating, rounds));
          });
    }

    return Result.value((data, null, null));
  }
}
