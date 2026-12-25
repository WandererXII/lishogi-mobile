import 'dart:math';

import 'package:dartshogi/dartshogi.dart';

import 'game.dart';
import 'http.dart';

/// An invented computer analysis: the evaluation wanders, with a mistake now and then.
class Analysis(Game game) {
  this {
    final random = Random(game.id.hashCode);
    var cp = 40;
    for (var i = 1; i < game.positions.length; i++) {
      final mover = game.positions[i - 1].turn;
      final loss = switch (random.nextInt(12)) {
        0 => 1100,
        1 => 600,
        2 => 330,
        _ => random.nextInt(60),
      };
      cp = (cp + (mover == .sente ? -loss : loss)).clamp(-3000, 3000);
      _evals.add(cp);
    }
  }

  /// The evaluation after each move, for sente.
  final _evals = <int>[];

  static double _chances(int cp) => 2 / (1 + exp(-0.0007 * cp)) - 1;

  int _before(int index) => index == 0 ? 40 : _evals[index - 1];

  String? _judgment(Game game, int index) {
    final side = game.positions[index].turn;
    final delta = _chances(_evals[index]) - _chances(_before(index));
    return switch (side == .sente ? -delta : delta) {
      >= .3 => 'blunder',
      >= .2 => 'mistake',
      >= .1 => 'inaccuracy',
      _ => null,
    };
  }

  /// A move that could have been played instead of the one at [index].
  String _best(Game game, int index) {
    final position = game.positions[index];
    final moves = legalMoves(position);
    return moves[index % moves.length].usi;
  }

  Json summary(Game game, Side side) {
    final indices = [
      for (var i = 0; i < _evals.length; i++)
        if (game.positions[i].turn == side) i,
    ];
    int count(String judgment) => indices.where((i) => _judgment(game, i) == judgment).length;
    final losses = indices.map((i) {
      final diff = _evals[i] - _before(i);
      return max(side == .sente ? -diff : diff, 0);
    });
    return {
      'inaccuracy': count('inaccuracy'),
      'mistake': count('mistake'),
      'blunder': count('blunder'),
      'acpl': losses.isEmpty ? 0 : losses.reduce((a, b) => a + b) ~/ losses.length,
    };
  }

  static String _name(String judgment) => '${judgment[0].toUpperCase()}${judgment.substring(1)}';

  /// The evaluations as in an exported game.
  List<Json> exportJson(Game game) => [
    for (final (i, cp) in _evals.indexed)
      {
        'eval': cp,
        if (_judgment(game, i) case final judgment?) ...{
          'best': _best(game, i),
          'variation': _best(game, i),
          'judgment': {
            'name': _name(judgment),
            'comment': '${_name(judgment)}. ${_best(game, i)} was best.',
          },
        },
      },
  ];

  Json summaryJson(Game game) => {
    'id': game.id,
    'sente': summary(game, .sente),
    'gote': summary(game, .gote),
  };

  Json roundJson(Game game) => {'summary': summaryJson(game), 'moves': exportJson(game)};

  /// The game as a tree, analysed up to the move [upTo].
  Json treeJson(Game game, {required int upTo}) {
    Json? node;
    for (var i = game.moves.length; i >= 0; i--) {
      final position = game.positions[i];
      final move = i == 0 ? null : game.moves[i - 1];
      final isAnalysed = i > 0 && i <= upTo;
      final judgment = isAnalysed ? _judgment(game, i - 1) : null;
      final best = judgment == null ? null : _best(game, i - 1);
      final ply = game.positions.first.ply + i;
      node = {
        'ply': ply,
        'sfen': makeSfen(position),
        if (move != null) ...{'id': scalashogiCharPair(move, position.rule), 'usi': move.usi},
        if (position.isCheck()) 'check': true,
        if (isAnalysed) 'eval': {'cp': _evals[i - 1], 'best': ?best},
        if (judgment != null) ...{
          'comments': [
            {
              'id': 'c$i',
              'text': 'i18n{$judgment;}i18n{dotSymbol;} i18n{bestMoveWasX;[usi:${ply - 1}.$best]}',
              'by': 'lishogi',
            },
          ],
          'glyphs': [
            switch (judgment) {
              'blunder' => {'id': 4, 'name': 'Blunder', 'symbol': '??'},
              'mistake' => {'id': 2, 'name': 'Mistake', 'symbol': '?'},
              _ => {'id': 6, 'name': 'Inaccuracy', 'symbol': '?!'},
            },
          ],
        },
        if (isAnalysed && i < game.timesLeft.length + 1) 'clock': game.timesLeft[i - 1].time,
        'children': [?node],
      };
    }
    return node!;
  }

  Json progressJson(Game game, {required int upTo}) => {
    'analysis': {...summaryJson(game), if (upTo < game.moves.length) 'partial': true},
    'tree': treeJson(game, upTo: upTo),
  };
}

/// The legal moves, those that have to promote written so.
List<MoveOrDrop> legalMoves(Position position) => [
  for (final MapEntry(key: from, value: dests) in position.allMoveDests().entries)
    for (final to in dests.squares) ...[
      for (final promotion in [true, false])
        if (NormalMove(from: from, to: to, promotion: promotion) case final move
            when promotion
                ? pieceCanPromote(
                    position.rule,
                    position.board.pieceAt(from)!,
                    from,
                    to,
                    position.board.pieceAt(to),
                  )
                : !pieceForcePromote(position.rule, position.board.pieceAt(from)!, to))
          move,
    ],
  for (final MapEntry(key: piece, value: dests) in position.allDropDests().entries)
    for (final to in dests.squares) DropMove(role: piece.role, to: to),
];

/// Evaluations of the first positions, as if others had analysed them.
Json? cloudEval(Json request) {
  const lines = {
    startSfen: [('7g7f 3c3d 2g2f 4c4d', 45), ('2g2f 8c8d 2f2e 8d8e', 38), ('5g5f 3c3d', -12)],
    'lnsgkgsnl/1r5b1/ppppppppp/9/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL w - 2': [
      ('3c3d 2g2f 4c4d', 45),
      ('8c8d 2g2f 8d8e', 52),
    ],
  };
  final sfen = '${request['sfen']}';
  final found = lines.entries.where((entry) => _board(entry.key) == _board(sfen)).firstOrNull;
  if (found == null) return null;
  return {
    'sfen': sfen,
    'path': request['path'],
    'knodes': 48000,
    'depth': 32,
    'pvs': [
      for (final (moves, cp) in found.value.take(int.tryParse('${request['mpv']}') ?? 1))
        {'moves': moves, 'cp': cp},
    ],
  };
}

/// The position, without the number of the move.
String _board(String sfen) => sfen.split(' ').take(3).join(' ');
