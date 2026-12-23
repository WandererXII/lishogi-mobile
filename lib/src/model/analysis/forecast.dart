import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';

part 'forecast.freezed.dart';
part 'forecast.g.dart';

const kMaxForecastPlies = 30;

/// Contains the current set of conditional premoves ("forecast") in a correspondence game.
///
/// The lines are checked as the server and `ui/analyse/src/forecast` do.
@Freezed(fromJson: true, toJson: true)
sealed class const Forecast._() with _$Forecast {
  const factory({required bool onMyTurn, required IList<UsiPath> lines}) = _Forecast;

  /// Two forecasts are considered to collide if the current player cannot theoretically play both of them.
  /// For example, for gote, 7g7f 3c3d and 7g7f 8c8d are colliding forecasts, as gote cannot play both
  /// 3c3d and 8c8d in response to 7g7f. However, for sente they are not colliding forecasts.
  ///
  /// If it is the current player's turn, divergences on the first forecasted move are not considered to collide.
  /// For example, 7g7f and 2g2f are not collisions on sente's turn.
  bool _collides(UsiPath lhs, UsiPath rhs) {
    for (var i = 0; i < min(lhs.size, rhs.size); i++) {
      if (lhs[i] != rhs[i]) {
        if (onMyTurn) {
          return i != 0 && i.isEven;
        }
        return i.isOdd;
      }
    }

    // If the two forecast lines are the same up to the size of the smaller one, they are not considered
    // to be contradictory, but the smaller is considered a prefix of the larger
    return false;
  }

  bool _isLongEnough(UsiPath path) {
    return path.size >= (onMyTurn ? 1 : 2);
  }

  /// Returns the given line forecast steps, truncated to a reasonable length and ending with the viewing player's move.
  UsiPath _truncate(UsiPath path) {
    final requiredPlyMod = onMyTurn ? 1 : 0;

    // must end with player move
    return (path.size % 2 != requiredPlyMod ? path.penultimate : path).truncate(kMaxForecastPlies);
  }

  /// Returns whether the given path is part of a new candidate premove line that is not a prefix of the other saved conditional premove lines.
  bool isCandidate(UsiPath path) {
    final forecastCandidate = _truncate(path);
    if (!_isLongEnough(forecastCandidate)) {
      return false;
    }

    return lines.none((line) => line.contains(forecastCandidate));
  }

  @useResult
  Forecast add(UsiPath newLine) {
    final candidate = _truncate(newLine);
    if (!isCandidate(candidate)) {
      return this;
    }
    return copyWith(
      lines: lines
          .removeWhere((line) => candidate.contains(line) || _collides(line, candidate))
          .insert(0, candidate),
    );
  }

  @useResult
  Forecast remove(UsiPath line) {
    return copyWith(lines: lines.remove(line));
  }

  IList<UsiPath> linesStartingWith(MoveOrDrop move) =>
      lines.where((line) => line.head == UsiCharPair.fromMove(move)).toIList();

  @useResult
  Forecast playMove(MoveOrDrop move) {
    return copyWith(
      lines: linesStartingWith(move)
          .map((line) => line.tail)
          .whereNot((line) => line.isEmpty)
          .toIList(),
      onMyTurn: !onMyTurn,
    );
  }

  String toApiForecast(ViewNode currentNode) => jsonEncode(
    lines
        .map(
          (line) => currentNode
              .branchesOn(line)
              .map(
                (branch) => {
                  'ply': branch.position.ply,
                  'usi': branch.playedMove.move.usi,
                  'sfen': branch.position.sfen,
                  if (branch.playedMove.isCheck) 'check': true,
                },
              )
              .toList(growable: false),
        )
        .toList(growable: false),
  );
}
