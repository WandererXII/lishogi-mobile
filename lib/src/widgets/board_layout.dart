import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/widgets.dart';
import 'package:shogiground/shogiground.dart';

/// Where the pieces in hand are.
enum HandsPlacement() {
  /// No room is kept for the hands.
  none,

  /// The hand of the opponent is above the board on the left, and that of the player below it on the
  /// right. For portrait screens.
  aboveAndBelow,

  /// The hand of the opponent is at the top left of the board, and that of the player at the bottom
  /// right. For landscape screens.
  beside,
}

/// The sizes and positions of a board and its hands.
///
/// All the screens with a board compute it here from the room they have. [BoardWidget] and
/// [StaticBoardWidget] draw it. A hand does not take the whole width of the board, so in portrait
/// there is some room next to it, the [opponentCompanionRect] and [playerCompanionRect], which can
/// show the players when the screen is not high enough for more rows.
@immutable
class const BoardLayout._({
  /// The variant, which decides the shape of the board and the pieces in hand.
  required final Rule rule,

  /// The width of the board, with its border.
  required final double boardWidth,

  /// Whether the board has a border, whose width is in proportion to the squares.
  required final bool hasBorder,

  /// The width of the pieces in hand.
  required final double handSquareWidth,
  required final HandsPlacement placement,
}) {
  /// The largest board that fits in the given space.
  ///
  /// With [HandsPlacement.aboveAndBelow] the pieces in hand are as big as those on the board, but
  /// they are the first to shrink when the height is limited, down to a size that is still easy to
  /// touch.
  factory fit({
    required double maxWidth,
    required double maxHeight,
    required HandsPlacement placement,
    Rule rule = Rule.shogi,
    bool hasBorder = false,
  }) {
    final Dimensions(:files, :ranks) = dimensions(rule);
    final roles = handRoles(rule).length;
    final effectivePlacement = roles == 0 ? HandsPlacement.none : placement;
    final width = math.max(0.0, maxWidth);
    final height = math.max(0.0, maxHeight);

    // The size of the board with its border, for squares with a width of 1.
    final border = hasBorder ? 2 * kBorderRatio : 0.0;
    final relativeWidth = files + border;
    final relativeHeight = ranks / kSquareAspectRatio + border;

    final double squareWidth;
    final double handSquareWidth;
    switch (effectivePlacement) {
      case HandsPlacement.none:
        squareWidth = math.min(width / relativeWidth, height / relativeHeight);
        handSquareWidth = 0;
      case HandsPlacement.beside:
        squareWidth = math.min(
          math.max(0.0, width - 2 * kHandGap) / (relativeWidth + 2),
          height / relativeHeight,
        );
        // All the pieces of a hand must fit along the board.
        handSquareWidth = [
          squareWidth,
          _kMaxHandSquareWidth,
          squareWidth * relativeHeight * kSquareAspectRatio / roles,
        ].reduce(math.min);
      case HandsPlacement.aboveAndBelow:
        final available = math.max(0.0, height - 2 * kHandGap);
        final fullWidth = width / relativeWidth;
        // The height that is left for one hand, if the board takes the whole width.
        final handHeight = (available - fullWidth * relativeHeight) / 2;
        final maxHand = math.min(width / roles, _kMaxHandSquareWidth);
        if (handHeight >= _kMinHandSquareWidth / kSquareAspectRatio) {
          squareWidth = fullWidth;
          handSquareWidth = [fullWidth, maxHand, handHeight * kSquareAspectRatio].reduce(math.min);
        } else {
          final withSmallHands =
              (available - 2 * _kMinHandSquareWidth / kSquareAspectRatio) / relativeHeight;
          // The pieces in hand are never bigger than those on the board.
          squareWidth = withSmallHands >= _kMinHandSquareWidth
              ? math.min(fullWidth, withSmallHands)
              : math.min(fullWidth, available / (relativeHeight + 2 / kSquareAspectRatio));
          handSquareWidth = math.min(squareWidth, math.min(_kMinHandSquareWidth, maxHand));
        }
    }

    return BoardLayout._(
      rule: rule,
      boardWidth: squareWidth * relativeWidth,
      hasBorder: hasBorder,
      handSquareWidth: handSquareWidth,
      placement: effectivePlacement,
    );
  }

  /// The height of the board, with its border.
  double get boardHeight {
    final ShogiboardGeometry(:height, :borderWidth) = geometry(.sente);
    return height + (hasBorder ? 2 * borderWidth : 0);
  }

  Size get boardSize => Size(boardWidth, boardHeight);

  /// Whether the hands of [rule] are narrow enough to show something next to them in portrait.
  ///
  /// There is no such room without hands, or if they can be about as wide as the board.
  static bool hasCompanionRoom(Rule rule) {
    final roles = handRoles(rule).length;
    return roles > 0 && dimensions(rule).files - roles >= 2;
  }

  /// The width of a square of the board.
  double get squareWidth => geometry(.sente).squareWidth;

  /// Where the squares are, relative to the top left corner of the grid, inside of the border.
  ShogiboardGeometry geometry(Side orientation) => ShogiboardGeometry.fromRule(
    rule,
    width: boardWidth,
    orientation: orientation,
    border: hasBorder,
  );

  Axis get handAxis => placement == .beside ? Axis.vertical : Axis.horizontal;

  /// The size of one hand.
  Size get handSize {
    if (placement == .none) return Size.zero;
    final roles = handRoles(rule).length;
    final squareHeight = handSquareWidth / kSquareAspectRatio;
    return placement == .beside
        ? Size(handSquareWidth, squareHeight * roles)
        : Size(handSquareWidth * roles, squareHeight);
  }

  /// The size of the board and its hands.
  Size get size => switch (placement) {
    .none => boardSize,
    .beside => Size(boardWidth + 2 * (handSize.width + kHandGap), boardHeight),
    .aboveAndBelow => Size(boardWidth, boardHeight + 2 * (handSize.height + kHandGap)),
  };

  /// The position of the board in [size].
  Rect get boardRect =>
      switch (placement) {
        .none => Offset.zero,
        .beside => Offset(handSize.width + kHandGap, 0),
        .aboveAndBelow => Offset(0, handSize.height + kHandGap),
      } &
      boardSize;

  /// The position in [size] of the hand of the side at the top of the board.
  Rect get opponentHandRect => Offset.zero & handSize;

  /// The position in [size] of the hand of the side at the bottom of the board.
  Rect get playerHandRect =>
      Offset(size.width - handSize.width, size.height - handSize.height) & handSize;

  /// The position in [size] of the place of [role], in the hand at the bottom of the board or in
  /// that at the top.
  Rect handPieceRect(Role role, {required bool isPlayer}) {
    final roles = handRoles(rule);
    // The strongest pieces are on the right, or next to the middle of the screen if the hands are on
    // the sides of the board.
    final isReversed = handAxis == .horizontal || !isPlayer;
    final position = roles.indexOf(role);
    final index = isReversed ? roles.length - 1 - position : position;
    final squareSize = Size(handSquareWidth, handSquareWidth / kSquareAspectRatio);
    return (isPlayer ? playerHandRect : opponentHandRect).topLeft +
            (handAxis == .horizontal
                ? Offset(index * squareSize.width, 0)
                : Offset(0, index * squareSize.height)) &
        squareSize;
  }

  /// The empty space on the right of the hand above the board.
  Rect get opponentCompanionRect => placement == .aboveAndBelow
      ? Rect.fromLTRB(
          math.min(size.width, handSize.width + _kCompanionGap),
          0,
          size.width,
          handSize.height,
        )
      : Rect.zero;

  /// The empty space on the left of the hand below the board.
  Rect get playerCompanionRect => placement == .aboveAndBelow
      ? Rect.fromLTRB(
          0,
          size.height - handSize.height,
          math.max(0.0, size.width - handSize.width - _kCompanionGap),
          size.height,
        )
      : Rect.zero;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoardLayout &&
          other.rule == rule &&
          other.boardWidth == boardWidth &&
          other.hasBorder == hasBorder &&
          other.handSquareWidth == handSquareWidth &&
          other.placement == placement;

  @override
  int get hashCode => Object.hash(rule, boardWidth, hasBorder, handSquareWidth, placement);
}

/// The space between the board and the hands.
const kHandGap = 4.0;

/// The space between a hand and what is shown next to it.
const _kCompanionGap = 6.0;

/// The smallest width of the pieces in hand, when only their size is reduced to save height.
const _kMinHandSquareWidth = 34.0;

/// The largest width of the pieces in hand, for tablets.
const _kMaxHandSquareWidth = 64.0;

/// Shows [board], drawn with the [layout], and what goes next to it.
class const BoardWithCompanions({
  required final BoardLayout layout,
  required final Widget board,

  /// Shown on the right of the hand above the board.
  final Widget? opponentCompanion,

  /// Shown on the left of the hand below the board.
  final Widget? playerCompanion,

  /// Shown on the right of the board, with the same height, typically an evaluation gauge.
  final Widget? gauge,

  /// The width of the [gauge].
  final double gaugeWidth = 0,

  /// The space between the board and the [gauge].
  final double gaugeMargin = 0,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final BoardLayout(:size, :boardRect) = layout;
    final width = size.width + (gauge != null ? gaugeWidth + gaugeMargin : 0);
    return SizedBox(
      width: width,
      height: size.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, top: 0, width: size.width, height: size.height, child: board),
          if (gauge != null)
            Positioned(
              top: boardRect.top,
              left: size.width + gaugeMargin,
              width: gaugeWidth,
              height: boardRect.height,
              child: gauge!,
            ),
          if (opponentCompanion != null)
            Positioned.fromRect(
              rect: Rect.fromLTRB(
                layout.opponentCompanionRect.left,
                layout.opponentCompanionRect.top,
                width,
                layout.opponentCompanionRect.bottom,
              ),
              child: opponentCompanion!,
            ),
          if (playerCompanion != null)
            Positioned.fromRect(rect: layout.playerCompanionRect, child: playerCompanion!),
        ],
      ),
    );
  }
}
