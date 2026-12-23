import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  group('App database', () {
    test('game table has composite index covering history paging', () async {
      final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);

      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'game'",
      );
      expect(indexes.map((row) => row['name']), contains('idx_game_user_lastModified'));

      final plan = await db.rawQuery(
        'EXPLAIN QUERY PLAN SELECT * FROM game WHERE userId = ? ORDER BY lastModified DESC LIMIT 20',
        ['**anonymous**'],
      );
      final detail = plan.map((row) => row['detail']! as String).join(' ');
      expect(detail, contains('idx_game_user_lastModified'));
      expect(detail, isNot(contains('SCAN')));
    });

    test('keeps its data when it is opened again', () async {
      final dir = await Directory.systemTemp.createTemp('db_reopen');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/app.db';
      final now = DateTime.now().toIso8601String();

      final first = await openAppDatabase(databaseFactoryFfi, path);
      await first.insert('learn_progress', {
        'stageKey': 'rook',
        'levelId': 1,
        'score': 3,
        'lastModified': now,
      });
      await first.insert('http_log', {
        'httpLogId': '1',
        'requestDateTime': now,
        'requestMethod': 'GET',
        'requestUrl': 'https://lishogi.org/api/account',
        'lastModified': now,
      });
      await first.close();

      final db = await openAppDatabase(databaseFactoryFfi, path);
      addTearDown(db.close);

      expect(await db.query('learn_progress'), hasLength(1));
      expect(await db.query('http_log'), hasLength(1));
    });

    test('deletes old games when it is opened', () async {
      final dir = await Directory.systemTemp.createTemp('db_ttl');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/app.db';

      final first = await openAppDatabase(databaseFactoryFfi, path);
      for (final (id, date) in [
        ('old', DateTime.now().subtract(gameTTL + const Duration(days: 1))),
        ('new', DateTime.now()),
      ]) {
        await first.insert('game', {
          'gameId': id,
          'userId': 'user',
          'data': '{}',
          'lastModified': date.toIso8601String(),
        });
      }
      await first.close();

      final db = await openAppDatabase(databaseFactoryFfi, path);
      addTearDown(db.close);

      expect((await db.query('game')).map((row) => row['gameId']), ['new']);
    });
  });
}
