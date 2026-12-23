import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart' hide File;

/// Checks on this machine that the engine of the app and dartshogi agree about the rules of shogi.
///
/// Run it with `dart run tool/check_engine.dart` after an update of `multistockfish_variant` or
/// dartshogi. It needs `g++`. It compiles the sources of the plugin with the flags of the Android
/// build (`android/build.gradle.kts`), then:
///
/// - plays random games, comparing the position and the legal moves after each move;
/// - searches random positions, with pieces of the usual set anywhere: the engine must survive, and
///   answer with a legal move.
///
/// The one known disagreement is reported apart: the engine takes the drop of a pawn that mates for a
/// legal move, which loses.
Future<void> main() async {
  final directory = await Directory.systemTemp.createTemp('check_engine');
  try {
    // Phones with a 32 bit processor take another path in the engine, which this does too.
    for (final is64Bit in [true, false]) {
      stdout.writeln('Engine for ${is64Bit ? 64 : 32} bit processors');
      final engine = await _Engine.start(await _compile(directory, is64Bit: is64Bit));
      await _checkRules(engine, games: 40);
      await _checkSearches(engine, positions: 400);
      await engine.quit();
    }
  } finally {
    await directory.delete(recursive: true);
  }
}

final _random = Random(1);

Future<String> _compile(Directory directory, {required bool is64Bit}) async {
  final config =
      jsonDecode(File('.dart_tool/package_config.json').readAsStringSync()) as Map<String, dynamic>;
  final package = (config['packages'] as List<dynamic>).cast<Map<String, dynamic>>().firstWhere(
    (package) => package['name'] == 'multistockfish_variant',
  );
  final root = Uri.parse(package['rootUri'] as String).toFilePath();
  final plugin = '$root/ios/multistockfish_variant/Sources/multistockfish_variant';
  final sources = [
    '$plugin/sfio.cpp',
    for (final file in Directory(plugin).listSync(recursive: true))
      if (file.path.contains('/src/') &&
          file.path.endsWith('.cpp') &&
          !file.path.endsWith('/pyffish.cpp') &&
          !file.path.endsWith('/ffishjs.cpp'))
        file.path,
  ];

  final output = '${directory.path}/engine${is64Bit ? 64 : 32}';
  final result = await Process.run('g++', [
    ...['-std=c++17', '-O2', '-w', '-fno-exceptions', '-DNDEBUG', '-DUSE_PTHREADS'],
    ...['-DNNUE_EMBEDDING_OFF', '-DLARGEBOARDS', '-DPRECOMPUTED_MAGICS'],
    if (is64Bit) ...['-DIS_64BIT', '-DUSE_POPCNT', '-mpopcnt'],
    ...['-o', output, ...sources, '-lpthread'],
  ]);
  if (result.exitCode != 0) throw Exception('g++ failed:\n${result.stderr}');
  return output;
}

Future<void> _checkRules(_Engine engine, {required int games}) async {
  final starts = [
    initialSfen(Rule.shogi),
    // Many drops, with few pieces on the board
    '4k4/9/9/9/9/9/9/9/4K4 b RBGSNLPrbgsnlp 1',
    // No king of sente, as in tsume
    '4k4/9/9/9/9/9/9/9/9 b 2R2B4G4S4N4L18P 1',
  ];
  var positions = 0;
  var pawnDropMates = 0;
  for (var game = 0; game < games; game++) {
    final start = starts[game % starts.length];
    var position = parseSfen(Rule.shogi, start).getOrThrow();
    final moves = <String>[];
    while (moves.length < 300) {
      final setup = 'position sfen $start${moves.isEmpty ? '' : ' moves ${moves.join(' ')}'}';
      final sfen = (await engine.ask([
        setup,
        'd',
      ], 'Chased')).firstWhere((line) => line.startsWith('Sfen: ')).substring(6);
      // The engine writes the hands in another order.
      if (makeSfen(parseSfen(Rule.shogi, sfen).getOrThrow()) != makeSfen(position)) {
        throw Exception('Different positions after $setup\n$sfen\n${makeSfen(position)}');
      }

      final legalMoves = _legalMoves(position);
      final perft = await engine.ask(['go perft 1'], 'Nodes searched');
      final engineMoves = {
        for (final line in perft)
          if (line.endsWith(': 1') && !line.contains(' searched')) line.split(':').first,
      };
      final missing = legalMoves.difference(engineMoves);
      final excess = engineMoves.difference(legalMoves);
      if (missing.isNotEmpty || excess.any((move) => !_isPawnDropMate(position, move))) {
        throw Exception('Different moves after $setup\nmissing: $missing\nin excess: $excess');
      }
      pawnDropMates += excess.length;
      positions++;

      if (legalMoves.isEmpty) break;
      final move = legalMoves.elementAt(_random.nextInt(legalMoves.length));
      moves.add(move);
      position = position.playUnchecked(MoveOrDrop.parse(move)!);
    }
  }
  stdout.writeln('  $positions positions, same moves but for $pawnDropMates mating pawn drops');
}

Future<void> _checkSearches(_Engine engine, {required int positions}) async {
  var pawnDropMates = 0;
  await engine.ask(['setoption name USI_MultiPV value 3', 'isready'], 'readyok');
  for (var i = 0; i < positions; i++) {
    final position = _randomPosition();
    final answer = (await engine.ask([
      'position sfen ${makeSfen(position)}',
      'go movetime 30',
    ], 'bestmove')).last.split(' ')[1];
    final legalMoves = _legalMoves(position);
    if (_isPawnDropMate(position, answer)) {
      pawnDropMates++;
    } else if (legalMoves.isEmpty ? answer != 'resign' : !legalMoves.contains(answer)) {
      throw Exception('The engine answered $answer in ${makeSfen(position)}');
    }
  }
  stdout.writeln('  $positions searches, $pawnDropMates mating pawn drops played');
}

/// A position that can be played, with the pieces of the usual set on the board or in the hands.
Position _randomPosition() {
  final initial = parseSfen(Rule.shogi, initialSfen(Rule.shogi)).getOrThrow();
  while (true) {
    var board = Board.empty;
    var hands = Hands.empty;
    final squares = fullSquareSet(Rule.shogi).squares.toList()..shuffle(_random);
    for (final (_, piece) in initial.board.pieces) {
      final isKing = piece.role == Role.king;
      final side = isKing ? piece.side : Side.values[_random.nextInt(2)];
      if (!isKing && _random.nextInt(3) == 0) {
        hands = hands.store(Piece(side: side, role: piece.role));
      } else {
        final promoted = _random.nextInt(3) == 0 ? promote(Rule.shogi, piece.role) : null;
        board = board.setPieceAt(
          squares.removeLast(),
          Piece(side: side, role: promoted ?? piece.role),
        );
      }
    }
    final position = initial.copyWith(
      board: board,
      hands: hands,
      turn: Side.values[_random.nextInt(2)],
    );
    if (position.validate(strict: true).isSuccess()) return position;
  }
}

bool _isPawnDropMate(Position position, String usi) {
  final move = MoveOrDrop.parse(usi);
  if (move is! DropMove || move.role != Role.pawn || position.isLegal(move)) return false;
  final after = position.playUnchecked(move);
  return after.isCheck() && !after.hasDests();
}

Set<String> _legalMoves(Position position) => {
  for (final MapEntry(key: from, value: dests) in position.allMoveDests().entries)
    for (final to in dests.squares)
      for (final promotion in [false, true])
        if (NormalMove(from: from, to: to, promotion: promotion) case final move
            when position.isLegal(move))
          move.usi,
  for (final MapEntry(key: piece, value: dests) in position.allDropDests().entries)
    for (final to in dests.squares) DropMove(role: piece.role, to: to).usi,
};

class _Engine(final Process _process) {
  late final _lines = StreamIterator(
    _process.stdout.transform(utf8.decoder).transform(const LineSplitter()),
  );

  static Future<_Engine> start(String path) async {
    final engine = _Engine(await Process.start(path, const []));
    await engine.ask(['usi'], 'usiok');
    return engine;
  }

  /// Sends [commands], and reads until a line that starts with [end].
  Future<List<String>> ask(List<String> commands, String end) async {
    commands.forEach(_process.stdin.writeln);
    final lines = <String>[];
    while (await _lines.moveNext()) {
      lines.add(_lines.current);
      if (_lines.current.startsWith(end)) return lines;
    }
    throw Exception('The engine died (${await _process.exitCode}) on $commands');
  }

  Future<void> quit() async {
    _process.stdin.writeln('quit');
    await _process.exitCode;
  }
}
