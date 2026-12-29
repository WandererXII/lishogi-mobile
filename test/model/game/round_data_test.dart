import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';

const _start = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1';

Map<String, dynamic> _round({
  Map<String, dynamic> game = const {},
  Map<String, dynamic> player = const {},
  List<Map<String, dynamic>>? steps,
}) => {
  'game': {
    'id': 'abcdefgh',
    'variant': {'key': 'standard', 'name': 'Standard'},
    'perf': 'realTime',
    'rated': true,
    'sfen': 'lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL b - 3',
    'player': 'sente',
    'plies': 2,
    'startedAtStep': 0,
    'startedAtPly': 0,
    'source': 'lobby',
    'status': {'id': 20, 'name': 'started'},
    'createdAt': 1700000000000,
    ...game,
  },
  'player': {
    'color': 'sente',
    'id': 'ijkl',
    'version': 7,
    'user': {'id': 'wanderer', 'username': 'Wanderer'},
    'rating': 1820,
    ...player,
  },
  'opponent': {'color': 'gote', 'ai': 3, 'aiCode': 'yn'},
  'orientation': 'sente',
  'pref': {'enablePremove': true, 'submitMove': false, 'clockTenths': 1},
  'clock': {
    'running': true,
    'initial': 300,
    'increment': 0,
    'byoyomi': 10,
    'periods': 3,
    'sPeriods': 0,
    'gPeriods': 2,
    'sente': 120.5,
    'gote': 8.25,
    'emerg': 37,
    'moretime': 15,
  },
  'steps':
      steps ??
      [
        {'ply': 0, 'usi': null, 'sfen': _start},
        {'ply': 1, 'usi': '7g7f', 'sfen': ''},
        {'ply': 2, 'usi': '3c3d', 'sfen': ''},
      ],
};

void main() {
  test('reads the moves from a list of USI, whatever the start position', () {
    for (final (sfen, usis, ply, number) in [
      (_start, ['7g7f', '3c3d'], 2, 3),
      // A handicap: gote has the first move, whose number is 1.
      ('lnsgkgsnl/7b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1', ['3c3d', '7g7f'], 3, 3),
      ('4k4/9/9/9/9/9/9/9/4K4 b G2p 5', ['G*5c', '5a4a'], 6, 7),
    ]) {
      final json = _round(game: {'initialSfen': sfen})
        ..remove('steps')
        ..['usis'] = usis;
      final RoundData(:game) = RoundData.fromJson(json);
      expect(game.steps.map((step) => step.playedMove?.usi), [null, ...usis]);
      expect(game.initialPosition.sfen, sfen);
      expect(game.lastPosition.ply, ply);
      expect(game.lastPosition.moveNumber, number);
    }
  });

  test('reads the round of a player', () {
    final RoundData(:game, :socketVersion) = RoundData.fromJson(_round());
    expect(socketVersion, 7);
    expect(game.youAre, Side.sente);
    expect(game.status, GameStatus.started);
    expect(game.meta.perf, Perf.realTime);
    expect(game.meta.clock?.config, const ClockConfig(300, byoyomi: 10, periods: 3));
    expect(game.steps.map((step) => step.playedMove?.usi), [null, '7g7f', '3c3d']);
    expect(game.lastPosition.ply, 2);
    expect(game.isMyTurn, isTrue);
    expect(game.clockOf(Side.sente), const SideClock(timeLeft: Duration(milliseconds: 120500)));
    expect(
      game.clockOf(Side.gote),
      const SideClock(timeLeft: Duration(milliseconds: 8250), spentPeriods: 2),
    );
    expect(game.gote.aiLevel, 3);
  });

  test('reads the forecasts of a correspondence game', () {
    final RoundData(:game) = RoundData.fromJson({
      ..._round(),
      'forecast': {
        'steps': [
          [
            {'ply': 3, 'usi': '8h2b+', 'sfen': ''},
            {'ply': 4, 'usi': '3a2b', 'sfen': ''},
            {'ply': 5, 'usi': 'B*4e', 'sfen': ''},
          ],
          [
            {'ply': 3, 'usi': '2g2f', 'sfen': ''},
          ],
        ],
      },
    });
    expect(
      game.correspondenceForecast?.map((line) => line.map((move) => move.usi).toList()).toList(),
      [
        ['8h2b+', '3a2b', 'B*4e'],
        ['2g2f'],
      ],
    );
  });

  test('reads what the game is about', () {
    final RoundData(:game) = RoundData.fromJson(_round());
    expect(game.id, const GameId('abcdefgh'));
    expect(
      game.meta,
      GameMeta(
        createdAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        rated: true,
        variant: Variant.standard,
        perf: Perf.realTime,
        clock: const (
          config: ClockConfig(300, byoyomi: 10, periods: 3),
          emergency: Duration(seconds: 37),
          moreTime: Duration(seconds: 15),
        ),
      ),
    );
  });

  test('a spectator does not play', () {
    final round = RoundData.fromJson(_round(player: {'spectator': true}));
    expect(round.game.youAre, isNull);
  });

  test('reads a handicap game, which gote begins', () {
    const sfen = 'lnsgkgsnl/7b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1';
    final round = RoundData.fromJson(
      _round(
        game: {'initialSfen': sfen},
        steps: [
          {'ply': 1, 'usi': null, 'sfen': sfen},
          {'ply': 2, 'usi': '3c3d', 'sfen': ''},
        ],
      ),
    );
    expect(round.game.initialPosition.ply, 1);
    expect(round.game.lastPosition.ply, 2);
    expect(round.game.lastPosition.turn, Side.sente);
  });

  test('reads a move event', () {
    final event = MoveEvent.fromJson(const {
      'usi': 'P*5e',
      'sfen': '9/9/9/9/4P4/9/9/9/9 w -',
      'ply': 31,
      'clock': {'sente': 10, 'gote': 4.5, 'sPer': 1, 'gPer': 0, 'lag': 12},
    });
    expect(event.ply, 31);
    expect(event.clock?.sente, const SideClock(timeLeft: Duration(seconds: 10), spentPeriods: 1));
    expect(event.clock?.gote, const SideClock(timeLeft: Duration(milliseconds: 4500)));
    expect(event.clock?.lag, const Duration(milliseconds: 120));
  });

  test('reads the end of a game', () {
    final event = GameEndEvent.fromJson(const {
      'winner': 'gote',
      'status': {'id': 40, 'name': 'perpetualCheck'},
      'clock': {'sc': 1234, 'gc': 500, 'sp': 0, 'gp': 3},
      'ratingDiff': {'sente': -6, 'gote': 5},
    });
    expect(event.status, GameStatus.perpetualCheck);
    expect(event.winner, Side.gote);
    expect(event.clock?.gote, const SideClock(timeLeft: Duration(seconds: 5), spentPeriods: 3));
    expect(event.ratingDiff, (sente: -6, gote: 5));
  });

  test('reads an exported game', () {
    final game = ExportedGame.fromServerJson(const {
      'id': 'abcdefgh',
      'rated': false,
      'variant': 'standard',
      'perf': 'realTime',
      'createdAt': 1700000000000,
      'lastMoveAt': 1700000100000,
      'status': 'resign',
      'players': {
        'sente': {
          'user': {'id': 'wanderer', 'name': 'Wanderer'},
          'rating': 1800,
        },
        'gote': {'aiLevel': 4},
      },
      'winner': 'sente',
      'moves': '7g7f 3c3d 8h2b+ 3a2b B*4e',
      'clock': {'initial': 300, 'increment': 0, 'byoyomi': 10, 'periods': 1, 'totalTime': 550},
    });
    expect(game.status, GameStatus.resign);
    expect(game.data.variant, Variant.standard);
    expect(game.steps, hasLength(6));
    expect(game.steps[3].playedMove?.isCapture, isTrue);
    expect(game.steps.last.playedMove?.usi, 'B*4e');
  });

  test('is restored from its own JSON', () {
    final game = RoundData.fromJson(
      _round(
        game: {
          'status': {'id': 31, 'name': 'resign'},
          'winner': 'sente',
        },
      ),
    ).game.toExportedGame(finishedAt: DateTime.fromMillisecondsSinceEpoch(1700000100000));
    final restored = ExportedGame.fromJson(
      jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>,
    );
    expect(restored.steps.last.position.sfen, game.steps.last.position.sfen);
    expect(restored.meta.clock?.config, game.meta.clock?.config);
  });
}
