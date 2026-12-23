import 'dart:math' as math;

import 'package:quizarena/core/core.dart';

/// Spotlight rays behind headline content.
class ArenaRays extends StatelessWidget {
  const ArenaRays({
    super.key,
    required this.color,
    required this.child,
    this.origin = const Alignment(0.7, -0.2),
    this.radius = 24,
    this.padding = const EdgeInsets.all(20),
  });

  final Color color;
  final Widget child;
  final Alignment origin;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _RayPainter(color, origin),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _RayPainter extends CustomPainter {
  const _RayPainter(this.color, this.origin);

  final Color color;
  final Alignment origin;

  static const _count = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = origin.alongSize(size);
    final reach = size.width + size.height;
    canvas
      ..clipRect(rect)
      ..drawRect(rect, Paint()..color = color);
    final ray = Paint()..color = Colors.white.withValues(alpha: 0.08);
    for (var i = 0; i < _count; i++) {
      final start = i * 2 * math.pi / _count;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(
            center.dx + math.cos(start) * reach,
            center.dy + math.sin(start) * reach,
          )
          ..lineTo(
            center.dx + math.cos(start + math.pi / _count) * reach,
            center.dy + math.sin(start + math.pi / _count) * reach,
          )
          ..close(),
        ray,
      );
    }
  }

  @override
  bool shouldRepaint(_RayPainter old) =>
      old.color != color || old.origin != origin;
}
