import 'dart:math' as math;

import 'package:calmspace/core/core.dart';

/// Calm landscape painted from one colour: sky, sun or moon, and soft hills.
class SceneArt extends StatelessWidget {
  const SceneArt({
    super.key,
    required this.color,
    this.seed = 0,
    this.night = false,
    this.skyOnly = false,
    this.radius = 0,
    this.child,
  });

  final Color color;
  final int seed;

  /// Adds stars and a crescent moon.
  final bool night;

  /// Leaves out the sun or moon, for layouts with their own centrepiece.
  final bool skyOnly;
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _ScenePainter(color, seed, night, skyOnly),
      child: child ?? const SizedBox.expand(),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.color, this.seed, this.night, this.skyOnly);

  final Color color;
  final int seed;
  final bool night;
  final bool skyOnly;

  Color _shade(double lightness, [double hue = 0]) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + lightness).clamp(0.08, 0.92))
        .withHue((hsl.hue + hue) % 360)
        .toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed * 131 + 7);
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: night
                ? [_shade(-0.18), _shade(0)]
                : [_shade(-0.08), _shade(0.14, -20)],
          ).createShader(rect),
      );
    final orb = Offset(
      size.width * (0.56 + random.nextDouble() * 0.2),
      size.height * (0.32 + random.nextDouble() * 0.1),
    );
    final r = size.shortestSide * 0.13;
    if (night) {
      for (var i = 0; i < 26; i++) {
        canvas.drawCircle(
          Offset(
            random.nextDouble() * size.width,
            random.nextDouble() * size.height * 0.6,
          ),
          0.6 + random.nextDouble() * 1.1,
          Paint()..color = Colors.white.withValues(alpha: 0.7),
        );
      }
      final moon = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: orb, radius: r)),
        Path()..addOval(
          Rect.fromCircle(center: orb.translate(-r * 0.5, -r * 0.3), radius: r),
        ),
      );
      if (!skyOnly) {
        canvas.drawPath(moon, Paint()..color = const Color(0xFFF7EBCB));
      }
    } else if (!skyOnly) {
      canvas
        ..drawCircle(
          orb,
          r * 1.9,
          Paint()..color = Colors.white.withValues(alpha: 0.14),
        )
        ..drawCircle(
          orb,
          r,
          Paint()..color = const Color(0xFFFFF3DC).withValues(alpha: 0.92),
        );
    }
    for (var layer = 0; layer < 3; layer++) {
      final base = size.height * (0.56 + layer * 0.15);
      final swell = size.height * (0.10 - layer * 0.02);
      final phase = random.nextDouble() * math.pi * 2;
      final waves = 1.1 + random.nextDouble() * 0.7;
      final hill = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 4; x += 4) {
        final t = x / size.width;
        hill.lineTo(
          x,
          base +
              math.sin(t * math.pi * waves + phase) * swell +
              math.sin(t * math.pi * waves * 2.3 + phase) * swell * 0.25,
        );
      }
      hill
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        hill,
        Paint()..color = _shade(-0.02 - layer * 0.09 - (night ? 0.1 : 0)),
      );
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.color != color || old.seed != seed || old.night != night;
}
