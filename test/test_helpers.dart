import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassScrollEdgeEffect;
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

const double _kTestScreenWidth = 390.0;
const double _kTestScreenHeight = 844.0;

const kTestSurfaces = [
  // https://www.browserstack.com/guide/common-screen-resolutions
  // phones
  Size(360, 800),
  Size(390, 844),
  Size(393, 873),
  Size(412, 915),
  Size(414, 896),
  Size(360, 780),
  // tablets
  Size(600, 1024),
  Size(810, 1080),
  Size(820, 1180),
  Size(1280, 800),
  Size(800, 1280),
  Size(601, 962),
  // folded motorola
  Size(564.7, 482.6),
  // pixel fold unfolded
  Size(701.0, 841.1),
  Size(841.1, 701.0),
];

/// iPhone 14 screen size.
const kTestSurfaceSize = Size(_kTestScreenWidth, _kTestScreenHeight);

const kPlatformVariant = TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS});

/// Checks that the bottom bar of a screen with an analysis layout floats over its tab view on iOS,
/// with thick glass buttons over the blurred bottom edge of the tab view.
///
/// Returns the bottom padding that the tab views must apply: the bar height on iOS, else 0.
double expectBottomBarOverTabView(WidgetTester tester) {
  final barRect = tester.getRect(find.byType(BottomBar));
  final tabViewBottom = tester.getBottomLeft(find.byType(TabBarView)).dy;
  final bottomEdgeEffect = find.byWidgetPredicate(
    (widget) => widget is GlassScrollEdgeEffect && widget.fadeBottom,
  );
  final thickGlassBar = find.ancestor(
    of: find.byType(BottomBar),
    matching: find.byType(ThickBottomBarGlass),
  );
  if (debugDefaultTargetPlatformOverride == TargetPlatform.iOS) {
    expect(tabViewBottom, greaterThan(barRect.top));
    expect(bottomEdgeEffect, findsOneWidget);
    expect(thickGlassBar, findsOneWidget);
    return barRect.height;
  } else {
    expect(tabViewBottom, barRect.top);
    expect(bottomEdgeEffect, findsNothing);
    expect(thickGlassBar, findsNothing);
    return 0.0;
  }
}

/// Mocks a surface with a given size.
class const TestSurface({required final Widget child, required final Size size, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: SizedBox(width: size.width, height: size.height, child: child),
    );
  }
}

/// Mocks an http response
Future<http.Response> mockResponse(
  String body,
  int code, {
  Map<String, String> headers = const {},
}) => Future.value(http.Response(body, code, headers: headers));

Future<void> meetsTapTargetGuideline(WidgetTester tester) async {
  if (debugDefaultTargetPlatformOverride == TargetPlatform.iOS) {
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  } else {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  }
}

/// Finds either an interactive [Shogiboard] or a [StaticShogiboard].
Finder _anyBoard() => find.byWidgetPredicate((w) => w is Shogiboard || w is StaticShogiboard);

/// Returns the pieces of the first [Shogiboard] or [StaticShogiboard] found in the widget tree.
///
/// Throws a [StateError] if no [PiecesPainter] is found.
Map<Square, Piece> getBoardPieces(WidgetTester tester) {
  for (final element
      in find.descendant(of: _anyBoard(), matching: find.byType(CustomPaint)).evaluate()) {
    final widget = element.widget as CustomPaint;
    if (widget.painter is PiecesPainter) {
      return (widget.painter! as PiecesPainter).pieces;
    }
  }
  throw StateError('PiecesPainter not found');
}

/// Returns the [HighlightsPainter] of the first [Shogiboard] or [StaticShogiboard] found in the widget tree.
///
/// Throws a [StateError] if no [HighlightsPainter] is found.
HighlightsPainter findBoardHighlightPainter(WidgetTester tester) {
  for (final element
      in find.descendant(of: _anyBoard(), matching: find.byType(CustomPaint)).evaluate()) {
    final widget = element.widget as CustomPaint;
    if (widget.painter is HighlightsPainter) {
      return widget.painter! as HighlightsPainter;
    }
  }
  throw StateError('HighlightsPainter not found');
}

/// Returns true if the board has [piece] at [square].
bool boardHasPiece(WidgetTester tester, Square square, Piece piece) {
  return getBoardPieces(tester)[square] == piece;
}

/// Returns the valid moves set currently highlighted on the interactive board.
Set<Square> getBoardValidMoves(WidgetTester tester) {
  return findBoardHighlightPainter(tester).interactionNotifier.moveDests;
}

/// Returns the square of the currently selected piece, or null if no piece is selected.
Square? getBoardSelectedSquare(WidgetTester tester) {
  return findBoardHighlightPainter(tester).interactionNotifier.selected;
}

/// Returns the last move currently highlighted on the board, or null if no last move is highlighted.
MoveOrDrop? getBoardLastMove(WidgetTester tester) {
  return findBoardHighlightPainter(tester).interactionNotifier.lastMove;
}

/// Returns true if the board has a premove highlight set for [move].
bool boardHasPremove(WidgetTester tester, MoveOrDrop move) {
  final p = findBoardHighlightPainter(tester);
  return p.interactionNotifier.premove != null &&
      switch (move) {
        NormalMove(:final from, :final to) =>
          p.interactionNotifier.premove!.squares.contains(from) &&
              p.interactionNotifier.premove!.squares.contains(to),
        DropMove(:final to) => p.interactionNotifier.premove!.to == to,
      };
}

/// Returns the offset of a square on a board defined by [boardRect].
Offset squareOffset(Square square, Rect boardRect, {Side orientation = Side.sente}) {
  final geometry = ShogiboardGeometry(
    dimensions: dimensions(Rule.shogi),
    width: boardRect.width,
    orientation: orientation,
  );
  return boardRect.topLeft + geometry.squareRect(square).center;
}

/// Plays a move on the board, from and to squares like `7g`.
///
/// If the move can promote the piece, the user must choose: see [choosePromotion].
Future<void> playMove(
  WidgetTester tester,
  String from,
  String to, {
  Rect? boardRect,
  Side orientation = Side.sente,
}) async {
  final rect = boardRect ?? tester.getRect(find.byType(Shogiboard));
  await tester.tapAt(squareOffset(Square.parse(from)!, rect, orientation: orientation));
  await tester.pump();
  await tester.tapAt(squareOffset(Square.parse(to)!, rect, orientation: orientation));
  await tester.pump();
}

/// Touches the promoted or the unpromoted piece shown over the destination [to] of a move.
Future<void> choosePromotion(
  WidgetTester tester,
  String to, {
  required bool promote,
  Side orientation = Side.sente,
}) async {
  final rect = tester.getRect(find.byType(Shogiboard));
  final square = Square.parse(to)!;
  final squareHeight = rect.height / dimensions(Rule.shogi).ranks;
  final promoted = squareOffset(square, rect, orientation: orientation);
  // The unpromoted piece is on the square nearer to the middle of the board.
  final direction = promoted.dy < rect.center.dy ? 1 : -1;
  await tester.tapAt(promote ? promoted : promoted.translate(0, direction * squareHeight));
  await tester.pump();
}

/// The center of the place of [role] in the hand of [side].
Offset handPieceOffset(WidgetTester tester, Side side, Role role, {Side orientation = Side.sente}) {
  final hand = find.byWidgetPredicate((widget) => widget is ShogiHand && widget.side == side);
  final rect = tester.getRect(hand);
  final roles = handRoles(Rule.shogi);
  final isHorizontal = rect.width > rect.height;
  // The strongest pieces are on the right, or next to the middle of the screen.
  final isReversed = isHorizontal || side != orientation;
  final index = isReversed ? roles.length - 1 - roles.indexOf(role) : roles.indexOf(role);
  final position = (index + 0.5) / roles.length;
  return isHorizontal
      ? Offset(rect.left + position * rect.width, rect.center.dy)
      : Offset(rect.center.dx, rect.top + position * rect.height);
}

/// Drops a piece of the hand of [side] on the square [to].
Future<void> playDrop(
  WidgetTester tester,
  Side side,
  Role role,
  String to, {
  Side orientation = Side.sente,
}) async {
  await tester.tapAt(handPieceOffset(tester, side, role, orientation: orientation));
  await tester.pump();
  final rect = tester.getRect(find.byType(Shogiboard));
  await tester.tapAt(squareOffset(Square.parse(to)!, rect, orientation: orientation));
  await tester.pump();
}

/// The center of [square] on the board editor.
Offset editorSquareOffset(WidgetTester tester, String square, {Side orientation = Side.sente}) =>
    squareOffset(
      Square.parse(square)!,
      tester.getRect(find.byType(ShogiboardEditor)),
      orientation: orientation,
    );

/// Drags a piece of the board editor from a square like `7g` to another one.
Future<void> dragEditorPiece(
  WidgetTester tester,
  String from,
  String to, {
  Side orientation = Side.sente,
}) async {
  final start = editorSquareOffset(tester, from, orientation: orientation);
  await tester.dragFrom(start, editorSquareOffset(tester, to, orientation: orientation) - start);
  await tester.pumpAndSettle();
}

void mockClipboard(String text) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (methodCall) async {
      if (methodCall.method == 'Clipboard.getData') {
        return {'text': text};
      }
      return null;
    },
  );
}

/// Finds widgets by their tooltip message.
///
/// [CommonFinders.byTooltip] cannot be used, because it only matches the [Tooltip] widget of the
/// Flutter material library, whereas the app renders the one of the `material_ui` package.
Finder _bottomBarButtonFinder(String label) =>
    find.byWidgetPredicate((widget) => widget is BottomBarButton && widget.label == label);

/// Checks that the buttons that go through the moves are the two rightmost ones of the [BottomBar].
void expectNavigationRightmost(WidgetTester tester) {
  final previous = tester.getRect(_bottomBarButtonFinder('Previous'));
  final next = tester.getRect(_bottomBarButtonFinder('Next'));
  expect(previous.right, lessThanOrEqualTo(next.left));
  for (final button in find.byType(BottomBarButton).evaluate()) {
    if (const ['Previous', 'Next'].contains((button.widget as BottomBarButton).label)) continue;
    expect(tester.getRect(find.byWidget(button.widget)).right, lessThanOrEqualTo(previous.left));
  }
}

Finder findByTooltip(String message, {bool skipOffstage = true}) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == message,
  description: 'tooltip "$message"',
  skipOffstage: skipOffstage,
);
