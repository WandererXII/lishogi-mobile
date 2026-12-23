import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/over_the_board_game.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';

import '../../example_data.dart';
import '../../tree_helpers.dart';
import 'round_example_data.dart';

void main() {
  group('PlayableGame', () {
    test('the clock warning threshold is the one of the server', () {
      final game = _playableGame(
        '',
        clock: roundTestClock(_clock, emerg: const Duration(seconds: 37)),
      );
      expect(game.meta.clock?.emergency, const Duration(seconds: 37));
    });

    test('usiLine, unfinished game', () {
      expect(_playableGame('').usiLine.toString(), 'startpos');
      expect(_playableGame('7g7f 3c3d').usiLine.toString(), 'startpos moves 7g7f 3c3d');
    });

    test('usiLine, handicap game', () {
      const lanceHandicap = 'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1';
      final game = _playableGame('3c3d 7g7f', initialSfen: lanceHandicap);
      expect(game.usiLine.toString(), 'sfen $lanceHandicap moves 3c3d 7g7f');
      expect(game.initialPly, 1);
      expect(game.lastPly, 3);
    });

    test('hands and material at each step', () {
      final game = _playableGame('7g7f 3c3d 8h2b+ 3a2b B*4e');
      expect(game.handAt(2, Side.sente).isEmpty, isTrue);
      expect(game.handAt(3, Side.sente).countOf(Role.bishop), 1);
      expect(game.handAt(4, Side.gote).countOf(Role.bishop), 1);
      expect(game.handAt(5, Side.sente).isEmpty, isTrue);
      // A bishop won, and the other one promoted.
      expect(game.materialAdvantageAt(3, Side.sente), 18);
      expect(game.materialAdvantageAt(4, Side.sente), 0);
      expect(game.movesText(MoveNotation.western), ['P-76', 'P-34', 'Bx22+', 'Sx22', 'B*45']);
    });

    test('a paused game cannot be played', () {
      final game = _playableGame('7g7f 3c3d 2g2f', status: .paused);
      expect(game.playable, isFalse);
      expect(game.finished, isFalse);
      expect(game.activeClockSide, isNull);
    });

    test('toExportedGame', () {
      for (final playableGame in [
        _playableGame(_moves, status: .resign, winner: .sente),
        _playableGame(
          '3c3d 7g7f',
          initialSfen: 'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
          clock: roundTestClock(const ClockConfig(0, byoyomi: 30, periods: 3)),
          status: .timeout,
          winner: .gote,
        ),
      ]) {
        final now = DateTime.now();
        final archivedGame = playableGame.toExportedGame(finishedAt: now);

        expect(archivedGame.id, playableGame.id);
        expect(archivedGame.meta, playableGame.meta);
        expect(archivedGame.source, playableGame.source);
        expect(archivedGame.data.id, playableGame.id);
        expect(archivedGame.data.lastMoveAt, now);
        expect(archivedGame.data.createdAt, playableGame.meta.createdAt);
        expect(archivedGame.data.lastSfen, playableGame.lastPosition.sfen);
        expect(archivedGame.data.variant, playableGame.meta.variant);
        expect(archivedGame.data.perf, playableGame.meta.perf);
        expect(archivedGame.data.rated, playableGame.meta.rated);
        expect(archivedGame.data.winner, playableGame.winner);
        expect(archivedGame.data.sente, playableGame.sente);
        expect(archivedGame.data.gote, playableGame.gote);
        expect(archivedGame.data.clock, playableGame.meta.clock?.config);
        expect(archivedGame.data.lastMove, playableGame.lastMove);
        expect(archivedGame.initialSfen, playableGame.initialSfen);
        expect(archivedGame.status, playableGame.status);
        expect(archivedGame.winner, playableGame.winner);
        expect(archivedGame.sente, playableGame.sente);
        expect(archivedGame.gote, playableGame.gote);
        expect(archivedGame.steps, playableGame.steps);
        expect(archivedGame.clocks, playableGame.clocks);
        expect(archivedGame.evals, playableGame.evals);
        expect(archivedGame.youAre, playableGame.youAre);
      }
    });
  });

  group('ExportedGame', () {
    test('steps carry the clocks of both players', () {
      final game = ExportedGame.fromServerJson(
        _exportedGameJson(
          moves: '7g7f 3c3d 2g2f',
          clocks: [12003, 12003, 11883],
          clock: const {'initial': 120, 'increment': 1},
        ),
      );
      expect(game.archivedSenteClockAt(0), const Duration(minutes: 2));
      expect(game.archivedSenteClockAt(1), const Duration(milliseconds: 120030));
      expect(game.archivedGoteClockAt(1), const Duration(minutes: 2));
      expect(game.archivedGoteClockAt(2), const Duration(milliseconds: 120030));
      expect(game.archivedClockOf(Side.sente, 3), const Duration(milliseconds: 118830));
      expect(game.archivedClockOf(Side.gote, 3), const Duration(milliseconds: 120030));
    });

    test('makeTree, with evals, clocks and computer variations', () {
      final json = _exportedGameJson(
        moves: '7i7h 3a4b 8g8f',
        clocks: [12003, 12003, 11883],
        clock: const {'initial': 120, 'increment': 1},
      );
      json['analysis'] = [
        {'eval': 32},
        {
          'eval': 177,
          'best': '3c3d',
          'variation': '3c3d 7g7f',
          'judgment': {'name': 'Mistake', 'comment': 'Mistake. 3c3d was best.'},
        },
        {'mate': -3},
      ];
      final tree = ExportedGame.fromServerJson(json).makeTree();
      final [first, second, third] = tree.mainline.toList();

      expect(tree.clock, const Duration(minutes: 2));
      expect(first.clock, const Duration(milliseconds: 120030));
      expect(first.serverEval?.cp, 32);
      expect(second.serverEval?.cp, 177);
      expect(second.annotations.glyphs, [Glyph.mistake]);
      // The best move is marked, to be written in the notation of the player.
      expect(second.annotations.comments.single.text, 'Mistake. [usi:1.3c3d] was best.');
      expect(second.annotations.comments.single.isComputer, isTrue);
      expect(third.serverEval?.mate, -3);
      expect(treeToText(tree), '7i7h 3a4b ( 3c3d 7g7f ) 8g8f');
      expect(first.children.last.isComputerVariation, isTrue);
    });

    group('moveTimes', () {
      ExportedGame gameWith({
        required String moves,
        List<int>? clocks,
        int? increment,
        int byoyomi = 0,
      }) => ExportedGame.fromServerJson(
        _exportedGameJson(
          moves: moves,
          clocks: clocks,
          clock: increment != null
              ? {'initial': 120, 'increment': increment, 'byoyomi': byoyomi, 'periods': 1}
              : null,
        ),
      );

      test('each side spends zero on its first move', () {
        final game = gameWith(
          moves: '7g7f 3c3d 2g2f 8c8d',
          clocks: [12000, 12000, 11800, 11700],
          increment: 0,
        );

        expect(game.moveTimes[0], Duration.zero);
        expect(game.moveTimes[1], Duration.zero);
      });

      test('adds the increment to the time spent', () {
        final withIncrement = gameWith(
          moves: '7g7f 3c3d 2g2f 8c8d 2f2e',
          clocks: [12000, 12000, 11800, 11700, 11500],
          increment: 1,
        );
        final withoutIncrement = gameWith(
          moves: '7g7f 3c3d 2g2f 8c8d 2f2e',
          clocks: [12000, 12000, 11800, 11700, 11500],
          increment: 0,
        );

        expect(withIncrement.moveTimes, const [
          Duration.zero,
          Duration.zero,
          Duration(seconds: 3),
          Duration(seconds: 4),
          Duration(seconds: 4),
        ]);
        expect(withoutIncrement.moveTimes, const [
          Duration.zero,
          Duration.zero,
          Duration(seconds: 2),
          Duration(seconds: 3),
          Duration(seconds: 3),
        ]);
      });

      test('a game that ended on time counts the whole remaining clock', () {
        final game = gameWith(
          moves: '7g7f 3c3d 2g2f 8c8d',
          clocks: [12000, 12000, 11800, 0],
          increment: 1,
        );

        expect(game.moveTimes.last, const Duration(seconds: 121));
      });

      test('reads the clocks of a whole game', () {
        final game = gameWith(moves: _moves, clocks: _clocks, increment: 1);

        expect(game.moveTimes.take(6), const [
          Duration.zero,
          Duration.zero,
          Duration(milliseconds: 2200),
          Duration(milliseconds: 2920),
          Duration(seconds: 3),
          Duration(milliseconds: 5320),
        ]);
        expect(game.moveTimes.length, game.clocks!.length);
      });

      test('is empty for a game without clocks', () {
        final game = gameWith(moves: '7g7f 3c3d 2g2f 8c8d');

        expect(game.clocks, isNull);
        expect(game.moveTimes, isEmpty);
      });

      test('is empty with a byoyomi, as the clock goes back to a full period', () {
        final game = gameWith(
          moves: '7g7f 3c3d 2g2f 8c8d',
          clocks: [12000, 12000, 3000, 3000],
          increment: 0,
          byoyomi: 30,
        );

        expect(game.clocks, hasLength(4));
        expect(game.moveTimes, isEmpty);
      });
    });
  });

  group('LocalGame', () {
    OverTheBoardGame gameWith({required List<Duration?> clocks, ClockConfig? clockConfig}) {
      final steps = makeSteps('7g7f 3c3d 2g2f 8c8d')
          .mapIndexed(
            (index, step) =>
                index == 0 ? step : step.copyWith(clock: clocks.elementAtOrNull(index - 1)),
          )
          .toIList();
      return OverTheBoardGame(
        id: const StringId('otb_test'),
        steps: steps,
        initialSfen: null,
        status: GameStatus.started,
        meta: GameMeta(
          createdAt: DateTime.utc(2026),
          rated: false,
          variant: Variant.standard,
          perf: Perf.realTime,
          clock: clockMetaOf(clockConfig ?? const ClockConfig(300, increment: 3)),
        ),
      );
    }

    test('clocks are derived from the steps', () {
      final game = gameWith(
        clocks: const [
          Duration(minutes: 5, seconds: 1),
          Duration(minutes: 5, seconds: 2),
          Duration(minutes: 4, seconds: 55),
          Duration(minutes: 4, seconds: 50),
        ],
      );

      expect(game.clocks, const [
        Duration(minutes: 5, seconds: 1),
        Duration(minutes: 5, seconds: 2),
        Duration(minutes: 4, seconds: 55),
        Duration(minutes: 4, seconds: 50),
      ]);
      expect(game.moveTimes, const [
        Duration.zero,
        Duration.zero,
        Duration(seconds: 9),
        Duration(seconds: 15),
      ]);
    });

    test('clocks are null for a game played without a time control', () {
      final game = gameWith(
        clocks: const [null, null, null, null],
        clockConfig: const ClockConfig.infinite(),
      );

      expect(game.clocks, isNull);
      expect(game.moveTimes, isEmpty);
    });

    test('clocks are null when only some of the moves carry one', () {
      final game = gameWith(
        clocks: const [null, null, Duration(minutes: 4, seconds: 55), Duration(minutes: 4)],
      );

      expect(game.clocks, isNull);
    });

    test('step clocks survive a storage round trip', () {
      final game = gameWith(
        clocks: const [
          Duration(minutes: 5, seconds: 1),
          Duration(minutes: 5, seconds: 2),
          Duration(minutes: 4, seconds: 55),
          Duration(minutes: 4, seconds: 50, milliseconds: 120),
        ],
      );

      final restored = OverTheBoardGame.fromJson(
        jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>,
      );

      expect(restored.clocks, game.clocks);
    });

    test('a game saved before clocks were recorded still loads', () {
      final game = gameWith(clocks: const [null, null, null, null]);

      final restored = OverTheBoardGame.fromJson(
        jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>,
      );

      expect(restored.steps.length, game.steps.length);
      expect(restored.clocks, isNull);
    });
  });
}

const _clock = ClockConfig(120, increment: 1);

/// The beginning of a game, and the time left after each move in centiseconds.
const _moves =
    '7i7h 3a4b 8g8f 7a7b 7h8g 6c6d 2h6h 7c7d 8h7i 4a3b 6h9h 8a7c 8g7f 3c3d 1g1f 2b3c 7i8h '
    '8c8d 3i2h 8b8c 4i3h 4b3a 5g5f 9c9d 4g4f 7b6c 2h1g 2c2d 3g3f 1a1b 2g2f 9d9e 4f4e 6c7b '
    '7f8g 7c6e 1g2h 6e5g+ 3h3g 5g6g 8h7i 3a2b 1i1g 7b8a';
const _clocks = [
  12003,
  12003,
  11883,
  11811,
  11683,
  11379,
  11307,
  11163,
  11043,
  11043,
  10899,
  10707,
  10155,
  10483,
  10019,
  9995,
  9635,
  9923,
  8963,
  8603,
  7915,
  8283,
  7763,
  7459,
  7379,
  6083,
  6587,
  5819,
  6363,
  5651,
  6075,
  5507,
  5675,
  4803,
  5059,
  4515,
  4547,
  3555,
  3971,
  3411,
  3235,
  3123,
  3120,
  2742,
];

PlayableGame _playableGame(
  String moves, {
  String? initialSfen,
  RoundTestClock? clock,
  GameStatus status = .started,
  Side? winner,
}) => PlayableGame.fromServerJson(
  jsonDecode(
    makeRoundJson(
      const GameId('CCW6EEru'),
      moves,
      senteUserName: 'veloce',
      goteUserName: 'chabrot',
      initialSfen: initialSfen,
      clock: clock ?? roundTestClock(_clock),
      status: status,
      winner: winner,
      youAre: .sente,
      rated: true,
    ),
  ) as Map<String, dynamic>,
);

Map<String, dynamic> _exportedGameJson({
  required String moves,
  List<int>? clocks,
  Map<String, dynamic>? clock,
}) => {
  'id': 'CCW6EEru',
  'rated': true,
  'source': 'lobby',
  'variant': 'standard',
  'perf': 'realTime',
  'createdAt': 1706185945680,
  'lastMoveAt': 1706186170504,
  'status': 'resign',
  'players': {
    'sente': {
      'user': {'name': 'veloce', 'id': 'veloce'},
      'rating': 1789,
      'ratingDiff': 9,
    },
    'gote': {
      'user': {'name': 'chabrot', 'id': 'chabrot'},
      'rating': 1810,
      'ratingDiff': -9,
    },
  },
  'winner': 'sente',
  'moves': moves,
  'clocks': ?clocks,
  'clock': ?clock,
};
