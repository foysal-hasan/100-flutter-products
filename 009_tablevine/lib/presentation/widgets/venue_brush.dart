part of 'venue_art.dart';

const _glow = Color(0xFFFFD48A);

/// Drawing helpers in units of the scene's height, centred horizontally.
class _Brush {
  /// [focus] is the point, in scene heights from the middle, that narrow
  /// crops centre on.
  _Brush(this.canvas, this.size, this.color, {double focus = 0})
    : h = size.height,
      mid =
          size.width / 2 -
          (size.width < size.height * 1.3 ? focus * size.height : 0);

  final Canvas canvas;
  final Size size;
  final Color color;
  final double h;
  final double mid;

  Color tone(double lightness, [double saturation = 1]) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness(lightness)
        .withSaturation((hsl.saturation * saturation).clamp(0.0, 1.0))
        .toColor();
  }

  Paint fill(Color c) => Paint()..color = c;

  Paint line(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width * h
    ..strokeCap = StrokeCap.round;

  /// Rectangle around the vertical centre line, offset by [x].
  Rect box(double x, double y, double width, double height) =>
      Rect.fromLTWH(mid + x * h, y * h, width * h, height * h);

  Offset at(double x, double y) => Offset(mid + x * h, y * h);

  void rect(double x, double y, double w, double ht, Color c, [double r = 0]) =>
      canvas.drawRRect(
        RRect.fromRectAndRadius(box(x, y, w, ht), Radius.circular(r * h)),
        fill(c),
      );

  void wall(Color top, Color bottom) {
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(area),
    );
  }

  void floor(double y, Color c) =>
      canvas.drawRect(Rect.fromLTRB(0, y * h, size.width, h), fill(c));

  void light(double x, double y, double radius, [double alpha = 0.55]) {
    final centre = at(x, y);
    canvas.drawCircle(
      centre,
      radius * h,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _glow.withValues(alpha: alpha),
            _glow.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centre, radius: radius * h)),
    );
  }

  void lamp(double x, double drop) {
    canvas.drawLine(
      at(x, 0),
      at(x, drop),
      line(const Color(0x88000000), 0.006),
    );
    light(x, drop + 0.05, 0.3, 0.6);
    canvas
      ..drawPath(
        Path()
          ..moveTo(mid + (x - 0.025) * h, drop * h)
          ..lineTo(mid + (x + 0.025) * h, drop * h)
          ..lineTo(mid + (x + 0.075) * h, (drop + 0.07) * h)
          ..lineTo(mid + (x - 0.075) * h, (drop + 0.07) * h)
          ..close(),
        fill(const Color(0xFF241A17)),
      )
      ..drawCircle(
        at(x, drop + 0.075),
        0.022 * h,
        fill(const Color(0xFFFFF1CF)),
      );
  }

  /// Table with cloth, two chairs, a candle and glasses.
  void table(double x, double top, double width) {
    final half = width / 2;
    const wood = Color(0xFF2A1D18);
    for (final side in const [-1.0, 1.0]) {
      final chair = x + side * (half + 0.075);
      canvas
        ..drawLine(
          at(chair + side * 0.03, top - 0.12),
          at(chair + side * 0.02, top + 0.26),
          line(wood, 0.016),
        )
        ..drawLine(
          at(chair - side * 0.05, top + 0.09),
          at(chair + side * 0.025, top + 0.09),
          line(wood, 0.022),
        )
        ..drawLine(
          at(chair - side * 0.045, top + 0.09),
          at(chair - side * 0.05, top + 0.26),
          line(wood, 0.014),
        );
    }
    canvas.drawPath(
      Path()
        ..moveTo(mid + (x - half) * h, top * h)
        ..lineTo(mid + (x + half) * h, top * h)
        ..lineTo(mid + (x + half + 0.02) * h, (top + 0.2) * h)
        ..quadraticBezierTo(
          mid + x * h,
          (top + 0.24) * h,
          mid + (x - half - 0.02) * h,
          (top + 0.2) * h,
        )
        ..close(),
      fill(const Color(0xFFFBF3E6)),
    );
    rect(x - half, top - 0.006, width, 0.014, const Color(0xFFFFFFFF));
    light(x, top - 0.06, 0.2, 0.75);
    rect(x - 0.008, top - 0.07, 0.016, 0.065, const Color(0xFFFFF6E3));
    canvas.drawOval(
      box(x - 0.008, top - 0.1, 0.016, 0.03),
      fill(const Color(0xFFFFB347)),
    );
    for (final side in const [-1.0, 1.0]) {
      final glass = x + side * half * 0.55;
      canvas
        ..drawLine(
          at(glass, top - 0.005),
          at(glass, top - 0.04),
          line(const Color(0xAA8A6A5A), 0.005),
        )
        ..drawOval(
          box(glass - 0.016, top - 0.082, 0.032, 0.046),
          fill(side < 0 ? const Color(0xDD8A1F3A) : const Color(0xDDF3D9A0)),
        );
    }
  }
}
