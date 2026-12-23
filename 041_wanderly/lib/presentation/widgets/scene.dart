import 'dart:math' as math;

import 'package:wanderly/core/core.dart';

export 'scene_shade.dart';

/// Illustrated landscape for a destination: skyline, coast, peaks or forest.
class Scene extends StatelessWidget {
  const Scene({
    super.key,
    required this.color,
    required this.style,
    this.seed = 0,
    this.radius = 0,
    this.child,
  });

  final Color color;

  /// `City`, `Beach`, `Mountain` or `Nature`.
  final String style;
  final int seed;
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _ScenePainter(color, style, seed),
      child: child,
    ),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.color, this.style, this.seed);

  final Color color;
  final String style;
  final int seed;

  Color _tone(double lightness, [double hue = 0]) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withHue((hsl.hue + hue) % 360)
        .withSaturation((hsl.saturation * 0.85).clamp(0.3, 0.8))
        .withLightness(lightness)
        .toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed * 131 + style.length);
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_tone(0.42), _tone(0.62, 12), _tone(0.84, 30)],
            stops: const [0, 0.5, 0.82],
          ).createShader(rect),
      );
    final sun = Offset(
      size.width * (0.62 + random.nextDouble() * 0.2),
      size.height * 0.34,
    );
    final sunRadius = size.shortestSide * 0.13;
    canvas
      ..drawCircle(
        sun,
        sunRadius * 1.9,
        Paint()..color = Colors.white.withValues(alpha: 0.16),
      )
      ..drawCircle(sun, sunRadius, Paint()..color = const Color(0xFFFFF3D6));
    _hills(canvas, size, random, 0.60, 0.10, _tone(0.58, 8));
    switch (style) {
      case 'City':
        _skyline(canvas, size, random, 0.46, 0.24, _tone(0.40, 6), false);
        _skyline(canvas, size, random, 0.66, 0.16, _tone(0.24), true);
      case 'Beach':
        _sea(canvas, size);
        _palm(canvas, size, size.width * 0.16, size.height * 0.36);
      case 'Mountain':
        _peaks(canvas, size, random, 0.40, _tone(0.40, 6));
        _peaks(canvas, size, random, 0.60, _tone(0.25));
      default:
        _hills(canvas, size, random, 0.68, 0.08, _tone(0.36, 4));
        _pines(canvas, size, random);
    }
  }

  void _hills(
    Canvas canvas,
    Size size,
    math.Random random,
    double base,
    double height,
    Color tone,
  ) {
    final path = Path()..moveTo(0, size.height);
    final phase = random.nextDouble() * math.pi * 2;
    for (var i = 0; i <= 24; i++) {
      final x = i / 24;
      final y = base - math.sin(x * 5 + phase) * height * 0.6;
      path.lineTo(x * size.width, y * size.height);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = tone);
  }

  void _skyline(
    Canvas canvas,
    Size size,
    math.Random random,
    double top,
    double spread,
    Color tone,
    bool windows,
  ) {
    final paint = Paint()..color = tone;
    final light = Paint()..color = const Color(0xFFFFE3A8);
    final unit = size.height * 0.11;
    var x = -unit * random.nextDouble();
    while (x < size.width) {
      final width = unit * (0.8 + random.nextDouble() * 0.9);
      final y = size.height * (top + random.nextDouble() * spread);
      canvas.drawRect(Rect.fromLTRB(x, y, x + width, size.height), paint);
      if (random.nextInt(3) == 0) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..lineTo(x + width / 2, y - unit * 0.6)
            ..lineTo(x + width, y)
            ..close(),
          paint,
        );
      }
      if (windows) {
        final w = unit * 0.13;
        for (var wy = y + w * 1.6; wy < size.height; wy += w * 2.8) {
          for (var wx = x + w * 1.2; wx < x + width - w * 1.5; wx += w * 2.4) {
            if (random.nextInt(3) == 0) {
              canvas.drawRect(Rect.fromLTWH(wx, wy, w, w * 1.3), light);
            }
          }
        }
      }
      x += width + unit * 0.08;
    }
  }

  void _sea(Canvas canvas, Size size) {
    final horizon = size.height * 0.62;
    canvas.drawRect(
      Rect.fromLTRB(0, horizon, size.width, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_tone(0.46), _tone(0.28)],
        ).createShader(Rect.fromLTRB(0, horizon, size.width, size.height)),
    );
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.height * 0.008;
    for (var i = 0; i < 5; i++) {
      final y = horizon + size.height * (0.05 + i * 0.065);
      final x = size.width * (0.3 + (i * 37 % 50) / 100);
      canvas.drawLine(Offset(x, y), Offset(x + size.width * 0.16, y), wave);
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.82)
        ..quadraticBezierTo(
          size.width * 0.35,
          size.height * 0.76,
          size.width * 0.62,
          size.height,
        )
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = const Color(0xFFF3DDB0),
    );
  }

  void _palm(Canvas canvas, Size size, double x, double y) {
    final unit = size.height * 0.22;
    final tone = _tone(0.18);
    canvas.drawPath(
      Path()
        ..moveTo(x - unit * 0.3, size.height * 0.88)
        ..quadraticBezierTo(x - unit * 0.2, size.height * 0.6, x, y),
      Paint()
        ..color = tone
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = unit * 0.13,
    );
    for (final angle in const [-2.9, -2.2, -1.2, -0.5, 0.2, 2.8]) {
      final tip = Offset(
        x + math.cos(angle) * unit,
        y + math.sin(angle) * unit * 0.6 + unit * 0.28,
      );
      final bend = Offset(
        x + math.cos(angle) * unit * 0.6,
        y + math.sin(angle) * unit * 0.8 - unit * 0.12,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(bend.dx, bend.dy, tip.dx, tip.dy)
          ..quadraticBezierTo(bend.dx, bend.dy + unit * 0.24, x, y),
        Paint()..color = tone,
      );
    }
  }

  void _peaks(
    Canvas canvas,
    Size size,
    math.Random random,
    double top,
    Color tone,
  ) {
    final width = size.height * 0.75;
    for (var x = -width * 0.3; x < size.width; x += width * 0.62) {
      final peak = Offset(
        x + width / 2,
        size.height * (top + random.nextDouble() * 0.12),
      );
      final height = size.height - peak.dy;
      final slope = width * 0.62 / height;
      canvas.drawPath(
        Path()
          ..moveTo(peak.dx, peak.dy)
          ..lineTo(peak.dx + slope * height, size.height)
          ..lineTo(peak.dx - slope * height, size.height)
          ..close(),
        Paint()..color = tone,
      );
      final snow = height * 0.2;
      canvas.drawPath(
        Path()
          ..moveTo(peak.dx, peak.dy)
          ..lineTo(peak.dx + slope * snow, peak.dy + snow)
          ..lineTo(peak.dx + slope * snow * 0.35, peak.dy + snow * 0.7)
          ..lineTo(peak.dx, peak.dy + snow * 1.1)
          ..lineTo(peak.dx - slope * snow * 0.4, peak.dy + snow * 0.7)
          ..lineTo(peak.dx - slope * snow, peak.dy + snow)
          ..close(),
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
  }

  void _pines(Canvas canvas, Size size, math.Random random) {
    final unit = size.height * 0.1;
    for (var x = 0.0; x < size.width; x += unit * 0.75) {
      final height = unit * (1.6 + random.nextDouble() * 1.8);
      final base = size.height * 0.98;
      final paint = Paint()..color = _tone(0.17 + random.nextDouble() * 0.07);
      for (var layer = 0; layer < 3; layer++) {
        final top = base - height + layer * height * 0.24;
        final half = unit * (0.26 + layer * 0.14);
        canvas.drawPath(
          Path()
            ..moveTo(x, top)
            ..lineTo(x + half, top + height * 0.42)
            ..lineTo(x - half, top + height * 0.42)
            ..close(),
          paint,
        );
      }
    }
    canvas.drawRect(
      Rect.fromLTRB(0, size.height * 0.94, size.width, size.height),
      Paint()..color = _tone(0.16),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.color != color || old.style != style || old.seed != seed;
}
