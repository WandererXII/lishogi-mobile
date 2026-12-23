import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_level_state.dart';
import 'package:lichess_mobile/src/model/learn/learn_score.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';

MoveOrDrop _move(String usi) => MoveOrDrop.parse(usi)!;

LearnLevelState _level(String stage, int number) =>
    LearnLevelState.initial(learnStageByKey(stage)!.levels[number - 1]);

/// Every move the player is offered, promoted or not.
Iterable<MoveOrDrop> _moves(LearnLevelState state) sync* {
  for (final MapEntry(key: from, value: dests) in state.playerMoveDests.entries) {
    for (final to in dests) {
      final piece = state.position.board.pieceAt(from)!;
      if (!pieceForcePromote(Rule.shogi, piece, to)) yield NormalMove(from: from, to: to);
      if (pieceCanPromote(Rule.shogi, piece, from, to, null)) {
        yield NormalMove(from: from, to: to, promotion: true);
      }
    }
  }
  for (final MapEntry(key: role, value: dests) in state.playerDropDests.entries) {
    for (final to in dests) {
      yield DropMove(role: role, to: to);
    }
  }
}

/// The moves that complete the levels of several moves that have no scenario.
const _solutions = {
  'king 1': '6g5f 5f4e 4e5d',
  'king 2': '4d4c 4c4b 4b5b 5b6c',
  'king 3': '5e4d 4d5c',
  'gold 1': '5f4e 4e4d',
  'gold 2': '8e8f 8f8g 8g7g 7g6f',
  'gold 3': '6i6h 6h7g 7g8f 8f8e 8e7d 7d6c 6c6d 6d5d',
  'gold 4': '3d2c 2c3b',
  'gold 5': '5f4e 4e5d',
  'silver 1': '5f5e 5e6d 6d7e 7e8f',
  'silver 2': '5d4e 4e5f 5f6g 6g5h 5h4i',
  'silver 3': '6e5f 3f3e 3e2f 5f6g 6g6f',
  'silver 4': '3d4c 4c5d+ 5d4d',
  'silver 5': '5f4e 4e5d',
  'silver 6': '5f4e 4e5d',
  'knight 1': '8i7g 7g8e',
  'knight 2': '8h7f 7f8d 8d7b+ 7b6b 6b6c',
  'knight 4': '5f4e 4e5d',
  'lance 1': '5i5g 5g5d',
  'lance 2': '1i1b+ 1b2a 9i9b+ 9b8a',
  'lance 4': '5f4e 4e5d',
  'bishop 1': '3g6d 6d8f',
  'bishop 2': 'B*1a 1a8h 8h7i 7i5g 5g7e 7e4h 4h5i',
  'bishop 3': '7g2b+ 2b3b 3b8g',
  'bishop 5': '5e8b 8b8c',
  'rook 2': 'R*3a 3a3g 3g7g',
  'rook 3': '2b2h+ 2h3i 3i3b 3b4c',
  'rook 5': '5e5b 5b6c',
  'pawn 1': '7g7f 7f7e 7e7d',
  'pawn 2': '3g3f 3f3e 3e3d 3d3c+ 3c2c',
  'pawn 3': '5f5e 5e5d',
  'pawn 4': '5f4e 4e5d',
  'capture 1': '5h5e 5e5b',
  'capture 2': '5d4c 4c5c',
  'capture 3': '5f6e 6e5d 5d3f 3f4g',
  'capture 4': '5d4b+ 4b4c 4c5b 5b6b 6b6c',
  'capture 5': '6d4d 4d3d B*6a 6a5b 3d3b 5b4c',
  'capture 6': '5c5b 5b4a 4a3b+ 3b4b 4b4c 4c4d 4d5d',
  'drop 1': '5g5d N*2e 2e1c',
  'drop 2': 'P*5f 5f5e B*2a 2a6e 6e5d 5d4e',
  'drop 3': '3h4f 4f5d S*6c 6c7d',
  'drop 4': '5c4b 4b4c L*4h 4h4f',
  'drop 5': '5e9a+ 9a9b 9b7d 7d5b 5b5a S*2b 2b1c',
  'drop 6': '4c5d+ P*2g 2g2f B*5a 5a6b+ 6b5b 5d6d',
  'drop 7': '2e4e G*6d 6d5c 5c5b R*3a 3a3c 3c7c 4e6e',
  'drop 8': '3g3f 3f3e P*5d 5d5c',
  'drop 9': '5b5c P*8d 8d8c N*1e 1e2c',
  'protection 3': '7g9e',
  'setup 2': '3h4h 4h5i',
  'value 4': '6f7g 7g5g 5g5d 5d5h 5h7h 7h7f 7f4f 4f4d 4d6d 6d6g 6g4g',
};

void main() {
  test('there are the stages of lishogi', () {
    expect(learnStages.map((stage) => stage.key), [
      'introduction',
      ...['king', 'gold', 'silver', 'knight', 'lance', 'bishop', 'rook', 'pawn'],
      ...['capture', 'drop', 'protection', 'check1', 'outOfCheck', 'checkmate1'],
      ...['setup', 'repetition', 'value'],
    ]);
  });

  for (final stage in learnStages) {
    for (final (index, level) in stage.levels.indexed) {
      group('${stage.key} ${index + 1}', () {
        final initial = LearnLevelState.initial(level);

        test('starts', () {
          expect(initial.position.turn, isNotNull);
          expect(() => (initial.shapes, initial.highlights, initial.checks), returnsNormally);
          expect(initial.isPlayerTurn || initial.isScriptedReplyDue, isTrue);
        });

        if (level.scenario.isNotEmpty) {
          test('is completed by its scenario', () {
            LearnLevelState state = initial;
            while (state.isPlaying) {
              if (state.isScriptedReplyDue) {
                state = state.scriptedReply();
              } else {
                final move = level.scenario[state.moves.length].move;
                expect(_moves(state), contains(move));
                state = state.playerMove(move);
              }
            }
            expect(state.isCompleted, isTrue);
            expect(state.score, 3);
          });
        } else if (level.nbMoves == 1) {
          test('can be completed in one move, with full score', () {
            final done = _moves(initial).map(initial.playerMove).where((s) => s.isCompleted);
            expect(done, isNotEmpty);
            expect(done.first.score, 3);
          });

          if (level.failure != null) {
            test('fails otherwise, with a reply that can be played', () {
              final failed = _moves(initial).map(initial.playerMove).where((s) => s.isFailed);
              expect(failed, isNotEmpty);
              for (final state in failed) {
                expect(() => (state.shapes, state.failureReply().shapes), returnsNormally);
              }
            });
          }
        } else if (level.text == null) {
          test('can be completed within the number of moves for a full score', () {
            LearnLevelState state = initial;
            for (final usi in _solutions['${stage.key} ${index + 1}']!.split(' ')) {
              expect(state.isPlaying, isTrue);
              final move = _move(usi);
              expect(_moves(state), contains(move));
              state = state.playerMove(move);
            }
            expect(state.isCompleted, isTrue);
            expect(state.moves, hasLength(lessThanOrEqualTo(level.nbMoves)));
            expect(state.score, 3);
          });
        }
      });
    }
  }

  test('collects stars, with fewer of them for more moves', () {
    LearnLevelState state = _level('king', 1);
    for (final usi in ['6g6f', '6f6e', '6e6d']) {
      state = state.playerMove(_move(usi));
      expect(state.isPlaying, isTrue);
    }
    expect(state.obstacles, hasLength(1));
    expect(state.isStarAt(_move('6d5d')), isTrue);
    state = state.playerMove(_move('6d5d'));
    expect(state.isCompleted, isTrue);
    expect(state.score, 2);
    expect(state.displayPosition.hands.isEmpty, isTrue);
  });

  test('the stars of a stage are the average of its levels, rounded down', () {
    expect(learnStageStars(const IListConst([3, 3, 3])), 3);
    expect(learnStageStars(const IListConst([3, 3, 2])), 2);
    expect(learnStageStars(const IListConst([1, 0, 0])), 0);
    expect(learnStageStars(const IListConst([])), 0);
  });

  test('shows how a piece is lost', () {
    final state = _level('capture', 2).playerMove(_move('5d4c'));
    expect(state.isFailed, isFalse);
    final lost = _level('capture', 2).playerMove(_move('5d5c'));
    expect(lost.isFailed, isTrue);
    expect(lost.failureReply().lastMove?.usi, '4c5c');
  });

  test('offers the mate by a dropped pawn, which fails', () {
    final state = _level('checkmate1', 12);
    expect(state.playerDropDests[Role.pawn], contains(Square.parse('1d')));
    expect(state.playerMove(_move('P*1d')).isFailed, isTrue);
    expect(state.playerMove(_move('L*1d')).isCompleted, isTrue);
  });

  test('the exchange can end with or without a promotion', () {
    for (final last in ['3b4c', '3b4c+']) {
      LearnLevelState state = _level('value', 8);
      for (final usi in ['7f4c+', 'S*3b']) {
        state = state.playerMove(_move(usi)).scriptedReply();
      }
      expect(state.playerMove(_move(last)).isCompleted, isTrue, reason: last);
    }
  });

  test('the shapes follow the moves', () {
    expect(_level('king', 1).shapes, hasLength(3));
    expect(_level('drop', 1).shapes, isEmpty);
    expect(
      _level('capture', 5).playerMove(_move('6d4d')).shapes.single.orig,
      const LearnHandPiece(Role.bishop),
    );
  });
}
