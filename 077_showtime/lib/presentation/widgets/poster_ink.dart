import 'package:showtime/core/core.dart';

/// Tonal palette of a poster, derived from the film's colour.
class PosterInk {
  PosterInk(Color color) : _hsl = HSLColor.fromColor(color);

  final HSLColor _hsl;

  Color _tone(double lightness, [double hueShift = 0]) => _hsl
      .withLightness(lightness)
      .withHue((_hsl.hue + hueShift) % 360)
      .toColor();

  late final deep = _tone(0.1, -12);
  late final base = _tone(0.36);
  late final glow = _tone(0.66, 24);
  late final pale = _tone(0.88, 30);
  late final shade = _tone(0.07);
  late final mid = _tone(0.2);
}

Paint inkFill(Color color) => Paint()..color = color;

Paint inkLine(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// Filled shape from points given as fractions of [size].
void inkShape(
  Canvas canvas,
  Size size,
  Color color,
  List<(double, double)> points,
) {
  final path = Path()
    ..moveTo(points.first.$1 * size.width, points.first.$2 * size.height);
  for (final (x, y) in points.skip(1)) {
    path.lineTo(x * size.width, y * size.height);
  }
  canvas.drawPath(path..close(), inkFill(color));
}
