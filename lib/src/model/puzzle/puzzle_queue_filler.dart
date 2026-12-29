import 'dart:math' show max;

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_solve_limit.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:logging/logging.dart';

/// Delay between successive fill requests, to spread the burst rather than fire
/// it all at the server at once.
///
/// There can be several of them: each asks for the puzzles that are missing, but the server decides
/// how many it gives at once.
const _kFillRequestDelay = Duration(milliseconds: 200);

/// How a fill of the offline queue ended.
enum PuzzleFillResult() {
  /// The queue has as many puzzles as wanted.
  full,

  /// The server has no other puzzles for now.
  exhausted,

  /// Offline, or an error of the server or of the storage. What was downloaded before is kept.
  failed,

  /// Nothing was done, because of another fill or of results that are not sent yet.
  skipped,
}

/// Whether a one-time offline-queue background fill is currently running.
final puzzleQueueFillerProvider = NotifierProvider<PuzzleQueueFiller, bool>(
  PuzzleQueueFiller.new,
  name: 'PuzzleQueueFillerProvider',
);

class PuzzleQueueFiller() extends Notifier<bool> {
  final Logger _log = Logger('PuzzleQueueFiller');

  @override
  bool build() => false;

  /// Downloads puzzles to play offline, until there are [nbPuzzles] of them.
  ///
  /// The number is kept in the preferences: the queue is filled up to it as puzzles are played.
  Future<PuzzleFillResult> download(int nbPuzzles, {required UserId? userId}) async {
    if (state) return .skipped;
    try {
      await ref.read(puzzlePreferencesProvider.notifier).setNbOfflinePuzzles(nbPuzzles);
      // The queue is not filled as long as there are results to send.
      if (!await sendSolved(userId: userId)) return .failed;
      return await fill(userId: userId);
    } catch (e, st) {
      _log.warning('Could not download puzzles', e, st);
      return .failed;
    }
  }

  Future<bool>? _sending;

  /// Sends the results of the puzzles that were solved offline, whatever their theme, and says whether
  /// none is left.
  ///
  /// Otherwise those of a theme are only sent when another puzzle of that theme is played. Never throws.
  Future<bool> sendSolved({required UserId? userId}) =>
      _sending ??= _sendSolved(userId).whenComplete(() => _sending = null);

  Future<bool> _sendSolved(UserId? userId) async {
    // The results of an anonymous user are not recorded.
    if (userId == null) return true;
    final limiter = ref.read(puzzleSolveLimiterProvider.notifier);
    try {
      final storage = await ref.read(puzzleBatchStorageProvider.future);
      final angles = [PuzzleThemeKey.mix, ...await storage.fetchAllAngles(userId: userId)];
      for (final angle in angles) {
        while (true) {
          final solved = (await storage.fetch(userId: userId, angle: angle))?.solved;
          if (solved == null || solved.isEmpty) break;
          if (limiter.isLimited) return false;

          final sent = solved.take(kMaxSolvedPerBatch).toIList();
          try {
            await ref.withClient(
              (client) => PuzzleRepository(client).sendSolutions(sent, angle: angle),
            );
          } on ServerException catch (e) {
            if (e.statusCode == 429) limiter.markLimited(solved.length);
            rethrow;
          }
          // Read again: a puzzle can be solved during the request.
          final fresh = await storage.fetch(userId: userId, angle: angle);
          if (fresh == null) break;
          await storage.save(
            userId: userId,
            angle: angle,
            data: fresh.copyWith(solved: fresh.solved.removeWhere(sent.contains)),
          );
        }
      }
      return true;
    } catch (e, st) {
      _log.warning('Could not send the results of the puzzles solved offline', e, st);
      return false;
    }
  }

  /// Changes the difficulty of the puzzles, and replaces those that are saved, of all the angles.
  ///
  /// Does nothing while the queue is being filled.
  Future<void> changeDifficulty(PuzzleDifficulty difficulty, {required UserId? userId}) async {
    if (state) return;
    state = true;
    try {
      final preferences = ref.read(puzzlePreferencesProvider.notifier);
      await preferences.setDifficulty(difficulty);
      final serviceFactory = ref.read(puzzleServiceFactoryProvider);
      final nbOfflinePuzzles = ref.read(puzzlePreferencesProvider).nbOfflinePuzzles;
      final batchStorage = await ref.read(puzzleBatchStorageProvider.future);
      final angles = [PuzzleThemeKey.mix, ...await batchStorage.fetchAllAngles(userId: userId)];
      for (final angle in angles) {
        final service = await serviceFactory(
          queueLength: offlineQueueLengthForAngle(angle, nbOfflinePuzzles),
        );
        await service.resetBatch(userId: userId, angle: angle);
      }
    } catch (e, st) {
      _log.warning('Could not replace the saved puzzles', e, st);
    } finally {
      state = false;
    }

    // One request may not be enough to fill the queue. Not before the end of the resets: they save
    // batches made from what was there before their requests, without merging.
    await fill(userId: userId);
  }

  /// Fills the offline queue for [angle] up to the configured
  /// `nbOfflinePuzzles`, one server batch at a time.
  ///
  /// This is a one-time, select-only action triggered when the user downloads
  /// puzzles or changes the difficulty. It never submits solves, so it can't race
  /// with the solve/sync path over the stored `solved` list. Re-reads storage
  /// *after* each network request and merges by puzzle id, so a solve made
  /// while a request is in flight is never clobbered. Guarded by [state] so
  /// overlapping calls can't double-fetch. Never throws: network and storage
  /// failures stop the fill.
  Future<PuzzleFillResult> fill({
    required UserId? userId,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
  }) async {
    if (state) return .skipped;
    state = true;
    try {
      final configured = ref.read(puzzlePreferencesProvider).nbOfflinePuzzles;
      final queueLength = offlineQueueLengthForAngle(angle, configured);
      final difficulty = ref.read(puzzlePreferencesProvider).difficulty;
      final batchStorage = await ref.read(puzzleBatchStorageProvider.future);

      // Tracks the stored queue length across passes. Stop when a pass fails to
      // grow the queue (server exhausted or a silent no-op write), not when it
      // shrinks: a solve made mid-fill lowers the count and legitimately widens
      // the deficit, so that pass should still top up.
      int lastLength = -1;
      bool isFirstRequest = true;
      while (true) {
        final PuzzleBatch? current;
        try {
          current = await batchStorage.fetch(userId: userId, angle: angle);
        } catch (e, st) {
          // Corrupted prefs, decode error, or sqflite failure: stop the fill.
          _log.warning('Offline puzzle queue fill: storage read failed', e, st);
          return .failed;
        }
        final unsolved = current?.unsolved ?? IList(const []);

        // Don't grow the unsolved queue while there are solves we still owe the
        // server: fetching more only enlarges a backlog we can't flush yet.
        // The results of an anonymous user are never sent.
        if (userId != null && current != null && current.solved.isNotEmpty) return .skipped;

        final deficit = max(0, queueLength - unsolved.length);
        if (deficit <= 0) return .full;

        if (unsolved.length == lastLength) return .exhausted;
        lastLength = unsolved.length;

        // Throttle: space out successive requests (no delay before the first).
        if (!isFirstRequest) {
          await Future<void>.delayed(_kFillRequestDelay);
        }
        isFirstRequest = false;

        // The server does not know which puzzles are in the queue: as many as possible are asked
        // for, to find enough new ones among them.
        final PuzzleBatchResponse response;
        try {
          response = await ref.withClient(
            (client) =>
                PuzzleRepository(client)
                    .selectBatch(nb: kServerPuzzleBatchCap, angle: angle, difficulty: difficulty),
          );
        } catch (e, st) {
          // Offline or server error: stop the fill, keep what we have.
          _log.warning('Offline puzzle queue fill failed', e, st);
          return .failed;
        }

        // Server has no more puzzles: stop rather than spin forever below an
        // unreachable `queueLength`.
        if (response.puzzles.isEmpty) return .exhausted;

        // Re-read storage AFTER the network round-trip: a solve made while the
        // request was in flight moves a puzzle unsolved->solved on this same
        // row. Merging into the pre-request snapshot would restore it to
        // unsolved and drop its solution. Merge into the fresh read instead.
        try {
          final fresh = await batchStorage.fetch(userId: userId, angle: angle);
          final freshUnsolved = fresh?.unsolved ?? IList(const []);

          // Skip ids already stored (in the fresh read) so a re-read after a
          // mid-fill solve can't reintroduce a duplicate.
          final existingIds = freshUnsolved.map((p) => p.puzzle.id).toISet();
          final additions = response.puzzles
              .where((p) => !existingIds.contains(p.puzzle.id))
              .take(deficit);
          if (additions.isEmpty) return .exhausted;

          await batchStorage.save(
            userId: userId,
            angle: angle,
            data: PuzzleBatch(
              solved: fresh?.solved ?? IList(const []),
              unsolved: IList([...freshUnsolved, ...additions]),
            ),
          );
        } catch (e, st) {
          // sqflite I/O or serialization failure on the merge read/write:
          // stop the fill rather than surface an unhandled async error.
          _log.warning('Offline puzzle queue fill: storage write failed', e, st);
          return .failed;
        }
      }
    } finally {
      state = false;
    }
  }
}
