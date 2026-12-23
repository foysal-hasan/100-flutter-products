import 'dart:math' as math;

import 'package:skycast/core/core.dart';

import '../../domain/astronomy.dart';
import '../../domain/units.dart';
import 'looks.dart';

/// Sunrise-to-sunset arc with the sun's current position, plus the moon.
class SunCard extends StatelessWidget {
  const SunCard({
    super.key,
    required this.sun,
    required this.date,
    required this.units,
    this.now,
  });

  final SunTimes sun;
  final DateTime date;
  final Units units;

  /// Local time; the sun marker is hidden when null.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final moon = MoonPhase.on(date);
    final length = sun.dayLength;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      child: Column(
        children: [
          SizedBox(
            height: 92,
            width: double.infinity,
            child: CustomPaint(
              painter: _ArcPainter(
                progress: now == null ? null : sun.progress(now!),
                isUp: now != null && sun.isDaylight(now!),
                track: context.colors.outlineVariant,
                sunColor: const Color(0xFFF5A524),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Text(
                  sun.isPolarDay
                      ? 'Midnight sun'
                      : sun.isPolarNight
                      ? 'Polar night'
                      : '${length.inHours} h ${length.inMinutes % 60} min of light',
                  style: context.text.titleSmall,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (!sun.isPolarDay && !sun.isPolarNight)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sunrise ${units.time(SunTimes.at(date, sun.sunrise))}',
                  style: muted,
                ),
                Text(
                  'Sunset ${units.time(SunTimes.at(date, sun.sunset))}',
                  style: muted,
                ),
              ],
            ),
          const Divider(height: 28),
          Row(
            children: [
              CustomPaint(
                size: const Size.square(40),
                painter: _MoonPainter(
                  moon,
                  toneOf(context, const Color(0xFF475569)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(moon.name, style: context.text.titleSmall)),
              Text('${Fmt.percent(moon.illumination)} lit', style: muted),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.progress,
    required this.isUp,
    required this.track,
    required this.sunColor,
  });

  final double? progress;
  final bool isUp;
  final Color track;
  final Color sunColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(12, 12, size.width - 24, (size.height - 14) * 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, paint..color = track);
    final t = progress;
    if (t == null) return;
    if (t > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * t,
        false,
        paint..color = sunColor,
      );
    }
    if (!isUp) return;
    final angle = math.pi + math.pi * t;
    final at =
        rect.center +
        Offset(
          math.cos(angle) * rect.width / 2,
          math.sin(angle) * rect.height / 2,
        );
    canvas
      ..drawCircle(at, 11, Paint()..color = sunColor)
      ..drawCircle(at, 17, Paint()..color = sunColor.withValues(alpha: 0.25));
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.isUp != isUp || old.track != track;
}

class _MoonPainter extends CustomPainter {
  const _MoonPainter(this.moon, this.lit);

  final MoonPhase moon;
  final Color lit;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.width / 2;
    canvas.drawOval(rect, Paint()..color = lit.withValues(alpha: 0.18));
    // The terminator is half an ellipse whose width follows the phase.
    final bulge = radius * (1 - 2 * moon.illumination);
    final inner = Rect.fromCenter(
      center: rect.center,
      width: bulge.abs() * 2,
      height: size.height,
    );
    final path = Path()
      ..addArc(rect, -math.pi / 2, math.pi)
      ..arcTo(inner, math.pi / 2, bulge > 0 ? -math.pi : math.pi, false)
      ..close();
    canvas.save();
    if (!moon.isWaxing) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..drawPath(path, Paint()..color = lit)
      ..restore();
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.moon.age != moon.age;
}
