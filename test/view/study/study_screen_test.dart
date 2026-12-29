import 'dart:async';
import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_preferences.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/view/study/study_screen.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/variations_bar.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassNavigationShell;
import 'package:material_ui/material_ui.dart' show Icons, TabBarView, TextButton;
import 'package:mocktail/mocktail.dart';
import 'package:shogiground/shogiground.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import '../../tree_helpers.dart';

class MockStudyRepository() extends Mock implements StudyRepository;

const testId = StudyId('test-id');

const sentePawn = Piece(side: Side.sente, role: Role.pawn);
const gotePawn = Piece(side: Side.gote, role: Role.pawn);

StudyChapter makeChapter({
  required StudyChapterId id,
  Side orientation = Side.sente,
  bool gamebook = false,
  StudyChapterFeatures? features,
  Map<String, String> tags = const {},
}) {
  return StudyChapter(
    id: id,
    setup: StudyChapterSetup(gameId: null, orientation: orientation, variant: Variant.standard),
    conceal: null,
    features: features ?? (computer: false),
    gamebook: gamebook,
    practise: false,
    tags: tags.lock,
  );
}

Study makeStudy({
  StudyChapter? chapter,
  IList<StudyChapterMeta>? chapters,
  IMap<UserId, StudyMember>? members,
}) {
  final effectiveChapter = chapter ?? makeChapter(id: const StudyChapterId('1'));
  return Study(
    id: testId,
    name: '',
    liked: false,
    likes: 0,
    ownerId: null,
    features: (cloneable: false, chat: false, sticky: false),
    topics: const IList.empty(),
    chapters: chapters ?? IList([StudyChapterMeta(id: effectiveChapter.id, name: '')]),
    chapter: effectiveChapter,
    members:
        members ??
        IMap(const {
          UserId(''): StudyMember(
            user: LightUser(id: UserId(''), name: ''),
            role: '',
          ),
        }),
  );
}

/// The answer of the server for a [study] whose chapter has the moves of [tree], as
/// [treeFromText] reads them.
StudyData makeStudyData(Study study, String tree, {String? sfen}) => StudyData(
  study: study,
  tree: treeFromText(tree, sfen: sfen),
);

void main() {
  group('Study screen', () {
    testWidgets('shows checkmate on the king only in the variation that mates', (tester) async {
      final mockRepository = MockStudyRepository();
      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async =>
            makeStudyData(makeStudy(), 'G*6b ( G*5b )', sfen: '4k4/9/4P4/9/9/9/9/9/4K4 b G 1'),
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      final checkmate = find.image(const AssetImage('assets/images/board-glyphs/mate.webp'));
      final variations = find.byType(VariationsBar);
      expect(checkmate, findsNothing);
      await tester.tap(find.descendant(of: variations, matching: find.text('G*52')));
      await tester.pumpAndSettle();
      expect(checkmate, findsOneWidget);
      final glyphs = tester
          .widget<Shogiboard>(find.byType(Shogiboard))
          .shapes
          .whereType<CustomShape>();
      expect(glyphs.map((shape) => shape.orig), [Square.parse('5a')]);
      await tester.tap(find.byKey(const ValueKey('goto-previous')));
      await tester.pumpAndSettle();
      expect(checkmate, findsNothing);
    });

    testWidgets('Displays moves and comments', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();

      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(makeStudy(), '{root comment} 7g7f {wow} 3c3d {such shogi}'),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
        defaultPreferences: {
          PrefCategory.study.storageKey: jsonEncode(
            StudyPrefs.defaults.copyWith(inlineNotation: true).toJson(),
          ),
          PrefCategory.engineEvaluation.storageKey: jsonEncode(
            EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
          ),
        },
      );
      await tester.pumpWidget(app);

      // Wait for study to load
      await tester.pumpAndSettle();

      expect(find.text('root comment'), findsOneWidget);
      expect(find.text('1. P-76'), findsOneWidget);
      expect(find.textContaining('wow'), findsOneWidget);
      expect(find.textContaining('P-34'), findsOneWidget);
      expect(find.textContaining('such shogi'), findsOneWidget);

      final buttons = tester.widgetList<BottomBarButton>(find.byType(BottomBarButton)).toList();
      expect(buttons, hasLength(lessThanOrEqualTo(5)));
      expect(buttons.first.icon, Icons.menu);
      expect(buttons.last.icon, CupertinoIcons.chevron_forward);
    });

    testWidgets(
      'keeps the pinned app bar once loaded',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (WidgetTester tester) async {
        final mockRepository = MockStudyRepository();
        final study = Completer<StudyData>();
        when(() => mockRepository.getStudy(id: testId)).thenAnswer((_) => study.future);

        final app = await makeTestProviderScopeApp(
          tester,
          home: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(StudyScreen.buildRoute((id: testId, initialChapter: null))),
                child: const Text('Open study'),
              ),
            ),
          ),
          overrides: {
            studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
          },
        );
        await tester.pumpWidget(app);
        await tester.tap(find.text('Open study'));
        // The loading shimmer never settles: waits for the push transition.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // The study is loaded after the route is shown.
        study.complete(makeStudyData(makeStudy(), '7g7f 3c3d'));
        await tester.pumpAndSettle();

        // The shell still draws the bar buttons of the route above the navigator.
        final context = tester.element(find.byType(StudyScreen));
        expect(GlassNavigationShell.maybeOf(context)!.isHoisting(ModalRoute.of(context)!), isTrue);
      },
    );

    testWidgets('the bottom bar floats over the tab view on iOS only', variant: kPlatformVariant, (
      WidgetTester tester,
    ) async {
      final mockRepository = MockStudyRepository();

      when(() => mockRepository.getStudy(id: testId))
          .thenAnswer((_) async => makeStudyData(makeStudy(), '7g7f 3c3d'));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final bottomInset = expectBottomBarOverTabView(tester);
      // The moves scroll under the bar.
      expect(
        tester
            .widget<SliverPadding>(
              find.descendant(of: find.byType(TabBarView), matching: find.byType(SliverPadding)),
            )
            .padding,
        EdgeInsets.only(bottom: bottomInset),
      );
    });

    testWidgets(
      'the gamebook comment scrolls under the floating bottom bar on iOS',
      variant: kPlatformVariant,
      (WidgetTester tester) async {
        final mockRepository = MockStudyRepository();
        when(() => mockRepository.getStudy(id: testId)).thenAnswer(
          (_) async => makeStudyData(
            makeStudy(chapter: makeChapter(id: const StudyChapterId('1'), gamebook: true)),
            '{A long introduction} 7g7f 3c3d',
          ),
        );

        final app = await makeTestProviderScopeApp(
          tester,
          home: const StudyScreen(options: (id: testId, initialChapter: null)),
          overrides: {
            studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
          },
        );
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        final bottomInset = expectBottomBarOverTabView(tester);
        expect(
          tester
              .widget<SingleChildScrollView>(
                find.ancestor(
                  of: find.text('A long introduction', findRichText: true),
                  matching: find.byType(SingleChildScrollView),
                ),
              )
              .padding,
          EdgeInsets.only(bottom: 16.0 + bottomInset),
        );
      },
    );

    testWidgets('Switch between chapters', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();

      final studyChapter1 = makeStudy(
        chapter: makeChapter(id: const StudyChapterId('1'), features: (computer: false)),
        chapters: IList(const [
          StudyChapterMeta(id: StudyChapterId('1'), name: 'Chapter 1'),
          StudyChapterMeta(id: StudyChapterId('2'), name: 'Chapter 2'),
        ]),
      );

      final studyChapter2 = studyChapter1.copyWith(
        chapter: makeChapter(id: const StudyChapterId('2'), features: (computer: false)),
      );

      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(studyChapter1, '{moves 1} 7g7f {wow} 3c3d {such shogi}'),
      );
      when(() => mockRepository.getStudy(id: testId, chapterId: const StudyChapterId('1')))
          .thenAnswer(
            (_) async => makeStudyData(studyChapter1, '{moves 1} 7g7f {wow} 3c3d {such shogi}'),
          );
      when(() => mockRepository.getStudy(id: testId, chapterId: const StudyChapterId('2')))
          .thenAnswer(
            (_) async => makeStudyData(studyChapter2, '{moves 2} 7g7f {wow} 3c3d {such shogi}'),
          );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);
      // Wait for study to load
      await tester.pumpAndSettle();

      expect(find.text('1. Chapter 1'), findsOneWidget);
      expect(find.text('2. Chapter 2'), findsNothing);

      expect(find.text('moves 1'), findsOneWidget);
      expect(find.text('moves 2'), findsNothing);

      // Open chapter selection dialog
      await tester.tap(findByTooltip('2 Chapters'));
      // Wait for dialog to open
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(Scrollable),
          matching: find.text('1 Chapter 1', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(Scrollable),
          matching: find.text('2 Chapter 2', findRichText: true),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('2 Chapter 2', findRichText: true));
      // Wait for chapter to load
      await tester.pumpAndSettle();

      expect(find.text('1. Chapter 1'), findsNothing);
      expect(find.text('2. Chapter 2'), findsOneWidget);

      expect(find.textContaining('moves 1'), findsNothing);
      expect(find.textContaining('moves 2'), findsOneWidget);
    });

    testWidgets('Loads initial chapter if given', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();

      final studyChapter1 = makeStudy(
        chapter: makeChapter(id: const StudyChapterId('1')),
        chapters: IList(const [
          StudyChapterMeta(id: StudyChapterId('1'), name: 'Chapter 1'),
          StudyChapterMeta(id: StudyChapterId('2'), name: 'Chapter 2'),
        ]),
      );

      final studyChapter2 = studyChapter1.copyWith(
        chapter: makeChapter(id: const StudyChapterId('2')),
      );

      when(() => mockRepository.getStudy(id: testId, chapterId: const StudyChapterId('2')))
          .thenAnswer((_) async => makeStudyData(studyChapter2, '{moves 2}'));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: StudyChapterId('2'))),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);
      // Wait for study to load
      await tester.pumpAndSettle();

      expect(find.text('1. Chapter 1'), findsNothing);
      expect(find.text('2. Chapter 2'), findsOneWidget);

      expect(find.text('moves 1'), findsNothing);
      expect(find.text('moves 2'), findsOneWidget);
    });

    testWidgets('Can play moves for both sides', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();
      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(id: const StudyChapterId('1'), orientation: Side.gote),
          ),
          '',
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
        defaultPreferences: {
          PrefCategory.study.storageKey: jsonEncode(
            StudyPrefs.defaults.copyWith(inlineNotation: true).toJson(),
          ),
          PrefCategory.engineEvaluation.storageKey: jsonEncode(
            EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
          ),
        },
      );
      await tester.pumpWidget(app);
      // Wait for study to load
      await tester.pumpAndSettle();

      await playMove(tester, '7g', '7f', orientation: Side.gote);

      expect(boardHasPiece(tester, Square.parse('7g')!, sentePawn), isFalse);
      expect(boardHasPiece(tester, Square.parse('7f')!, sentePawn), isTrue);

      await playMove(tester, '3c', '3d', orientation: Side.gote);

      expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isTrue);
      expect(boardHasPiece(tester, Square.parse('3c')!, gotePawn), isFalse);

      expect(find.text('1. P-76'), findsOneWidget);
      expect(find.text('2. P-34'), findsOneWidget);
    });
    testWidgets('Variations bar displays variations and can be tapped', (
      WidgetTester tester,
    ) async {
      final mockRepository = MockStudyRepository();

      // Return a study that branches after 7g7f: 3c3d and 8c8d
      when(() => mockRepository.getStudy(id: testId))
          .thenAnswer((_) async => makeStudyData(makeStudy(), '7g7f 3c3d ( 8c8d )'));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
        defaultPreferences: {
          PrefCategory.study.storageKey: jsonEncode(
            StudyPrefs.defaults.copyWith(inlineNotation: true).toJson(),
          ),
          PrefCategory.engineEvaluation.storageKey: jsonEncode(
            EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Jump to 1. P-76
      await tester.tap(find.textContaining('P-76'));
      await tester.pump();

      // The variations bar should now display both moves
      expect(find.byType(VariationsBar), findsOneWidget);

      // Look for them specifically inside the VariationsBar
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-34')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-84')),
        findsOneWidget,
      );

      // Tap the second variation inside the VariationsBar widget
      await tester.tap(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('P-84')),
      );

      await tester.pump();

      // Verify a gote pawn is placed on 8d
      expect(boardHasPiece(tester, Square.parse('8d')!, gotePawn), isTrue);
    });

    testWidgets('Can flip the board', (tester) async {
      final mockRepository = MockStudyRepository();
      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(id: const StudyChapterId('1'), orientation: Side.sente),
          ),
          '',
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);
      // Wait for study to load
      await tester.pumpAndSettle();

      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).orientation, Side.sente);

      await tester.tap(findByTooltip('Menu'));
      await tester.pumpAndSettle(); // Wait for menu to open

      await tester.tap(find.text('Flip board'));
      await tester.pumpAndSettle(); // Wait for board to flip

      expect(tester.widget<Shogiboard>(find.byType(Shogiboard)).orientation, Side.gote);

      // The ways to share are in the same menu.
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      await tester.tap(findByTooltip('Menu'));
      await tester.pumpAndSettle();
      // Only a signed in user can like a study.
      expect(find.byIcon(Icons.favorite_border), findsNothing);
      await tester.tap(find.byIcon(Icons.share_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Study URL'), findsOneWidget);
      expect(find.text('GIF'), findsOneWidget);
    });

    testWidgets('Interactive study', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();
      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(
              id: const StudyChapterId('1'),
              orientation: Side.sente,
              gamebook: true,
            ),
          ),
          "{We begin our lecture with an 'easy but not easy' example. Sente to play and win.} "
          '7g7f !! {Brilliant! You noticed that the bishop was kinda smothered.} '
          '( 2g2f ? {Not much to say after P-34.} ) '
          '3c3d 8h2b+ 3a2b B*4e ! {A fork, threatening B-34 & B-63.} 6a5b '
          "4e3d {...and the pawn is gone. GGs. If this was too hard for you, don't worry, there will be easier examples.}",
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);
      // Wait for study to load
      await tester.pumpAndSettle();

      const introText =
          "We begin our lecture with an 'easy but not easy' example. Sente to play and win.";

      expect(find.text(introText), findsOneWidget);

      expect(
        find.text('Brilliant! You noticed that the bishop was kinda smothered.'),
        findsNothing,
      );

      // Play a wrong move
      await playMove(tester, '1g', '1f');
      expect(find.text("That's not the move!"), findsOneWidget);
      expect(find.text(introText), findsNothing);

      // Wrong move will be taken back automatically after a short delay
      await tester.pump(const Duration(seconds: 1));
      expect(find.text("That's not move!"), findsNothing);
      expect(find.text(introText), findsOneWidget);

      // Play another wrong move, but this one has an explicit comment
      await playMove(tester, '2g', '2f');

      // If there's an explicit comment, the move is not taken back automatically
      // Verify this by waiting the same duration as above
      await tester.pump(const Duration(seconds: 1));

      // Regression test: there was a bug where the opponent's piece could be moved in this state:
      await playMove(tester, '3c', '3d');
      expect(boardHasPiece(tester, Square.parse('3c')!, gotePawn), isTrue);
      expect(boardHasPiece(tester, Square.parse('3d')!, gotePawn), isFalse);

      expect(find.text('Not much to say after P-34.'), findsOneWidget);
      expect(find.text(introText), findsNothing);

      await tester.tap(findByTooltip('Retry'));
      await tester.pump(); // Wait for move to be taken back

      expect(find.text(introText), findsOneWidget);

      // Play the correct move
      await playMove(tester, '7g', '7f');

      expect(
        find.text('Brilliant! You noticed that the bishop was kinda smothered.'),
        findsOneWidget,
      );

      // The move has an explicit feedback comment, so opponent move should not be played automatically
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.text('Brilliant! You noticed that the bishop was kinda smothered.'),
        findsOneWidget,
      );

      await tester.tap(findByTooltip('Next'));
      await tester.pump(); // Wait for opponent move to be played

      expect(find.text('What would you play in this position?'), findsOneWidget);

      await playMove(tester, '8h', '2b');
      await choosePromotion(tester, '2b', promote: true);
      expect(find.text('Good move'), findsOneWidget);

      // No explicit feedback, so opponent move should be played automatically after delay
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('What would you play in this position?'), findsOneWidget);

      await playDrop(tester, Side.sente, Role.bishop, '4e');
      expect(find.text('A fork, threatening B-34 & B-63.'), findsOneWidget);

      await tester.tap(findByTooltip('Next'));
      await tester.pump(); // Wait for opponent move to be played

      expect(find.text('What would you play in this position?'), findsOneWidget);

      await playMove(tester, '4e', '3d');

      expect(
        find.text(
          "...and the pawn is gone. GGs. If this was too hard for you, don't worry, there will be easier examples.",
        ),
        findsOneWidget,
      );

      expect(findByTooltip('Play again'), findsOneWidget);
      expect(findByTooltip('Next chapter'), findsOneWidget);
      expect(findByTooltip('Analysis board'), findsOneWidget);
    });

    testWidgets('Interactive study hints and deviation comments', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();
      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(
              id: const StudyChapterId('1'),
              orientation: Side.sente,
              gamebook: true,
            ),
            chapters: IList(const [
              StudyChapterMeta(id: StudyChapterId('1'), name: 'Chapter 1'),
              StudyChapterMeta(id: StudyChapterId('2'), name: 'Chapter 2'),
            ]),
          ),
          'hint{Hint 1} 7g7f deviation{Shown if any move other than P-26 is played} '
          '( 2g2f {Shown if P-26 is played} ) 3c3d 2g2f 8c8d hint{Hint 2} 2f2e',
        ),
      );
      when(() => mockRepository.getStudy(id: testId, chapterId: const StudyChapterId('2')))
          .thenAnswer(
            (_) async => makeStudyData(
              makeStudy(
                chapter: makeChapter(
                  id: const StudyChapterId('2'),
                  orientation: Side.sente,
                  gamebook: true,
                ),
              ),
              'hint{Hint 1} 7g7f 3c3d',
            ),
          );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);
      // Wait for study to load
      await tester.pumpAndSettle();

      expect(find.text('Get a hint'), findsOneWidget);
      expect(find.text('Hint 1'), findsNothing);

      await tester.tap(find.text('Get a hint'));
      await tester.pump(); // Wait for hint to be shown
      expect(find.text('Hint 1'), findsOneWidget);
      expect(find.text('Get a hint'), findsNothing);

      await playMove(tester, '1g', '1f');
      expect(find.text('Shown if any move other than P-26 is played'), findsOneWidget);
      await tester.tap(findByTooltip('Retry'));
      await tester.pump(); // Wait for move to be taken back

      // Hint should still be shown after incorrect move
      expect(find.text('Hint 1'), findsOneWidget);

      await playMove(tester, '2g', '2f');
      expect(find.text('Shown if P-26 is played'), findsOneWidget);
      await tester.tap(findByTooltip('Retry'));
      await tester.pump(); // Wait for move to be taken back

      expect(findByTooltip('View the solution'), findsOneWidget);
      await tester.tap(findByTooltip('View the solution'));
      // Wait for correct move and opponent's response to be played
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Get a hint'), findsNothing);

      // Play a wrong move again - generic feedback should be shown
      await playMove(tester, '1g', '1f');
      expect(find.text("That's not the move!"), findsOneWidget);
      // Wait for wrong move to be taken back
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('What would you play in this position?'), findsOneWidget);
      expect(find.text("That's not the move!"), findsNothing);

      await playMove(tester, '2g', '2f');
      // Wait move and opponent's response to be played
      await tester.pump(const Duration(seconds: 1));

      // This move has a hint again
      expect(find.text('Get a hint'), findsOneWidget);
      await tester.tap(find.text('Get a hint'));
      await tester.pump(); // Wait for hint to be shown
      expect(find.text('Hint 2'), findsOneWidget);

      // Open chapter selection dialog
      await tester.tap(findByTooltip('2 Chapters'));
      // Wait for dialog to open
      await tester.pumpAndSettle();

      await tester.tap(find.text('2 Chapter 2', findRichText: true));
      // Wait for chapter to load
      await tester.pumpAndSettle();

      // When switching to a new chapter, hint state should be reset as well
      expect(find.text('Get a hint'), findsOneWidget);
      await tester.tap(find.text('Get a hint'));
      await tester.pump(); // Wait for hint to be shown
      expect(find.text('Hint 1'), findsOneWidget);
    });

    testWidgets('Illegal Position in Study Chapter', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();

      final studyChapter1 = makeStudy(
        chapter: makeChapter(id: const StudyChapterId('1')),
        chapters: IList(const [
          StudyChapterMeta(id: StudyChapterId('1'), name: 'Legal Chapter'),
          StudyChapterMeta(id: StudyChapterId('2'), name: 'Illegal Chapter'),
        ]),
      );

      final studyChapter2 = studyChapter1.copyWith(
        chapter: makeChapter(id: const StudyChapterId('2')),
      );

      // First chapter has a valid position
      when(() => mockRepository.getStudy(id: testId))
          .thenAnswer((_) async => makeStudyData(studyChapter1, '7g7f 3c3d'));

      when(() => mockRepository.getStudy(id: testId, chapterId: const StudyChapterId('1')))
          .thenAnswer((_) async => makeStudyData(studyChapter1, '7g7f 3c3d'));

      // Second chapter has an illegal position (no pieces on Board)
      when(() => mockRepository.getStudy(id: testId, chapterId: const StudyChapterId('2')))
          .thenAnswer((_) async => StudyData(study: studyChapter2, tree: null));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // First chapter should load normally
      expect(find.text('1. Legal Chapter'), findsOneWidget);

      // Navigate to second chapter with illegal position
      await tester.tap(findByTooltip('2 Chapters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 Illegal Chapter', findRichText: true));
      await tester.pumpAndSettle();

      // Second chapter should still load, but with static board
      expect(find.text('2. Illegal Chapter'), findsOneWidget);

      expect(find.byType(Shogiboard), findsNothing);
      expect(find.byType(StaticShogiboard), findsOneWidget);
      final staticBoard = tester.widget<StaticShogiboard>(find.byType(StaticShogiboard));
      expect(staticBoard.sfen, kEmptySfen);

      // Verify we can navigate back to first chapter
      await tester.tap(findByTooltip('2 Chapters'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('1 Legal Chapter', findRichText: true));
      await tester.pumpAndSettle();

      expect(find.text('1. Legal Chapter'), findsOneWidget);
      // Verify we can navigate back to first chapter
      await tester.tap(findByTooltip('2 Chapters'));
      await tester.pumpAndSettle();

      //Check that also via the chapter list the illegal chapter can be navigated to
      await tester.tap(find.text('2 Illegal Chapter', findRichText: true));
      await tester.pumpAndSettle();
      expect(find.text('2. Illegal Chapter'), findsOneWidget);
    });
  });

  testWidgets('Displays annotations on the correct square when gote starts', (
    WidgetTester tester,
  ) async {
    final mockRepository = MockStudyRepository();
    when(() => mockRepository.getStudy(id: testId)).thenAnswer(
      (_) async => makeStudyData(
        makeStudy(
          chapter: makeChapter(
            id: const StudyChapterId('1'),
            orientation: Side.sente,
            gamebook: false,
          ),
        ),
        '3c3d 7g7f !! 4a3b 2g2f 8c8d 2f2e ??',
        sfen: 'lnsgkgsnl/7b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
      ),
    );

    final app = await makeTestProviderScopeApp(
      tester,
      home: const StudyScreen(options: (id: testId, initialChapter: null)),
      overrides: {
        studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
      },
    );
    await tester.pumpWidget(app);
    // Wait for study to load
    await tester.pumpAndSettle();

    void expectAnnotations(Iterable<Matcher> annotations) {
      final board = tester.widget<Shogiboard>(find.byType(Shogiboard));

      if (annotations.isEmpty) {
        expect(board.annotations, isEmpty);
      } else {
        expect(board.annotations.length, annotations.length);
        expect(board.annotations, allOf(annotations));
      }
    }

    expectAnnotations([]);

    // each pumpAndSettle() call waits for move to be played and potential annotation to appear

    await tester.tap(findByTooltip('Next'));
    await tester.pumpAndSettle();
    expectAnnotations([]);

    await tester.tap(findByTooltip('Next'));
    await tester.pumpAndSettle();

    // 7g7f!!
    expectAnnotations([
      containsPair(
        Square.parse('7f'),
        predicate<Annotation>((annotation) => annotation.symbol == '!!'),
      ),
    ]);

    await tester.tap(findByTooltip('Next'));
    await tester.pumpAndSettle(); // Wait for move to be played
    expectAnnotations([]);

    await tester.tap(findByTooltip('Next'));
    await tester.pumpAndSettle(); // Wait for move to be played
    expectAnnotations([]);

    await tester.tap(findByTooltip('Next'));
    await tester.pumpAndSettle(); // Wait for move to be played
    expectAnnotations([]);

    await tester.tap(findByTooltip('Next'));
    await tester.pumpAndSettle(); // Wait for move to be played

    // Regression test for https://github.com/lichess-org/mobile/issues/2231
    // 2f2e??
    expectAnnotations([
      containsPair(
        Square.parse('2e'),
        predicate<Annotation>((annotation) => annotation.symbol == '??'),
      ),
    ]);
  });

  testWidgets('Displays player names and clocks', (WidgetTester tester) async {
    final mockRepository = MockStudyRepository();
    when(() => mockRepository.getStudy(id: testId)).thenAnswer(
      (_) async => makeStudyData(
        makeStudy(
          chapter: makeChapter(
            id: const StudyChapterId('1'),
            orientation: Side.sente,
            tags: const {'Sente': 'Magnus', 'Gote': 'Hikaru', 'Result': '1-0'},
          ),
        ),
        '7g7f clock=600 3c3d clock=600 2g2f clock=590',
      ),
    );

    final app = await makeTestProviderScopeApp(
      tester,
      home: const StudyScreen(options: (id: testId, initialChapter: null)),
      overrides: {
        studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
      },
    );
    await tester.pumpWidget(app);
    // Wait for study to load
    await tester.pumpAndSettle();

    await playMove(tester, '7g', '7f');
    await playMove(tester, '3c', '3d');
    await playMove(tester, '2g', '2f');

    final senteFooter = find.byKey(const ValueKey(Side.sente));
    expect(find.descendant(of: senteFooter, matching: find.text('Magnus')), findsOneWidget);
    expect(find.descendant(of: senteFooter, matching: find.text('09:50')), findsOneWidget);

    final goteHeader = find.byKey(const ValueKey(Side.gote));
    expect(find.descendant(of: goteHeader, matching: find.text('Hikaru')), findsOneWidget);
    expect(find.descendant(of: goteHeader, matching: find.text('10:00')), findsOneWidget);
  });

  testWidgets('Displays the annotation of a drop on its square', (WidgetTester tester) async {
    final mockRepository = MockStudyRepository();
    when(() => mockRepository.getStudy(id: testId)).thenAnswer(
      (_) async => makeStudyData(
        makeStudy(
          chapter: makeChapter(
            id: const StudyChapterId('1'),
            orientation: Side.sente,
            gamebook: false,
          ),
        ),
        '7g7f 3c3d 8h2b+ 3a2b B*4e !!',
      ),
    );

    final app = await makeTestProviderScopeApp(
      tester,
      home: const StudyScreen(options: (id: testId, initialChapter: null)),
      overrides: {
        studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
      },
    );
    await tester.pumpWidget(app);
    // Wait for study to load
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      await tester.tap(findByTooltip('Next'));
      await tester.pumpAndSettle();
    }

    final board = tester.widget<Shogiboard>(find.byType(Shogiboard));
    expect(board.annotations.length, 1);
    expect(
      board.annotations,
      containsPair(
        Square.parse('4e'),
        predicate<Annotation>((annotation) => annotation.symbol == '!!'),
      ),
    );
  });

  group('Server Analysis', () {
    testWidgets('Does not display server analysis tab if chapter does not allow it', (
      WidgetTester tester,
    ) async {
      final mockRepository = MockStudyRepository();

      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(
              id: const StudyChapterId('1'),
              orientation: Side.sente,
              features: (computer: false),
            ),
          ),
          '',
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);

      // Wait for study to load
      await tester.pumpAndSettle();

      // Server analysis tab should not be displayed since chapter does not allow it
      expect(find.bySemanticsLabel(RegExp('Computer analysis')), findsNothing);
    });

    testWidgets('Cannot request server analysis if study has less than 4 moves', (
      WidgetTester tester,
    ) async {
      final mockRepository = MockStudyRepository();

      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(
              id: const StudyChapterId('1'),
              orientation: Side.sente,
              features: (computer: true),
            ),
          ),
          '',
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
      );
      await tester.pumpWidget(app);

      // Wait for study to load
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(RegExp('Computer analysis')));
      await tester.pumpAndSettle(); // wait for switch to server analysis tab

      expect(find.textContaining('The chapter is too short'), findsOneWidget);
    });

    testWidgets('Cannot request server analysis without write permissions', (
      WidgetTester tester,
    ) async {
      final mockRepository = MockStudyRepository();

      final user = AuthUser(
        user: LightUser(id: UserId.fromUserName('John'), name: 'John'),
        token: 'test-token',
      );

      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(
              id: const StudyChapterId('1'),
              orientation: Side.sente,
              features: (computer: true),
            ),
            members: IMap<UserId, StudyMember>(const {})
                .add(user.user.id, StudyMember(user: user.user, role: '')),
          ),
          '7g7f 3c3d 2g2f 8c8d',
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
        authUser: user,
      );
      await tester.pumpWidget(app);

      // Wait for study to load
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(RegExp('Computer analysis')));
      await tester.pumpAndSettle(); // wait for switch to server analysis tab

      expect(find.textContaining('Only the study contributors'), findsOneWidget);
    });

    testWidgets('Can request server analysis if chapter is long enough and has write permissions', (
      WidgetTester tester,
    ) async {
      final mockRepository = MockStudyRepository();

      final user = AuthUser(
        user: LightUser(id: UserId.fromUserName('John'), name: 'John'),
        token: 'test-token',
      );

      when(() => mockRepository.getStudy(id: testId)).thenAnswer(
        (_) async => makeStudyData(
          makeStudy(
            chapter: makeChapter(
              id: const StudyChapterId('1'),
              orientation: Side.sente,
              features: (computer: true),
            ),
            members: IMap<UserId, StudyMember>(const {})
                .add(user.user.id, StudyMember(user: user.user, role: 'w')),
          ),
          '7g7f 3c3d 2g2f 8c8d',
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StudyScreen(options: (id: testId, initialChapter: null)),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
        authUser: user,
      );
      await tester.pumpWidget(app);

      // Wait for study to load
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(RegExp('Computer analysis')));
      await tester.pumpAndSettle(); // wait for switch to server analysis tab

      expect(find.textContaining('Request a computer analysis'), findsOneWidget);
    });
  });
}
