import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/tools/import_game_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

const _handicapSfen = 'lnsgkgsnl/7b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1';

Future<Widget> _makeApp(WidgetTester tester) => makeTestProviderScopeApp(
  tester,
  home: const ImportGameScreen(),
  defaultPreferences: {
    PrefCategory.engineEvaluation.storageKey: jsonEncode(
      EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
    ),
  },
);

bool _canImport(WidgetTester tester) =>
    tester.widget<FilledButton>(find.bySubtype<FilledButton>()).onPressed != null;

void main() {
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  Future<void> import(WidgetTester tester, String text) async {
    await tester.pumpWidget(await _makeApp(tester));
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    expect(_canImport(tester), isTrue);
    await tester.tap(find.bySubtype<FilledButton>());
    await tester.pumpAndSettle();
    expect(find.byType(ImportGameScreen), findsNothing);
    expect(find.byType(AnalysisScreen), findsOneWidget);
  }

  testWidgets('the hint has examples that can be imported', (tester) async {
    await tester.pumpWidget(await _makeApp(tester));
    for (final example in kImportExamples) {
      expect(find.textContaining(example), findsOneWidget);
      await tester.enterText(find.byType(TextField), example);
      await tester.pump();
      expect(_canImport(tester), isTrue);
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
    }
  });

  testWidgets('there is nothing to import at first', (tester) async {
    await tester.pumpWidget(await _makeApp(tester));
    expect(_canImport(tester), isFalse);
  });

  testWidgets('pastes from the clipboard, then opens the analysis board', (tester) async {
    mockClipboard('  7g7f 3c3d 2g2f\n');
    await tester.pumpWidget(await _makeApp(tester));

    await tester.tap(find.byIcon(Icons.paste));
    await tester.pumpAndSettle();
    expect(find.text('7g7f 3c3d 2g2f'), findsOneWidget);
    expect(_canImport(tester), isTrue);

    await tester.tap(find.bySubtype<FilledButton>());
    await tester.pumpAndSettle();
    expect(find.byType(AnalysisScreen), findsOneWidget);
    expect(find.textContaining('P-76'), findsOneWidget);
    expect(find.textContaining('P-26'), findsOneWidget);
  });

  testWidgets('starts on the first move of the game', (tester) async {
    await import(tester, 'position startpos moves 7g7f 3c3d 2g2f');
    expect(
      boardHasPiece(tester, Square.parse('7f')!, const Piece(side: .sente, role: .pawn)),
      isTrue,
    );
    expect(
      boardHasPiece(tester, Square.parse('3c')!, const Piece(side: .gote, role: .pawn)),
      isTrue,
    );
  });

  testWidgets('imports a handicap position', (tester) async {
    await import(tester, _handicapSfen);
    // Without the rook of gote.
    expect(
      boardHasPiece(tester, Square.parse('2b')!, const Piece(side: .gote, role: .bishop)),
      isTrue,
    );
    expect(getBoardPieces(tester).length, 39);
  });

  testWidgets('imports a game with drops from a position', (tester) async {
    await import(tester, 'sfen 4k4/9/9/9/9/9/9/9/4K4 b G2p 1 moves G*5c 5a4a');
    expect(
      boardHasPiece(tester, Square.parse('5c')!, const Piece(side: .sente, role: .gold)),
      isTrue,
    );
    expect(find.textContaining('G*53'), findsOneWidget);
  });

  for (final (name, text) in [
    ('a text that is not a game', 'hello'),
    ('an illegal move', '7g7e'),
    ('an invalid SFEN', 'lnsgkgsnl/9/9 b - 1'),
  ]) {
    testWidgets('refuses $name', (tester) async {
      await tester.pumpWidget(await _makeApp(tester));
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      expect(find.text('This is not a valid position or game.'), findsOneWidget);
      expect(_canImport(tester), isFalse);
    });
  }

  testWidgets('imports a KIF with its players, comments and variations', (tester) async {
    await import(tester, '''
手合割：飛車落ち
下手：Peter
上手：Steven
1 ３四歩(33)
*A quiet start.
2 ７六歩(77)
変化：2手
2 ２六歩(27)
''');
    expect(getBoardPieces(tester).length, 39);
    expect(find.textContaining('Peter'), findsOneWidget);
    expect(find.textContaining('Steven'), findsOneWidget);
    expect(find.textContaining('A quiet start.', findRichText: true), findsOneWidget);
    // In the moves, and in the bar to choose a variation.
    expect(find.textContaining('P-76'), findsWidgets);
    expect(find.textContaining('P-26'), findsWidgets);
  });

  testWidgets('tells the format, and why a text is refused', (tester) async {
    await tester.pumpWidget(await _makeApp(tester));
    for (final (text, message) in [
      ('PI\n+\n+7776FU\n-3334FU', 'CSA • 2 moves'),
      ('▲７六歩 △３四歩', 'KI2 cannot be imported. Use KIF or CSA.'),
      ('手合割：謎落ち', 'This line cannot be read: 謎落ち'),
    ]) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      expect(find.text(message), findsOneWidget);
    }
  });

  testWidgets('tells which move of a game is illegal', (tester) async {
    await import(tester, '手合割：平手\n1 ７六歩(77)\n2 ５五歩(53)');
    expect(find.text('Move 2 is illegal: the game is cut before it.'), findsOneWidget);
  });

  testWidgets('opens a file', (tester) async {
    const channel = MethodChannel('mobile.lichess.org/share');
    final messenger = tester.binding.defaultBinaryMessenger;
    Object? answer = '手合割：平手\n1 ７六歩(77)\n';
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'openTextFile');
      final result = answer;
      return result is Exception ? throw result : result;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(await _makeApp(tester));
    await tester.tap(find.text('Open a file'));
    await tester.pumpAndSettle();
    expect(find.text('KIF • 1 move'), findsOneWidget);

    // No file was picked.
    answer = null;
    await tester.tap(find.text('Open a file'));
    await tester.pumpAndSettle();
    expect(find.text('KIF • 1 move'), findsOneWidget);

    answer = PlatformException(code: 'unreadable');
    await tester.tap(find.text('Open a file'));
    await tester.pumpAndSettle();
    expect(find.text('Could not read the file'), findsOneWidget);
  });
}
