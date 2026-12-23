import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';

import '../../tree_helpers.dart';

PlayedMove _move(String usi) => PlayedMove(MoveOrDrop.parse(usi)!);

void main() {
  group('Node', () {
    test('Root.fromMoves', () {
      final root = Root.fromMoves(Variant.standard.initialPosition, [
        MoveOrDrop.parse('7g7f')!,
        MoveOrDrop.parse('3c3d')!,
      ]);
      expect(root.position, equals(Variant.standard.initialPosition));
      expect(root.children.length, equals(1));
      final child = root.children.first;
      expect(child.id, equals(UsiCharPair.fromMove(MoveOrDrop.parse('7g7f')!)));
      expect(child.playedMove, equals(_move('7g7f')));
      expect(
        child.position.sfen,
        equals('lnsgkgsnl/1r5b1/ppppppppp/9/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL w - 2'),
      );
      expect(root.mainline.map((n) => n.playedMove.usi), ['7g7f', '3c3d']);
    });

    test('Root.fromMoves, long game', () {
      final moves = _longGame.split(' ').map((usi) => MoveOrDrop.parse(usi)!);
      final root = Root.fromMoves(Variant.standard.initialPosition, moves);
      expect(root.mainline.length, equals(91));
      expect(root.mainline.map((n) => n.playedMove.move), moves);
      expect(root.mainline.last.position.isCheckmate, isTrue);
    });

    test('Root.fromMoves stops at an illegal move', () {
      final root = Root.fromMoves(Variant.standard.initialPosition, [
        MoveOrDrop.parse('7g7f')!,
        MoveOrDrop.parse('P*5e')!,
        MoveOrDrop.parse('3c3d')!,
      ]);
      expect(root.mainline.map((n) => n.playedMove.usi), ['7g7f']);
    });

    test('tells which moves capture and give check', () {
      final root = treeFromText('7g7f 3c3d 8h2b+ 3a2b B*5e 2b3c 5e3c+');
      expect(root.mainline.map((n) => n.playedMove.isCapture), [
        false,
        false,
        true,
        true,
        false,
        false,
        true,
      ]);
      expect(root.mainline.map((n) => n.playedMove.isCheck), [...List.filled(6, false), true]);
    });

    test('variations', () {
      final root = treeFromText('7g7f 8c8d 2g2f 8d8e ( 3c3d 6g6f ( 7i7h ) ) 7i7h');
      expect(root.position, equals(Variant.standard.initialPosition));
      expect(root.children.length, equals(1));
      expect(root.mainline.length, equals(5));
      final nodeWithVariation = root.nodeAt(UsiPath.fromUsiMoves(['7g7f', '8c8d', '2g2f']));
      expect(nodeWithVariation.children.length, 2);
      expect(nodeWithVariation.children[1].playedMove.usi, equals('3c3d'));
      expect(nodeWithVariation.children[1].children.length, 2);
    });

    test('nodesOn', () {
      final root = treeFromText('7g7f 3c3d');
      final path = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      final nodeList = root.nodesOn(path).toList();
      expect(nodeList.length, equals(2));
      expect(nodeList[0], equals(root));
      expect(nodeList[1], equals(root.nodeAt(path) as Branch));
    });

    test('branchesOn, simple', () {
      final root = treeFromText('7g7f 3c3d');
      final path = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      final nodeList = root.branchesOn(path);
      expect(nodeList.length, equals(1));
      expect(nodeList.first, equals(root.nodeAt(path) as Branch));

      expect(nodeList.map((n) => n.view), root.view.branchesOn(path));
    });

    test('branchesOn, with variation', () {
      final root = treeFromText('7g7f 3c3d 2g2f');
      final move = MoveOrDrop.parse('6g6f')!;
      final (newPath, _) = root.addMoveAt(
        UsiPath.fromIds([UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('3c3d')].lock),
        move,
      );
      final newNode = root.nodeAt(newPath!);

      // mainline has not changed
      expect(root.mainline.length, equals(3));
      expect(root.mainline.last, equals(root.nodeAt(root.mainlinePath) as Branch));

      final nodeList = root.branchesOn(newPath);
      expect(nodeList.length, equals(3));
      expect(nodeList.last, equals(newNode));

      expect(nodeList.map((n) => n.view), root.view.branchesOn(newPath));
    });

    test('mainline', () {
      final root = treeFromText('7g7f 3c3d');
      final mainline = root.mainline;

      expect(mainline.length, equals(2));
      final list = mainline.toList();
      expect(list[0].playedMove, equals(_move('7g7f')));
      expect(list[1].playedMove, equals(_move('3c3d')));
    });

    test('isOnMainline', () {
      final root = treeFromText('7g7f 3c3d 2g2f');
      final path = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      expect(root.isOnMainline(path), isTrue);

      final move = MoveOrDrop.parse('6g6f')!;
      final (newPath, _) = root.addMoveAt(
        UsiPath.fromIds([UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('3c3d')].lock),
        move,
      );

      expect(root.isOnMainline(newPath!), isFalse);
    });

    test('add child', () {
      final root = Root(position: Variant.standard.initialPosition);
      final child = Branch(playedMove: _move('7g7f'), position: Variant.standard.initialPosition);
      root.addChild(child);
      expect(root.children.length, equals(1));
      expect(root.children.first, equals(child));
    });

    test('prepend child', () {
      final root = treeFromText('7g7f 3c3d');
      final child = Branch(playedMove: _move('6g6f'), position: Variant.standard.initialPosition);
      root.prependChild(child);
      expect(root.children.length, equals(2));
      expect(root.children.first, equals(child));
      expect(root.children.last.id, equals(UsiCharPair.fromUsi('7g7f')));
    });

    test('nodeAt', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = root.nodeAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));
      expect(branch, equals(root.children.first));
    });

    test('nodeAtOrNull', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = root.nodeAtOrNull(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));
      expect(branch, equals(root.children.first));

      final branch2 = root.nodeAtOrNull(UsiPath.fromId(UsiCharPair.fromUsi('6g6f')));
      expect(branch2, isNull);
    });

    test('branchAt from root', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = root.branchAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));
      expect(branch, equals(root.children.first));
    });

    test('branchAt from branch', () {
      final root = treeFromText('7g7f 3c3d 2g2f');
      final branch = root.branchAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));
      final branch2 = branch!.branchAt(UsiPath.fromId(UsiCharPair.fromUsi('3c3d')));
      expect(branch2, equals(branch.children.first));
    });

    test('updateAt', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = Branch(playedMove: _move('8c8d'), position: Variant.standard.initialPosition);

      final fromPath = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      final (nodePath, _) = root.addNodeAt(fromPath, branch);

      expect(root.branchesOn(nodePath!), equals([root.children.first, branch]));

      final eval = LocalEval(
        position: branch.position,
        searchTime: const Duration(seconds: 10),
        cp: 100,
        depth: 10,
        nodes: 1000,
        millis: 1000,
        pvs: IList([
          PvData(moves: IList(const ['7g7f'])),
        ]),
        threatMode: false,
      );

      final newNode = root.updateAt(nodePath, (node) {
        node.eval = eval;
      });

      expect(root.branchesOn(nodePath), equals([root.children.first, newNode!]));
    });

    test('updateAll', () {
      final root = treeFromText('7g7f 3c3d 2g2f');

      expect(root.mainline.map((n) => n.eval), equals([null, null, null]));

      final eval = LocalEval(
        position: root.position,
        searchTime: const Duration(seconds: 10),
        cp: 100,
        depth: 10,
        nodes: 1000,
        millis: 1000,
        pvs: IList([
          PvData(moves: IList(const ['7g7f'])),
        ]),
        threatMode: false,
      );

      root.updateAll((node) {
        node.eval = eval;
      });

      expect(root.mainline.map((n) => n.eval), equals([eval, eval, eval]));
    });

    test('addNodeAt', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = Branch(playedMove: _move('8c8d'), position: Variant.standard.initialPosition);
      final (newPath, isNewNode) = root.addNodeAt(
        UsiPath.fromId(UsiCharPair.fromUsi('7g7f')),
        branch,
      );

      expect(
        newPath,
        equals(UsiPath.fromIds(IList([UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('8c8d')]))),
      );

      expect(isNewNode, isTrue);

      final testNode = root.nodeAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));
      expect(testNode.children.length, equals(2));
      expect(testNode.children[1], equals(branch));
    });

    test('addNodeAt, prepend', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = Branch(playedMove: _move('8c8d'), position: Variant.standard.initialPosition);
      root.addNodeAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')), branch, prepend: true);

      final testNode = root.nodeAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));
      expect(testNode.children.length, equals(2));
      expect(testNode.children[0], equals(branch));
    });

    test('addNodeAt, with an existing node at path', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = Branch(playedMove: _move('3c3d'), position: Variant.standard.initialPosition);
      final (newPath, isNewNode) = root.addNodeAt(
        UsiPath.fromId(UsiCharPair.fromUsi('7g7f')),
        branch,
      );

      expect(
        newPath,
        equals(UsiPath.fromIds(IList([UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('3c3d')]))),
      );

      expect(isNewNode, isFalse);

      final testNode = root.nodeAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));

      // node is not replaced
      expect(testNode.children.length, equals(1));
      expect(testNode.children[0], isNot(branch));
    });

    test('addNodeAt, prepend duplicate move', () {
      final root = treeFromText('7g7f 3c3d');
      final newBranch = Branch(
        playedMove: _move('3c3d'),
        position: Variant.standard.initialPosition,
      );
      final pawnPath = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      final (newPath, isNewNode) = root.addNodeAt(pawnPath, newBranch, prepend: true);

      expect(isNewNode, isTrue);
      expect(newPath, equals(pawnPath + newBranch.id));

      final pawnNode = root.nodeAt(pawnPath);
      expect(pawnNode.children.length, equals(2));
      expect(pawnNode.children[0], equals(newBranch));
      expect(pawnNode.children[0].id, equals(UsiCharPair.fromUsi('3c3d')));
      expect(
        pawnNode.children[1].id,
        equals(UsiCharPair.disambiguated(UsiCharPair.fromUsi('3c3d'), 1)),
      );
    });

    test('addNodeAt, navigates to existing sibling even if only disambiguated id exists', () {
      const text = '7g7f ( 7g7f 3c3d ) 5c5d';
      final root = treeFromText(text);
      // Delete the mainline (7g7f 5c5d)
      root.deleteAt(UsiPath.fromId(root.children[0].id));
      expect(root.children.length, 1);
      final remainingDisambiguatedId = root.children[0].id;
      expect(
        remainingDisambiguatedId,
        equals(UsiCharPair.disambiguated(UsiCharPair.fromUsi('7g7f'), 1)),
      );

      // User plays '7g7f' (which has base ID)
      final branch = Branch(playedMove: _move('7g7f'), position: Variant.standard.initialPosition);
      final (newPath, isNewNode) = root.addNodeAt(UsiPath.empty, branch);

      expect(isNewNode, isFalse);
      expect(newPath, equals(UsiPath.fromId(remainingDisambiguatedId)));
      expect(root.children.length, 1);
    });

    test('addNodesAt', () {
      final root = treeFromText('7g7f 3c3d');
      final branch = Branch(playedMove: _move('8c8d'), position: Variant.standard.initialPosition);
      final branch2 = Branch(playedMove: _move('7a7b'), position: Variant.standard.initialPosition);
      root.addNodesAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')), [branch, branch2]);

      final testNode = root.nodeAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')));
      expect(testNode.children.length, equals(2));
      expect(testNode.children[1], equals(branch));
      expect(testNode.children[1].children[0], equals(branch2));
    });

    test('addMoveAt', () {
      final root = treeFromText('7g7f 3c3d');
      final move = MoveOrDrop.parse('6g6f')!;
      final path = UsiPath.fromIds([UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('3c3d')].lock);
      final currentPath = root.mainlinePath;
      final (newPath, _) = root.addMoveAt(path, move);
      expect(newPath, equals(currentPath + UsiCharPair.fromMove(move)));
      final newNode = root.branchAt(newPath!);
      expect(newNode?.position.ply, equals(3));
      expect(newNode?.playedMove, equals(PlayedMove(move)));
      expect(
        newNode?.position.sfen,
        equals('lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2PP5/PP2PPPPP/1B5R1/LNSGKGSNL w - 4'),
      );

      final testNode = root.nodeAt(path);
      expect(testNode.children.length, equals(1));
      expect(testNode.children.first.playedMove, equals(PlayedMove(move)));
      expect(
        testNode.children.first.position.sfen,
        equals('lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2PP5/PP2PPPPP/1B5R1/LNSGKGSNL w - 4'),
      );
    });

    test('addMovesAt', () {
      final root = treeFromText('7g7f 3c3d');
      final moves = [MoveOrDrop.parse('8c8d')!, MoveOrDrop.parse('6g6f')!];
      final newPath = root.addMovesAt(UsiPath.fromId(UsiCharPair.fromUsi('7g7f')), moves);

      expect(
        newPath,
        equals(
          UsiPath.fromIds([
            UsiCharPair.fromUsi('7g7f'),
            UsiCharPair.fromUsi('8c8d'),
            UsiCharPair.fromUsi('6g6f'),
          ]),
        ),
      );

      final lastNewNode = root.branchAt(newPath!)!;
      expect(lastNewNode.position.ply, 3);
      expect(lastNewNode.playedMove, _move('6g6f'));
      expect(
        lastNewNode.position.sfen,
        'lnsgkgsnl/1r5b1/p1ppppppp/1p7/9/2PP5/PP2PPPPP/1B5R1/LNSGKGSNL w - 4',
      );

      expect(root.children.first.children.length, 2);
    });

    test('deleteAt', () {
      final root = treeFromText('7g7f 3c3d 2g2f');
      final path = UsiPath.fromIds([UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('3c3d')]);
      root.deleteAt(path);
      expect(root.mainline.length, equals(1));
      expect(root.mainline.last, equals(root.children.first));
    });

    test('deleteAt, root element', () {
      final root = treeFromText('7g7f');
      final path = UsiPath.fromIds([UsiCharPair.fromUsi('7g7f')]);
      root.deleteAt(path);
      expect(root.mainline.length, equals(0));
    });

    test('deleteAt, duplicate sideline only deletes that specific variation', () {
      const text = '7g7f ( 7g7f 3c3d ) ( 7g7f 4c4d ) 5c5d';
      final root = treeFromText(text);
      expect(root.children.length, 3); // mainline (5c5d), sideline 1 (3c3d), sideline 2 (4c4d)

      final sideline1Id = root.children[1].id;
      final sideline2Id = root.children[2].id;

      // Delete sideline 1 (7g7f 3c3d)
      root.deleteAt(UsiPath.fromId(sideline1Id));

      // Mainline and sideline 2 remain
      expect(root.children.length, 2);
      expect(root.mainline.map((n) => n.playedMove.usi).toList(), equals(['7g7f', '5c5d']));
      expect(root.children[1].id, equals(sideline2Id));
      expect(root.children[1].children.first.playedMove.usi, equals('4c4d'));
    });

    test('deleteAt, mainline with duplicate sidelines leaves sidelines intact', () {
      const text = '7g7f ( 7g7f 3c3d ) ( 7g7f 4c4d ) 5c5d';
      final root = treeFromText(text);
      expect(root.children.length, 3);

      final mainlineId = root.children[0].id;
      final sideline1Id = root.children[1].id;
      final sideline2Id = root.children[2].id;

      // Delete the mainline (7g7f 5c5d)
      root.deleteAt(UsiPath.fromId(mainlineId));

      // The two sidelines remain, and the first sideline becomes the new mainline
      expect(root.children.length, 2);
      expect(root.children[0].id, equals(sideline1Id));
      expect(root.children[1].id, equals(sideline2Id));
      expect(root.mainline.map((n) => n.playedMove.usi).toList(), equals(['7g7f', '3c3d']));
    });

    test('promoteAt', () {
      const text = '7g7f 8c8d 2g2f 8d8e ( 3c3d 6g6f ( 7i7h ) ) 7i7h';
      final root = treeFromText(text);
      final path = UsiPath.fromUsiMoves(['7g7f', '8c8d', '2g2f', '3c3d']);
      expect(root.nodeAt(path), isNotNull);
      root.promoteAt(path, toMainline: false);
      expect(
        root.mainline.map((n) => n.playedMove.usi).toList(),
        equals(['7g7f', '8c8d', '2g2f', '3c3d', '6g6f']),
      );
      expect(treeToText(root), equals('7g7f 8c8d 2g2f 3c3d ( 8d8e 7i7h ) 6g6f ( 7i7h )'));
    });

    test('promoteAt, to mainline', () {
      const text = '7g7f 8c8d 2g2f 8d8e ( 3c3d 6g6f ( 7i7h ) ) 7i7h';
      final root = treeFromText(text);
      final path = UsiPath.fromUsiMoves(['7g7f', '8c8d', '2g2f', '3c3d', '7i7h']);
      expect(root.nodeAt(path), isNotNull);
      root.promoteAt(path, toMainline: true);
      expect(
        root.mainline.map((n) => n.playedMove.usi).toList(),
        equals(['7g7f', '8c8d', '2g2f', '3c3d', '7i7h']),
      );
      expect(treeToText(root), equals('7g7f 8c8d 2g2f 3c3d ( 8d8e 7i7h ) 7i7h ( 6g6f )'));
    });

    test('promoteAt, root node', () {
      const text = '7g7f ( 2g2f )';
      final root = treeFromText(text);
      final path = UsiPath.fromUsiMoves(['2g2f']);
      expect(root.nodeAt(path), isNotNull);
      root.promoteAt(path, toMainline: false);
      expect(root.mainline.map((n) => n.playedMove.usi).toList(), equals(['2g2f']));
      expect(treeToText(root), equals('2g2f ( 7g7f )'));
    });

    test('promoteAt, duplicate variation to mainline', () {
      const text = '7g7f ( 7g7f 3c3d 2g2f ) 5c5d';
      final root = treeFromText(text);
      expect(root.children.length, 2);

      final duplicateId = root.children[1].id;
      final replyId = root.children[1].children.first.id;
      final duplicatePath = UsiPath.fromIds([duplicateId, replyId]);

      expect(root.isOnMainline(duplicatePath), isFalse);

      // Promote the duplicate variation (7g7f 3c3d 2g2f) to mainline
      root.promoteAt(duplicatePath, toMainline: true);

      // The promoted line is now the mainline
      expect(root.mainline.map((n) => n.playedMove.usi).toList(), equals(['7g7f', '3c3d', '2g2f']));

      // isOnMainline now reports true for the promoted line
      expect(root.isOnMainline(duplicatePath), isTrue);

      // The text has the promoted line as mainline and old mainline in parens
      expect(treeToText(root), equals('7g7f ( 7g7f 5c5d ) 3c3d 2g2f'));
    });

    group('merge', () {
      final moves = _longGame.split(' ');

      Root archivedGame(int length, {String? variation}) {
        final root = treeFromText([...moves.take(length), ?variation].join(' '));
        for (final (index, node) in root.mainline.indexed) {
          node.clock = Duration(minutes: 60, seconds: -7 * index);
        }
        return root;
      }

      void expectSameMoves(Root root, Root other) {
        for (final [node1, node2] in IterableZip([root.mainline, other.mainline])) {
          expect(node1.playedMove, equals(node2.playedMove));
          expect(node1.position.sfen, equals(node2.position.sfen));
          expect(node1.clock, equals(node2.clock));
        }
      }

      test('add moves', () {
        final root = archivedGame(48);
        expect(root.mainline.length, equals(48));

        final root2 = archivedGame(50);
        expect(root2.mainline.length, equals(50));

        root2.merge(root);
        expect(root2.mainline.length, equals(50));
        expect(root2.mainline.last.playedMove.usi, equals('6f5f'));
        expectSameMoves(root, root2);
      });

      test('preserve variations', () {
        final root = archivedGame(52, variation: '( 6a5b 5h6h )');
        expect(root.mainline.length, equals(52));

        final root2 = archivedGame(59);
        expect(root2.mainline.length, equals(59));

        root2.merge(root);
        expect(root2.mainline.length, equals(59));
        expect(
          treeToText(root2),
          [...moves.take(52), '( 6a5b 5h6h )', ...moves.getRange(52, 59)].join(' '),
        );
        expectSameMoves(root, root2);
      });

      test('preserve evals', () {
        final root = archivedGame(59);
        expect(root.mainline.length, equals(59));
        final localEval = LocalEval(
          position: Variant.standard.initialPosition,
          depth: 22,
          nodes: 100000,
          pvs: IList<PvData>(),
          millis: 1230900,
          searchTime: const Duration(milliseconds: 1230900),
          cp: 23,
          threatMode: false,
        );
        root.mainline.last.eval = localEval;

        final root2 = archivedGame(79);
        root2.mainline.last.serverEval = const ExternalEval(cp: 117, mate: null, depth: 33);
        expect(root2.mainline.length, equals(79));

        root2.merge(root);
        expect(root2.mainline.length, equals(79));
        expectSameMoves(root, root2);

        // one new external eval
        expect(root2.mainline.where((n) => n.serverEval != null).length, equals(1));
        // one old local eval preseved
        expect(root2.mainline.where((node) => node.eval != null).length, equals(1));
        expect(
          root2.mainline.firstWhereOrNull((node) => node.eval != null)?.eval,
          equals(localEval),
        );
      });
    });

    group('makeUsiLine', () {
      final root = treeFromText('7g7f 3c3d ( 8c8d 2g2f ( 6g6f ) ) 2g2f 4c4d ( 8c8d ) 3i4h');

      test('main line, without the sidelines', () {
        expect(
          root.makeUsiLine(UsiPath.fromUsiMoves(['7g7f', '3c3d'])),
          'startpos moves 7g7f 3c3d 2g2f 4c4d 3i4h',
        );
      });

      test('variation, followed until its end', () {
        expect(
          root.makeUsiLine(UsiPath.fromUsiMoves(['7g7f', '8c8d'])),
          'startpos moves 7g7f 8c8d 2g2f',
        );
      });

      test('nested variation', () {
        final root = treeFromText('7g7f 3c3d ( 8c8d 2g2f ( 6g6f 8d8e ( 7c7d ) 8h7g ) ) 2g2f');
        expect(
          root.makeUsiLine(UsiPath.fromUsiMoves(['7g7f', '8c8d', '6g6f'])),
          'startpos moves 7g7f 8c8d 6g6f 8d8e 8h7g',
        );
      });

      test('from the root', () {
        expect(root.makeUsiLine(UsiPath.empty), 'startpos moves 7g7f 3c3d 2g2f 4c4d 3i4h');
      });

      test('starts with the SFEN of a custom position', () {
        const sfen = 'lnsgkgsnl/1r5b1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL b - 3';
        final root = treeFromText('2g2f 4c4d', sfen: sfen);
        expect(root.makeUsiLine(root.mainlinePath), 'sfen $sfen moves 2g2f 4c4d');
      });

      test('can be read again when gote moves first, in a handicap game', () {
        const sfen = 'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1';
        final root = treeFromText('3c3d 7g7f 4c4d', sfen: sfen);
        final line = root.makeUsiLine(root.mainlinePath);
        expect(line, 'sfen $sfen moves 3c3d 7g7f 4c4d');
        final parsed = UsiLine.parse(line);
        final replay = Root.fromMoves(parsed.position, parsed.moves);
        expect(replay.mainline.last.position.sfen, root.mainline.last.position.sfen);
      });

      test('keeps drops and promotions', () {
        final root = treeFromText('7g7f 3c3d 8h2b+ 3a2b B*5e');
        expect(root.makeUsiLine(root.mainlinePath), 'startpos moves 7g7f 3c3d 8h2b+ 3a2b B*5e');
      });

      test('is empty when there is no move to copy', () {
        expect(Root(position: Variant.standard.initialPosition).makeUsiLine(UsiPath.empty), '');
      });
    });
  });

  group('addMoveAt isUserAdded', () {
    test('isUserAdded is true when extending the mainline', () {
      // Simulates adding a move at the end of a Lishogi archived game
      final root = treeFromText('7g7f 3c3d');
      final mainlinePath = root.mainlinePath;
      final (newPath, _) = root.addMoveAt(
        mainlinePath,
        MoveOrDrop.parse('2g2f')!,
        isUserAdded: true,
      );
      final newBranch = root.branchAt(newPath!);
      expect(newBranch?.isUserAdded, isTrue);
    });

    test('isUserAdded is false when creating a sideline mid-game', () {
      // Simulates adding a sideline: the position already has a child (the game move)
      final root = treeFromText('7g7f 3c3d 2g2f');
      final afterFirst = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      final (newPath, _) = root.addMoveAt(afterFirst, MoveOrDrop.parse('8c8d')!, isUserAdded: true);
      final newBranch = root.branchAt(newPath!);
      expect(newBranch?.isUserAdded, isFalse);
    });

    test('isUserAdded is false when isUserAdded param is false', () {
      // Simulates an import: isUserAdded is never set to true
      final root = treeFromText('7g7f 3c3d');
      final mainlinePath = root.mainlinePath;
      final (newPath, _) = root.addMoveAt(mainlinePath, MoveOrDrop.parse('2g2f')!);
      final newBranch = root.branchAt(newPath!);
      expect(newBranch?.isUserAdded, isFalse);
    });

    test('isUserAdded is false when adding a move inside a sideline', () {
      // Simulates adding a second move within a sideline: the sideline path is not on mainline
      final root = treeFromText('7g7f 3c3d 2g2f');
      final afterFirst = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      final (sidelinePath, _) = root.addMoveAt(
        afterFirst,
        MoveOrDrop.parse('8c8d')!,
        isUserAdded: true,
      );
      final (newPath, _) = root.addMoveAt(sidelinePath!, MoveOrDrop.parse('2g2f')!);
      final newBranch = root.branchAt(newPath!);
      expect(newBranch?.isUserAdded, isFalse);
    });

    test('isUserAdded is true when prepend is true on mainline', () {
      // prepend=true counts as willBeMainline even when children already exist
      final root = treeFromText('7g7f 3c3d 2g2f');
      final afterSecond = UsiPath.fromIds(
        [UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('3c3d')].lock,
      );
      final (newPath, _) = root.addMoveAt(
        afterSecond,
        MoveOrDrop.parse('6g6f')!,
        prepend: true,
        isUserAdded: true,
      );
      final newBranch = root.branchAt(newPath!);
      expect(newBranch?.isUserAdded, isTrue);
    });

    test('isUserAdded is true when replace is true on mainline', () {
      // replace=true counts as willBeMainline even when children already exist
      final root = treeFromText('7g7f 3c3d 2g2f');
      final afterSecond = UsiPath.fromIds(
        [UsiCharPair.fromUsi('7g7f'), UsiCharPair.fromUsi('3c3d')].lock,
      );
      final (newPath, _) = root.addMoveAt(
        afterSecond,
        MoveOrDrop.parse('6g6f')!,
        replace: true,
        isUserAdded: true,
      );
      final newBranch = root.branchAt(newPath!);
      expect(newBranch?.isUserAdded, isTrue);
    });

    test('isUserAdded is false when prepend is true but not on mainline', () {
      // prepend=true does not override the isOnMainline check
      final root = treeFromText('7g7f 3c3d 2g2f');
      final afterFirst = UsiPath.fromId(UsiCharPair.fromUsi('7g7f'));
      final (sidelinePath, _) = root.addMoveAt(afterFirst, MoveOrDrop.parse('8c8d')!);
      final (newPath, _) = root.addMoveAt(
        sidelinePath!,
        MoveOrDrop.parse('2g2f')!,
        prepend: true,
        isUserAdded: true,
      );
      final newBranch = root.branchAt(newPath!);
      expect(newBranch?.isUserAdded, isFalse);
    });
  });

  group('ViewNode', () {
    test('mainline', () {
      const text = '7g7f 3c3d ( 8c8d 9g9f ) 9g9f';
      final root = treeFromText(text);
      final viewRoot = root.view;

      {
        final mainline = viewRoot.mainline;

        expect(mainline.length, equals(3));
        final list = mainline.toList();
        expect(list[0].playedMove, equals(_move('7g7f')));
        expect(list[1].playedMove, equals(_move('3c3d')));
        expect(list[2].playedMove, equals(_move('9g9f')));
      }

      {
        final childMainline = viewRoot.children.first.mainline;

        expect(childMainline.length, equals(2));
        final list = childMainline.toList();
        expect(list[0].playedMove, equals(_move('3c3d')));
        expect(list[1].playedMove, equals(_move('9g9f')));
      }
    });
  });
}

/// A game of 91 moves that ends with a checkmate by sente.
const _longGame =
    '7i7h 3a4b 8g8f 7a7b 7h8g 6c6d 2h6h 7c7d 8h7i 4a3b 6h9h 8a7c 8g7f 3c3d 1g1f 2b3c 7i8h 8c8d '
    '3i2h 8b8c 4i3h 4b3a 5g5f 9c9d 4g4f 7b6c 2h1g 2c2d 3g3f 1a1b 2g2f 9d9e 4f4e 6c7b 7f8g 7c6e '
    '1g2h 6e5g+ 3h3g 5g6g 8h7i 3a2b 1i1g 7b8a 1f1e 8c7c 3g2g 6g6f 9h7h 6f5f 6i5h 6a7a 5h6h 8a8b '
    '2i3g 7c6c 7i8h 6c6b 8g9h 3b2c 2h3i 6b3b 7h7i 8b8c 2g2h 9a9d 7i6i 7a6a 2h1h 3b6b 3i4h 7d7e '
    '1g1f 6b6c 1h1i 6c6b 9h8g 8c7d 6h5h 5f5e 8g7h 6b9b 6i6d 9b9a 6d7d 5e6f 7d7c+ 3c5e 7c5c P*5b '
    'S*4b';
