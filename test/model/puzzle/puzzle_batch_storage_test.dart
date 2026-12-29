import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:sqflite/sqflite.dart';

import '../../test_container.dart';
import 'example_data.dart';

void main() {
  group('PuzzleBatchStorage', () {
    test('save and fetch data', () async {
      final container = await makeContainer();

      final storage = await container.read(puzzleBatchStorageProvider.future);

      await storage.save(userId: null, angle: PuzzleThemeKey.mix, data: data);

      expect(storage.fetch(userId: null, angle: PuzzleThemeKey.mix), completion(equals(data)));
    });

    test('deletes a batch that can not be read', () async {
      final container = await makeContainer();

      final database = await container.read(databaseProvider.future);
      final storage = await container.read(puzzleBatchStorageProvider.future);

      for (final unreadable in ['not json', '[]', '{"solved": [], "unsolved": [{"puzzle": 1}]}']) {
        await storage.save(userId: null, angle: PuzzleThemeKey.fork, data: data);
        await database.insert('puzzle_batchs', {
          'userId': '**anon**',
          'angle': PuzzleThemeKey.mix.name,
          'data': unreadable,
        }, conflictAlgorithm: ConflictAlgorithm.replace);

        expect(await storage.fetch(userId: null), isNull);
        expect(await storage.fetchNbUnsolved(userId: null, angle: PuzzleThemeKey.mix), 0);
        expect(await storage.fetch(userId: null, angle: PuzzleThemeKey.fork), data);
      }
    });

    test('fetchSavedThemes', () async {
      final container = await makeContainer();

      final storage = await container.read(puzzleBatchStorageProvider.future);

      await storage.save(userId: null, angle: PuzzleThemeKey.mix, data: data);
      await storage.save(userId: null, angle: PuzzleThemeKey.tsume, data: data);
      await storage.save(userId: null, angle: PuzzleThemeKey.mateIn3, data: data);

      expect(
        storage.fetchSavedThemes(userId: null),
        completion(
          equals(
            IMap(const {
              PuzzleThemeKey.mix: 1,
              PuzzleThemeKey.tsume: 1,
              // Of the mix too, but the same puzzle.
              PuzzleThemeKey.mateIn3: 1,
              // Only of the mix.
              PuzzleThemeKey.endgame: 1,
              PuzzleThemeKey.short: 1,
              PuzzleThemeKey.lishogiGames: 1,
            }),
          ),
        ),
      );
    });

    test('fetchNbUnsolved', () async {
      final container = await makeContainer();

      final storage = await container.read(puzzleBatchStorageProvider.future);

      await storage.save(userId: null, angle: PuzzleThemeKey.pin, data: data);

      expect(
        storage.fetchNbUnsolved(userId: null, angle: PuzzleThemeKey.pin),
        completion(equals(1)),
      );
      expect(
        storage.fetchNbUnsolved(userId: null, angle: PuzzleThemeKey.fork),
        completion(equals(0)),
      );
    });

    test('every write of the same instance refreshes the listeners', () async {
      final container = await makeContainer();
      int nbBuilds = 0;
      final sub = container.listen(puzzleBatchStorageProvider, (_, next) {
        if (next is AsyncData && !next.isLoading) nbBuilds++;
      });
      addTearDown(sub.close);

      final storage = await container.read(puzzleBatchStorageProvider.future);
      for (var i = 0; i < 3; i++) {
        final before = nbBuilds;
        await storage.save(userId: null, angle: PuzzleThemeKey.mix, data: data);
        await container.read(puzzleBatchStorageProvider.future);
        await container.pump();
        expect(nbBuilds, greaterThan(before), reason: 'write number ${i + 1}');
      }
    });

    test('fetchAllAngles', () async {
      final container = await makeContainer();

      final database = await container.read(databaseProvider.future);
      final storage = await container.read(puzzleBatchStorageProvider.future);

      Future<void> save(PuzzleThemeKey angle, PuzzleBatch data, String timestamp) {
        return database.insert('puzzle_batchs', {
          'userId': '**anon**',
          'angle': angle.name,
          'data': jsonEncode(data.toJson()),
          'lastModified': timestamp,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      await save(PuzzleThemeKey.tsume, data, '2021-01-02T00:00:00Z');
      await save(PuzzleThemeKey.mateIn3, data, '2021-01-03T00:00:00Z');
      await save(PuzzleThemeKey.pin, data, '2021-01-04T00:00:00Z');
      await save(PuzzleThemeKey.fork, data, '2021-01-04T80:00:00Z');

      expect(
        storage.fetchAllAngles(userId: null),
        completion(
          equals(
            const [
              PuzzleThemeKey.fork,
              PuzzleThemeKey.pin,
              PuzzleThemeKey.mateIn3,
              PuzzleThemeKey.tsume,
            ].toIList(),
          ),
        ),
      );
    });
  });
}

final data = makePuzzleBatch(
  solved: const [
    PuzzleSolution(id: PuzzleId('pId'), win: true, rated: true),
    PuzzleSolution(id: PuzzleId('pId2'), win: false, rated: true),
  ],
  unsolved: const [PuzzleId('pId3')],
);
