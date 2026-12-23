import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/study/create_study_chapter_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_bottom_sheet_opener.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

class OnChaptersCreatedCallback() extends Mock {
  void call(StudyId studyId, IList<StudyChapterId> chapterIds);
}

void main() {
  group('CreateStudyChapterBottomSheet', () {
    testWidgets('Create empty chapter of existing study', (tester) async {
      final callback = OnChaptersCreatedCallback();

      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateChapterOfExistingStudy(const StudyId('test-id')),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/api/study/test-id/import-usi' &&
                    request.method == 'POST') {
                  expect(request.bodyFields, containsPair('name', 'Chapter 1'));
                  expect(request.bodyFields, containsPair('orientation', 'gote'));
                  expect(request.bodyFields, containsPair('variant', 'standard'));
                  expect(request.bodyFields, containsPair('initial', 'false'));

                  expect(request.bodyFields, containsPair('usi', 'startpos'));

                  return mockResponse(
                    jsonEncode({
                      'chapters': [
                        {'id': 'new-chapter'},
                      ],
                    }),
                    200,
                  );
                }
                return mockResponse('', 404);
              }),
            ),
          ),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      expect(find.byType(CreateStudyChapterBottomSheet), findsOneWidget);

      // Default chapter text
      expect(find.text('Chapter 1'), findsOneWidget);

      // Change orientation
      await tester.tap(find.text('Sente'));
      await tester.pumpAndSettle(); // wait for the dialog to open
      await tester.tap(find.text('Gote'));
      await tester.pumpAndSettle(); // wait for the dialog to close

      await tester.tap(find.text('Create chapter'));
      await tester.pumpAndSettle();

      verify(
        () => callback.call(const StudyId('test-id'), [const StudyChapterId('new-chapter')].lock),
      );
    });

    testWidgets('Create empty chapter of a new study', (tester) async {
      final callback = OnChaptersCreatedCallback();
      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateFirstChapterOfNewStudy(
              const CreateStudyPayload(
                name: 'study name',
                chat: StudyFeatureAccess.member,
                cloneable: StudyFeatureAccess.everyone,
                computer: StudyFeatureAccess.everyone,
                visibility: StudyVisibility.unlisted,
                sticky: true,
              ),
            ),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/api/study' && request.method == 'POST') {
                  expect(request.bodyFields, containsPair('name', 'study name'));
                  expect(request.bodyFields, containsPair('chat', 'member'));
                  expect(request.bodyFields, containsPair('cloneable', 'everyone'));
                  expect(request.bodyFields, containsPair('computer', 'everyone'));
                  expect(request.bodyFields, containsPair('visibility', 'unlisted'));
                  expect(request.bodyFields, containsPair('sticky', 'true'));

                  return mockResponse(jsonEncode({'id': 'test-id'}), 200);
                }

                if (request.url.path == '/api/study/test-id/import-usi' &&
                    request.method == 'POST') {
                  expect(request.bodyFields, containsPair('name', 'Chapter 1'));
                  expect(request.bodyFields, containsPair('orientation', 'sente'));
                  expect(request.bodyFields, containsPair('variant', 'standard'));
                  expect(request.bodyFields, containsPair('initial', 'true'));

                  expect(request.bodyFields, containsPair('usi', 'startpos'));

                  return mockResponse(
                    jsonEncode({
                      'chapters': [
                        {'id': 'new-chapter'},
                      ],
                    }),
                    200,
                  );
                }

                return mockResponse('', 404);
              }),
            ),
          ),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      expect(find.byType(CreateStudyChapterBottomSheet), findsOneWidget);

      await tester.tap(find.text('Create chapter'));
      await tester.pumpAndSettle();

      verify(
        () => callback.call(const StudyId('test-id'), [const StudyChapterId('new-chapter')].lock),
      );
    });

    testWidgets('Create chapter from SFEN', (tester) async {
      final callback = OnChaptersCreatedCallback();

      const sfen = 'lnsgkgsnl/1r7/pppppp1pp/6p2/9/2P6/PP1PPPPPP/1B5R1/LNSGKGSNL b B 5';

      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateChapterOfExistingStudy(const StudyId('test-id')),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/api/study/test-id/import-usi' &&
                    request.method == 'POST') {
                  expect(request.bodyFields, containsPair('name', 'Chapter 1'));
                  expect(request.bodyFields, containsPair('orientation', 'gote'));
                  expect(request.bodyFields, containsPair('variant', 'standard'));
                  expect(request.bodyFields, containsPair('initial', 'false'));

                  expect(request.bodyFields, containsPair('usi', 'sfen $sfen'));

                  return mockResponse(
                    jsonEncode({
                      'chapters': [
                        {'id': 'new-chapter'},
                      ],
                    }),
                    200,
                  );
                }
                return mockResponse('', 404);
              }),
            ),
          ),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      expect(find.byType(CreateStudyChapterBottomSheet), findsOneWidget);

      await tester.tap(find.text('SFEN'));
      await tester.pumpAndSettle(); // wait for content to switch to SFEN input

      mockClipboard(sfen);
      await tester.tap(find.byIcon(Icons.paste));
      await tester.pump();
      expect(find.textContaining('Invalid SFEN'), findsNothing);

      // Change orientation
      await tester.tap(find.text('Sente'));
      await tester.pumpAndSettle(); // wait for the dialog to open
      await tester.tap(find.text('Gote'));
      await tester.pumpAndSettle(); // wait for the dialog to close

      await tester.tap(find.text('Create chapter'));
      await tester.pumpAndSettle();

      verify(
        () => callback.call(const StudyId('test-id'), [const StudyChapterId('new-chapter')].lock),
      );
    });

    testWidgets('Create chapter from pasted moves', (tester) async {
      final callback = OnChaptersCreatedCallback();

      const usiLine = 'startpos moves 7g7f 3c3d';

      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateChapterOfExistingStudy(const StudyId('test-id')),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/api/study/test-id/import-usi' &&
                    request.method == 'POST') {
                  expect(request.bodyFields, containsPair('name', 'Chapter 1'));
                  expect(request.bodyFields, containsPair('orientation', 'gote'));
                  expect(request.bodyFields, containsPair('initial', 'false'));

                  expect(request.bodyFields, containsPair('variant', 'standard'));

                  expect(request.bodyFields, containsPair('usi', usiLine));

                  return mockResponse(
                    jsonEncode({
                      'chapters': [
                        {'id': 'new-chapter'},
                      ],
                    }),
                    200,
                  );
                }
                return mockResponse('', 404);
              }),
            ),
          ),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      expect(find.byType(CreateStudyChapterBottomSheet), findsOneWidget);

      await tester.tap(find.text('USI'));
      await tester.pumpAndSettle(); // wait for content to switch to USI input

      mockClipboard('7g7f 3c3d');
      await tester.tap(find.byIcon(Icons.paste));
      await tester.pump();

      // Change orientation
      await tester.tap(find.text('Sente'));
      await tester.pumpAndSettle(); // wait for the dialog to open
      await tester.tap(find.text('Gote'));
      await tester.pumpAndSettle(); // wait for the dialog to close

      await tester.tap(find.text('Create chapter'));
      await tester.pumpAndSettle();

      verify(
        () => callback.call(const StudyId('test-id'), [const StudyChapterId('new-chapter')].lock),
      );
    });

    testWidgets('Create chapter from an existing game', (tester) async {
      final callback = OnChaptersCreatedCallback();

      const usiLine = 'startpos moves 7g7f 3c3d';

      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateChapterOfExistingStudy(
              const StudyId('test-id'),
              usiLine: usiLine,
              orientation: Side.gote,
            ),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/api/study/test-id/import-usi' &&
                    request.method == 'POST') {
                  expect(request.bodyFields, containsPair('name', 'Chapter 1'));
                  expect(request.bodyFields, containsPair('orientation', 'gote'));
                  expect(request.bodyFields, containsPair('initial', 'false'));

                  expect(request.bodyFields, containsPair('variant', 'standard'));

                  expect(request.bodyFields, containsPair('usi', usiLine));

                  return mockResponse(
                    jsonEncode({
                      'chapters': [
                        {'id': 'new-chapter'},
                      ],
                    }),
                    200,
                  );
                }
                return mockResponse('', 404);
              }),
            ),
          ),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      expect(find.byType(CreateStudyChapterBottomSheet), findsOneWidget);

      // The moves are already known (from a game or analysis),
      // so it shouldn't offer to paste other ones.
      expect(find.byIcon(Icons.paste), findsNothing);
      expect(find.text('USI'), findsNothing);

      // Should show the orientation that was passed in, and not the default (sente).
      expect(find.text('Gote'), findsOneWidget);

      await tester.tap(find.text('Create chapter'));
      await tester.pumpAndSettle();

      verify(
        () => callback.call(const StudyId('test-id'), [const StudyChapterId('new-chapter')].lock),
      );
    });

    testWidgets('Invalid SFEN', (tester) async {
      final callback = OnChaptersCreatedCallback();

      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateChapterOfExistingStudy(const StudyId('test-id')),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      expect(find.byType(CreateStudyChapterBottomSheet), findsOneWidget);

      await tester.tap(find.text('SFEN'));
      await tester.pumpAndSettle(); // wait for content to switch to SFEN input

      mockClipboard('not a valid SFEN');
      await tester.tap(find.byIcon(Icons.paste));
      await tester.pump();
      expect(find.textContaining('Invalid SFEN'), findsOneWidget);
    });

    testWidgets('Sheet content is padded by the keyboard height', (tester) async {
      final callback = OnChaptersCreatedCallback();

      const keyboardHeight = 300.0;

      // The sheet is rendered directly, rather than through `showModalBottomSheet`, so that the
      // simulated keyboard inset reaches it: `TestSurface` wraps the whole app in a `MediaQuery`
      // holding a fresh `MediaQueryData`, which zeroes out `tester.view.viewInsets`.
      final app = await makeTestProviderScopeApp(
        tester,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(viewInsets: const EdgeInsets.only(bottom: keyboardHeight)),
            child: CreateStudyChapterBottomSheet(
              params: CreateChapterOfExistingStudy(const StudyId('test-id')),
              initialChapterName: 'Chapter 1',
              onChaptersCreated: callback.call,
            ),
          ),
        ),
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // The sheet grows upwards from the bottom of the screen, so padding its content by the
      // keyboard height is what lifts the submit button clear of the keyboard.
      final scrollView = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(CreateStudyChapterBottomSheet),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(
        scrollView.padding!.resolve(TextDirection.ltr).bottom,
        greaterThanOrEqualTo(keyboardHeight),
      );
    });

    testWidgets('Invalid game', (tester) async {
      final callback = OnChaptersCreatedCallback();

      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateChapterOfExistingStudy(const StudyId('test-id')),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      await tester.tap(find.text('USI'));
      await tester.pumpAndSettle(); // wait for content to switch to USI input

      mockClipboard('7g7f 7g7f');
      await tester.tap(find.byIcon(Icons.paste));
      await tester.pump();
      expect(find.textContaining('not a valid position or game'), findsOneWidget);

      // a SFEN without moves is a legitimate chapter: a starting position
      mockClipboard('sfen 4k4/9/9/9/9/9/9/9/4K4 b G2p 1');
      await tester.tap(find.byIcon(Icons.paste));
      await tester.pump();
      expect(find.textContaining('not a valid position or game'), findsNothing);
    });

    testWidgets('Chapter creation failure keeps the sheet open and shows an error', (tester) async {
      final callback = OnChaptersCreatedCallback();

      var requestCount = 0;

      final app = await makeTestProviderScopeApp(
        tester,
        home: TestBottomSheetOpener(
          builder: (_) => CreateStudyChapterBottomSheet(
            params: CreateChapterOfExistingStudy(const StudyId('test-id')),
            initialChapterName: 'Chapter 1',
            onChaptersCreated: callback.call,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/api/study/test-id/import-usi' &&
                    request.method == 'POST') {
                  requestCount++;
                  // delayed so that the in-flight state lasts long enough to be rendered
                  return Future.delayed(
                    const Duration(milliseconds: 50),
                    () => mockResponse('', 400),
                  );
                }
                return mockResponse('', 404);
              }),
            ),
          ),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      await TestBottomSheetOpener.openBottomSheet(tester);

      await tester.tap(find.text('Create chapter'));
      await tester.pump(); // start the request, button goes into its submitting state

      // a second tap while the request is in flight must not send another one: the button is
      // disabled and shows a spinner in place of its label
      expect(find.byType(ButtonLoadingIndicator), findsOneWidget);
      await tester.tap(find.byType(ButtonLoadingIndicator));

      await tester.pump(const Duration(milliseconds: 100)); // let the request fail
      await tester.pumpAndSettle();

      expect(requestCount, 1);

      // the sheet stays open so the user can retry, and the failure is reported
      expect(find.byType(CreateStudyChapterBottomSheet), findsOneWidget);
      expect(find.textContaining('Could not create chapter'), findsOneWidget);
      verifyZeroInteractions(callback);
    });
  });
}
