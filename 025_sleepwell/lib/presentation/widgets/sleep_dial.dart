import 'dart:math' as math;

import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../../domain/schedule.dart';
import 'moon.dart';

/// 24-hour dial with midnight at the top and tonight's sleep as an arc.
class SleepDial extends StatelessWidget {
  const SleepDial({super.key, required this.tonight, this.size = 244});

  final Tonight tonight;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _DialPainter(
        windDown: _turn(tonight.windDown),
        bed: _turn(tonight.bedtime),
        wake: _turn(tonight.wake),
        arc: context.colors.primary,
        accent: context.amber,
        track: context.colors.surfaceContainerLow,
        tick: context.colors.onSurfaceVariant.withValues(alpha: 0.5),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hoursMinutes(tonight.wake.difference(tonight.bedtime)),
              style: context.text.headlineMedium,
            ),
            Text(
              '${Fmt.time(tonight.bedtime)} to ${Fmt.time(tonight.wake)}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Share of the day after midnight.
  static double _turn(DateTime t) => (t.hour * 60 + t.minute) / 1440;
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.windDown,
    required this.bed,
    required this.wake,
    required this.arc,
    required this.accent,
    required this.track,
    required this.tick,
  });

  final double windDown;
  final double bed;
  final double wake;
  final Color arc;
  final Color accent;
  final Color track;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 28.0;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    double angle(double turn) => turn * 2 * math.pi - math.pi / 2;
    double sweep(double from, double to) => ((to - from) % 1) * 2 * math.pi;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(center, radius, stroke..color = track)
      ..drawArc(
        rect,
        angle(windDown),
        sweep(windDown, bed),
        false,
        stroke..color = accent.withValues(alpha: 0.45),
      )
      ..drawArc(rect, angle(bed), sweep(bed, wake), false, stroke..color = arc);
    for (var hour = 0; hour < 24; hour++) {
      final a = angle(hour / 24);
      final long = hour % 6 == 0;
      final outer = radius - width / 2 - 8;
      final inner = outer - (long ? 9 : 4);
      canvas.drawLine(
        center + Offset(math.cos(a), math.sin(a)) * outer,
        center + Offset(math.cos(a), math.sin(a)) * inner,
        Paint()
          ..color = tick
          ..strokeWidth = long ? 2 : 1,
      );
    }
    for (final (turn, icon) in [
      (bed, Icons.bedtime_rounded),
      (wake, Icons.wb_sunny_rounded),
    ]) {
      final a = angle(turn);
      final at = center + Offset(math.cos(a), math.sin(a)) * radius;
      canvas.drawCircle(at, width / 2 - 2, Paint()..color = Colors.white);
      final glyph = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: 16,
            color: const Color(0xFF2E2690),
          ),
        ),
      )..layout();
      glyph
        ..paint(canvas, at - Offset(glyph.width / 2, glyph.height / 2))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.windDown != windDown ||
      old.bed != bed ||
      old.wake != wake ||
      old.arc != arc ||
      old.track != track;
}
