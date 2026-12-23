import 'package:dartshogi/dartshogi.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';

part 'usi.freezed.dart';
part 'usi.g.dart';

/// The id of a move among those of a position, as `UsiCharPair` in scalashogi.
@Freezed(fromJson: true, toJson: true, toStringOverride: false)
sealed class const UsiCharPair._() with _$UsiCharPair {
  const factory(String a, String b) = _UsiCharPair;

  factory fromStringId(String id) {
    if (id.length != 2) {
      throw ArgumentError('Invalid id $id');
    }
    return UsiCharPair(id[0], id[1]);
  }

  /// Creates a UsiCharPair from a USI move.
  ///
  /// Throws an [ArgumentError] if the move is invalid.
  factory fromUsi(String usi, {Rule rule = Rule.shogi}) {
    final move = MoveOrDrop.parse(usi);
    if (move == null) {
      throw ArgumentError('Invalid usi $usi');
    }
    return UsiCharPair.fromMove(move, rule: rule);
  }

  factory fromMove(MoveOrDrop move, {Rule rule = Rule.shogi}) =>
      UsiCharPair.fromStringId(scalashogiCharPair(move, rule));

  /// Creates a disambiguated [UsiCharPair] for duplicate variations of the same move.
  ///
  /// For [duplicateIndex] <= 0, returns [base] unchanged.
  /// For [duplicateIndex] > 0, encodes the duplicate index using Unicode private use area (0xE000..0xF8FF).
  factory disambiguated(UsiCharPair base, int duplicateIndex) {
    final cleanBase = base.basePair;
    if (duplicateIndex <= 0) return cleanBase;
    return UsiCharPair(
      cleanBase.a,
      String.fromCharCode(0xE000 + (duplicateIndex << 8) | cleanBase.b.codeUnitAt(0)),
    );
  }

  /// Returns the base [UsiCharPair] without any disambiguation encoding.
  UsiCharPair get basePair {
    final bCode = b.codeUnitAt(0);
    if (bCode >= 0xE000 && bCode <= 0xF8FF) {
      return UsiCharPair(a, String.fromCharCode(bCode & 0xFF));
    }
    return this;
  }

  factory fromJson(Map<String, dynamic> json) => _$UsiCharPairFromJson(json);

  @override
  String toString() => '$a$b';
}

/// Compact representation of a path to a game node made from concatenated
/// UsiCharPair strings.
@Freezed(fromJson: true, toJson: true)
sealed class const UsiPath._() with _$UsiPath {
  const factory(String value) = _UsiPath;

  factory fromId(UsiCharPair id) => UsiPath(id.toString());
  factory fromIds(Iterable<UsiCharPair> ids) => UsiPath(ids.map((id) => id.toString()).join(''));

  factory fromNodeList(Iterable<Branch> nodeList) {
    final path = StringBuffer();
    for (final node in nodeList) {
      path.write(node.id);
    }
    return UsiPath(path.toString());
  }

  factory join(UsiPath a, UsiPath b) => UsiPath(a.value + b.value);

  /// Creates a UsiPath from a list of USI moves.
  ///
  /// Throws an [ArgumentError] if any of the moves is invalid.
  factory fromUsiMoves(Iterable<UsiMove> moves, {Rule rule = Rule.shogi}) {
    final path = StringBuffer();
    for (final move in moves) {
      path.write(UsiCharPair.fromUsi(move, rule: rule));
    }
    return UsiPath(path.toString());
  }

  static const empty = UsiPath('');

  UsiPath operator +(UsiCharPair id) => UsiPath(value + id.toString());

  UsiCharPair operator [](int index) {
    assert(index >= 0 && index < size);
    return UsiCharPair(value[index * 2], value[index * 2 + 1]);
  }

  bool contains(UsiPath other) => value.startsWith(other.value);

  UsiPath stripPrefix(UsiPath prefix) =>
      contains(prefix) ? UsiPath(value.substring(prefix.value.length)) : this;

  UsiPath truncate(int maxSize) =>
      size <= maxSize ? this : UsiPath(value.substring(0, maxSize * 2));

  int get size => value.length ~/ 2;

  UsiCharPair? get head => value.isEmpty ? null : UsiCharPair(value[0], value[1]);

  UsiCharPair? get last =>
      value.isEmpty ? null : UsiCharPair(value[value.length - 2], value[value.length - 1]);

  UsiPath get tail => value.isEmpty ? UsiPath.empty : UsiPath(value.substring(2));

  UsiPath get penultimate =>
      value.isEmpty ? UsiPath.empty : UsiPath(value.substring(0, value.length - 2));

  bool get isEmpty => value.isEmpty;

  factory fromJson(Map<String, dynamic> json) => _$UsiPathFromJson(json);
}
