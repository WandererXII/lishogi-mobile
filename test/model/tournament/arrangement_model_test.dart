import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';

import '../../view/tournament/arrangement_example_data.dart';

void main() {
  const akira = UserId('akira');
  const botan = UserId('botan');
  const chika = UserId('chika');
  const daigo = UserId('daigo');

  test('makes up the games of a round-robin that nothing happened to', () {
    final tournament = Tournament.fromServerJson(makeRobinJson());

    final game = tournament.arrangementBetween(chika, akira);
    expect(game.id, 'robin001/akira;chika');
    expect((game.user1, game.user2, game.gameId), (akira, chika, null));
    expect(tournament.arrangementById('robin001/akira;chika'), game);
    expect(
      tournament.arrangementBetween(botan, akira).gameId,
      const GameId('game0001'),
      reason: 'the order of the players does not matter',
    );
  });

  test('does not make up the games of an organized tournament', () {
    expect(Tournament.fromServerJson(makeOrganizedJson()).arrangementById('nothere1'), isNull);
  });

  test('gives the points of the game, or the usual ones', () {
    final robin = Tournament.fromServerJson(makeRobinJson()).arrangementBetween(akira, botan);
    expect((robin.pointsOf(akira), robin.pointsOf(botan), robin.pointsOf(chika)), (3, 1, null));

    final organized = Tournament.fromServerJson(makeOrganizedJson()).arrangementById('arr00002')!;
    expect((organized.pointsOf(chika), organized.pointsOf(daigo)), (5, 0));
    expect(organized.annulledGameIds, [const GameId('game0000')]);
  });

  test('ranks equal scores by who joined first, and removed players last', () {
    final players = Tournament.fromServerJson(makeOrganizedJson()).standing!.players;
    expect(players.map((player) => player.user.id), [chika, akira, botan, daigo]);
    expect(players.last.isKicked, isTrue);
  });

  test('only the organizer is the organizer', () {
    final tournament = Tournament.fromServerJson(makeRobinJson());
    expect(tournament.isOrganizer(daigo), isTrue);
    expect(tournament.isOrganizer(akira), isFalse);
    expect(tournament.isOrganizer(null), isFalse);
  });
}
