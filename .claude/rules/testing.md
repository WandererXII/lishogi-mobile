---
paths:
  - "test/**/*.dart"
---

# Tests

## Mock HTTP, not providers

Override `httpClientFactoryProvider`, never a network provider:

```dart
overrides: {
  httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
    return FakeHttpClientFactory(
      () => MockClient((request) async {
        if (request.url.path == '/api/puzzle/daily') {
          return http.Response(mockDailyPuzzleResponse, 200);
        }
        return http.Response('', 404);
      }),
    );
  }),
},
```

- Why: an overridden `FutureProvider.autoDispose` skips the `keepAlive()` of
  `ref.withClientCacheFor`, so it can be disposed before its future resolves (the test silently
  fails, e.g. navigation never happens), and the provider's own logic goes untested.
- Overriding a non-network provider (a repository backed by a mock, a service without HTTP) is
  fine.

## Shogiboard

Pieces and highlights are drawn by `CustomPainter`s: never look for them with `find.byKey`. Use the
helpers in `test/test_helpers.dart`. Squares are written in USI (`'7g'`):

```dart
getBoardPieces(tester)                                 // Map<Square, Piece>
boardHasPiece(tester, Square.parse('7f')!, const Piece(side: Side.sente, role: Role.pawn))
getBoardLastMove(tester)                               // MoveOrDrop?
boardHasPremove(tester, MoveOrDrop.parse('B*5e')!)     // premoves and predrops
await playMove(tester, '7g', '7f');                    // add `orientation: .gote` on a flipped board
await playDrop(tester, .sente, .pawn, '5e');           // taps the piece in hand, then the square
await choosePromotion(tester, '2b', promote: true);    // answers the promotion dialog
squareOffset(square, tester.getRect(find.byType(Shogiboard))) // to tap/move at a square
handPieceOffset(...)                                   // to tap/drag from a hand
```

For the board editor use `editorSquareOffset` and `dragEditorPiece`, and read the pieces on
`tester.widget<ShogiboardEditor>(find.byType(ShogiboardEditor))`.

## Shogi test data

- Never guess a position, a SFEN or a move: derive them by playing USI moves with dartshogi.
  `test/example_data.dart` has `makeSteps(moves)`, `makeStepsFrom(sfen, moves)`,
  `generateExportedGames` and `kYaguraMoves`, a quiet legal opening.
- Payloads have the shape lishogi sends, see `docs/port/SERVER_ENDPOINTS.md` and the `JsonView`s
  of the server, not the shape that makes the parser happy.
- A game is fetched with `GET /:fullId`, then the socket only sends events. Build that round with
  `makeRoundJson` (`test/model/game/round_example_data.dart`), its clock with
  `roundTestClock(const ClockConfig(60, byoyomi: 10, periods: 2), ...)`. In
  `test/view/game/game_screen_test.dart`, `moveEvent` builds a `usi` event and `reloadTestGame`
  changes the game on the server, then makes the app fetch it again.
- Puzzles: `test/model/puzzle/example_data.dart`. Analysis and study trees:
  `test/tree_helpers.dart`.
- Engine fakes (`test/model/engine/fake_engine.dart`) give scores from the point of view of the
  side to move, as the engine does.

## iOS liquid glass

- `GlassTabBar` renders each tab label twice: expect them with `findsWidgets`.
- A pushed screen's app bar button is in the tree twice (a placeholder in the route and the pinned
  copy): tap and expect it with `.hitTestable()`.
- `pump()` once more after a screen's app bar actions change (the pinned copy is redrawn a frame
  later).
- Accessibility checks can't reach custom bar items
  (https://github.com/sdegenaar/liquid_glass_widgets/issues/432): the puzzle and storm a11y tests
  run on Android only until it is fixed.

## Timers

Use `FakeAsync` for tests involving timers and microtasks.
