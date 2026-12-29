import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/ongoing_game.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/board_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

const _kDefaultCardOpacity = 0.9;
const kGameCarouselFlexWeights = [6, 2];
const kGameCarouselPadding = EdgeInsets.symmetric(horizontal: 8.0);

/// A widget that displays a carousel of games.
class const GamesCarousel<T>({
  required final IList<T> list,
  required final Widget Function(T data) builder,
  required final void Function(int index)? onTap,
  required final Route<dynamic> Function(BuildContext) moreScreenRouteBuilder,
  required final int maxGamesToShow,
}) extends StatefulWidget {
  @override
  State<GamesCarousel<T>> createState() => _GamesCarouselState<T>();
}

class _GamesCarouselState<T>() extends State<GamesCarousel<T>> {
  final _controller = CarouselController();

  @override
  void initState() {
    super.initState();
    homeTabInteraction.addListener(_onTabInteraction);
  }

  @override
  void dispose() {
    homeTabInteraction.removeListener(_onTabInteraction);
    super.dispose();
  }

  void _onTabInteraction() {
    if (_controller.hasClients) {
      _controller.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Styles.verticalBodyPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: Styles.horizontalBodyPadding,
            child: ListSectionHeader(
              title: Text(context.l10n.nbGamesInPlay(widget.list.length)),
              onTap: widget.list.length > 2
                  ? () {
                      Navigator.of(context).push(widget.moreScreenRouteBuilder(context));
                    }
                  : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              height: _CarouselItemLayout.of(context).height,
              child: CarouselView.weighted(
                controller: _controller,
                padding: kGameCarouselPadding,
                shape: const RoundedRectangleBorder(borderRadius: Styles.cardBorderRadius),
                elevation: Theme.of(context).platform == TargetPlatform.iOS ? 0 : 1,
                flexWeights: kGameCarouselFlexWeights,
                itemSnapping: true,
                onTap: (index) {
                  widget.onTap?.call(index);
                },
                children: [for (final game in widget.list) widget.builder(game)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A widget that displays an ongoing game carousel item.
///
/// Typically used in a [GamesCarousel].
class const OngoingGameCarouselItem({required final OngoingGame game}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final timeLeft = game.secondsLeft != null
        ? relativeDate(context.l10n, DateTime.now().add(Duration(seconds: game.secondsLeft!)))
        : null;
    final timeTextStyle = TextStyle(
      fontSize: TextTheme.of(context).labelMedium?.fontSize,
      fontWeight: FontWeight.w500,
    );

    return Opacity(
      opacity: game.isRealTime || game.isMyTurn ? _kDefaultCardOpacity : 0.7,
      child: _BoardCarouselItem(
        isRealTimeGame: game.isRealTime,
        sfen: game.sfen,
        rule: game.variant.rule,
        orientation: game.orientation,
        lastMove: game.lastMove,
        description: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (game.isMyTurn) ...[
                      const Icon(Icons.timer, size: 16.0),
                      const SizedBox(width: 4.0),
                      if (timeLeft != null) Text(timeLeft, style: timeTextStyle),
                    ] else
                      Text(context.l10n.waitingForOpponent, style: timeTextStyle),
                  ],
                ),
                const SizedBox(height: 4.0),
                UserFullNameWidget.player(
                  user: game.opponent,
                  rating: game.opponentRating,
                  provisional: game.opponentProvisional,
                  aiLevel: game.opponentAiLevel,
                  style: Styles.boardPreviewTitle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _kCarouselItemPadding = 8.0;

/// The sizes of an item of a [GamesCarousel], when it is the main one.
class const _CarouselItemLayout._({
  required final double width,

  /// The width of the board with the hands on its sides.
  required final double thumbnailWidth,
  required final double boardHeight,
  required final double height,
}) {
  factory of(BuildContext context) {
    final totalFlex = kGameCarouselFlexWeights.reduce((a, b) => a + b);
    final width =
        (MediaQuery.widthOf(context) - 16.0) * kGameCarouselFlexWeights[0] / totalFlex -
        kGameCarouselPadding.horizontal;
    final thumbnailWidth = math.min(width - 2 * _kCarouselItemPadding, _kMaxCarouselThumbnailWidth);
    final board = BoardThumbnail.layoutFor(thumbnailWidth, handsPlacement: .beside);
    return _CarouselItemLayout._(
      width: width,
      thumbnailWidth: thumbnailWidth,
      boardHeight: board.size.height,
      height:
          _kCarouselItemPadding +
          board.size.height +
          MediaQuery.textScalerOf(context).scale(_kCarouselDescriptionHeight),
    );
  }
}

/// The largest thumbnail, for tablets.
const _kMaxCarouselThumbnailWidth = 360.0;

/// The height of the time and of the name of the opponent, with the default size of the text.
const _kCarouselDescriptionHeight = 58.0;

class const _BoardCarouselItem({
  /// Side by which the board is oriented.
  required final Side orientation,

  /// SFEN string describing the position of the board.
  required final String sfen,
  required final Rule rule,
  required final Widget description,

  /// Last move played, used to highlight corresponding squares.
  final MoveOrDrop? lastMove,

  /// Whether the game is a real-time game, so it will be highlighted differently.
  final bool isRealTimeGame = false,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boardPrefs = ref.watch(boardPreferencesProvider);
    final brightness = ColorScheme.of(context).brightness;

    final backgroundColor = lighten(
      isRealTimeGame ? context.lichessColors.brag : boardPrefs.boardTheme.colors.board,
      brightness == Brightness.light ? 0.25 : 0.0,
    );

    final foregroundColor = switch (ThemeData.estimateBrightnessForColor(backgroundColor)) {
      .light => Colors.black87,
      .dark => Colors.white,
    };

    final layout = _CarouselItemLayout.of(context);

    return ColoredBox(
      color: backgroundColor,
      child: OverflowBox(
        maxWidth: layout.width,
        minWidth: layout.width,
        child: IconTheme.merge(
          data: IconThemeData(color: foregroundColor),
          child: DefaultTextStyle.merge(
            // The counts of the pieces in hand have this color too.
            style: TextStyle(color: foregroundColor),
            child: Column(
              children: [
                const SizedBox(height: _kCarouselItemPadding),
                // Boards that are higher than the standard one are scaled down to its height.
                SizedBox(
                  height: layout.boardHeight,
                  child: FittedBox(
                    fit: .scaleDown,
                    child: BoardThumbnail(
                      rule: rule,
                      width: layout.thumbnailWidth,
                      handsPlacement: .beside,
                      sfen: sfen,
                      orientation: orientation,
                      lastMove: lastMove,
                      colorScheme: isRealTimeGame ? realTimeColors(context) : null,
                    ),
                  ),
                ),
                Expanded(child: description),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ShogiboardColorScheme realTimeColors(BuildContext context) {
    final brag = context.lichessColors.brag;
    return ShogiboardColorScheme(board: lighten(brag, 0.45), grid: darken(brag, 0.4));
  }
}
