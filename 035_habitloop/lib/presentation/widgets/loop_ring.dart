import 'dart:math' as math;

import 'package:habitloop/core/core.dart';

/// One arc of the loop: a habit's colour and how much of it is done.
typedef LoopSegment = ({Color color, double progress});

/// The day as a loop with one arc per habit. It closes when all are done.
class LoopRing extends StatelessWidget {
  const LoopRing({
    super.key,
    required this.segments,
    this.size = 190,
    this.thickness = 20,
    this.child,
  });

  final List<LoopSegment> segments;
  final double size;
  final double thickness;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => CustomPaint(
        painter: _LoopPainter(
          segments,
          thickness,
          context.colors.outlineVariant,
          t,
        ),
        child: child,
      ),
      child: Center(child: child),
    ),
  );
}

class _LoopPainter extends CustomPainter {
  const _LoopPainter(this.segments, this.thickness, this.track, this.reveal);

  final List<LoopSegment> segments;
  final double thickness;
  final Color track;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(thickness / 2);
    final radius = rect.width / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    if (segments.isEmpty) {
      canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
      return;
    }
    final step = math.pi * 2 / segments.length;
    // Round caps reach past the arc by half the stroke on each side.
    final gap = segments.length == 1 ? 0.0 : (thickness + 5) / radius;
    final sweep = math.max(step - gap, 0.02);
    for (final (i, segment) in segments.indexed) {
      final start = -math.pi / 2 + i * step + gap / 2;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        paint..color = segment.color.withValues(alpha: 0.18),
      );
      final filled = segment.progress * reveal;
      if (filled > 0) {
        canvas.drawArc(
          rect,
          start,
          math.max(sweep * filled, 0.001),
          false,
          paint..color = segment.color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_LoopPainter old) =>
      old.reveal != reveal || old.segments != segments || old.track != track;
}
