import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n_en.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_stage_controller.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/view/learn/learn_screen.dart';
import 'package:lichess_mobile/src/view/learn/learn_stage_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final l10n = AppLocalizationsEnUs();

void main() {
  testWidgets('shows the intro, then completes a level and moves to the next one', (tester) async {
    final rook = learnStageByKey('rook')!;
    final app = await makeTestProviderScopeApp(tester, home: LearnStageScreen(stage: rook));
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text(l10n.learnRookIntro), findsOneWidget);
    await tester.tap(find.text(l10n.learnLetsGo));
    await tester.pump();

    expect(find.text(l10n.learnRookGoal), findsOneWidget);
    await playMove(tester, '5h', '5d');

    expect(
      boardHasPiece(tester, Square.parse('5d')!, const Piece(side: Side.sente, role: Role.rook)),
      isTrue,
    );
    expect(find.text(l10n.learnAwesome), findsOneWidget);

    // The score is saved as soon as the level is completed.
    final container = ProviderScope.containerOf(tester.element(find.byType(LearnStageScreen)));
    await tester.pump();
    expect(container.read(learnProgressProvider).value!.levelScore(rook, 0), 3);

    await tester.pump(kLearnNextLevelDelay);
    await tester.pumpAndSettle();
    expect(find.text(l10n.learnGrabAllTheStarsRemember), findsOneWidget);
    // The rook of the next level has to be dropped.
    expect(getBoardPieces(tester), isEmpty);
    await playDrop(tester, .sente, .rook, '3a');
    expect(
      boardHasPiece(tester, Square.parse('3a')!, const Piece(side: Side.sente, role: Role.rook)),
      isTrue,
    );
  });

  testWidgets('the opponent replies with its scripted moves', (tester) async {
    final setup = learnStageByKey('setup')!;
    final app = await makeTestProviderScopeApp(tester, home: LearnStageScreen(stage: setup));
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.learnLetsGo));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('3'),
      50.0,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)),
    );
    await tester.tap(find.text('3'));
    await tester.pump();
    const senteGold = Piece(side: Side.sente, role: Role.gold);
    const goteGold = Piece(side: Side.gote, role: Role.gold);
    await playDrop(tester, .sente, .gold, '6i');
    expect(boardHasPiece(tester, Square.parse('6i')!, senteGold), isTrue);
    expect(boardHasPiece(tester, Square.parse('4a')!, goteGold), isFalse);

    await tester.pump(kLearnOpponentMoveDelay);
    await tester.pumpAndSettle();
    expect(boardHasPiece(tester, Square.parse('4a')!, goteGold), isTrue);

    await playDrop(tester, .sente, .gold, '4i');
    await tester.pump(kLearnOpponentMoveDelay);
    await tester.pump();
    expect(find.text(l10n.learnGreatJob), findsOneWidget);

    await tester.pump(kLearnNextLevelDelay);
    await tester.pumpAndSettle();
  });

  testWidgets('a failed level can be retried', (tester) async {
    final capture = learnStageByKey('capture')!;
    final app = await makeTestProviderScopeApp(tester, home: LearnStageScreen(stage: capture));
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.learnLetsGo));
    await tester.pump();

    // Go to the second level, where the gold can be lost.
    await tester.tap(find.text('2'));
    await tester.pump();
    await playMove(tester, '5d', '5c');
    expect(find.text(l10n.learnPuzzleFailed), findsOneWidget);

    await tester.pump(kLearnFailureFollowUpDelay);
    await tester.pumpAndSettle();
    expect(getBoardPieces(tester)[Square.parse('5c')]?.side, Side.gote);

    await tester.tap(find.text(l10n.learnRetry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.learnPuzzleFailed), findsNothing);
    expect(
      boardHasPiece(tester, Square.parse('5d')!, const Piece(side: Side.sente, role: Role.gold)),
      isTrue,
    );
    expect(find.byType(Shogiboard), findsOneWidget);
  });

  testWidgets('the menu lists every stage and opens one', (tester) async {
    final app = await makeTestProviderScopeApp(tester, home: const LearnScreen());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text(l10n.learnProgressX('0%')), findsOneWidget);
    expect(find.text(l10n.learnTheRook), findsOneWidget);

    await tester.ensureVisible(find.text(l10n.learnTheRook));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.learnTheRook));
    await tester.pumpAndSettle();
    expect(find.byType(LearnStageScreen), findsOneWidget);
    expect(find.text(l10n.learnRookIntro), findsOneWidget);

    // Leave the screen so that no timer is pending at the end of the test.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(l10n.learnTheRook), findsOneWidget);
  });
}
