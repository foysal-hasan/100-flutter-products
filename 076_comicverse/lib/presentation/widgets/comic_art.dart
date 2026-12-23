import 'dart:math' as math;

import 'package:comicverse/core/core.dart';

import 'comic_hero.dart';
import 'ink.dart';

/// Procedurally painted comic panel. [genre] picks the scenery, [seed] the
/// composition.
class ComicArt extends StatelessWidget {
  const ComicArt({
    super.key,
    required this.color,
    required this.seed,
    this.genre = 'Hero',
  });

  final Color color;
  final int seed;
  final String genre;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _ComicPainter(color, seed, genre),
  );
}

class _ComicPainter extends CustomPainter {
  const _ComicPainter(this.color, this.seed, this.genre);

  final Color color;
  final int seed;
  final String genre;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final random = math.Random(seed * 101 + 7);
    final hue = HSLColor.fromColor(color);
    final isNight = genre == 'Horror' || genre == 'Sci-Fi';
    final sky = hue
        .withHue((hue.hue + random.nextInt(60)) % 360)
        .withSaturation(isNight ? 0.45 : 0.75)
        .withLightness(isNight ? 0.24 : 0.64)
        .toColor();
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = sky);
    final focus = Offset(
      size.width * (0.25 + random.nextDouble() * 0.5),
      size.height * (0.28 + random.nextDouble() * 0.2),
    );
    _burst(canvas, size, focus, isNight ? 0.07 : 0.24);
    canvas.drawCircle(
      focus,
      size.shortestSide * 0.24,
      Paint()
        ..color = isNight ? const Color(0xFFE7ECF5) : const Color(0xFFFDE68A),
    );
    _halftone(canvas, size);
    switch (genre) {
      case 'Sci-Fi':
        _space(canvas, size, random);
      case 'Horror':
        _forest(canvas, size, random);
      case 'Action':
        _waves(canvas, size, random);
      default:
        _skyline(canvas, size, random);
    }
    paintHero(canvas, size, random, color, genre);
    canvas.restore();
  }

  void _burst(Canvas canvas, Size size, Offset focus, double alpha) {
    final ray = Paint()..color = Colors.white.withValues(alpha: alpha);
    final r = size.longestSide * 1.5;
    for (var i = 0; i < 14; i++) {
      final a = i / 14 * math.pi * 2;
      canvas.drawPath(
        Path()
          ..moveTo(focus.dx, focus.dy)
          ..lineTo(focus.dx + math.cos(a) * r, focus.dy + math.sin(a) * r)
          ..lineTo(
            focus.dx + math.cos(a + 0.2) * r,
            focus.dy + math.sin(a + 0.2) * r,
          )
          ..close(),
        ray,
      );
    }
  }

  void _halftone(Canvas canvas, Size size) {
    final dot = Paint()..color = color.withValues(alpha: 0.5);
    final step = (size.shortestSide / 22).clamp(3.0, 9.0);
    for (var y = 0.0; y < size.height; y += step) {
      for (var x = 0.0; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), step / 3 * y / size.height, dot);
      }
    }
  }

  void _skyline(Canvas canvas, Size size, math.Random random) {
    final ink = Paint()..color = inkColor;
    final light = Paint()..color = const Color(0xFFFDE047);
    var x = 0.0;
    while (x < size.width) {
      final w = size.width * (0.1 + random.nextDouble() * 0.12);
      final h = size.height * (0.12 + random.nextDouble() * 0.28);
      canvas.drawRect(Rect.fromLTWH(x, size.height - h, w + 1, h), ink);
      for (var row = 1; row < 4; row++) {
        if (random.nextBool()) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            x + w * (random.nextBool() ? 0.22 : 0.58),
            size.height - h + h * row * 0.22,
            w * 0.2,
            h * 0.08,
          ),
          light,
        );
      }
      x += w;
    }
  }

  void _space(Canvas canvas, Size size, math.Random random) {
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.8,
        ),
        size.shortestSide * 0.008,
        Paint()..color = Colors.white,
      );
    }
    final planet = Offset(
      size.width * random.nextDouble(),
      size.height * (0.18 + random.nextDouble() * 0.2),
    );
    final r = size.shortestSide * 0.13;
    canvas
      ..drawCircle(planet, r, Paint()..color = color)
      ..drawOval(
        Rect.fromCenter(center: planet, width: r * 3.6, height: r * 0.8),
        Paint()
          ..color = captionYellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.16,
      );
    canvas.drawOval(
      Rect.fromLTWH(
        -size.width * 0.3,
        size.height * 0.84,
        size.width * 1.6,
        size.height * 0.5,
      ),
      Paint()..color = inkColor,
    );
  }

  void _forest(Canvas canvas, Size size, math.Random random) {
    final ink = Paint()..color = inkColor;
    for (var i = 0; i < 9; i++) {
      final x = size.width * (i / 8 + random.nextDouble() * 0.06 - 0.03);
      final h = size.height * (0.3 + random.nextDouble() * 0.35);
      final w = size.width * 0.09;
      for (var tier = 0; tier < 3; tier++) {
        final top = size.height - h + h * tier * 0.24;
        final half = w * (0.7 + tier * 0.4);
        canvas.drawPath(
          Path()
            ..moveTo(x, top)
            ..lineTo(x - half, top + h * 0.4)
            ..lineTo(x + half, top + h * 0.4)
            ..close(),
          ink,
        );
      }
    }
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.9, size.width, size.height * 0.1),
      ink,
    );
  }

  void _waves(Canvas canvas, Size size, math.Random random) {
    for (var row = 0; row < 3; row++) {
      final y = size.height * (0.72 + row * 0.1);
      final path = Path()..moveTo(0, size.height);
      final phase = random.nextDouble() * math.pi * 2;
      for (var i = 0; i <= 24; i++) {
        final t = i / 24;
        path.lineTo(
          size.width * t,
          y + math.sin(t * math.pi * 5 + phase) * size.height * 0.028,
        );
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Color.lerp(color, inkColor, 0.35 + row * 0.3)!,
      );
    }
  }

  @override
  bool shouldRepaint(_ComicPainter old) =>
      old.color != color || old.seed != seed || old.genre != genre;
}
