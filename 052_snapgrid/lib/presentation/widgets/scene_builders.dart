import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:snapgrid/core/core.dart';

import 'scene_palette.dart';

/// Skyline in three depths. [isLit] switches the windows on.
void paintCity(
  Canvas canvas,
  Size size,
  ScenePalette p,
  math.Random random, {
  required bool isLit,
}) {
  for (var layer = 0; layer < 3; layer++) {
    final t = layer / 2;
    var x = -size.width * random.nextDouble() * 0.1;
    while (x < size.width) {
      final width = size.width * (0.09 + random.nextDouble() * 0.10);
      final top =
          size.height * (0.30 + layer * 0.17 + random.nextDouble() * 0.20);
      final block = Rect.fromLTRB(x, top, x + width, size.height);
      canvas.drawRect(block, Paint()..color = p.depth(0.15 + t * 0.85));
      if (random.nextInt(4) == 0) {
        canvas.drawRect(
          Rect.fromLTWH(
            block.center.dx - 1,
            top - size.height * 0.05,
            size.width * 0.006,
            size.height * 0.05,
          ),
          Paint()..color = p.depth(0.15 + t * 0.85),
        );
      }
      if (layer > 0) {
        final cell = size.width * 0.022;
        for (var wx = x + cell * 0.8; wx < x + width - cell; wx += cell) {
          for (var wy = top + cell; wy < size.height; wy += cell * 1.5) {
            if (random.nextDouble() > (isLit ? 0.42 : 0.7)) continue;
            canvas.drawRect(
              Rect.fromLTWH(wx, wy, cell * 0.5, cell * 0.75),
              Paint()
                ..color = (isLit ? const Color(0xFFFFD27A) : p.sky.last)
                    .withValues(alpha: isLit ? 0.9 : 0.35),
            );
          }
        }
      }
      x += width * (0.96 + random.nextDouble() * 0.12);
    }
  }
}

void paintForest(Canvas canvas, Size size, ScenePalette p, math.Random random) {
  for (var layer = 0; layer < 4; layer++) {
    final t = layer / 3;
    final base = size.height * (0.62 + layer * 0.14);
    final paint = Paint()..color = p.depth(t);
    canvas.drawRect(Rect.fromLTRB(0, base - 1, size.width, size.height), paint);
    final width = size.width * (0.055 + layer * 0.035);
    for (var x = -width; x < size.width + width; x += width * 0.62) {
      final height =
          size.height *
          (0.13 + layer * 0.07) *
          (0.65 + random.nextDouble() * 0.7);
      final foot = base + size.height * 0.02;
      for (var tier = 0; tier < 4; tier++) {
        final spread = width * (0.24 + tier * 0.12);
        final y = foot - height + height * tier * 0.22;
        canvas.drawPath(
          Path()..addPolygon([
            Offset(x, y),
            Offset(x - spread, y + height * 0.36),
            Offset(x + spread, y + height * 0.36),
          ], true),
          paint,
        );
      }
    }
    if (layer < 3) {
      final haze = Rect.fromLTRB(
        0,
        base - size.height * 0.08,
        size.width,
        base + size.height * 0.10,
      );
      canvas.drawRect(
        haze,
        Paint()
          ..shader = ui.Gradient.linear(haze.topCenter, haze.bottomCenter, [
            p.sky.last.withValues(alpha: 0),
            p.sky.last.withValues(alpha: 0.32),
          ]),
      );
    }
  }
}
