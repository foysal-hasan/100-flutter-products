import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/astronomy.dart';
import '../../domain/night.dart';
import '../../domain/target.dart';

/// Sky brightness from noon to noon. With a [target] it also draws the
/// target's altitude, from the horizon at the bottom to overhead.
class NightChart extends StatelessWidget {
  const NightChart({
    super.key,
    required this.night,
    this.target,
    this.height = 120,
  });

  final Night night;
  final SkyTarget? target;
  final double height;

  @override
  Widget build(BuildContext context) {
    final site = night.site;
    final now = DateTime.now().toUtc();
    final passed = now.difference(night.start).inSeconds / 86400;
    return Semantics(
      label: 'Darkness and altitude through the night',
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              size: Size(double.infinity, height),
              painter: _NightPainter(
                sun: [
                  for (var i = 0; i <= 96; i++)
                    () {
                      final t = night.start.add(Duration(minutes: i * 15));
                      return site.look(sunPosition(t), t).altitude;
                    }(),
                ],
                altitude: [
                  if (target != null)
                    for (var i = 0; i <= 96; i++)
                      () {
                        final t = night.start.add(Duration(minutes: i * 15));
                        return site.look(target!.positionAt(t), t).altitude;
                      }(),
                ],
                now: passed >= 0 && passed <= 1 ? passed : null,
                accent: context.colors.tertiary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final label in ['12:00', '18:00', '00:00', '06:00', '12:00'])
                Text(
                  label,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

Color _skyColor(double sunAltitude) => switch (sunAltitude) {
  > 0 => const Color(0xFF6FA8E8),
  > -6 => Color.lerp(
    const Color(0xFFE59A6B),
    const Color(0xFF6FA8E8),
    (sunAltitude + 6) / 6,
  )!,
  > -12 => Color.lerp(
    const Color(0xFF4A3F86),
    const Color(0xFFE59A6B),
    (sunAltitude + 12) / 6,
  )!,
  > -18 => Color.lerp(
    const Color(0xFF12132F),
    const Color(0xFF4A3F86),
    (sunAltitude + 18) / 6,
  )!,
  _ => const Color(0xFF12132F),
};

class _NightPainter extends CustomPainter {
  const _NightPainter({
    required this.sun,
    required this.altitude,
    required this.now,
    required this.accent,
  });

  final List<double> sun;
  final List<double> altitude;
  final double? now;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [for (final s in sun) _skyColor(s)],
          stops: [for (var i = 0; i < sun.length; i++) i / (sun.length - 1)],
        ).createShader(rect),
    );
    final random = Random(4);
    for (var i = 0; i < 90; i++) {
      final x = random.nextDouble();
      final y = random.nextDouble();
      if (sun[(x * (sun.length - 1)).round()] > -14) continue;
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        0.4 + random.nextDouble() * 0.8,
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.2 + random.nextDouble() * 0.6,
          ),
      );
    }
    if (altitude.isNotEmpty) {
      Offset at(int i) => Offset(
        size.width * i / (altitude.length - 1),
        size.height - altitude[i] / 90 * (size.height - 10),
      );
      final path = Path()..moveTo(at(0).dx, at(0).dy);
      for (var i = 1; i < altitude.length; i++) {
        path.lineTo(at(i).dx, at(i).dy);
      }
      canvas
        ..drawPath(
          Path.from(path)
            ..lineTo(size.width, size.height * 3)
            ..lineTo(0, size.height * 3)
            ..close(),
          Paint()..color = accent.withValues(alpha: 0.14),
        )
        ..drawPath(
          path,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
    }
    if (now != null) {
      final x = now! * size.width;
      canvas
        ..drawLine(
          Offset(x, 0),
          Offset(x, size.height),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 1.5,
        )
        ..drawCircle(Offset(x, 5), 4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_NightPainter old) =>
      old.now != now || old.sun != sun || old.altitude != altitude;
}
