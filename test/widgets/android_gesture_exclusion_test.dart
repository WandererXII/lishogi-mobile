import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/widgets/android_gesture_exclusion.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../test_provider_scope.dart';

const _channel = MethodChannel('mobile.lichess.org/gestures_exclusion');

final _interactiveParams = GameBoardParams.interactive(
  position: Variant.standard.initialPosition,
  playerSide: PlayerSide.sente,
  onMove: (_, {viaDragAndDrop}) {},
);

void main() {
  /// The rects sent to the platform, in physical pixels, for each call.
  late List<List<Rect>> sentPhysicalRects;

  setUp(() {
    debugSetGesturesExclusionSupported(true);
    sentPhysicalRects = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      (call) async {
        sentPhysicalRects.add([
          for (final rect in (call.arguments as List<Object?>).cast<Map<Object?, Object?>>())
            Rect.fromLTRB(
              (rect['left']! as int).toDouble(),
              (rect['top']! as int).toDouble(),
              (rect['right']! as int).toDouble(),
              (rect['bottom']! as int).toDouble(),
            ),
        ]);
        return null;
      },
    );
  });

  /// The rects sent to the platform for each call, in logical pixels.
  List<List<Rect>> sentRects(WidgetTester tester) {
    final ratio = MediaQuery.devicePixelRatioOf(tester.element(find.byType(Shogiboard)));
    return [
      for (final rects in sentPhysicalRects)
        [
          for (final r in rects)
            Rect.fromLTRB(r.left / ratio, r.top / ratio, r.right / ratio, r.bottom / ratio),
        ],
    ];
  }

  tearDown(() {
    debugSetGesturesExclusionSupported(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      null,
    );
  });

  Widget boardLayout(GameBoardParams boardParams) => GameLayout(
    orientation: Side.sente,
    boardParams: boardParams,
    topTable: const SizedBox(height: 100, child: Text('Top table')),
    bottomTable: const SizedBox(height: 100, child: Text('Bottom table')),
  );

  Future<void> pumpBoard(
    WidgetTester tester, {
    required GameBoardParams boardParams,
    bool isImmersiveMode = false,
    double sideMargin = 0,
  }) async {
    final app = await makeTestProviderScope(
      tester,
      child: MaterialApp(
        home: Scaffold(
          body: AndroidImmersiveModeWidget(
            enabled: isImmersiveMode,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: sideMargin),
              child: boardLayout(boardParams),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  /// The last rects sent to the platform, in logical pixels.
  List<Rect> lastSentRects(WidgetTester tester) => sentRects(tester).lastOrNull ?? const [];

  /// The rect of [square], on the first or last file, extended over the border of the board.
  Rect squareRect(WidgetTester tester, Square square) {
    final boardRect = tester.getRect(find.byType(Shogiboard));
    final geometry = tester.widget<Shogiboard>(find.byType(Shogiboard)).geometry;
    final border = Offset(geometry.borderWidth, geometry.borderWidth);
    final rect = geometry.squareRect(square).shift(boardRect.topLeft + border);
    return geometry.columnOf(square) == 0
        ? Rect.fromLTRB(boardRect.left, rect.top, rect.right, rect.bottom)
        : Rect.fromLTRB(rect.left, rect.top, boardRect.right, rect.bottom);
  }

  /// The squares of the 1st and 9th files with a piece of sente in the initial position.
  final senteEdgeSquares = ['9i', '9g', '1i', '1g'].map((name) => Square.parse(name)!);

  void expectRects(List<Rect> actual, List<Rect> expected) {
    expect(actual, hasLength(expected.length));
    for (final rect in expected) {
      expect(
        actual.any(
          (r) =>
              (r.left - rect.left).abs() < 1 &&
              (r.top - rect.top).abs() < 1 &&
              (r.right - rect.right).abs() < 1 &&
              (r.bottom - rect.bottom).abs() < 1,
        ),
        isTrue,
        reason: '$rect should be in $actual',
      );
    }
  }

  group('AndroidBoardGesturesExclusion', () {
    testWidgets('excludes the edge squares with a piece the player can drag', (tester) async {
      await pumpBoard(tester, boardParams: _interactiveParams);

      expectRects(lastSentRects(tester), [
        for (final square in senteEdgeSquares) squareRect(tester, square),
      ]);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('extends the excluded edge squares to the screen edges', (tester) async {
      await pumpBoard(tester, boardParams: _interactiveParams, sideMargin: 12);

      final boardRect = tester.getRect(find.byType(Shogiboard));
      expect(boardRect.left, greaterThanOrEqualTo(12));
      final screenWidth = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expectRects(lastSentRects(tester), [
        for (final square in [Square.parse('9i')!, Square.parse('9g')!])
          if (squareRect(tester, square) case final rect)
            Rect.fromLTRB(0, rect.top, rect.right, rect.bottom),
        for (final square in [Square.parse('1i')!, Square.parse('1g')!])
          if (squareRect(tester, square) case final rect)
            Rect.fromLTRB(rect.left, rect.top, screenWidth, rect.bottom),
      ]);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('updates the excluded squares when the position changes', (tester) async {
      await pumpBoard(tester, boardParams: _interactiveParams);

      await pumpBoard(
        tester,
        boardParams: GameBoardParams.interactive(
          position: Variant.standard.initialPosition.playUnchecked(MoveOrDrop.parse('9g9f')!),
          playerSide: PlayerSide.sente,
          onMove: (_, {viaDragAndDrop}) {},
        ),
      );

      expectRects(lastSentRects(tester), [
        for (final square in ['9i', '9f', '1i', '1g'].map((name) => Square.parse(name)!))
          squareRect(tester, square),
      ]);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('follows the zoom of the board', (tester) async {
      await pumpBoard(
        tester,
        boardParams: GameBoardParams.interactive(
          position: Variant.chushogi.initialPosition,
          playerSide: PlayerSide.sente,
          onMove: (_, {viaDragAndDrop}) {},
        ),
      );
      final before = lastSentRects(tester);
      final board = tester.getRect(find.byType(Shogiboard));

      final corner = board.bottomLeft - const Offset(-60, 60);
      final a = await tester.startGesture(corner - const Offset(20, 0), pointer: 11);
      final b = await tester.startGesture(corner + const Offset(20, 0), pointer: 12);
      await b.moveBy(const Offset(40, 0));
      await a.up();
      await b.up();
      await tester.pumpAndSettle();

      final rects = lastSentRects(tester);
      expect(rects, isNot(before));
      expect(rects, isNotEmpty);
      for (final rect in rects) {
        expect(board.inflate(1).contains(rect.topLeft), isTrue);
        expect(board.inflate(1).contains(rect.bottomRight), isTrue);
        expect(rect.left < board.left + 1 || rect.right > board.right - 1, isTrue);
      }
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('excludes the hand of the player when it has pieces', (tester) async {
      await pumpBoard(
        tester,
        boardParams: GameBoardParams.interactive(
          position: positionFromSfen('4k4/9/9/9/9/9/9/9/4K4 b Gg 1'),
          playerSide: PlayerSide.sente,
          onMove: (_, {viaDragAndDrop}) {},
        ),
        sideMargin: 12,
      );

      final hand = tester.getRect(
        find.byWidgetPredicate((widget) => widget is ShogiHand && widget.side == Side.sente),
      );
      final screenWidth = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expectRects(lastSentRects(tester), [
        Rect.fromLTRB(hand.left, hand.top, screenWidth, hand.bottom),
      ]);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('excludes nothing on a board that cannot be played on', (tester) async {
      await pumpBoard(
        tester,
        boardParams: GameBoardParams.readonly(position: Variant.standard.initialPosition),
      );

      expect(lastSentRects(tester), isEmpty);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('excludes the whole edge columns in immersive mode', (tester) async {
      await pumpBoard(tester, boardParams: _interactiveParams, isImmersiveMode: true);

      final boardRect = tester.getRect(find.byType(Shogiboard));
      final geometry = tester.widget<Shogiboard>(find.byType(Shogiboard)).geometry;
      final squareSize = geometry.squareWidth + geometry.borderWidth;
      expectRects(lastSentRects(tester), [
        Rect.fromLTRB(
          boardRect.left,
          boardRect.top - 10,
          boardRect.left + squareSize,
          boardRect.bottom,
        ),
        Rect.fromLTRB(
          boardRect.right - squareSize,
          boardRect.top - 10,
          boardRect.right,
          boardRect.bottom,
        ),
      ]);

      await pumpBoard(tester, boardParams: _interactiveParams);
      expect(lastSentRects(tester), hasLength(4), reason: 'back to the pieces squares');
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('excludes nothing on a board in a vertical scroll view', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        child: MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [SizedBox(height: 700, child: boardLayout(_interactiveParams))],
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(sentPhysicalRects, isEmpty);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('clears the rects when the board screen is covered or popped', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    appBar: AppBar(
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const Scaffold(body: Text('Covering screen')),
                            ),
                          ),
                          child: const Text('Cover'),
                        ),
                      ],
                    ),
                    body: boardLayout(_interactiveParams),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(lastSentRects(tester), hasLength(4));

      await tester.tap(find.text('Cover'));
      await tester.pumpAndSettle();
      expect(sentPhysicalRects.last, isEmpty, reason: 'covered screen');

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(lastSentRects(tester), hasLength(4), reason: 'visible again');

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.byType(Shogiboard), findsNothing);
      expect(sentPhysicalRects.last, isEmpty, reason: 'popped screen');
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('does nothing on iOS', (tester) async {
      await pumpBoard(tester, boardParams: _interactiveParams);

      expect(sentPhysicalRects, isEmpty);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  });
}
