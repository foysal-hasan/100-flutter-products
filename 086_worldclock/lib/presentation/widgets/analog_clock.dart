import 'dart:math' as math;

import 'package:worldclock/core/core.dart';

class AnalogClock extends StatelessWidget {
  const AnalogClock({
    super.key,
    required this.time,
    required this.isDay,
    this.size = 88,
  });

  final DateTime time;
  final bool isDay;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Clock showing ${Fmt.time(time)}',
    child: CustomPaint(
      size: Size.square(size),
      painter: _ClockPainter(
        time,
        isDay,
        context.colors.tertiary,
        context.colors.outlineVariant,
      ),
    ),
  );
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter(this.time, this.isDay, this.accent, this.rim);

  final DateTime time;
  final bool isDay;
  final Color accent;
  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ink = isDay ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    canvas
      ..drawCircle(
        center,
        r - 1,
        Paint()
          ..color = isDay ? const Color(0xFFFFF7ED) : const Color(0xFF1E293B),
      )
      ..drawCircle(
        center,
        r - 1,
        Paint()
          ..color = rim
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    Offset at(double turn, double length) {
      final angle = turn * math.pi * 2 - math.pi / 2;
      return center + Offset(math.cos(angle), math.sin(angle)) * r * length;
    }

    void line(double turn, double from, double to, double width, Color color) =>
        canvas.drawLine(
          at(turn, from),
          at(turn, to),
          Paint()
            ..color = color
            ..strokeWidth = r * width
            ..strokeCap = StrokeCap.round,
        );
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      if (!major && r < 70) continue;
      line(
        i / 60,
        major ? 0.80 : 0.86,
        0.89,
        major ? 0.03 : 0.012,
        ink.withValues(alpha: 0.55),
      );
    }
    final minutes = time.minute + time.second / 60;
    line((time.hour % 12 + minutes / 60) / 12, 0, 0.48, 0.075, ink);
    line(minutes / 60, 0, 0.70, 0.05, ink);
    line(time.second / 60, -0.15, 0.76, 0.022, accent);
    canvas.drawCircle(center, r * 0.06, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_ClockPainter old) =>
      old.time != time ||
      old.isDay != isDay ||
      old.accent != accent ||
      old.rim != rim;
}
