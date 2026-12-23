import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';

/// A tsume, which does not come from a game: gote mates in one with a drop.
final puzzle = Puzzle(
  puzzle: PuzzleData(
    id: const PuzzleId('6Sz3s'),
    initialSfen: '4k4/9/9/9/9/9/4p4/9/4K4 w g 1',
    plays: 68176,
    rating: 1984,
    solution: IList(const ['G*5h']),
    themes: ISet(const ['endgame', 'mateIn1', 'oneMove', 'tsume', 'otherSources']),
    author: 'Kanju',
  ),
);

/// A puzzle made from a game: after `3c5e` of gote, sente mates in three.
final puzzle2 = Puzzle(
  puzzle: PuzzleData(
    id: const PuzzleId('2nNdI'),
    rating: 1090,
    plays: 23890,
    initialSfen: 'r2gk2n1/7sl/2+R1ppbgp/lp4pp1/p1p2P2P/1P1+n2PPL/P1P3N2/1BS1GS3/LN2K3G w SP2p 88',
    initialMove: MoveOrDrop.parse('3c5e'),
    solution: IList(const ['7c5c', 'P*5b', 'S*4b']),
    themes: ISet(const {'endgame', 'short', 'mateIn3', 'lishogiGames'}),
    gameId: const GameId('w32JTzEf'),
  ),
  game: const PuzzleGame(
    id: GameId('w32JTzEf'),
    rated: true,
    sente: PuzzleGamePlayer(side: Side.sente, name: 'Li', rating: 1721),
    gote: PuzzleGamePlayer(side: Side.gote, name: 'Gabriela', rating: 1690),
    moves: '7i7h 3a4b 8g8f 7a7b 7h8g 6c6d 2h6h 7c7d 8h7i 4a3b 6h9h 8a7c 8g7f 3c3d 1g1f 2b3c 7i8h 8c8d 3i2h 8b8c 4i3h 4b3a 5g5f 9c9d 4g4f 7b6c 2h1g 2c2d 3g3f 1a1b 2g2f 9d9e 4f4e 6c7b 7f8g 7c6e 1g2h 6e5g+ 3h3g 5g6g 8h7i 3a2b 1i1g 7b8a 1f1e 8c7c 3g2g 6g6f 9h7h 6f5f 6i5h 6a7a 5h6h 8a8b 2i3g 7c6c 7i8h 6c6b 8g9h 3b2c 2h3i 6b3b 7h7i 8b8c 2g2h 9a9d 7i6i 7a6a 2h1h 3b6b 3i4h 7d7e 1g1f 6b6c 1h1i 6c6b 9h8g 8c7d 6h5h 5f5e 8g7h 6b9b 6i6d 9b9a 6d7d 5e6f 7d7c+ 3c5e',
  ),
);

final batch = PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle]));

/// A batch of puzzles that only differ by their ids.
PuzzleBatch makePuzzleBatch({
  required List<PuzzleId> unsolved,
  List<PuzzleSolution> solved = const [],
}) => PuzzleBatch(
  solved: IList(solved),
  unsolved: IList([for (final id in unsolved) makePuzzle(id)]),
);

/// A puzzle as [puzzle2], with another id.
Puzzle makePuzzle(PuzzleId id) => puzzle2.copyWith(puzzle: puzzle2.puzzle.copyWith(id: id));

/// The puzzle as the server writes it, on its own.
Map<String, Object?> _puzzleToJson(Puzzle puzzle) {
  final PuzzleData(:initialSfen, :initialMove) = puzzle.puzzle;
  return {
    'id': puzzle.puzzle.id.value,
    'rating': puzzle.puzzle.rating,
    'plays': puzzle.puzzle.plays,
    'initialSfen': initialSfen,
    'initialPly': int.parse(initialSfen.split(' ').last) - 1,
    'solution': puzzle.puzzle.solution.toList(),
    'themes': puzzle.puzzle.themes.toList(),
    if (initialMove != null) 'initialUsi': initialMove.usi,
  };
}

/// The response of `/training/mobile/:theme`, or to that of a single puzzle.
String makePuzzleBatchJson(Iterable<Puzzle> puzzles, {int? userRating, bool provisional = false}) =>
    jsonEncode({
      'puzzles': [
        for (final puzzle in puzzles)
          {
            ..._puzzleToJson(puzzle),
            'gameId': puzzle.puzzle.gameId?.value,
            'author': puzzle.puzzle.author,
          },
      ],
      'theme': 'mix',
      if (userRating != null)
        'user': {
          'id': 'testuser',
          'rating': userRating,
          if (provisional) 'provisional': provisional,
        },
    });

/// The response of `/api/puzzle/daily`.
String makeDailyPuzzleJson(Puzzle puzzle) {
  final PuzzleData(:initialSfen, :author, :description) = puzzle.puzzle;
  final game = puzzle.game;
  return jsonEncode({
    'game': game != null
        ? {
            'id': game.id.value,
            'perf': {'icon': 'C', 'name': 'Shogi'},
            'rated': game.rated,
            'players': [
              for (final player in [game.sente, game.gote])
                {
                  'color': player.side.name,
                  'userId': ?player.name?.toLowerCase(),
                  'name': ?player.name,
                  'title': ?player.title,
                  'rating': ?player.rating,
                  'ai': ?player.aiLevel,
                },
            ],
            'moves': game.moves,
            'clock': '10+0|30',
          }
        : {'sfen': initialSfen, 'author': ?author, 'description': ?description},
    'puzzle': _puzzleToJson(puzzle),
    'theme': {'key': 'mix', 'name': 'Puzzle Themes', 'desc': 'A bit of everything.'},
  });
}

/// A line of the response of `/api/puzzle/activity`.
String makePuzzleActivityJson(String id, {required DateTime date, bool win = true}) => jsonEncode({
  'id': id,
  'date': date.millisecondsSinceEpoch,
  'win': win,
  'puzzleRating': 2018,
  'sfen': 'r2gk2n1/7sl/2+R1pp1gp/lp4pp1/p1p1bP2P/1P1+n2PPL/P1P3N2/1BS1GS3/LN2K3G b SP2p 89',
  'lastUsi': '3c5e',
});
