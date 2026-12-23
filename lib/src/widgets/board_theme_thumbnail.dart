import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// A row of empty squares of a [BoardTheme].
class const BoardThemeThumbnail({
  required final BoardTheme theme,
  final int squares = 6,
  final double height = 44.0,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = theme.colors;
    final image = colors.boardImage;
    final border = BorderSide(color: colors.grid);
    return Container(
      width: squares * height * kSquareAspectRatio,
      height: height,
      decoration: BoxDecoration(
        color: colors.board,
        image: image != null
            ? DecorationImage(image: image, fit: .cover, alignment: .topLeft)
            : null,
        border: Border.fromBorderSide(border),
      ),
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          for (var i = 0; i < squares; i++)
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(border: i > 0 ? Border(left: border) : null),
              ),
            ),
        ],
      ),
    );
  }
}
