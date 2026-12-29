import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/db/json_row.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:logging/logging.dart';
import 'package:sqflite/sqflite.dart';

part 'puzzle_batch_storage.freezed.dart';
part 'puzzle_batch_storage.g.dart';

/// A provider for [PuzzleBatchStorage].
final puzzleBatchStorageProvider = FutureProvider<PuzzleBatchStorage>((Ref ref) async {
  final database = await ref.watch(databaseProvider.future);
  return PuzzleBatchStorage(database, ref.read(_refProvider));
}, name: 'PuzzleBatchStorageProvider');

/// A [Ref] that stays mounted as long as the app runs.
///
/// Each write rebuilds [puzzleBatchStorageProvider], which unmounts its own [Ref]: with it, only the
/// first write of whoever keeps a [PuzzleBatchStorage] would refresh what is displayed.
final _refProvider = Provider<Ref>((ref) => ref);

final _logger = Logger('PuzzleBatchStorage');

const _anonUserKey = '**anon**';
const _tableName = 'puzzle_batchs';

final _themeKeys = puzzleThemeNameMap.keys.toList(growable: false);
final _themeKeysPlaceholders = List.filled(_themeKeys.length, '?').join(', ');

List<dynamic> _unsolved(String raw) {
  final json = jsonDecode(raw);
  if (json is! Map<String, dynamic> || json['unsolved'] is! List) {
    throw const FormatException('[PuzzleBatchStorage] cannot count puzzles: expected an object');
  }
  return json['unsolved']! as List<dynamic>;
}

/// Local storage for puzzles.
class const PuzzleBatchStorage(final Database _db, final Ref _ref) {
  /// Reads the saved batch of [angle].
  ///
  /// A batch that can't be read is deleted, so that a new one is downloaded in its place.
  Future<PuzzleBatch?> fetch({
    required UserId? userId,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
  }) async {
    const where = 'userId = ? AND angle = ?';
    final whereArgs = [userId ?? _anonUserKey, angle.name];
    try {
      return await _db.fetchJsonRow(
        table: _tableName,
        where: where,
        whereArgs: whereArgs,
        fromJson: PuzzleBatch.fromJson,
        errorMessage: '[PuzzleBatchStorage] cannot fetch puzzles: expected an object',
      );
    } on DatabaseException {
      rethrow;
    } catch (e, st) {
      _logger.warning('Deleting the unreadable puzzle batch of ${angle.name}:', e, st);
      await _db.deleteJsonRow(_tableName, where: where, whereArgs: whereArgs);
      return null;
    }
  }

  Future<void> save({
    required UserId? userId,
    required PuzzleBatch data,
    PuzzleThemeKey angle = PuzzleThemeKey.mix,
  }) async {
    await _db.saveJsonRow(_tableName, {
      'userId': userId ?? _anonUserKey,
      'angle': angle.name,
      'data': jsonEncode(data.toJson()),
    });
    if (_ref.mounted) _ref.invalidate(puzzleBatchStorageProvider);
  }

  Future<void> delete({required UserId? userId, PuzzleThemeKey angle = PuzzleThemeKey.mix}) async {
    await _db.deleteJsonRow(
      _tableName,
      where: '''
      userId = ? AND
      angle = ?
    ''',
      whereArgs: [userId ?? _anonUserKey, angle.name],
    );
    if (_ref.mounted) _ref.invalidate(puzzleBatchStorageProvider);
  }

  /// Fetches the angles of all saved puzzle batches (except mix) for the given user.
  Future<IList<PuzzleThemeKey>> fetchAllAngles({required UserId? userId}) async {
    final list = await _db.query(
      _tableName,
      columns: ['angle'],
      where: 'userId = ?',
      whereArgs: [userId ?? _anonUserKey],
      orderBy: 'lastModified DESC',
    );
    return list
        .map((entry) {
          final key = entry['angle'] as String?;
          final angle = key != null ? puzzleThemeNameMap.get(key) : null;

          return angle == PuzzleThemeKey.mix ? null : angle;
        })
        .nonNulls
        .toIList();
  }

  /// Fetches the number of unsolved puzzles that can be played for each theme by the given user: those
  /// saved for the theme, and those of the mix of all themes that have it.
  Future<IMap<PuzzleThemeKey, int>> fetchSavedThemes({required UserId? userId}) async {
    final list = await _db.query(
      _tableName,
      columns: ['angle', 'data'],
      where: 'userId = ? AND angle IN ($_themeKeysPlaceholders)',
      whereArgs: [userId ?? _anonUserKey, ..._themeKeys],
    );

    final idsByTheme = <PuzzleThemeKey, Set<Object?>>{};
    for (final row in list) {
      final angle = puzzleThemeNameMap.get(row['angle'] as String? ?? '');
      final raw = row['data'] as String?;
      if (angle == null || raw == null) continue;

      final ids = idsByTheme.putIfAbsent(angle, () => {});
      for (final item in _unsolved(raw)) {
        final (id, themes) = switch (item) {
          {'puzzle': {'id': final Object id, 'themes': final List<dynamic> themes}} => (id, themes),
          _ => throw const FormatException('[PuzzleBatchStorage] cannot read the saved puzzles'),
        };
        ids.add(id);
        if (angle != PuzzleThemeKey.mix) continue;
        for (final name in themes) {
          final theme = puzzleThemeNameMap.get(name as String);
          if (theme != null) idsByTheme.putIfAbsent(theme, () => {}).add(id);
        }
      }
    }
    return IMap({for (final MapEntry(:key, :value) in idsByTheme.entries) key: value.length});
  }

  /// Returns the number of unsolved puzzles saved for [angle], or 0 if it has no saved batch.
  Future<int> fetchNbUnsolved({required UserId? userId, required PuzzleThemeKey angle}) async {
    final list = await _db.query(
      _tableName,
      columns: ['data'],
      where: 'userId = ? AND angle = ?',
      whereArgs: [userId ?? _anonUserKey, angle.name],
    );

    final raw = list.firstOrNull?['data'] as String?;

    return raw != null ? _unsolved(raw).length : 0;
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class PuzzleBatch with _$PuzzleBatch {
  const factory({required IList<PuzzleSolution> solved, required IList<Puzzle> unsolved}) =
      _PuzzleBatch;

  factory fromJson(Map<String, dynamic> json) => _$PuzzleBatchFromJson(json);
}
