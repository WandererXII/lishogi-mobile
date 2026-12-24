import 'dart:io';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/puzzle/example_data.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  /// Opens the next puzzle of a queue with [puzzles], without a network.
  Future<PuzzleBatchStorage> openPuzzles(WidgetTester tester, List<Puzzle> puzzles) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const PuzzleScreen(angle: PuzzleThemeKey.mix),
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(
            () => MockClient((_) async => throw const SocketException('No network')),
          ),
        ),
      },
    );
    await tester.pumpWidget(app);
    final container = ProviderScope.containerOf(tester.element(find.byType(PuzzleScreen)));
    final storage = await container.read(puzzleBatchStorageProvider.future);
    await storage.save(
      userId: fakeAuthUser.user.id,
      data: PuzzleBatch(solved: IList(const []), unsolved: IList(puzzles)),
    );
    container.invalidate(nextPuzzleProvider(PuzzleThemeKey.mix));
    await tester.pump(const Duration(seconds: 1));
    // The hint is not given at once.
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(Shogiboard), findsOneWidget);
    return storage;
  }

  // The highlight of the piece in hand used to take the place of the board among the children of the
  // stack: a second board was then attached to the same controller, or the only one detached from it.
  testWidgets('the hint of a drop leaves the board as it is', (tester) async {
    final storage = await openPuzzles(tester, [puzzle, makePuzzle(const PuzzleId('next0'))]);
    final board = tester.state(find.byType(Shogiboard));

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byIcon(Icons.lightbulb_outline));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(tester.state(find.byType(Shogiboard)), same(board));
    }

    await playDrop(tester, .gote, .gold, '5h', orientation: .gote);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.state(find.byType(Shogiboard)), same(board));
    expect(find.text('Success!'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    final batch = await storage.fetch(userId: fakeAuthUser.user.id);
    expect(batch!.solved, [PuzzleSolution(id: puzzle.puzzle.id, win: true, rated: false)]);
    expect(batch.unsolved.map((p) => p.puzzle.id), [const PuzzleId('next0')]);
  });
}
