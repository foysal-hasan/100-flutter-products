import 'dart:math' as math;

import 'package:artfolio/core/core.dart';

import '../../domain/recipe.dart';

class ArtCanvas extends StatelessWidget {
  const ArtCanvas(this.recipe, {super.key});

  final ArtRecipe recipe;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _RecipePainter(recipe)),
  );
}

class _RecipePainter extends CustomPainter {
  const _RecipePainter(this.recipe);

  final ArtRecipe recipe;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(recipe.seed);
    final colors = recipe.palette;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = colors.first);
    Color ink() => colors[1 + random.nextInt(4)];
    switch (recipe.style) {
      case ArtStyle.orbits:
        _orbits(canvas, size, random, ink);
      case ArtStyle.waves:
        _waves(canvas, size, random, ink);
      case ArtStyle.mosaic:
        _mosaic(canvas, size, random, ink);
      case ArtStyle.flow:
        _flow(canvas, size, random, ink);
      case ArtStyle.truchet:
        _truchet(canvas, size, random, ink);
      case ArtStyle.petals:
        _petals(canvas, size, random, ink);
    }
  }

  void _orbits(
    Canvas canvas,
    Size size,
    math.Random random,
    Color Function() ink,
  ) {
    final center = Offset(
      size.width * (0.3 + random.nextDouble() * 0.4),
      size.height * (0.3 + random.nextDouble() * 0.4),
    );
    final step = size.longestSide * 0.75 / recipe.complexity;
    for (var i = 1; i <= recipe.complexity; i++) {
      final color = ink();
      final angle = random.nextDouble() * math.pi * 2;
      canvas
        ..drawArc(
          Rect.fromCircle(center: center, radius: step * i),
          angle,
          2 + random.nextDouble() * 4,
          false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = step * (0.1 + random.nextDouble() * 0.4),
        )
        ..drawCircle(
          center + Offset.fromDirection(angle, step * i),
          step * 0.4,
          Paint()..color = ink(),
        );
    }
  }

  void _waves(
    Canvas canvas,
    Size size,
    math.Random random,
    Color Function() ink,
  ) {
    canvas.drawCircle(
      Offset(
        size.width * (0.2 + random.nextDouble() * 0.6),
        size.height * 0.25,
      ),
      size.shortestSide * 0.16,
      Paint()..color = ink(),
    );
    for (var i = 0; i < recipe.complexity; i++) {
      final base = size.height * (0.3 + 0.7 * i / recipe.complexity);
      final amplitude = size.height * (0.02 + random.nextDouble() * 0.06);
      final phase = random.nextDouble() * 6;
      final path = Path()..moveTo(0, size.height);
      for (var s = 0; s <= 40; s++) {
        path.lineTo(
          size.width * s / 40,
          base + math.sin(s / 40 * 7 + phase) * amplitude,
        );
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = ink().withValues(alpha: 0.85));
    }
  }

  void _mosaic(
    Canvas canvas,
    Size size,
    math.Random random,
    Color Function() ink,
  ) {
    final columns = 3 + recipe.complexity ~/ 3;
    final cell = size.width / columns;
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = 0; x < columns; x++) {
        final rect = Rect.fromLTWH(x * cell, y * cell, cell, cell);
        final paint = Paint()..color = ink();
        switch (random.nextInt(4)) {
          case 0:
            canvas.drawRect(rect, paint);
          case 1:
            canvas.drawCircle(rect.center, cell / 2, paint);
          case 2:
            canvas.drawArc(
              Rect.fromCircle(center: rect.topLeft, radius: cell),
              0,
              math.pi / 2,
              true,
              paint,
            );
          default:
            canvas.drawPath(
              Path()
                ..moveTo(rect.left, rect.bottom)
                ..lineTo(rect.right, rect.bottom)
                ..lineTo(rect.right, rect.top)
                ..close(),
              paint,
            );
        }
      }
    }
  }

  void _flow(
    Canvas canvas,
    Size size,
    math.Random random,
    Color Function() ink,
  ) {
    final bend = 1 + random.nextDouble() * 3;
    for (var i = 0; i < recipe.complexity * 12; i++) {
      var p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final path = Path()..moveTo(p.dx, p.dy);
      for (var s = 0; s < 24; s++) {
        final angle =
            math.sin(p.dx / size.width * bend + recipe.seed) * 2 +
            math.cos(p.dy / size.height * bend) * 2;
        p += Offset.fromDirection(angle, size.width * 0.018);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = ink().withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.width * 0.012,
      );
    }
  }

  /// Quarter arcs on a grid that join into winding ribbons.
  void _truchet(
    Canvas canvas,
    Size size,
    math.Random random,
    Color Function() ink,
  ) {
    final columns = 3 + recipe.complexity ~/ 2;
    final cell = size.width / columns;
    final under = ink();
    final over = ink();
    final accent = ink();
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = 0; x < columns; x++) {
        final tile = Rect.fromLTWH(x * cell, y * cell, cell, cell);
        final isFlipped = random.nextBool();
        final color = random.nextInt(7) == 0 ? accent : over;
        canvas
          ..save()
          ..clipRect(tile.inflate(0.3));
        for (final (corner, start) in [
          (isFlipped ? tile.topRight : tile.topLeft, isFlipped ? 0.5 : 0.0),
          (
            isFlipped ? tile.bottomLeft : tile.bottomRight,
            isFlipped ? 1.5 : 1.0,
          ),
        ]) {
          for (final (width, tone) in [(0.44, under), (0.22, color)]) {
            canvas.drawArc(
              Rect.fromCircle(center: corner, radius: cell / 2),
              start * math.pi,
              math.pi / 2,
              false,
              Paint()
                ..color = tone
                ..style = PaintingStyle.stroke
                ..strokeWidth = cell * width,
            );
          }
        }
        canvas.restore();
      }
    }
  }

  /// Layered flowers on thin stems, back to front.
  void _petals(
    Canvas canvas,
    Size size,
    math.Random random,
    Color Function() ink,
  ) {
    final stem = ink();
    final count = recipe.complexity;
    for (var i = 0; i < count; i++) {
      final depth = i / count;
      final center = Offset(
        size.width * (0.08 + random.nextDouble() * 0.84),
        size.height * (0.12 + depth * 0.5 + random.nextDouble() * 0.2),
      );
      final radius = size.width * (0.07 + random.nextDouble() * 0.11);
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..quadraticBezierTo(
            center.dx + (random.nextDouble() - 0.5) * size.width * 0.2,
            size.height * 0.85,
            center.dx + (random.nextDouble() - 0.5) * size.width * 0.1,
            size.height,
          ),
        Paint()
          ..color = stem.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.008,
      );
      final petals = 5 + random.nextInt(7);
      final outer = ink();
      final inner = ink();
      final turn = random.nextDouble() * math.pi;
      for (final (scale, color) in [(1.0, outer), (0.58, inner)]) {
        for (var p = 0; p < petals; p++) {
          canvas
            ..save()
            ..translate(center.dx, center.dy)
            ..rotate(turn * scale + p / petals * math.pi * 2)
            ..drawOval(
              Rect.fromLTWH(
                0,
                -radius * scale * 0.24,
                radius * scale,
                radius * scale * 0.48,
              ),
              Paint()..color = color.withValues(alpha: 0.88),
            )
            ..restore();
        }
      }
      canvas.drawCircle(center, radius * 0.16, Paint()..color = stem);
    }
  }

  @override
  bool shouldRepaint(_RecipePainter old) => old.recipe != recipe;
}
