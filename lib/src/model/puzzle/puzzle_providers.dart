import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/utils/riverpod.dart';

/// Reads the next unsolved puzzle of [angle] from the local queue, without ever syncing with the
/// server.
///
/// It only tells the puzzle tab whether there is something to play: filling the queue is
/// [nextPuzzleProvider]'s job, when the user opens a puzzle.
///
/// The one exception is the mix angle: when nothing has ever been downloaded, its empty queue falls
/// back to [nextPuzzleProvider], so that puzzles can be played offline later.
final nextPuzzlePreviewProvider = FutureProvider.autoDispose.family<Puzzle?, PuzzleThemeKey>((
  Ref ref,
  PuzzleThemeKey angle,
) async {
  final authUser = ref.watch(authControllerProvider);
  // Watched, so that saving a batch (which invalidates the storage provider) refreshes it.
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  ref.cacheFor(const Duration(minutes: 1));

  final batch = await storage.fetch(userId: authUser?.user.id, angle: angle);
  final next = batch?.unsolved.firstOrNull;
  if (next != null) return next;

  return isConfigurableOfflineQueueAngle(angle)
      ? (await ref.watch(nextPuzzleProvider(angle).future))?.puzzle
      : null;
}, name: 'NextPuzzlePreviewProvider');

/// Fetches the next puzzle for the given [PuzzleThemeKey], syncing the offline queue with the server
/// if it is short.
///
/// Because reading it downloads puzzles, it belongs to the screens that play them. Use
/// [nextPuzzlePreviewProvider] to only display a puzzle.
final nextPuzzleProvider = FutureProvider.autoDispose.family<PuzzleContext?, PuzzleThemeKey>((
  Ref ref,
  PuzzleThemeKey angle,
) async {
  final authUser = ref.watch(authControllerProvider);
  // Read, don't watch: rebuilding this provider runs a queue sync, which saves
  // a batch built from a snapshot taken before its own request, without
  // merging. Watching the offline queue length would make a change of that
  // setting start such a sync at the very moment [PuzzleQueueFiller] starts
  // filling the queue up to the new length, and the two writers would overwrite
  // each other. The value is picked up again on the next rebuild anyway.
  final nbOfflinePuzzles = ref.read(puzzlePreferencesProvider).nbOfflinePuzzles;
  final puzzleService = await ref.read(puzzleServiceFactoryProvider)(
    queueLength: offlineQueueLengthForAngle(angle, nbOfflinePuzzles),
  );
  ref.cacheFor(const Duration(minutes: 1));

  return await puzzleService.nextPuzzle(userId: authUser?.user.id, angle: angle);
}, name: 'NextPuzzleProvider');

/// Fetches the list of puzzles to replay for the given number of [days] and [theme].
final puzzleReplayProvider = FutureProvider.autoDispose
    .family<PuzzleContext?, ({int days, String theme})>((
      Ref ref,
      ({int days, String theme}) params,
    ) async {
      final authUser = ref.watch(authControllerProvider);
      if (authUser == null) return null;
      final repo = ref.read(puzzleRepositoryProvider);
      final remaining = await repo.puzzleReplay(params.days, params.theme);
      if (remaining.isEmpty) return null;
      final puzzle = await repo.fetch(remaining.first);
      return PuzzleContext(
        puzzle: puzzle,
        angle: PuzzleThemeKey.mix,
        userId: authUser.user.id,
        replayRemaining: remaining.removeAt(0),
      );
    }, name: 'PuzzleReplayProvider');

/// Fetches a puzzle from the local storage if available, otherwise fetches it from the server.
final puzzleProvider = FutureProvider.autoDispose.family<Puzzle, PuzzleId>((
  Ref ref,
  PuzzleId id,
) async {
  final puzzleStorage = await ref.watch(puzzleStorageProvider.future);
  final puzzle = await puzzleStorage.fetch(puzzleId: id);
  if (puzzle != null) return puzzle;
  return await ref.read(puzzleRepositoryProvider).fetch(id);
}, name: 'PuzzleProvider');

/// Fetches the daily puzzle.
final dailyPuzzleProvider = FutureProvider.autoDispose<Puzzle>((Ref ref) {
  return ref.withClientCacheFor(
    (client) => PuzzleRepository(client).daily(),
    const Duration(hours: 6),
  );
}, name: 'DailyPuzzleProvider');

/// Fetches saved puzzle theme batches for the current user.
final savedThemeBatchesProvider = FutureProvider.autoDispose<IMap<PuzzleThemeKey, int>>((
  Ref ref,
) async {
  final authUser = ref.watch(authControllerProvider);
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  return await storage.fetchSavedThemes(userId: authUser?.user.id);
}, name: 'SavedThemeBatchesProvider');

/// Fetches the number of unsolved puzzles saved for the given [PuzzleThemeKey].
final savedBatchNbUnsolvedProvider = FutureProvider.autoDispose.family<int, PuzzleThemeKey>((
  Ref ref,
  PuzzleThemeKey angle,
) async {
  final authUser = ref.watch(authControllerProvider);
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  // The puzzle tab disposes and recreates it many times as the user scrolls.
  ref.cacheFor(const Duration(minutes: 1));

  return await storage.fetchNbUnsolved(userId: authUser?.user.id, angle: angle);
}, name: 'SavedBatchNbUnsolvedProvider');

/// Fetches the puzzle dashboard for the current user for the given number of [days].
final puzzleDashboardProvider = FutureProvider.autoDispose.family<PuzzleDashboard?, int>((
  Ref ref,
  int days,
) {
  final authUser = ref.watch(authControllerProvider);
  if (authUser == null) return null;
  return ref.watch(puzzleRepositoryProvider).puzzleDashboard(days);
}, name: 'PuzzleDashboardProvider');

/// Fetches recent puzzle activity for the current user.
final puzzleRecentActivityProvider = FutureProvider.autoDispose<IList<PuzzleHistoryEntry>?>((
  Ref ref,
) {
  final authUser = ref.watch(authControllerProvider);
  if (authUser == null) return null;
  return ref.watch(puzzleRepositoryProvider).puzzleActivity(20);
}, name: 'PuzzleRecentActivityProvider');

/// Fetches available puzzle themes.
final puzzleThemesProvider = FutureProvider.autoDispose<IMap<PuzzleThemeKey, PuzzleThemeData>>((
  Ref ref,
) {
  return ref.withClientCacheFor(
    (client) => PuzzleRepository(client).puzzleThemes(),
    const Duration(days: 1),
  );
}, name: 'PuzzleThemesProvider');
