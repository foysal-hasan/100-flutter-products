import 'dart:math' as math;

import 'package:hydrate/core/core.dart';

/// Circular vessel with a moving waterline. [level] is 0 to 1. [pace] draws a
/// mark at the level that keeps the day on track.
class WaterVessel extends StatefulWidget {
  const WaterVessel({
    super.key,
    required this.level,
    required this.child,
    this.size = 270,
    this.pace,
  });

  final double level;
  final double size;
  final double? pace;
  final Widget child;

  @override
  State<WaterVessel> createState() => _WaterVesselState();
}

class _WaterVesselState extends State<WaterVessel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: widget.level.clamp(0.0, 1.0)),
    duration: const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (context, level, child) => CustomPaint(
      size: Size.square(widget.size),
      painter: _WaterPainter(
        _wave,
        level,
        context.colors.primary,
        context.colors.surfaceContainerLow,
        widget.pace,
        context.colors.tertiary,
      ),
      child: child,
    ),
    child: SizedBox.square(
      dimension: widget.size,
      child: Center(child: widget.child),
    ),
  );
}

class _WaterPainter extends CustomPainter {
  _WaterPainter(
    this.wave,
    this.level,
    this.color,
    this.glass,
    this.pace,
    this.mark,
  ) : super(repaint: wave);

  final Animation<double> wave;
  final double level;
  final Color color;
  final Color glass;
  final double? pace;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Offset.zero & size;
    canvas
      ..drawOval(circle, Paint()..color = glass)
      ..save()
      ..clipPath(Path()..addOval(circle.deflate(8)));
    for (final (phase, alpha) in [(math.pi, 0.22), (0.0, 0.42)]) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 4) {
        final angle =
            x / size.width * math.pi * 2 + wave.value * math.pi * 2 + phase;
        path.lineTo(x, size.height * (1 - level) + math.sin(angle) * 8);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
    }
    _bubbles(canvas, size);
    canvas
      ..restore()
      ..drawOval(
        circle.deflate(3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = color.withValues(alpha: 0.25),
      );
    _paceMark(canvas, size);
  }

  void _bubbles(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.35);
    final surface = size.height * (1 - level) + 14;
    for (var i = 0; i < 7; i++) {
      final rise = (wave.value * (i.isEven ? 1 : 2) + i * 0.37) % 1;
      final y = size.height - rise * size.height;
      if (y < surface) continue;
      final x = size.width * (0.22 + (i * 0.29) % 0.6);
      canvas.drawCircle(Offset(x, y), 2.0 + i % 3 * 1.4, paint);
    }
  }

  void _paceMark(Canvas canvas, Size size) {
    if (pace == null || pace! <= 0.02 || pace! >= 0.98) return;
    final radius = size.width / 2 - 3;
    final y = size.height * (1 - pace!);
    final half = math.sqrt(
      math.max(0, radius * radius - math.pow(y - radius, 2)),
    );
    final edge = Offset(size.width / 2 + half, y);
    canvas
      ..drawCircle(edge, 9, Paint()..color = glass)
      ..drawCircle(edge, 6.5, Paint()..color = mark);
  }

  @override
  bool shouldRepaint(_WaterPainter old) =>
      old.level != level ||
      old.color != color ||
      old.glass != glass ||
      old.pace != pace;
}
