import 'dart:math' as math;

import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../pots.dart';

/// Glass jar filled to the pot's progress, with the goal's icon inside.
class PotJar extends StatelessWidget {
  const PotJar({super.key, required this.progress, this.height = 96});

  final GoalProgress progress;
  final double height;

  @override
  Widget build(BuildContext context) => JarFill(
    ratio: progress.ratio,
    color: Color(progress.goal.color),
    icon: progress.isComplete && progress.goal.isActive
        ? Icons.check_rounded
        : goalIcon(progress.goal),
    height: height,
  );
}

class JarFill extends StatelessWidget {
  const JarFill({
    super.key,
    required this.ratio,
    required this.color,
    required this.icon,
    this.height = 96,
    this.onColor = false,
  });

  final double ratio;
  final Color color;
  final IconData icon;
  final double height;

  /// Draws the glass in white, for jars on a coloured background.
  final bool onColor;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: ratio),
    duration: const Duration(milliseconds: 700),
    curve: Curves.easeOutCubic,
    builder: (context, fill, child) => CustomPaint(
      size: Size(height * 0.82, height),
      painter: _JarPainter(
        fill,
        color,
        onColor
            ? Colors.white.withValues(alpha: 0.9)
            : Color.lerp(context.colors.outlineVariant, color, 0.28)!,
        onColor
            ? Colors.white.withValues(alpha: 0.16)
            : color.withValues(alpha: 0.07),
      ),
      child: child,
    ),
    child: SizedBox(
      width: height * 0.82,
      height: height,
      child: Align(
        alignment: const Alignment(0, 0.66),
        child: Icon(
          icon,
          size: height * 0.32,
          color: onColor || ratio >= 0.45
              ? Colors.white
              : potToneOf(context, color),
        ),
      ),
    ),
  );

  static Color potToneOf(BuildContext context, Color color) =>
      Theme.of(context).brightness == Brightness.light
      ? color
      : HSLColor.fromColor(color).withLightness(0.72).toColor();
}

class _JarPainter extends CustomPainter {
  const _JarPainter(this.fill, this.color, this.glass, this.body);

  final double fill;
  final Color color;
  final Color glass;
  final Color body;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = math.max(2.0, h * 0.028);
    final jar = Path()
      ..moveTo(w * 0.24, h * 0.15)
      ..cubicTo(w * 0.24, h * 0.24, w * 0.06, h * 0.24, w * 0.06, h * 0.42)
      ..lineTo(w * 0.06, h * 0.84)
      ..quadraticBezierTo(w * 0.06, h - stroke, w * 0.22, h - stroke)
      ..lineTo(w * 0.78, h - stroke)
      ..quadraticBezierTo(w * 0.94, h - stroke, w * 0.94, h * 0.84)
      ..lineTo(w * 0.94, h * 0.42)
      ..cubicTo(w * 0.94, h * 0.24, w * 0.76, h * 0.24, w * 0.76, h * 0.15)
      ..close();
    canvas.drawPath(jar, Paint()..color = body);
    if (fill > 0) {
      final top = h - (h * 0.78) * fill.clamp(0.04, 1.0);
      final wave = fill >= 1 ? 0.0 : h * 0.025;
      final liquid = Path()
        ..moveTo(0, top)
        ..cubicTo(w * 0.3, top - wave * 2, w * 0.6, top + wave * 2, w, top)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas
        ..save()
        ..clipPath(jar)
        ..drawPath(liquid, Paint()..color = color)
        ..drawCircle(
          Offset(w * 0.27, math.min(h * 0.88, top + h * 0.2)),
          h * 0.02,
          Paint()..color = Colors.white.withValues(alpha: 0.4),
        )
        ..drawCircle(
          Offset(w * 0.74, math.min(h * 0.9, top + h * 0.28)),
          h * 0.03,
          Paint()..color = Colors.white.withValues(alpha: 0.3),
        )
        ..restore();
    }
    canvas
      ..drawPath(
        jar,
        Paint()
          ..color = glass
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18, h * 0.03, w * 0.64, h * 0.12),
          Radius.circular(h * 0.045),
        ),
        Paint()..color = glass,
      );
  }

  @override
  bool shouldRepaint(_JarPainter old) =>
      old.fill != fill ||
      old.color != color ||
      old.glass != glass ||
      old.body != body;
}
