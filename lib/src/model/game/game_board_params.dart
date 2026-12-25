import 'package:dartshogi/dartshogi.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:shogiground/shogiground.dart';

part 'game_board_params.freezed.dart';

@freezed
sealed class const GameBoardParams._() with _$GameBoardParams {
  const factory readonly({required Position position, MoveOrDrop? lastMove}) = ReadonlyBoardParams;

  const factory interactive({
    required Position position,
    required PlayerSide playerSide,
    required void Function(MoveOrDrop, {bool? viaDragAndDrop}) onMove,
    MoveOrDrop? lastMove,
  }) = InteractiveBoardParams;

  const factory empty({@Default(Rule.shogi) Rule rule}) = EmptyBoardParams;

  static const emptyBoard = EmptyBoardParams();

  String get sfen => switch (this) {
    ReadonlyBoardParams(:final position) => position.sfen,
    InteractiveBoardParams(:final position) => position.sfen,
    EmptyBoardParams(:final rule) => emptySfen(rule),
  };

  Rule get rule => switch (this) {
    ReadonlyBoardParams(:final position) => position.rule,
    InteractiveBoardParams(:final position) => position.rule,
    EmptyBoardParams(:final rule) => rule,
  };

  PlayerSide get playerSide => switch (this) {
    ReadonlyBoardParams() => PlayerSide.none,
    InteractiveBoardParams(:final playerSide) => playerSide,
    EmptyBoardParams() => PlayerSide.none,
  };
}

/// Board parameters for the high-performance path, where the caller owns a
/// [ShogiboardController] and drives it directly.
///
/// Mutually exclusive with [GameBoardParams]: the [controller] carries the live
/// position and game state (including `playerSide` and `sideToMove`), so this
/// only needs to provide what isn't part of the controller: the [onMove] callback.
class const ControllerBoardParams({
  /// The externally owned controller. [GameLayout] renders the board with it but
  /// never creates, disposes, or drives it.
  required final ShogiboardController controller,

  /// Called when the user completes a move on the board.
  final void Function(MoveOrDrop, {bool? viaDragAndDrop})? onMove,
});
