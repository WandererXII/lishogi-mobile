import 'package:material_ui/material_ui.dart';

/// An icon with the outline of a shogi piece, used like an [Icon].
class const ShogiPieceIcon({final double? size, final Color? color, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final iconColor = color ?? theme.color ?? ColorScheme.of(context).onSurface;
    return CustomPaint(
      size: Size.square(size ?? theme.size ?? 24.0),
      painter: _ShogiPiecePainter(
        iconColor.withValues(alpha: iconColor.a * (theme.opacity ?? 1.0)),
      ),
    );
  }
}

class const _ShogiPiecePainter(final Color color) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const corners = [
      Offset(0.5, 0.1),
      Offset(0.77, 0.24),
      Offset(0.88, 0.88),
      Offset(0.12, 0.88),
      Offset(0.23, 0.24),
    ];
    canvas.drawPath(
      Path()
        ..addPolygon([for (final corner in corners) corner.scale(size.width, size.height)], true),
      Paint()
        ..color = color
        ..style = .stroke
        ..strokeJoin = .round
        ..strokeWidth = size.width / 12,
    );
  }

  @override
  bool shouldRepaint(_ShogiPiecePainter oldDelegate) => color != oldDelegate.color;
}
