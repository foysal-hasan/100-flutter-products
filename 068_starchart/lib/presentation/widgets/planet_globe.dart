import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/planet.dart';

/// Painted planet that spins under a horizontal drag.
class PlanetGlobe extends StatefulWidget {
  const PlanetGlobe({super.key, required this.planet, required this.size});

  final Planet planet;
  final double size;

  @override
  State<PlanetGlobe> createState() => _PlanetGlobeState();
}

class _PlanetGlobeState extends State<PlanetGlobe> {
  double _spin = 0;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${widget.planet.name}, drag to rotate',
    child: GestureDetector(
      onHorizontalDragUpdate: (d) =>
          setState(() => _spin += d.delta.dx / widget.size * 2),
      child: PlanetImage(planet: widget.planet, size: widget.size, spin: _spin),
    ),
  );
}

class PlanetImage extends StatelessWidget {
  const PlanetImage({
    super.key,
    required this.planet,
    required this.size,
    this.spin = 0,
  });

  final Planet planet;
  final double size;
  final double spin;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _PlanetPainter(planet, spin),
  );
}

class _PlanetPainter extends CustomPainter {
  const _PlanetPainter(this.planet, this.spin);

  final Planet planet;
  final double spin;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * (planet.hasRings ? 0.31 : 0.42);
    final base = Color(planet.color);
    final band = Color(planet.bandColor);
    final disc = Rect.fromCircle(center: center, radius: radius);
    canvas
      ..drawCircle(
        center,
        radius * 1.12,
        Paint()
          ..color = base.withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.22),
      )
      ..save()
      ..clipPath(Path()..addOval(disc))
      ..drawRect(disc, Paint()..color = base);
    if (planet.isBanded) {
      for (var i = 0; i < 6; i++) {
        final y = disc.top + radius * (0.2 + i * 0.32);
        final path = Path()..moveTo(disc.left, y);
        for (var x = 0.0; x <= 1; x += 0.1) {
          path.lineTo(
            disc.left + x * radius * 2,
            y + sin(x * 6 + spin * 3 + i) * radius * 0.035,
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = band.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * (i.isEven ? 0.13 : 0.06),
        );
      }
    }
    final random = Random(planet.name.length * 31 + planet.moons);
    for (var i = 0; i < (planet.isBanded ? 3 : 16); i++) {
      final longitude = random.nextDouble() * 2 * pi + spin;
      final latitude = (random.nextDouble() - 0.5) * 2.2;
      final depth = cos(longitude);
      if (depth <= 0) continue;
      final patch = radius * (0.12 + random.nextDouble() * 0.24);
      canvas.drawOval(
        Rect.fromCenter(
          center:
              center +
              Offset(
                sin(longitude) * cos(latitude) * radius,
                sin(latitude) * radius,
              ),
          width: patch * 2 * depth,
          height: patch * 1.2,
        ),
        Paint()..color = band.withValues(alpha: 0.7),
      );
    }
    canvas
      ..drawRect(
        disc,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.5, -0.5),
            radius: 1,
            colors: [
              Colors.white.withValues(alpha: 0.28),
              Colors.transparent,
              Colors.black.withValues(alpha: 0.7),
            ],
            stops: const [0, 0.4, 1],
          ).createShader(disc),
      )
      ..restore();
    if (planet.hasRings) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(-0.3);
      for (final (scale, alpha) in [(1.4, 0.8), (1.52, 0.45)]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius * 2 * scale,
            height: radius * 0.6 * scale,
          ),
          -0.25,
          pi + 0.5,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.09
            ..color = Color.lerp(
              base,
              Colors.white,
              0.3,
            )!.withValues(alpha: alpha),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PlanetPainter old) =>
      old.spin != spin || old.planet != planet;
}
