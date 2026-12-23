import 'dart:math' as math;

import 'package:sleepwell/core/core.dart';

/// Moon lit by [fraction], from new (0) to full (1). SleepWell shows a night's
/// score this way: a perfect night is a full moon.
class Moon extends StatelessWidget {
  const Moon({super.key, required this.fraction, this.size = 44, this.child});

  Moon.score(int score, {Key? key, double size = 44, Widget? child})
    : this(key: key, fraction: phaseFor(score), size: size, child: child);

  /// Spreads the scores people actually get, 40 to 100, over all phases.
  static double phaseFor(int score) => ((score - 40) / 60).clamp(0.06, 1);

  final double fraction;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: MoonPainter(
          fraction.clamp(0, 1),
          lit: dark ? const Color(0xFFF2C879) : const Color(0xFFE9B04D),
          shade: dark
              ? Colors.white.withValues(alpha: 0.12)
              : context.colors.primary.withValues(alpha: 0.12),
        ),
        child: child == null
            ? null
            : SizedBox.square(
                dimension: size,
                child: Center(child: child),
              ),
      ),
    );
  }
}

class MoonPainter extends CustomPainter {
  const MoonPainter(this.fraction, {required this.lit, required this.shade});

  final double fraction;
  final Color lit;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final top = Offset(r, 0);
    final bottom = Offset(r, size.height);
    canvas.drawCircle(Offset(r, r), r, Paint()..color = shade);
    if (fraction <= 0.01) return;
    final path = Path()
      ..moveTo(top.dx, top.dy)
      ..arcToPoint(bottom, radius: Radius.circular(r))
      ..arcToPoint(
        top,
        radius: Radius.elliptical(
          math.max(0.01, (1 - 2 * fraction).abs() * r),
          r,
        ),
        clockwise: fraction > 0.5,
      )
      ..close();
    canvas
      ..drawPath(path, Paint()..color = lit)
      ..save()
      ..clipPath(path);
    final crater = Paint()..color = Colors.black.withValues(alpha: 0.07);
    for (final (x, y, s) in const [
      (1.28, 0.62, 0.2),
      (1.5, 1.12, 0.13),
      (1.1, 1.38, 0.24),
      (0.62, 0.86, 0.17),
      (0.78, 0.42, 0.1),
    ]) {
      canvas.drawCircle(Offset(r * x, r * y), r * s, crater);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MoonPainter old) =>
      old.fraction != fraction || old.lit != lit || old.shade != shade;
}

/// Starry night gradient behind hero content.
class NightSky extends StatelessWidget {
  const NightSky({
    super.key,
    required this.child,
    this.radius = 30,
    this.dawn = false,
  });

  final Widget child;
  final double radius;

  /// Warms the horizon.
  final bool dawn;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(painter: _SkyPainter(dawn), child: child),
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.dawn);

  final bool dawn;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dawn
              ? const [Color(0xFF1B1652), Color(0xFF5A43B8), Color(0xFFC2719B)]
              : const [Color(0xFF14103F), Color(0xFF3D32B8)],
        ).createShader(rect),
    );
    for (var i = 0; i < 48; i++) {
      canvas.drawCircle(
        Offset(size.width * (i * 0.618 % 1), size.height * (i * 0.371 % 0.72)),
        0.7 + i % 3 * 0.45,
        Paint()..color = Colors.white.withValues(alpha: 0.25 + i % 4 * 0.14),
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.dawn != dawn;
}

extension MoonColors on BuildContext {
  /// Moonlight accent that stays readable on light backgrounds.
  Color get amber => Theme.of(this).brightness == Brightness.dark
      ? colors.tertiary
      : const Color(0xFFA9680F);
}
