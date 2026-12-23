import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../test_container.dart';
import 'example_data.dart';

void main() {
  final dbFactory = databaseFactoryFfi;

  group('PuzzleHistoryStorage', () {
    test('save and fetch data', () async {
      final db = await openAppDatabase(dbFactory, inMemoryDatabasePath);

      final container = await makeContainer(
        overrides: {
          databaseProvider: databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        },
      );

      final storage = await container.read(puzzleStorageProvider.future);

      await storage.save(puzzle: puzzle);
      await storage.save(puzzle: puzzle2);
      expect(storage.fetch(puzzleId: puzzle.puzzle.id), completion(equals(puzzle)));
      expect(storage.fetch(puzzleId: puzzle2.puzzle.id), completion(equals(puzzle2)));
    });
  });
}
