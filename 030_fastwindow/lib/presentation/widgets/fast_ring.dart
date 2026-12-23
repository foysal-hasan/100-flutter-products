import 'dart:math' as math;

import 'package:fastwindow/core/core.dart';

/// Large timer ring with a gradient arc and a dot for each quarter of the goal.
class FastRing extends StatelessWidget {
  const FastRing({
    super.key,
    required this.progress,
    required this.child,
    this.size = 286,
    this.isEating = false,
  });

  /// 1 is the goal; more adds a second, brighter lap.
  final double progress;
  final Widget child;
  final double size;
  final bool isEating;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 2.0)),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => CustomPaint(
        painter: _RingPainter(
          progress: value,
          color: isEating ? context.colors.tertiary : context.colors.primary,
          track: context.colors.onSurface.withValues(alpha: 0.07),
          dot: context.colors.surface,
        ),
        child: child,
      ),
      child: Center(child: child),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.dot,
  });

  final double progress;
  final Color color;
  final Color track;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 26.0;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, stroke..color = track);
    final light = Color.lerp(color, const Color(0xFFFFC46B), 0.65)!;
    final sweep = math.min(progress, 1.0) * math.pi * 2;
    if (sweep > 0.01) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            colors: [light, color, light],
            stops: const [0, 0.9, 1],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(rect),
      );
    }
    if (progress > 1) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        (progress - 1) * math.pi * 2,
        false,
        stroke
          ..color = light
          ..strokeWidth = 8,
      );
    }
    Offset at(double share) => Offset(
      center.dx + radius * math.sin(share * math.pi * 2),
      center.dy - radius * math.cos(share * math.pi * 2),
    );
    for (var i = 1; i < 4; i++) {
      canvas.drawCircle(
        at(i / 4),
        3.5,
        Paint()
          ..color = progress >= i / 4
              ? Colors.white.withValues(alpha: 0.9)
              : color.withValues(alpha: 0.35),
      );
    }
    if (progress > 0 && progress < 1) {
      canvas
        ..drawCircle(at(progress), 10, Paint()..color = Colors.white)
        ..drawCircle(at(progress), 5.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// 24-hour face showing fasting time, meals and the current time.
class DayDial extends StatelessWidget {
  const DayDial({
    super.key,
    required this.spans,
    this.meals = const [],
    this.now,
    this.size = 190,
    this.child,
  });

  /// Fasting parts in minutes after midnight.
  final List<(int, int)> spans;

  /// Meal times in minutes after midnight.
  final List<int> meals;

  /// Minutes after midnight of the hand; null on other days.
  final int? now;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _DialPainter(
        spans: spans,
        meals: meals,
        now: now,
        fasting: context.colors.primary,
        eating: context.colors.tertiary,
        text: context.text.labelSmall!.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
        hand: context.colors.onSurface,
      ),
      child: Center(child: child),
    ),
  );
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.spans,
    required this.meals,
    required this.now,
    required this.fasting,
    required this.eating,
    required this.text,
    required this.hand,
  });

  final List<(int, int)> spans;
  final List<int> meals;
  final int? now;
  final Color fasting;
  final Color eating;
  final TextStyle text;
  final Color hand;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 16.0;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - width / 2 - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);
    double angle(num minutes) => minutes / 1440 * math.pi * 2;
    Offset at(num minutes, double r) => Offset(
      center.dx + r * math.sin(angle(minutes)),
      center.dy - r * math.cos(angle(minutes)),
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas.drawCircle(
      center,
      radius,
      stroke..color = eating.withValues(alpha: 0.2),
    );
    for (final (from, to) in spans) {
      canvas.drawArc(
        rect,
        angle(from) - math.pi / 2,
        angle(to - from),
        false,
        stroke..color = fasting,
      );
    }
    for (final (minutes, label) in const [
      (0, '0'),
      (360, '6'),
      (720, '12'),
      (1080, '18'),
    ]) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: text),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        at(minutes, size.width / 2 - 6) - painter.size.center(Offset.zero),
      );
    }
    for (final meal in meals) {
      canvas
        ..drawCircle(at(meal, radius), 6.5, Paint()..color = Colors.white)
        ..drawCircle(at(meal, radius), 4.5, Paint()..color = eating);
    }
    if (now != null) {
      canvas.drawLine(
        at(now!, radius - width / 2 - 5),
        at(now!, radius + width / 2 + 2),
        Paint()
          ..color = hand
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) => true;
}
