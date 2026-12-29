import 'dart:io' as io;
import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n_en.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_stage_controller.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/view/learn/learn_screen.dart';
import 'package:lichess_mobile/src/view/learn/learn_stage_screen.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final l10n = AppLocalizationsEnUs();

int _longestGoal(LearnStage stage) =>
    stage.levels.map((level) => level.goal(l10n).length).reduce(math.max);

/// The button of a level. The board shows numbers too, next to the pieces in hand.
Finder _level(int number) => find.widgetWithText(InkWell, '$number');

/// Loads the font of the app: the one of the tests is about twice as wide.
Future<void> _loadRoboto() async {
  final fonts = '${io.Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    loader.addFont(
      io.File('$fonts/Roboto-$weight.ttf')
          .readAsBytes()
          .then((bytes) => ByteData.sublistView(bytes)),
    );
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRoboto);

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

    await tester.tap(_level(3));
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

  testWidgets('the introduction begins with the look of the pieces, then the basics', (
    tester,
  ) async {
    final introduction = learnStageByKey('introduction')!;
    final app = await makeTestProviderScopeApp(tester, home: LearnStageScreen(stage: introduction));
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.learnLetsGo));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(LearnStageScreen)));
    expect(find.byType(Shogiboard), findsNothing);
    await tester.tap(find.text(StandardPieceSet.intlColored2d.label));
    await tester.tap(find.text(BoardTheme.natural.label));
    await tester.pumpAndSettle();
    final prefs = container.read(boardPreferencesProvider);
    expect(prefs.pieceSet, StandardPieceSet.intlColored2d);
    expect(prefs.boardTheme, BoardTheme.natural);

    await tester.tap(find.text(l10n.learnNext));
    await tester.pumpAndSettle();
    expect(container.read(learnProgressProvider).value!.levelScore(introduction, 0), 3);

    final level = introduction.levels[1];
    expect(find.text(level.goal(l10n)), findsOneWidget);
    await playMove(tester, '7g', '7f');
    await tester.pump(kLearnOpponentMoveDelay);
    await tester.pumpAndSettle();
    expect(find.text(level.nextGoals[0](l10n)), findsOneWidget);
    await playMove(tester, '7f', '7e');
    await tester.pump(kLearnOpponentMoveDelay);
    await tester.pumpAndSettle();
    expect(find.text(level.nextGoals[1](l10n)), findsOneWidget);
    await playDrop(tester, .sente, .gold, '5b');
    await tester.pump();
    expect(container.read(learnProgressProvider).value!.levelScore(introduction, 1), 3);
    await tester.pump(kLearnNextLevelDelay);
    await tester.pumpAndSettle();
    expect(find.text(introduction.levels[2].goal(l10n)), findsOneWidget);
  });

  testWidgets('the cards of all the stages have the same size, and so do their icons', (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const LearnScreen(),
      surfaceSize: const Size(412, 3000),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    final cards = find.byType(Card);
    expect(cards, findsNWidgets(learnStages.length));
    expect(cards.evaluate().map((e) => e.size).toSet(), hasLength(1));
    final icons = find.descendant(of: cards, matching: find.byType(LearnStageIcon));
    expect(icons.evaluate().map((e) => e.size).toSet(), hasLength(1));
  });

  testWidgets('a failed level can be retried', (tester) async {
    final capture = learnStageByKey('capture')!;
    final app = await makeTestProviderScopeApp(tester, home: LearnStageScreen(stage: capture));
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.learnLetsGo));
    await tester.pump();

    // Go to the second level, where the gold can be lost.
    await tester.tap(_level(2));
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

  for (final size in const [
    Size(360, 640),
    Size(412, 915),
    Size(800, 1280),
    Size(640, 360),
    Size(915, 412),
    Size(1280, 800),
  ]) {
    for (final textScale in [1.0, 1.3, 1.6, 2.0]) {
      testWidgets('the choice of the pieces fits at $size with a text scale of $textScale', (
        tester,
      ) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: LearnStageScreen(stage: learnStageByKey('introduction')!),
            ),
          ),
          surfaceSize: size,
        );
        final errors = <String>[];
        final onError = FlutterError.onError;
        FlutterError.onError = (details) => errors.add(details.exceptionAsString());
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(l10n.learnLetsGo));
        await tester.tap(find.text(l10n.learnLetsGo));
        await tester.pumpAndSettle();
        FlutterError.onError = onError;
        expect(errors, isEmpty);
        await tester.ensureVisible(find.text(l10n.learnNext));
        await tester.tap(find.text(l10n.learnNext));
        await tester.pumpAndSettle();
        expect(find.byType(Shogiboard), findsOneWidget);
      });
    }

    for (final textScale in [1.0, 1.3]) {
      testWidgets('everything fits without scrolling at $size with a text scale of $textScale', (
        tester,
      ) async {
        const insets = EdgeInsets.only(top: 24.0, bottom: 24.0);
        final longestText = learnStages.reduce(
          (a, b) => _longestGoal(a) >= _longestGoal(b) ? a : b,
        );
        final mostLevels = learnStages.reduce((a, b) => a.levels.length >= b.levels.length ? a : b);
        final errors = <String>[];
        for (final stage in {longestText, mostLevels}) {
          final app = await makeTestProviderScopeApp(
            tester,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  padding: insets,
                  viewPadding: insets,
                  textScaler: TextScaler.linear(textScale),
                ),
                child: LearnStageScreen(stage: stage),
              ),
            ),
            surfaceSize: size,
          );
          // The test scope ignores overflows, but nothing may overflow here.
          final onError = FlutterError.onError;
          FlutterError.onError = (details) => errors.add(details.exceptionAsString());
          await tester.pumpWidget(app);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text(l10n.learnLetsGo));
          await tester.tap(find.text(l10n.learnLetsGo));
          await tester.pumpAndSettle();

          final container = ProviderScope.containerOf(
            tester.element(find.byType(LearnStageScreen)),
          );
          final controller = container.read(learnStageControllerProvider(stage).notifier);
          final index = stage.levels.indexWhere(
            (level) => level.goal(l10n).length == _longestGoal(stage),
          );
          controller.goToLevel(index);
          // Not until settled: the opponent may play.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          FlutterError.onError = onError;
          expect(errors, isEmpty, reason: stage.key);
          final screen = Rect.fromLTRB(0, 24.0, size.width, size.height - 24.0);
          final board = tester.getRect(find.byType(BoardWidget));
          final goal = tester.getRect(find.text(stage.levels[index].goal(l10n)));
          final levels = [for (var i = 1; i <= stage.levels.length; i++) tester.getRect(_level(i))];
          for (final rect in [board, goal, ...levels]) {
            expect(screen.expandToInclude(rect), screen, reason: '${stage.key}: $rect');
          }
          for (final rect in [goal, ...levels]) {
            expect(board.overlaps(rect), isFalse, reason: '${stage.key}: $rect');
          }
          expect(levels.any(goal.overlaps), isFalse, reason: stage.key);
          final scrollable = tester.state<ScrollableState>(
            find.descendant(of: find.byType(LearnStageScreen), matching: find.byType(Scrollable)),
          );
          expect(scrollable.position.maxScrollExtent, 0.0, reason: stage.key);
          final square = tester.getSize(find.byType(Shogiboard)).width / 9;
          expect(square, greaterThan(24.0), reason: '${stage.key}: the width of a square');

          // Leave the screen so that no timer is pending.
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
        }
      });
    }
  }

  testWidgets('the menu lists every stage and opens one', (tester) async {
    final app = await makeTestProviderScopeApp(tester, home: const LearnScreen());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('0%'), findsOneWidget);
    // The first stage is also the next one to play.
    expect(find.text(l10n.learnTheIntroduction), findsNWidgets(3));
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
