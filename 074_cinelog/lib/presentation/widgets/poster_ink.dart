import 'package:cinelog/core/core.dart';

typedef PosterScene = void Function(Canvas canvas, PosterInk ink);

/// Closed polygon through [points].
Path shape(List<(double, double)> points) =>
    Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true);

/// Figure standing at [x] with feet at [y].
void person(Canvas c, double x, double y, double height, Paint paint) => c
  ..drawCircle(Offset(x, y - height * .86), height * .13, paint)
  ..drawPath(
    shape([
      (x - height * .13, y),
      (x - height * .16, y - height * .68),
      (x + height * .16, y - height * .68),
      (x + height * .13, y),
    ]),
    paint,
  );

/// Tones of one poster. Shades run from 0 (dark) to 1 (light).
class PosterInk {
  PosterInk(Color color) : _hsl = HSLColor.fromColor(color);

  final HSLColor _hsl;

  Paint fill(double shade, [double hueShift = 0]) => Paint()
    ..color = _hsl
        .withHue((_hsl.hue + hueShift) % 360)
        .withLightness(.06 + shade * .88)
        .toColor();

  Paint line(double shade, double width, [double hueShift = 0]) =>
      fill(shade, hueShift)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width;
}
