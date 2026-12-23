import 'package:dartshogi/dartshogi.dart';
import 'package:material_ui/material_ui.dart';

/// Indicates the side of the player based on the current theme.
class const SideIndicator({super.key, required final Side side, required final double size})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    // Sente is black and gote is white.
    final isFilled = isLight == (side == .sente);
    return Icon(isFilled ? Icons.circle : Icons.circle_outlined, size: size);
  }
}
