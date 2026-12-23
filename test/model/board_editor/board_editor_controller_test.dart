import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/board_editor/board_editor_controller.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:shogiground/shogiground.dart';

void main() {
  ProviderContainer makeContainer(BoardEditorControllerParams? params) {
    final container = ProviderContainer();
    final subscription = container.listen(boardEditorControllerProvider(params), (_, _) {});
    addTearDown(subscription.close);
    addTearDown(container.dispose);
    return container;
  }

  final provider = boardEditorControllerProvider(null);

  group('BoardEditorController', () {
    // Gote has two pawns on a file: the SFEN can be read, but the position it describes is illegal.
    const illegalPositionSfen = '4k4/9/4p4/4p4/9/9/4P4/4R4/4K4 b G2p 5';

    test('loads a SFEN whose position is illegal', () {
      final container = makeContainer(null);

      container.read(provider.notifier).loadSfen(illegalPositionSfen);

      final state = container.read(provider);
      expect(state.pieces, readBoardSfen(Rule.shogi, illegalPositionSfen).lock);
      expect(state.hands.sente.countOf(Role.gold), 1);
      expect(state.hands.gote.countOf(Role.pawn), 2);
      expect(state.sideToPlay, Side.sente);
      expect(state.moveNumber, 5);
      expect(state.sfen, illegalPositionSfen);
      // The position is still not playable, so it cannot be analyzed.
      expect(state.position, isNull);
    });

    test('opens with an initial SFEN whose position is illegal', () {
      const params = (
        initialVariant: Variant.standard,
        initialSfen: illegalPositionSfen,
        initialOrientation: null,
      );
      final container = makeContainer(params);

      expect(container.read(boardEditorControllerProvider(params)).sfen, illegalPositionSfen);
    });

    test('keeps what a SFEN does not have', () {
      final container = makeContainer(null);
      container.read(provider.notifier)
        ..loadSfen('4k4/9/9/9/9/9/9/9/4K4 w G2p 5')
        ..loadSfen('4k4/9/9/9/4P4/9/9/9/4K4');

      expect(container.read(provider).sfen, '4k4/9/9/9/4P4/9/9/9/4K4 w G2p 5');
    });

    test('an invalid SFEN changes nothing', () {
      final container = makeContainer(null);

      expect(() => container.read(provider.notifier).loadSfen('nonsense'), throwsA(anything));
      expect(container.read(provider).sfen, kInitialSfen);
    });

    test('puts captured pieces in hand, without their promotion', () {
      final container = makeContainer(null);
      final notifier = container.read(provider.notifier)..clearBoard();
      notifier
        ..addToHand(const Piece(side: Side.sente, role: Role.dragon))
        ..addToHand(const Piece(side: Side.sente, role: Role.tokin))
        ..addToHand(const Piece(side: Side.sente, role: Role.pawn))
        ..addToHand(const Piece(side: Side.gote, role: Role.gold))
        // kings are never held
        ..addToHand(const Piece(side: Side.gote, role: Role.king));
      expect(container.read(provider).sfen, '9/9/9/9/9/9/9/9/9 b R2Pg 1');

      notifier
        ..removeFromHand(const Piece(side: Side.sente, role: Role.pawn))
        // not held
        ..removeFromHand(const Piece(side: Side.sente, role: Role.silver));
      expect(container.read(provider).sfen, '9/9/9/9/9/9/9/9/9 b RPg 1');
    });

    test('gives the rest of the pieces to gote, as in tsume', () {
      final container = makeContainer(null);
      container.read(provider.notifier)
        ..loadSfen('4k4/9/4P4/9/9/9/9/9/9 b G 1')
        ..fillGoteHand();

      expect(container.read(provider).sfen, '4k4/9/4P4/9/9/9/9/9/9 b G2r2b3g4s4n4l17p 1');
      // tsume have no king of sente, and can be analyzed
      expect(container.read(provider).position, isNotNull);
    });

    test('a position without any king is not playable', () {
      final container = makeContainer(null);
      container.read(provider.notifier).loadSfen('9/9/4P4/9/9/9/9/9/9 b G 1');

      expect(container.read(provider).position, isNull);
    });
  });
}
