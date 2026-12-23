import 'package:dartshogi/dartshogi.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

/// How moves are written.
///
/// [serverId] is the value of the `notation` preference of the server, which has others: the ones
/// of the KIF and USI files are shown with the closest one here.
enum MoveNotation(final int serverId, final String label, final String example) {
  western(0, 'Western', 'P-76'),
  kawasaki(1, 'Kitao-Kawasaki', '歩-76'),
  japanese(2, 'Japanese', '７六歩'),
  westernEngine(3, 'Western engine', 'P-7f'),
  yorozuya(6, 'Yorozuya', '午六歩');

  static MoveNotation fromServerId(int id) => switch (id) {
    1 => kawasaki,
    2 || 4 => japanese,
    3 || 5 => westernEngine,
    6 => yorozuya,
    _ => western,
  };

  /// Whether the moves are preceded by the symbol of the side that plays them, in texts.
  bool get showsSide => this == kawasaki || this == japanese;
}

const _senteSymbol = '☗';
const _goteSymbol = '☖';

String sideSymbol(Side side) => side == Side.sente ? _senteSymbol : _goteSymbol;

/// Writes [move], which is played in [position].
///
/// Some notations have a special form for a move to the square of the previous one. That square is
/// [previousDest], which can be left out if [position] was reached by playing moves.
///
/// With [withSide], the symbol of the side is added if [notation] uses it.
String moveText(
  MoveNotation notation,
  Position position,
  MoveOrDrop move, {
  Square? previousDest,
  bool withSide = false,
}) {
  final last = previousDest ?? position.history.lastMoveOrDrop?.to;
  final text = switch (notation) {
    .western => makeWesternMoveOrDrop(position, move),
    .kawasaki => makeKitaoKawasakiMoveOrDrop(position, move, last),
    .japanese => makeJapaneseMoveOrDrop(position, move, last),
    .westernEngine => makeWesternEngineMoveOrDrop(position, move),
    .yorozuya => makeYorozuyaMoveOrDrop(position, move, last),
  };
  if (text == null) return move.usi;
  return withSide && notation.showsSide ? '${sideSymbol(position.turn)}$text' : text;
}

/// Writes the moves of a line starting from [position], stopping at the first illegal one.
List<String> lineText(
  MoveNotation notation,
  Position position,
  Iterable<MoveOrDrop> moves, {
  Square? previousDest,
  bool withSide = false,
}) {
  Position current = position;
  Square? last = previousDest;
  final texts = <String>[];
  for (final move in moves) {
    if (!current.isLegal(move)) break;
    texts.add(moveText(notation, current, move, previousDest: last, withSide: withSide));
    current = current.playUnchecked(move);
    last = move.to;
  }
  return texts;
}

final _usiInText = RegExp(
  r'\[usi:(?:(\d+)\.)?((?:\d\d?[a-p]|[A-Z]\*)(?:\d\d?[a-p])?\d\d?[a-p][+=]?)\]',
);

/// Writes the moves of a comment, as `[usi:7g7f]` or `[usi:12.7g7f]`, in the preferred notation.
///
/// The number is the ply of the position in which the move is played. It decides between [position],
/// on which the comment is, and [parent], the one before it, for example for a better move.
String replaceUsiInText(
  MoveNotation notation,
  String text, {
  required Position position,
  Position? parent,
}) => text.replaceAllMapped(_usiInText, (match) {
  final usi = match[2]!;
  final move = MoveOrDrop.parse(usi);
  if (move == null) return '[$usi]';

  final ply = int.tryParse(match[1] ?? '') ?? position.ply;
  final positions = [position, ?parent];
  for (final from in ply.isEven == position.ply.isEven ? positions : positions.reversed) {
    if (from.isLegal(move)) return moveText(notation, from, move, withSide: true);
  }
  return '[$usi]';
});

final _i18nInText = RegExp(r'i18n\{([^}]+)\}');

/// Writes the templates of the comments of the computer analysis, as `i18n{blunder;}`.
String replaceAdviceInText(String text) => text.replaceAllMapped(_i18nInText, (match) {
  final parts = match[1]!.split(';').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  final [key, ...args] = parts;
  return switch (key) {
    'inaccuracy' => 'Inaccuracy',
    'mistake' => 'Mistake',
    'blunder' => 'Blunder',
    'dotSymbol' => '.',
    'mateCreatedDescription' => 'Checkmate is now unavoidable',
    'mateDelayedDescription' => 'Not the best checkmate sequence',
    'mateLostDescription' => 'Lost forced checkmate sequence',
    'bestMoveWasX' => 'Best move was ${args.firstOrNull ?? '?'}',
    _ => key,
  };
});
