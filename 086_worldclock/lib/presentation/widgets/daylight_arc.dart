import 'dart:math' as math;

import 'package:worldclock/core/core.dart';

import '../../domain/city.dart';
import '../../domain/sun.dart';
import '../cubits/prefs_cubit.dart';

/// Sunrise-to-sunset arc with the sun at its current position.
class DaylightCard extends StatelessWidget {
  const DaylightCard({super.key, required this.city, required this.utc});

  final City city;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final today = city.timeAt(utc);
    final sun = SunDay.of(city, today);
    final yesterday = SunDay.of(city, today.subtract(const Duration(days: 1)));
    final change = sun.daylight - yesterday.daylight;
    final hours = sun.daylight.inHours;
    final minutes = sun.daylight.inMinutes % 60;
    final sunrise = sun.sunrise;
    final sunset = sun.sunset;
    final progress = sunrise == null || sunset == null
        ? (sun.isPolarDay ? 0.5 : -1.0)
        : utc.difference(sunrise).inSeconds /
              sunset.difference(sunrise).inSeconds;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Daylight', style: context.text.titleMedium),
              ),
              Text(
                sun.isPolarNight
                    ? 'Polar night'
                    : sun.isPolarDay
                    ? 'Midnight sun'
                    : '$hours h $minutes min',
                style: context.text.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 92,
            width: double.infinity,
            child: CustomPaint(
              painter: _ArcPainter(
                progress: progress,
                accent: context.colors.tertiary,
                line: context.colors.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (sunrise != null && sunset != null)
            Row(
              children: [
                Expanded(
                  child: _SunTime(
                    'Sunrise',
                    prefs.clock(city.timeAt(sunrise)),
                    CrossAxisAlignment.start,
                  ),
                ),
                Expanded(
                  child: _SunTime(
                    'Since yesterday',
                    '${change.isNegative ? '-' : '+'}'
                        '${change.inSeconds.abs() ~/ 60} min '
                        '${change.inSeconds.abs() % 60} s',
                    CrossAxisAlignment.center,
                  ),
                ),
                Expanded(
                  child: _SunTime(
                    'Sunset',
                    prefs.clock(city.timeAt(sunset)),
                    CrossAxisAlignment.end,
                  ),
                ),
              ],
            )
          else
            Text(
              sun.isPolarNight
                  ? 'The sun does not rise in ${city.name} today.'
                  : 'The sun does not set in ${city.name} today.',
              style: context.text.bodyMedium,
            ),
        ],
      ),
    );
  }
}

class _SunTime extends StatelessWidget {
  const _SunTime(this.label, this.value, this.alignment);

  final String label;
  final String value;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignment,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.labelSmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      Text(value, maxLines: 1, style: context.text.titleSmall),
    ],
  );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.progress,
    required this.accent,
    required this.line,
  });

  /// 0 at sunrise and 1 at sunset. Outside that range the sun is down.
  final double progress;
  final Color accent;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final horizon = size.height * 0.78;
    Offset at(double t) => Offset(
      size.width * (0.08 + 0.84 * t),
      horizon - math.sin(t * math.pi) * horizon * 0.86,
    );
    Path arc(double end) {
      final path = Path()..moveTo(at(0).dx, at(0).dy);
      for (var i = 1; i <= 60; i++) {
        final p = at(end * i / 60);
        path.lineTo(p.dx, p.dy);
      }
      return path;
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(arc(1), stroke..color = line);
    final isUp = progress >= 0 && progress <= 1;
    if (isUp && progress > 0) {
      canvas.drawPath(arc(progress), stroke..color = accent);
    }
    canvas.drawLine(
      Offset(0, horizon),
      Offset(size.width, horizon),
      Paint()
        ..color = line
        ..strokeWidth = 1.5,
    );
    if (!isUp) return;
    canvas
      ..drawCircle(
        at(progress),
        15,
        Paint()..color = accent.withValues(alpha: 0.22),
      )
      ..drawCircle(at(progress), 8, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.accent != accent || old.line != line;
}
