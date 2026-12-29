import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game_import.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

const _kif = '''
手合割：平手
持ち時間：600秒|30秒(1)+0秒
先手：Peter
後手：Steven
手数----指手---------消費時間--
1 ７六歩(77) (00:10/00:00:10)
*The usual start.
*Second line.
2 ３四歩(33) (00:20/00:00:20)
3 ２六歩(27) (09:55/00:10:05)
4 投了
変化：3手
3 ６六歩(67)
''';

const _csa = '''
V2.2
N+Peter
N-Steven
\$TIME_LIMIT:00:10+30
PI
+
+7776FU,T10
-3334FU,T20
%TORYO
''';

ImportedGame _parse(String text) => switch (GameImport.parse(text)) {
  final ImportedGame game => game,
  ImportFailure(:final error, :final source) => fail('$error: $source'),
};

(ImportError, String?) _failure(String text) => switch (GameImport.parse(text)) {
  ImportFailure(:final error, :final source) => (error, source),
  ImportedGame(:final format, :final line) => fail('$format: $line'),
};

Iterable<String> _usis(ImportedGame game) => game.line.moves.map((move) => move.usi);

void main() {
  test('SFEN and USI', () {
    final sfen = _parse('4k4/9/9/9/9/9/9/9/4K4 b G2p 5');
    expect((sfen.format, sfen.variant), (ImportFormat.sfen, Variant.standard));
    expect(sfen.line.position.moveNumber, 5);
    final usi = _parse('position startpos moves 7g7f 3c3d');
    expect(usi.format, ImportFormat.usi);
    expect(_usis(usi), ['7g7f', '3c3d']);
    expect((usi.record, usi.moveTimes, usi.clockConfig), (null, null, null));
  });

  test('KIF with players, clocks, comments and variations', () {
    // As some editors and Windows programs write it.
    final game = _parse('\uFEFF${_kif.replaceAll('\n', '\r\n')}');
    expect((game.format, game.variant), (ImportFormat.kif, Variant.standard));
    expect(_usis(game), ['7g7f', '3c3d', '2g2f']);
    expect(game.illegalMoveNumber, isNull);
    expect((game.playerName(.sente), game.playerName(.gote)), ('Peter', 'Steven'));
    // Gote resigns on move 4.
    expect(game.record!.result, RecordResult.senteWins);
    expect(game.clockConfig, ClockConfig.defaultSetup);
    expect(game.moveTimes, const [
      Duration(seconds: 10),
      Duration(seconds: 20),
      Duration(minutes: 9, seconds: 55),
    ]);
    // Sente is in byoyomi after the last move.
    expect(game.clocks, const [
      Duration(minutes: 9, seconds: 50),
      Duration(minutes: 9, seconds: 40),
      Duration(seconds: 30),
    ]);

    final root = Root.fromRecord(game.record!);
    expect(root.mainline.map((node) => node.playedMove.usi), ['7g7f', '3c3d', '2g2f']);
    expect(root.mainline.first.annotations.comments.single.text, 'The usual start.\nSecond line.');
    expect(root.mainline.elementAt(1).children.map((node) => node.playedMove.usi), [
      '2g2f',
      '6g6f',
    ]);

    // Written again, nothing is lost but the times.
    final again = _parse(makeKif(root.toRecord(tags: game.record!.tags)));
    expect(Root.fromRecord(again.record!).view, root.view);
    expect(again.playerName(.sente), 'Peter');
  });

  test('CSA', () {
    final game = _parse(_csa);
    expect((game.format, game.variant), (ImportFormat.csa, Variant.standard));
    expect(_usis(game), ['7g7f', '3c3d']);
    expect((game.playerName(.sente), game.playerName(.gote)), ('Peter', 'Steven'));
    expect(game.clockConfig, ClockConfig.defaultSetup);
    expect(game.clocks, const [
      Duration(minutes: 9, seconds: 50),
      Duration(minutes: 9, seconds: 40),
    ]);
    // The first game of a file that has several.
    expect(_usis(_parse('$_csa/\n${_csa.replaceAll('7776', '2726')}')), ['7g7f', '3c3d']);
  });

  test('a long malformed clock is refused quickly', () {
    final stopwatch = Stopwatch()..start();
    final game = _parse(_kif.replaceFirst('600秒|30秒(1)+0秒', '${'1' * 60}x'));
    expect(game.line.moves, isNotEmpty);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('no times without a clock', () {
    final game = _parse('手合割：平手\n1 ７六歩(77) (00:00/00:00:00)\n2 ３四歩(33) (00:00/00:00:00)');
    expect((game.moveTimes, game.clocks), (null, null));
  });

  test('a handicap starts with gote on move 1', () {
    final game = _parse('手合割：飛車落ち\n1 ３四歩(33)\n2 ７六歩(77)');
    expect(game.line.position.turn, Side.gote);
    expect(game.line.position.moveNumber, 1);
    expect(_usis(game), ['3c3d', '7g7f']);
    // Without a move.
    expect(_parse('手合割：飛車落ち').line.position.sfen, game.line.position.sfen);
  });

  test('every variant that the app writes', () {
    for (final variant in Variant.values) {
      final start = variant.initialPosition;
      final root = Root.fromMoves(start, [start.legalMoves.first]);
      final game = _parse(makeKif(root.toRecord()));
      expect(game.variant, variant);
      expect(_usis(game), root.mainline.map((node) => node.playedMove.usi), reason: variant.name);
    }
  });

  test('stops before an illegal move', () {
    final game = _parse('手合割：平手\n1 ７六歩(77)\n2 ３四歩(33)\n3 ５五歩(57)\n4 ８四歩(83)');
    expect(_usis(game), ['7g7f', '3c3d']);
    expect(game.illegalMoveNumber, 3);
    expect(Root.fromRecord(game.record!).mainline.length, 2);
  });

  test('errors', () {
    for (final text in ['', 'hello', '7g7e', 'lnsgkgsnl/9/9 b - 1', '先手：Peter']) {
      expect(_failure(text), (ImportError.unknown, null), reason: text);
    }
    expect(_failure('手合割：平手\n▲７六歩 △３四歩 ▲２六歩'), (ImportError.ki2, null));
    expect(_failure('手合割：平手\n1 ５五歩(57)').$1, ImportError.line);
    expect(_failure('手合割：謎落ち').$1, ImportError.line);
    expect(_failure('PI\n+\n+77ZZFU').$1, ImportError.line);
  });
}
