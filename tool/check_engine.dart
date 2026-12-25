import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dartshogi/dartshogi.dart' hide File;
import 'package:lichess_mobile/src/model/engine/fairy_format.dart';

/// Checks on this machine that the engine of the app and dartshogi agree about the rules.
///
/// Run it with `dart run tool/check_engine.dart` after an update of `multistockfish_variant` or
/// dartshogi. It needs `g++`. It compiles the sources of the plugin with the flags of the Android
/// build (`android/build.gradle.kts`), then, for each variant that has an engine:
///
/// - plays random games, comparing the position and the legal moves after each move;
/// - searches random positions, with pieces of the usual set anywhere: the engine must survive, and
///   answer with a legal move.
///
/// Name the variants to check only some of them: `dart run tool/check_engine.dart shogi dobutsu`.
/// `--engine=path` uses an engine that is compiled already.
///
/// The known disagreements are allowed: the engine takes the drop of a pawn that mates for a legal
/// move, which loses, and in dobutsu it does not know that a king can be left in check.
Future<void> main(List<String> arguments) async {
  const engineOption = '--engine=';
  final compiled = [
    for (final argument in arguments)
      if (argument.startsWith(engineOption)) argument.substring(engineOption.length),
  ];
  final names = [
    for (final argument in arguments)
      if (!argument.startsWith(engineOption)) argument,
  ];
  final rules = names.isEmpty ? _starts.keys : names.map(Rule.values.byName);

  final directory = await Directory.systemTemp.createTemp('check_engine');
  try {
    // Phones with a 32 bit processor take another path in the engine, which this does too.
    final paths = compiled.isNotEmpty
        ? compiled
        : [
            for (final is64Bit in [true, false]) await _compile(directory, is64Bit: is64Bit),
          ];
    for (final path in paths) {
      stdout.writeln(path);
      final engine = await _Engine.start(path);
      kFairyCheckshogiDefinition.forEach(engine.send);
      for (final rule in rules) {
        stdout.writeln('  ${rule.name}');
        await engine.ask([
          'setoption name USI_Variant value ${rule.name}',
          'setoption name USI_MultiPV value 1',
          'usinewgame',
          'isready',
        ], 'readyok');
        await _checkRules(engine, rule, games: 40);
        await _checkSearches(engine, rule, positions: 400);
      }
      await engine.quit();
    }
  } finally {
    await directory.delete(recursive: true);
  }
}

/// The positions from which games are played, for each variant that has an engine, besides the
/// initial one.
const _starts = {
  Rule.shogi: _shogiStarts,
  Rule.minishogi: [
    '4k/5/5/5/K4 b RBSGPrbsgp 1',
    // No king of sente, as in tsume
    '4k/5/5/5/5 b 2R2B2S2G2P 1',
  ],
  Rule.kyotoshogi: ['4k/5/5/5/K4 b PGTSpgts 1', '4k/5/5/5/5 b 2P2G2T2S 1'],
  Rule.checkshogi: _shogiStarts,
  Rule.dobutsu: ['1k1/3/3/1K1 b RBPrbp 1'],
};

const _shogiStarts = [
  // Many drops, with few pieces on the board
  '4k4/9/9/9/9/9/9/9/4K4 b RBGSNLPrbgsnlp 1',
  // No king of sente, as in tsume
  '4k4/9/9/9/9/9/9/9/9 b 2R2B4G4S4N4L18P 1',
];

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

Future<void> _checkRules(_Engine engine, Rule rule, {required int games}) async {
  final starts = [initialSfen(rule), ..._starts[rule]!];
  var positions = 0;
  var pawnDropMates = 0;
  var movesIntoCheck = 0;
  var skipped = 0;
  for (var game = 0; game < games; game++) {
    final initialPosition = parseSfen(rule, starts[game % starts.length]).getOrThrow();
    var position = initialPosition;
    final moves = <String>[];
    while (moves.length < 300) {
      final legalMoves = _legalMoves(position);
      if (isFairyPosition(position)) {
        final setup = fairyPositionCommand(initialPosition, moves);
        final sfen = (await engine.ask([
          setup,
          'd',
        ], 'Chased')).firstWhere((line) => line.startsWith('Sfen: ')).substring(6);
        final expectedSfen = toFairySfen(rule, makeSfen(position));
        if (_sortHands(sfen) != _sortHands(expectedSfen)) {
          throw Exception('Different positions after $setup\n$sfen\n$expectedSfen');
        }

        final perft = await engine.ask(['go perft 1'], 'Nodes searched');
        final engineMoves = {
          for (final line in perft)
            if (line.endsWith(': 1') && !line.contains(' searched'))
              fromFairyMove(rule, line.split(':').first),
        };
        final missing = legalMoves.difference(engineMoves);
        final excess = engineMoves.difference(legalMoves);
        if (missing.any((move) => !_isMoveIntoCheck(position, move)) ||
            excess.any((move) => !_isPawnDropMate(position, move))) {
          throw Exception('Different moves after $setup\nmissing: $missing\nin excess: $excess');
        }
        for (final move in legalMoves) {
          if (fromFairyMove(rule, toFairyMove(position, move)) != move) {
            throw Exception('$move is not converted both ways in ${makeSfen(position)}');
          }
        }
        pawnDropMates += excess.length;
        movesIntoCheck += missing.length;
        positions++;
      } else {
        skipped++;
      }

      // Shogi is played on after a repetition, to reach more positions.
      if (legalMoves.isEmpty || (rule != Rule.shogi && position.isEnd())) break;
      final move = legalMoves.elementAt(_random.nextInt(legalMoves.length));
      moves.add(move);
      position = position.playUnchecked(MoveOrDrop.parse(move)!);
    }
  }
  stdout.writeln(
    '    $positions positions ($skipped not for the engine), same moves but for '
    '$pawnDropMates mating pawn drops and $movesIntoCheck moves into check',
  );
}

/// The engine writes the hands in another order.
String _sortHands(String sfen) {
  final fields = sfen.split(' ');
  final pieces = RegExp(r'\d*[a-zA-Z]').allMatches(fields[2]).map((match) => match[0]!).toList()
    ..sort();
  return [...fields.take(2), pieces.join(), ...fields.skip(3)].join(' ');
}

Future<void> _checkSearches(_Engine engine, Rule rule, {required int positions}) async {
  var pawnDropMates = 0;
  await engine.ask(['setoption name USI_MultiPV value 3', 'isready'], 'readyok');
  for (var i = 0; i < positions; i++) {
    final position = _randomPosition(rule);
    final lines = await engine.ask([
      fairyPositionCommand(position, const []),
      'go movetime 30',
    ], 'bestmove');
    final answer = fromFairyMove(rule, lines.last.split(' ')[1]);
    final legalMoves = _legalMoves(position);
    if (_isPawnDropMate(position, answer)) {
      pawnDropMates++;
    } else if (legalMoves.isEmpty ? answer != 'resign' : !legalMoves.contains(answer)) {
      throw Exception('The engine answered $answer in ${makeSfen(position)}');
    }
    if (rule == Rule.checkshogi) _expectWinIfCheck(position, legalMoves, lines);
  }
  stdout.writeln('    $positions searches, $pawnDropMates mating pawn drops played');
}

/// In checkshogi, the engine must see that a check wins.
void _expectWinIfCheck(Position position, Set<String> legalMoves, List<String> lines) {
  final canCheck = legalMoves.any(
    (move) => position.playUnchecked(MoveOrDrop.parse(move)!).isCheck(),
  );
  final score = lines.lastWhere((line) => line.contains(' multipv 1 '), orElse: () => '');
  if (canCheck != score.contains('score mate 1 ')) {
    throw Exception('Check: $canCheck, but the engine said $score in ${makeSfen(position)}');
  }
}

/// A position that can be played, with the pieces of the usual set on the board or in the hands.
Position _randomPosition(Rule rule) {
  final initial = parseSfen(rule, initialSfen(rule)).getOrThrow();
  while (true) {
    var board = Board.empty;
    var hands = Hands.empty;
    final squares = fullSquareSet(rule).squares.toList()..shuffle(_random);
    for (final (_, initialPiece) in initial.board.pieces) {
      final piece = Piece(
        side: initialPiece.side,
        role: unpromoteForHand(rule, initialPiece.role) ?? initialPiece.role,
      );
      final isKing = piece.role == Role.king;
      final side = isKing ? piece.side : Side.values[_random.nextInt(2)];
      if (!isKing && _random.nextInt(3) == 0) {
        hands = hands.store(Piece(side: side, role: piece.role));
      } else {
        final promoted = _random.nextInt(3) == 0 ? promote(rule, piece.role) : null;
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
    if (position.validate(strict: true).isSuccess() && isFairyPosition(position)) return position;
  }
}

bool _isPawnDropMate(Position position, String usi) {
  final move = MoveOrDrop.parse(usi);
  if (move is! DropMove || move.role != Role.pawn || position.isLegal(move)) return false;
  final after = position.playUnchecked(move);
  return after.isCheck() && !after.hasDests();
}

/// Legal in dobutsu, but the engine does not know it.
bool _isMoveIntoCheck(Position position, String usi) =>
    position.rule == Rule.dobutsu &&
    position.playUnchecked(MoveOrDrop.parse(usi)!).isCheck(position.turn);

Set<String> _legalMoves(Position position) => {
  for (final MapEntry(key: from, value: dests) in position.allMoveDests().entries)
    for (final to in dests.squares)
      for (final promotion in [false, true])
        if (NormalMove(from: from, to: to, promotion: promotion) case final move
            when position.isLegal(move))
          move.usi,
  for (final MapEntry(key: piece, value: dests) in position.allDropDests().entries)
    for (final to in dests.squares)
      for (final role in [
        piece.role,
        // Either side of a piece can be dropped in kyotoshogi.
        if (position.rule == Rule.kyotoshogi) ?promote(position.rule, piece.role),
      ])
        if (DropMove(role: role, to: to) case final move when position.isLegal(move)) move.usi,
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

  void send(String command) => _process.stdin.writeln(command);

  /// Sends [commands], and reads until a line that starts with [end].
  Future<List<String>> ask(List<String> commands, String end) async {
    commands.forEach(send);
    final lines = <String>[];
    while (await _lines.moveNext()) {
      lines.add(_lines.current);
      if (_lines.current.startsWith(end)) return lines;
    }
    throw Exception('The engine died (${await _process.exitCode}) on $commands');
  }

  Future<void> quit() async {
    send('quit');
    await _process.exitCode;
    await _lines.cancel();
  }
}
