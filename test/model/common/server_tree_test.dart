import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';

const _start = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1';
const _afterP76 = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL w - 2';
const _afterP26 = 'lnsgkgsnl/1r5b1/ppppppppp/9/9/7P1/PPPPPPP1P/1B5R1/LNSGKGSNL w - 2';
const _afterP34 = 'lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL b - 3';

Map<String, dynamic> _node(int ply, String usi, String sfen, [Map<String, dynamic>? extra]) => {
  'ply': ply,
  'usi': usi,
  'sfen': sfen,
  'id': UsiCharPair.fromUsi(usi).toString(),
  'children': <dynamic>[],
  ...?extra,
};

void main() {
  test('path ids are those of scalashogi', () {
    // a = 35 + square, with squares counted from 1a by rows of 9
    expect(UsiCharPair.fromUsi('1a1b').toString(), String.fromCharCodes([35, 44]));
    expect(UsiCharPair.fromUsi('7g7f').toString(), String.fromCharCodes([95, 86]));
    // a promotion is the reversed pair, the second char of a drop is after those of the squares
    expect(UsiCharPair.fromUsi('7g7f+').toString(), String.fromCharCodes([86, 95]));
    expect(UsiCharPair.fromUsi('P*5e').a, String.fromCharCode(35 + 40));
    expect(UsiCharPair.fromUsi('P*5e').b.codeUnitAt(0), greaterThanOrEqualTo(35 + 81));
  });

  final variation = _node(1, '2g2f', _afterP26, {
    'comp': true,
    'eval': {'cp': 40},
  });
  final reply = _node(2, '3c3d', _afterP34, {
    'glyphs': [
      {'id': 2, 'symbol': '?', 'name': 'Mistake'},
    ],
  });
  Map<String, dynamic> first() => _node(1, '7g7f', _afterP76, {
    'eval': {'cp': 31, 'best': '2g2f'},
    'comments': [
      {
        'id': 'abcd',
        'text': 'Opens the diagonal',
        'by': {'id': 'wanderer', 'name': 'Wanderer'},
      },
    ],
    'clock': 30000,
  });

  void expectTree(Root root) {
    expect(root.mainline.map((node) => node.playedMove.usi), ['7g7f', '3c3d']);
    expect(root.children.map((node) => node.playedMove.usi), ['7g7f', '2g2f']);
    expect(root.children.last.isComputerVariation, isTrue);
    final node = root.children.first;
    expect(node.serverEval?.cp, 31);
    expect(node.clock, const Duration(minutes: 5));
    expect(node.annotations.comments.single.text, 'Opens the diagonal');
    expect(root.mainline.last.annotations.glyphs.single, Glyph.mistake);
    expect(
      root.nodeAt(UsiPath.fromUsiMoves(['7g7f', '3c3d'])).position.sfen.split(' ').first,
      _afterP34.split(' ').first,
    );
  }

  test('reads a nested tree', () {
    expectTree(
      Root.fromServerPick(
        pick({
          'ply': 0,
          'sfen': _start,
          'children': [
            {
              ...first(),
              'children': [reply],
            },
            variation,
          ],
        }),
      ),
    );
  });

  test('reads tree parts', () {
    expectTree(
      Root.fromServerPick(
        pick([
          {
            'ply': 0,
            'sfen': _start,
            'children': [variation],
          },
          first(),
          reply,
        ]),
      ),
    );
  });

  test('hides the variations of variations of variations', () {
    // The positions are those after the moves, whatever the server says.
    Map<String, dynamic> node(String usi, [List<Map<String, dynamic>> children = const []]) =>
        _node(0, usi, _start, {'children': children});

    final root = Root.fromServerPick(
      pick([
        {
          'ply': 0,
          'sfen': _start,
          'children': [
            node('2g2f', [
              node('3c3d'),
              node('8c8d', [
                node('7g7f'),
                node('9g9f', [node('1c1d')]),
              ]),
            ]),
          ],
        },
        node('7g7f'),
      ]),
    );

    final sideline = root.children.last;
    expect(sideline.playedMove.usi, '2g2f');
    expect(sideline.isCollapsed, isFalse);
    expect(sideline.children.map((node) => node.isCollapsed), [false, false]);
    expect(sideline.children.last.children.map((node) => node.isCollapsed), [true, true]);
  });
}
