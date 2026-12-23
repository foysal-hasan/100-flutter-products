import 'dart:math';

import 'package:kidscount/core/core.dart';

import '../../domain/skill.dart';

typedef WorldLook = ({Color sky, Color ground, Color path, Color text});

const worldLooks = <World, WorldLook>{
  World.meadow: (
    sky: Color(0xFFBAE6FD),
    ground: Color(0xFF86EFAC),
    path: Color(0xFFFEF9C3),
    text: Color(0xFF14532D),
  ),
  World.beach: (
    sky: Color(0xFF7DD3FC),
    ground: Color(0xFFFDE68A),
    path: Color(0xFFFFFBEB),
    text: Color(0xFF713F12),
  ),
  World.forest: (
    sky: Color(0xFFA7F3D0),
    ground: Color(0xFF34D399),
    path: Color(0xFFECFCCB),
    text: Color(0xFF064E3B),
  ),
  World.space: (
    sky: Color(0xFF312E81),
    ground: Color(0xFF1E1B4B),
    path: Color(0xFFC4B5FD),
    text: Color(0xFFFFFFFF),
  ),
};

/// Landscape of one world with the path through its [stops], given as
/// fractions of the width and pixels from the top.
class WorldPainter extends CustomPainter {
  const WorldPainter({required this.world, this.stops = const []});

  final World world;
  final List<Offset> stops;

  @override
  void paint(Canvas canvas, Size size) {
    final look = worldLooks[world]!;
    final random = Random(world.index * 31 + 7);
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [look.sky, look.ground],
          stops: const [0, 0.45],
        ).createShader(Offset.zero & size),
    );
    Paint fill(Color c) => Paint()..color = c;
    void cloud(double x, double y, double r) {
      final white = fill(Colors.white.withValues(alpha: 0.75));
      canvas
        ..drawCircle(Offset(x, y), r, white)
        ..drawCircle(Offset(x + r, y - r * 0.4), r * 1.2, white)
        ..drawCircle(Offset(x + r * 2.1, y), r * 0.9, white);
    }

    switch (world) {
      case World.meadow:
        cloud(w * 0.62, 46, 14);
        cloud(w * 0.12, 88, 10);
        for (var i = 0; i < 26; i++) {
          final at = Offset(
            random.nextDouble() * w,
            h * 0.25 + random.nextDouble() * h * 0.75,
          );
          final petal = fill(
            [
              const Color(0xFFFFFFFF),
              const Color(0xFFF9A8D4),
              const Color(0xFFFDE047),
            ][i % 3],
          );
          for (var k = 0; k < 5; k++) {
            final a = k / 5 * 2 * pi;
            canvas.drawCircle(at + Offset(cos(a), sin(a)) * 4.5, 3.6, petal);
          }
          canvas.drawCircle(at, 3, fill(const Color(0xFFF59E0B)));
        }
      case World.beach:
        final wave = Path()..moveTo(0, h * 0.2);
        for (var x = 0.0; x <= w; x += w / 6) {
          wave.quadraticBezierTo(
            x + w / 12,
            h * 0.2 + ((x * 6 / w).round().isEven ? 18 : -10),
            x + w / 6,
            h * 0.2,
          );
        }
        wave
          ..lineTo(w, 0)
          ..lineTo(0, 0)
          ..close();
        canvas
          ..drawPath(wave.shift(const Offset(0, 12)), fill(Colors.white70))
          ..drawPath(wave, fill(const Color(0xFF38BDF8)))
          ..drawCircle(Offset(w * 0.84, 52), 26, fill(const Color(0xFFFDE047)));
        for (var i = 0; i < 40; i++) {
          canvas.drawCircle(
            Offset(
              random.nextDouble() * w,
              h * 0.28 + random.nextDouble() * h * 0.7,
            ),
            1.5 + random.nextDouble() * 2,
            fill(const Color(0xFFD97706).withValues(alpha: 0.35)),
          );
        }
      case World.forest:
        for (var i = 0; i < 20; i++) {
          final left = i.isEven;
          final x = left
              ? random.nextDouble() * w * 0.24
              : w * 0.78 + random.nextDouble() * w * 0.24;
          final y = (left ? 150 : 100) + (h - 170) * i / 20;
          final s = 0.8 + random.nextDouble() * 0.6;
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(x, y + 34 * s),
              width: 8 * s,
              height: 16 * s,
            ),
            fill(const Color(0xFF92400E)),
          );
          for (var k = 0; k < 3; k++) {
            canvas.drawPath(
              Path()
                ..moveTo(x, y - 30 * s + k * 16 * s)
                ..lineTo(x - (14 + k * 5) * s, y - 4 * s + k * 16 * s)
                ..lineTo(x + (14 + k * 5) * s, y - 4 * s + k * 16 * s)
                ..close(),
              fill(
                Color.lerp(
                  const Color(0xFF15803D),
                  const Color(0xFF166534),
                  k / 2,
                )!,
              ),
            );
          }
        }
      case World.space:
        for (var i = 0; i < 90; i++) {
          canvas.drawCircle(
            Offset(random.nextDouble() * w, random.nextDouble() * h),
            0.8 + random.nextDouble() * 1.8,
            fill(
              Colors.white.withValues(alpha: 0.35 + random.nextDouble() * 0.6),
            ),
          );
        }
        canvas
          ..drawCircle(Offset(w * 0.86, 90), 34, fill(const Color(0xFFF472B6)))
          ..drawOval(
            Rect.fromCenter(
              center: Offset(w * 0.86, 90),
              width: 104,
              height: 24,
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5
              ..color = const Color(0xFFFBCFE8),
          )
          ..drawCircle(
            Offset(w * 0.1, h * 0.62),
            22,
            fill(const Color(0xFF38BDF8)),
          );
    }
    _drawPath(canvas, size, look.path);
  }

  void _drawPath(Canvas canvas, Size size, Color color) {
    if (stops.length < 2) return;
    Offset at(int i) => Offset(stops[i].dx * size.width, stops[i].dy);
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < stops.length; i++) {
      final a = at(i - 1), b = at(i);
      final middle = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, middle, b.dx, middle, b.dx, b.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(WorldPainter old) =>
      old.world != world || old.stops != stops;
}
