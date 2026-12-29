import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';

enum ImportFormat() {
  sfen,
  usi,
  kif,
  csa;

  String get label => name.toUpperCase();
}

/// Why a text cannot be imported.
enum ImportError() {
  /// The text has none of the known formats, or is a SFEN or USI moves that are not valid.
  unknown,

  /// The text is KI2, whose moves do not tell where the pieces come from.
  ki2,

  /// The position that a KIF or CSA starts from is not valid.
  position,

  /// A line of a KIF or CSA cannot be read, or its first move is illegal: [ImportFailure.source].
  line,
}

sealed class const GameImport() {
  /// Reads a game or a position in any of the formats of [ImportFormat].
  factory parse(String text) {
    // The mark that some editors put at the start of a file.
    final content = text.replaceFirst('\uFEFF', '').trim();
    if (content.isEmpty) return const ImportFailure(ImportError.unknown);

    if (UsiLine.tryParseAnyVariant(content) case (final variant, final line)) {
      return ImportedGame._(
        format: line.moves.isEmpty ? .sfen : .usi,
        variant: variant,
        line: line,
      );
    }
    if (_csaRegex.hasMatch(content)) {
      // A file can have several games.
      final csa = content.split(_csaSeparatorRegex).firstWhere((game) => game.trim().isNotEmpty);
      return _import(.csa, () => parseCsa(csa).getOrThrow());
    }
    if (_ki2MoveRegex.hasMatch(content) && !_kifOriginRegex.hasMatch(content)) {
      return const ImportFailure(ImportError.ki2);
    }
    final import = _import(.kif, () => parseKif(content).getOrThrow());
    // The parser takes any text without a move for the header of a game that has none.
    return import is ImportedGame &&
            import.record!.steps.isEmpty &&
            !_kifPositionRegex.hasMatch(content)
        ? const ImportFailure(ImportError.unknown)
        : import;
  }
}

class const ImportFailure(
  final ImportError error, {

  /// The part of the text that cannot be read.
  final String? source,
}) extends GameImport;

@immutable
class const ImportedGame._({
  required final ImportFormat format,
  required final Variant variant,

  /// The start position and the moves of the main line, all legal.
  required final UsiLine line,

  /// What a KIF or CSA has besides the moves. Its moves may be illegal.
  final GameRecord? record,
}) extends GameImport {
  /// The number of the first move that was left out with all that follow, as it is illegal. Null if
  /// the main line is complete.
  int? get illegalMoveNumber => record != null && line.moves.length < record!.steps.length
      ? line.position.moveNumber + line.moves.length
      : null;

  String? playerName(Side side) => record?.tags[side == .sente ? 'Sente' : 'Gote'];

  /// The time control, if it is written in a way that is understood.
  ClockConfig? get clockConfig {
    final tags = record?.tags;
    final text = tags?['TimeControl'];
    if (text == null) return null;
    final config = _kifClock(text) ?? _csaClock(text);
    final byoyomi = switch (tags!['Byoyomi']) {
      final text? => _kifSeconds(text),
      null => null,
    };
    return byoyomi != null ? config?.copyWith(byoyomi: byoyomi) : config;
  }

  /// The time spent on each move of [line], null if it is not known.
  IList<Duration>? get moveTimes {
    final steps = record?.steps.take(line.moves.length);
    // Without a clock, some programs write that every move took no time.
    if (steps == null ||
        steps.any((step) => step.timeSpent == null) ||
        steps.every((step) => step.timeSpent == Duration.zero)) {
      return null;
    }
    return steps.map((step) => step.timeSpent!).toIList();
  }

  /// The time left after each move of [line], null if it cannot be worked out.
  IList<Duration>? get clocks {
    final config = clockConfig;
    final times = moveTimes;
    if (config == null || config.isInfinite || times == null) return null;
    final left = [config.startTime, config.startTime];
    final isInByoyomi = [config.startsInByoyomi, config.startsInByoyomi];
    final clocks = <Duration>[];
    for (final (index, time) in times.indexed) {
      final player = index % 2;
      final rest = left[player] - time;
      if (config.hasByoyomi && rest <= Duration.zero) isInByoyomi[player] = true;
      left[player] = isInByoyomi[player]
          ? Duration(seconds: config.byoyomi)
          : rest > Duration.zero
          ? rest + Duration(seconds: config.increment)
          : Duration.zero;
      clocks.add(left[player]);
    }
    return clocks.lock;
  }
}

GameImport _import(ImportFormat format, GameRecord Function() parse) {
  final GameRecord record;
  try {
    record = parse();
  } on KifException catch (e) {
    return switch (e.cause) {
      .board || .hands => const ImportFailure(ImportError.position),
      .handicap || .step || .variationDepth => ImportFailure(ImportError.line, source: e.source),
    };
  } on CsaException catch (e) {
    return switch (e.cause) {
      .position || .board || .hands => const ImportFailure(ImportError.position),
      .handicap || .step => ImportFailure(ImportError.line, source: e.source),
    };
  } on Exception {
    return const ImportFailure(ImportError.position);
  }

  final start = positionFromSfen(record.initialPosition.sfen, rule: record.rule);
  final moves = <MoveOrDrop>[];
  Position position = start;
  for (final RecordStep(:move) in record.steps) {
    if (!position.isLegal(move)) break;
    position = position.playUnchecked(move);
    moves.add(move);
  }
  if (moves.isEmpty && record.steps.isNotEmpty) {
    return ImportFailure(ImportError.line, source: record.steps.first.move.usi);
  }
  return ImportedGame._(
    format: format,
    variant: Variant.values.firstWhere((variant) => variant.rule == record.rule),
    line: UsiLine(position: start, moves: moves),
    record: record,
  );
}

/// The position or a move of a CSA, which can follow others on a line that is not a comment.
final _csaRegex = RegExp(
  r"^(?:[^'*\n][^\n]*,)?(?:PI|P1[-+ ]|P[-+]\d\d|[-+]\d{4}[A-Z]{2})",
  multiLine: true,
);
final _csaSeparatorRegex = RegExp(r'^/\s*$', multiLine: true);

final _ki2MoveRegex = RegExp(r'[▲△▼▽☗☖]\s*(?:[1-9１-９][1-9１-９一二三四五六七八九]|同)');

/// The square that a move of a KIF starts from.
final _kifOriginRegex = RegExp('[(（][1-9１-９][0-9０-９]{1,3}[)）]');

/// What gives the position of a KIF without moves: its handicap, or a diagram.
final _kifPositionRegex = RegExp(r'^\s*(?:手合割\s*[:：]|\|)', multiLine: true);

// Without a repeated group that can match digits in several ways: a long number would take forever.
const _kifTime = r'((?:\d+(?:時間|分|秒))*\d*)';

/// `600秒|30秒(1)+0秒` as lishogi writes it, or `5分+30秒`: the time, the byoyomi with its periods
/// and the increment.
final _kifClockRegex = RegExp(
  '^$_kifTime(?:[+|]$_kifTime)?'
  r'(?:\((\d)\))?'
  '(?:[+|]$_kifTime)?\$',
);
final _kifTimeRegex = RegExp(r'^(?:(\d+)時間)?(?:(\d+)分)?(?:(\d+)秒?)?$');

/// `00:10+30`, in hours and minutes, with the seconds if there are three numbers.
final _csaClockRegex = RegExp(r'^(\d+):(\d+)(?::(\d+))?[+|](\d+)(?:[+|](\d+))?$');

ClockConfig? _kifClock(String text) {
  final match = _kifClockRegex.firstMatch(text.replaceAll(RegExp(r'\s'), ''));
  final time = match == null ? null : _kifSeconds(match[1]!);
  if (time == null) return null;
  return ClockConfig(
    time,
    byoyomi: _kifSeconds(match![2] ?? '') ?? 0,
    periods: math.max(1, int.parse(match[3] ?? '1')),
    increment: _kifSeconds(match[4] ?? '') ?? 0,
  );
}

int? _kifSeconds(String text) {
  final match = _kifTimeRegex.firstMatch(text.trim());
  if (match == null || text.trim().isEmpty) return null;
  int number(int group) => int.tryParse(match[group] ?? '') ?? 0;
  return number(1) * 3600 + number(2) * 60 + number(3);
}

ClockConfig? _csaClock(String text) {
  final match = _csaClockRegex.firstMatch(text.trim());
  if (match == null) return null;
  int number(int group) => int.tryParse(match[group] ?? '') ?? 0;
  return ClockConfig(
    number(1) * 3600 + number(2) * 60 + number(3),
    byoyomi: number(4),
    increment: number(5),
  );
}
