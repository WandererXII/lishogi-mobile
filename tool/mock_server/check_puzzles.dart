import 'dart:io';

import 'package:dartshogi/dartshogi.dart';

import 'src/analysis.dart';
import 'src/puzzles.dart';
import 'src/world.dart';

/// Verifies the puzzles of the mock: their moves are legal, and the mates have only one solution.
void main() {
  final puzzles = World().puzzles.puzzles.values;
  var errors = 0;
  for (final puzzle in puzzles) {
    if (_errorOf(puzzle) case final error?) {
      errors++;
      stdout.writeln('${puzzle.id}: $error');
    }
  }
  final mates = puzzles.where((puzzle) => puzzle.isMate).length;
  stdout.writeln('${puzzles.length} puzzles, $mates mates, $errors wrong');
  if (errors > 0) exitCode = 1;
}

String? _errorOf(Puzzle puzzle) {
  final strict = parseSfen(Rule.shogi, puzzle.sfen).getOrNull();
  if (strict == null) return 'the position cannot be read';
  if (puzzle.game case final game?
      when makeSfen(game.positions[puzzle.movesOfGame]) != makeSfen(puzzle.position)) {
    return 'the position is not in the game';
  }
  var position = puzzle.start;
  for (final usi in puzzle.line) {
    final move = MoveOrDrop.parse(usi);
    if (move == null || !position.isLegal(move)) return '$usi is not legal';
    position = position.playUnchecked(move);
  }
  if (puzzle.game == null && !puzzle.isMate) return 'the solution does not mate';
  if (!puzzle.isMate) return null;

  position = puzzle.position;
  for (final (i, usi) in puzzle.solution.indexed) {
    final left = puzzle.solution.length - i;
    if (i.isEven) {
      final solutions = [
        for (final move in legalMoves(position))
          if (_mates(position.playUnchecked(move), left - 1)) move.usi,
      ];
      if (!solutions.contains(usi)) return '$usi does not mate in $left';
      // The last move can be another one: any mate is accepted.
      if (left > 1 && solutions.length > 1) return 'mates in $left: $solutions';
      if (left > 2 &&
          legalMoves(position).any((move) => _mates(position.playUnchecked(move), left - 3))) {
        return 'there is a shorter mate';
      }
    }
    position = position.playUnchecked(MoveOrDrop.parse(usi)!);
  }
  return null;
}

/// Whether the side to move is in check and is mated in at most [plies], whatever it plays.
bool _mates(Position position, int plies) {
  if (!position.isCheck()) return false;
  final defences = legalMoves(position);
  if (defences.isEmpty) return true;
  if (plies < 2) return false;
  return defences.every((defence) {
    final next = position.playUnchecked(defence);
    return legalMoves(next).any((move) => _mates(next.playUnchecked(move), plies - 2));
  });
}
