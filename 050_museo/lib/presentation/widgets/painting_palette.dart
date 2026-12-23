import 'package:museo/core/core.dart';

/// Colour and brush helpers shared by all compositions.
class Palette {
  const Palette(this.color);

  final Color color;

  /// The base colour with a shifted hue, scaled saturation and new lightness.
  Color tone(double hue, double saturation, double lightness) {
    final hsl = HSLColor.fromColor(color);
    return HSLColor.fromAHSL(
      1,
      (hsl.hue + hue) % 360,
      (hsl.saturation * saturation).clamp(0, 1),
      lightness.clamp(0, 1),
    ).toColor();
  }

  Paint fill(Color c) => Paint()..color = c;

  void wash(Canvas canvas, Size size, List<Color> colors) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(rect),
    );
  }
}
