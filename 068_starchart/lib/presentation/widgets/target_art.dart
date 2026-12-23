import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/constellation.dart';
import '../../domain/deep_sky.dart';
import '../../domain/moon_phase.dart';
import '../../domain/planet.dart';
import '../../domain/target.dart';
import 'moon_disc.dart';
import 'planet_globe.dart';
import 'sky_canvas.dart';

/// Picture of any sky object at the given [size].
class TargetArt extends StatelessWidget {
  const TargetArt({super.key, required this.target, required this.size});

  final SkyTarget target;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: switch (target) {
      final Planet p => PlanetImage(planet: p, size: size),
      final Constellation c => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: SkyCanvas(constellation: c),
      ),
      final Star s => CustomPaint(painter: _StarPainter(Color(s.color.tint))),
      final DeepSkyObject d => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: CustomPaint(painter: DeepSkyPainter(d.type, d.id)),
      ),
      _ => Center(
        child: MoonDisc(phase: MoonPhase(DateTime.now()), size: size * 0.84),
      ),
    },
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0.12, 0.3, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final ray = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = max(1, r * 0.045)
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(c.translate(-r * 0.8, 0), c.translate(r * 0.8, 0), ray)
      ..drawLine(c.translate(0, -r * 0.8), c.translate(0, r * 0.8), ray)
      ..drawCircle(c, r * 0.2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}

/// Sketch of a galaxy, nebula or cluster. The [seed] keeps each one distinct.
class DeepSkyPainter extends CustomPainter {
  const DeepSkyPainter(this.type, this.seed);

  final DeepSkyType type;
  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(seed.codeUnits.fold<int>(7, (h, c) => h * 31 + c));
    final rect = Offset.zero & size;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas
      ..clipRect(rect)
      ..drawRect(rect, Paint()..color = const Color(0xFF0B0D22));
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        r * (0.008 + random.nextDouble() * 0.014),
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.2 + random.nextDouble() * 0.5,
          ),
      );
    }
    void glow(Offset at, double radius, Color color, [double squash = 1]) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(1, squash)
        ..drawCircle(
          Offset.zero,
          radius,
          Paint()
            ..shader =
                RadialGradient(
                  colors: [color, color.withValues(alpha: 0)],
                ).createShader(
                  Rect.fromCircle(center: Offset.zero, radius: radius),
                ),
        )
        ..restore();
    }

    switch (type) {
      case DeepSkyType.galaxy:
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..rotate(-0.6 + random.nextDouble() * 0.5)
          ..scale(1, 0.42)
          ..translate(-c.dx, -c.dy);
        glow(c, r * 0.92, const Color(0xAA7C8CF8));
        for (var arm = 0; arm < 2; arm++) {
          for (var i = 0; i < 90; i++) {
            final t = i / 90 * 4.2;
            final d = r * (0.1 + t * 0.18);
            canvas.drawCircle(
              c +
                  Offset(cos(t + arm * pi), sin(t + arm * pi)) * d +
                  Offset(random.nextDouble() - 0.5, random.nextDouble() - 0.5) *
                      r *
                      0.12,
              r * 0.022,
              Paint()..color = const Color(0xFFDDE4FF).withValues(alpha: 0.55),
            );
          }
        }
        glow(c, r * 0.34, const Color(0xFFFFF1D0));
        canvas.restore();
      case DeepSkyType.nebula:
        for (var i = 0; i < 9; i++) {
          glow(
            c +
                Offset(random.nextDouble() - 0.5, random.nextDouble() - 0.5) *
                    r *
                    0.95,
            r * (0.35 + random.nextDouble() * 0.4),
            [
              const Color(0x99E879A6),
              const Color(0x887C5CF8),
              const Color(0x7738BDF8),
            ][i % 3],
          );
        }
        for (var i = 0; i < 4; i++) {
          canvas.drawCircle(
            c + Offset((i.isEven ? -1 : 1) * r * 0.05, (i - 1.5) * r * 0.06),
            r * 0.025,
            Paint()..color = Colors.white,
          );
        }
      case DeepSkyType.planetaryNebula:
        glow(c, r * 0.75, const Color(0x5538BDF8), 0.85);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: r * 0.92, height: r * 0.74),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.17
            ..color = const Color(0xFF67E8C9).withValues(alpha: 0.75)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.05),
        );
        canvas.drawCircle(c, r * 0.025, Paint()..color = Colors.white);
      case DeepSkyType.openCluster:
        glow(c, r * 0.8, const Color(0x443B6BE0));
        for (var i = 0; i < 24; i++) {
          final a = random.nextDouble() * 2 * pi;
          final d = r * 0.68 * sqrt(random.nextDouble());
          canvas.drawCircle(
            c + Offset(cos(a), sin(a)) * d,
            r * (0.02 + random.nextDouble() * 0.045),
            Paint()..color = const Color(0xFFCFDCFF),
          );
        }
      case DeepSkyType.globularCluster:
        glow(c, r * 0.7, const Color(0xCCFFE9C2));
        for (var i = 0; i < 260; i++) {
          final a = random.nextDouble() * 2 * pi;
          final d = r * 0.82 * pow(random.nextDouble(), 1.7);
          canvas.drawCircle(
            c + Offset(cos(a), sin(a)) * d.toDouble(),
            r * 0.014,
            Paint()..color = const Color(0xFFFFF3DC).withValues(alpha: 0.85),
          );
        }
    }
  }

  @override
  bool shouldRepaint(DeepSkyPainter old) =>
      old.type != type || old.seed != seed;
}
