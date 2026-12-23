import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';
import 'scene_builders.dart';
import 'scene_palette.dart';

/// Paints a stylised landscape that stands in for a photograph.
class ScenePainter extends CustomPainter {
  const ScenePainter(this.photo);

  final Photo photo;

  @override
  void paint(Canvas canvas, Size size) {
    final palette = scenePalettes[photo.light]!;
    final random = math.Random(photo.seed * 7919 + photo.scene.index * 101);
    canvas.clipRect(Offset.zero & size);
    final sun = Offset(
      size.width * (0.22 + random.nextDouble() * 0.56),
      size.height * (0.20 + random.nextDouble() * 0.18),
    );
    _paintSky(canvas, size, palette, sun, random);
    switch (photo.scene) {
      case Scene.peaks:
        _paintPeaks(canvas, size, palette, random, size.height, 4);
      case Scene.dunes:
        _paintDunes(canvas, size, palette, random);
      case Scene.ocean:
        _paintWater(canvas, size, palette, random, sun, size.height * 0.56);
      case Scene.city:
        paintCity(
          canvas,
          size,
          palette,
          random,
          isLit: photo.light == Light.night || photo.light == Light.dusk,
        );
      case Scene.forest:
        paintForest(canvas, size, palette, random);
      case Scene.lake:
        _paintLake(canvas, size, palette, random, sun);
    }
  }

  void _paintSky(
    Canvas canvas,
    Size size,
    ScenePalette p,
    Offset sun,
    math.Random random,
  ) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height * 0.72),
          p.sky,
          const [0, 0.55, 1],
        ),
    );
    if (photo.light == Light.night) {
      final star = Paint()..color = Colors.white;
      for (var i = 0; i < 70; i++) {
        canvas.drawCircle(
          Offset(
            random.nextDouble() * size.width,
            random.nextDouble() * size.height * 0.6,
          ),
          size.shortestSide * (0.0012 + random.nextDouble() * 0.0026),
          star,
        );
      }
    }
    final radius =
        size.shortestSide * (photo.light == Light.night ? 0.05 : 0.08);
    canvas
      ..drawCircle(
        sun,
        radius * 4,
        Paint()
          ..shader = ui.Gradient.radial(sun, radius * 4, [
            p.sun.withValues(alpha: 0.45),
            p.sun.withValues(alpha: 0),
          ]),
      )
      ..drawCircle(sun, radius, Paint()..color = p.sun);
  }

  void _paintPeaks(
    Canvas canvas,
    Size size,
    ScenePalette p,
    math.Random random,
    double floor,
    int layers,
  ) {
    for (var layer = 0; layer < layers; layer++) {
      final t = layer / (layers - 1);
      final base = floor * (0.52 + t * 0.26);
      final rise = floor * (0.26 - t * 0.12);
      final points = <Offset>[Offset(-size.width * 0.1, base)];
      var x = -size.width * 0.1;
      var up = true;
      while (x < size.width * 1.1) {
        x += size.width * (0.09 + random.nextDouble() * 0.13);
        points.add(
          Offset(x, base - (up ? rise * (0.5 + random.nextDouble() * 0.6) : 0)),
        );
        up = !up;
      }
      final ridge = Path()..moveTo(points.first.dx, floor);
      for (final point in points) {
        ridge.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        ridge
          ..lineTo(points.last.dx, floor)
          ..close(),
        Paint()..color = p.depth(t),
      );
      if (layer > 1) continue;
      for (var i = 1; i < points.length - 1; i++) {
        final (before, top, after) = (points[i - 1], points[i], points[i + 1]);
        if (top.dy >= before.dy || top.dy >= after.dy) continue;
        final left = Offset.lerp(top, before, 0.34)!;
        final right = Offset.lerp(top, after, 0.30)!;
        final middle = Offset(top.dx, (left.dy + right.dy) / 2);
        canvas.drawPath(
          Path()..addPolygon([
            top,
            left,
            Offset.lerp(left, middle, 0.5)!.translate(0, -rise * 0.06),
            middle.translate(0, rise * 0.05),
            right,
          ], true),
          Paint()..color = p.sun.withValues(alpha: 0.75),
        );
      }
    }
  }

  void _paintDunes(
    Canvas canvas,
    Size size,
    ScenePalette p,
    math.Random random,
  ) {
    for (var layer = 0; layer < 4; layer++) {
      final t = layer / 3;
      final base = size.height * (0.50 + layer * 0.13);
      final crest = size.width * (0.2 + random.nextDouble() * 0.6);
      final lift = size.height * (0.10 + random.nextDouble() * 0.07);
      final top = Offset(crest, base - lift);
      final lit = Path()
        ..moveTo(-10, size.height)
        ..lineTo(-10, base + lift * 0.3)
        ..quadraticBezierTo(crest * 0.55, base + lift * 0.2, top.dx, top.dy)
        ..quadraticBezierTo(
          crest + (size.width - crest) * 0.4,
          base + lift * 0.4,
          size.width + 10,
          base + lift * 0.1,
        )
        ..lineTo(size.width + 10, size.height)
        ..close();
      canvas.drawPath(lit, Paint()..color = p.depth(t * 0.85));
      final shade = Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(
          crest + (size.width - crest) * 0.4,
          base + lift * 0.4,
          size.width + 10,
          base + lift * 0.1,
        )
        ..lineTo(size.width + 10, size.height)
        ..lineTo(crest - size.width * 0.12, size.height)
        ..quadraticBezierTo(
          crest + size.width * 0.1,
          base + lift,
          top.dx,
          top.dy,
        )
        ..close();
      canvas.drawPath(shade, Paint()..color = p.depth(0.35 + t * 0.6));
    }
  }

  void _paintWater(
    Canvas canvas,
    Size size,
    ScenePalette p,
    math.Random random,
    Offset sun,
    double horizon,
  ) {
    final water = Rect.fromLTRB(0, horizon, size.width, size.height);
    canvas.drawRect(
      water,
      Paint()
        ..shader = ui.Gradient.linear(water.topCenter, water.bottomCenter, [
          Color.lerp(p.sky.last, p.far, 0.45)!,
          Color.lerp(p.far, p.near, 0.75)!,
        ]),
    );
    if (photo.scene == Scene.ocean) {
      final cliffLeft = random.nextBool();
      final reach = size.width * (0.24 + random.nextDouble() * 0.16);
      double x(double v) => cliffLeft ? v : size.width - v;
      canvas.drawPath(
        Path()
          ..moveTo(x(0), horizon - size.height * 0.17)
          ..lineTo(x(reach * 0.55), horizon - size.height * 0.14)
          ..lineTo(x(reach * 0.7), horizon - size.height * 0.05)
          ..lineTo(x(reach), horizon + 1)
          ..lineTo(x(0), horizon + 1)
          ..close(),
        Paint()..color = p.depth(0.55),
      );
    }
    for (var i = 0; i < 26; i++) {
      final t = i / 26;
      final y = horizon + 3 + t * t * water.height;
      final width = size.width * (0.05 + random.nextDouble() * 0.12) * (1 + t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(
              sun.dx +
                  (random.nextDouble() - 0.5) * size.width * 0.14 * (1 + t),
              y,
            ),
            width: width,
            height: size.height * (0.003 + t * 0.006),
          ),
          const Radius.circular(9),
        ),
        Paint()..color = p.sun.withValues(alpha: 0.65 - t * 0.35),
      );
      canvas.drawLine(
        Offset(random.nextDouble() * size.width, y),
        Offset(random.nextDouble() * size.width, y),
        Paint()
          ..color = p.near.withValues(alpha: 0.10)
          ..strokeWidth = 1 + t * size.height * 0.006,
      );
    }
  }

  void _paintLake(
    Canvas canvas,
    Size size,
    ScenePalette p,
    math.Random random,
    Offset sun,
  ) {
    final shore = size.height * 0.62;
    final seed = random.nextInt(1 << 20);
    _paintWater(canvas, size, p, random, sun, shore);
    void range() => _paintPeaks(
      canvas,
      Size(size.width, shore),
      p,
      math.Random(seed),
      shore * 1.02,
      3,
    );
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, shore, size.width, size.height))
      ..saveLayer(null, Paint()..color = Colors.white.withValues(alpha: 0.42))
      ..translate(0, shore * 2)
      ..scale(1, -1);
    range();
    canvas
      ..restore()
      ..restore()
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, size.width, shore));
    range();
    canvas
      ..restore()
      ..drawLine(
        Offset(0, shore),
        Offset(size.width, shore),
        Paint()
          ..color = p.sun.withValues(alpha: 0.4)
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(ScenePainter old) => old.photo != photo;
}
