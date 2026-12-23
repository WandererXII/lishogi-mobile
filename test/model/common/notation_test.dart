import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

void main() {
  final start = Variant.standard.initialPosition;
  MoveOrDrop move(String usi) => MoveOrDrop.parse(usi)!;

  test('writes a move in every notation', () {
    expect(
      {for (final n in MoveNotation.values) n: moveText(n, start, move('7g7f'))},
      {for (final n in MoveNotation.values) n: n.example},
    );
  });

  test('writes a recapture with its special form', () {
    final moves = ['7g7f', '3c3d', '8h2b+', '3a2b'].map(move);
    expect(lineText(MoveNotation.japanese, start, moves), ['７六歩', '３四歩', '２二角成', '同　銀']);
    expect(lineText(MoveNotation.japanese, start, moves, withSide: true).last, '☖同　銀');
  });

  test('stops at an illegal move', () {
    expect(lineText(MoveNotation.western, start, ['7g7f', '7f7e'].map(move)), hasLength(1));
  });

  test('replaces the moves of the comments of the server', () {
    final (after, _) = start.playMove(move('9g9f'));
    expect(
      replaceUsiInText(
        MoveNotation.western,
        replaceAdviceInText('i18n{blunder;}i18n{dotSymbol;} i18n{bestMoveWasX;[usi:0.7g7f]}'),
        position: after,
        parent: start,
      ),
      'Blunder. Best move was P-76',
    );
  });
}
