import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:shogiground/shogiground.dart';

extension NodeShapeOnBoard on NodeShape {
  /// The shapes that show this one on a board.
  ///
  /// The board cannot draw over the hands: an arrow from a piece in hand is shown as this piece on
  /// the square where it goes, and a circle on a piece in hand is not shown.
  Iterable<Shape> toBoardShapes(PieceAssets pieceAssets) sync* {
    final color = (ShapeColor.values.asNameMap()[brush] ?? ShapeColor.green).color;
    switch ((orig, dest)) {
      case (SquareTarget(square: final from), SquareTarget(square: final to)) when from != to:
        yield Arrow(color: color, orig: from, dest: to);
        if (piece case final piece?) {
          yield PieceShape(orig: to, piece: piece, pieceAssets: pieceAssets, opacity: 0.75);
        }
      case (SquareTarget(:final square), _):
        yield Circle(color: color, orig: square);
        if (piece case final piece?) {
          yield PieceShape(orig: square, piece: piece, pieceAssets: pieceAssets, opacity: 0.75);
        }
      case (HandTarget(piece: final inHand), SquareTarget(:final square)):
        yield Circle(color: color, orig: square);
        yield PieceShape(orig: square, piece: inHand, pieceAssets: pieceAssets, opacity: 0.75);
      case (HandTarget(), HandTarget()):
        break;
    }
  }
}
