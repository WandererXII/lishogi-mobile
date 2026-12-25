import 'dart:math' as math;

import 'package:lichess_mobile/src/widgets/network_image.dart';
import 'package:material_ui/material_ui.dart';

/// The cover of an article, in 16:9.
///
/// Without an image, or if it cannot be loaded, it is a gradient made from the id of the article,
/// the same as on the site.
class const ArticleCover({
  required final String articleId,

  /// The address of the image.
  required final String? image,

  /// How wide it is shown, to not decode a larger image than needed.
  required final double width,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: articleGradient(articleId)),
        child: image != null
            ? HttpNetworkImageWidget(
                image!,
                fit: BoxFit.cover,
                cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            : null,
      ),
    );
  }
}

/// The gradient of the article [id] without a cover (`Gradient.scala` in lishogi).
LinearGradient articleGradient(String id) {
  const aspectRatio = (width: 16.0, height: 9.0);

  final h1 = _javaHashCode(id) & 0x7fffffff;
  final h2 = _xorShift(h1);
  final h3 = _xorShift(h2);
  final hue = h1 % 360;

  Color hsl(int hue, int saturation, int lightness) =>
      HSLColor.fromAHSL(1, hue.toDouble(), saturation / 100, lightness / 100).toColor();

  // A CSS angle turns clockwise from the top, and the gradient goes as far as the corners.
  final angle = (120 + h1 % 50) * math.pi / 180;
  final (dx, dy) = (math.sin(angle), -math.cos(angle));
  final length = aspectRatio.width * dx.abs() + aspectRatio.height * dy.abs();
  final end = Alignment(dx * length / aspectRatio.width, dy * length / aspectRatio.height);

  return LinearGradient(
    begin: -end,
    end: end,
    colors: [
      hsl(hue, 55 + h1 % 15, 35 + h1 % 10),
      hsl((hue + 30 + h2 % 30) % 360, 50 + h2 % 15, 25 + h2 % 10),
      hsl((hue + 60 + h3 % 30) % 360, 45 + h3 % 15, 15 + h3 % 10),
    ],
  );
}

/// `String.hashCode` of the JVM.
int _javaHashCode(String string) =>
    string.codeUnits.fold(0, (hash, unit) => (31 * hash + unit).toSigned(32));

int _xorShift(int seed) {
  var x = seed.toSigned(32);
  x ^= (x << 13).toSigned(32);
  x ^= x.toUnsigned(32) >> 17;
  x ^= (x << 5).toSigned(32);
  return x & 0x7fffffff;
}
