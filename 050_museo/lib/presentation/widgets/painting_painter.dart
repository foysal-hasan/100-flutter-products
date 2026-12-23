import 'dart:math' as math;

import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import 'object_scenes.dart';
import 'painting_palette.dart';

class PaintingPainter extends CustomPainter {
  const PaintingPainter({
    required this.style,
    required this.color,
    required this.seed,
  });

  final ArtStyle style;
  final Color color;
  final int seed;

  Palette get _palette => Palette(color);

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed * 53 + 11);
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    switch (style) {
      case ArtStyle.landscape:
        _landscape(canvas, size, random);
      case ArtStyle.seascape:
        _seascape(canvas, size, random);
      case ArtStyle.figure:
        ObjectScenes(color, seed).figure(canvas, size);
      case ArtStyle.interior:
        ObjectScenes(color, seed).interior(canvas, size);
      case ArtStyle.geometry:
        _geometry(canvas, size, random);
      case ArtStyle.textile:
        _textile(canvas, size, random);
      case ArtStyle.sculpture:
        ObjectScenes(color, seed).sculpture(canvas, size);
      case ArtStyle.stillLife:
        ObjectScenes(color, seed).stillLife(canvas, size);
    }
    _grain(canvas, size, random);
    canvas.restore();
  }

  Path _ridge(Size size, double base, double swing, double phase) {
    final path = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 30; i++) {
      final x = i / 30;
      final y =
          base -
          swing * math.sin(x * 4.4 + phase) -
          swing * 0.35 * math.sin(x * 11 + phase * 2);
      path.lineTo(x * size.width, y * size.height);
    }
    return path
      ..lineTo(size.width, size.height)
      ..close();
  }

  void _landscape(Canvas canvas, Size size, math.Random random) {
    final w = size.width;
    final h = size.height;
    _palette.wash(canvas, size, [
      _palette.tone(22, 0.7, 0.78),
      _palette.tone(12, 0.9, 0.88),
    ]);
    canvas.drawCircle(
      Offset(w * (0.2 + random.nextDouble() * 0.6), h * 0.26),
      size.shortestSide * 0.12,
      _palette.fill(_palette.tone(30, 1, 0.94)),
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawPath(
        _ridge(size, 0.46 + i * 0.13, 0.07, random.nextDouble() * 6),
        _palette.fill(
          _palette.tone(i.isEven ? 0 : 40, 0.85 - i * 0.05, 0.62 - i * 0.12),
        ),
      );
    }
    final wall = Rect.fromLTWH(
      w * (0.12 + random.nextDouble() * 0.4),
      h * 0.5,
      w * 0.26,
      h * 0.2,
    );
    canvas
      ..drawRect(wall, _palette.fill(_palette.tone(10, 0.5, 0.9)))
      ..drawPath(
        Path()
          ..moveTo(wall.left - w * 0.02, wall.top)
          ..lineTo(wall.center.dx, wall.top - h * 0.1)
          ..lineTo(wall.right + w * 0.02, wall.top)
          ..close(),
        _palette.fill(_palette.tone(-8, 1, 0.34)),
      )
      ..drawRect(
        Rect.fromLTWH(
          wall.center.dx - w * 0.025,
          wall.bottom - h * 0.1,
          w * 0.05,
          h * 0.1,
        ),
        _palette.fill(_palette.tone(-10, 0.9, 0.24)),
      );
  }

  void _seascape(Canvas canvas, Size size, math.Random random) {
    final w = size.width;
    final h = size.height;
    _palette.wash(canvas, size, [
      _palette.tone(-10, 0.6, 0.7),
      _palette.tone(24, 0.8, 0.88),
    ]);
    canvas
      ..drawCircle(
        Offset(w * 0.7, h * 0.4),
        size.shortestSide * 0.1,
        _palette.fill(_palette.tone(18, 1, 0.93)),
      )
      ..drawRect(
        Rect.fromLTRB(0, h * 0.5, w, h),
        _palette.fill(_palette.tone(-4, 0.8, 0.44)),
      );
    for (var i = 0; i < 60; i++) {
      final y = h * (0.52 + random.nextDouble() * 0.46);
      final depth = (y / h - 0.5) * 2;
      final x = random.nextDouble() * w;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + w * (0.03 + depth * 0.12), y),
        Paint()
          ..color = _palette.tone(
            random.nextBool() ? 14 : -14,
            0.9,
            0.36 + random.nextDouble() * 0.45,
          )
          ..strokeWidth = 1 + depth * h * 0.012,
      );
    }
    for (var i = 0; i < 2 + seed % 2; i++) {
      final x = w * (0.2 + i * 0.26);
      final y = h * (0.56 + i * 0.07);
      final s = h * (0.17 + i * 0.05);
      canvas
        ..drawPath(
          Path()
            ..moveTo(x, y - s)
            ..lineTo(x + s * 0.5, y - s * 0.1)
            ..lineTo(x, y - s * 0.1)
            ..close(),
          _palette.fill(_palette.tone(20, 0.6, 0.92)),
        )
        ..drawPath(
          Path()
            ..moveTo(x - s * 0.4, y - s * 0.05)
            ..lineTo(x + s * 0.55, y - s * 0.05)
            ..lineTo(x + s * 0.35, y + s * 0.14)
            ..lineTo(x - s * 0.25, y + s * 0.14)
            ..close(),
          _palette.fill(_palette.tone(0, 0.7, 0.2)),
        );
    }
  }

  void _geometry(Canvas canvas, Size size, math.Random random) {
    canvas.drawRect(
      Offset.zero & size,
      _palette.fill(_palette.tone(20, 0.25, 0.93)),
    );
    final columns = 4 + seed % 3;
    final cell = size.width / columns;
    final rows = (size.height / cell).ceil();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        final rect = Rect.fromLTWH(c * cell, r * cell, cell, cell);
        final paint = _palette.fill(
          _palette.tone(
            random.nextInt(5) * 14 - 28,
            0.9,
            0.3 + random.nextDouble() * 0.45,
          ),
        );
        switch (random.nextInt(5)) {
          case 0:
            canvas.drawRect(rect, paint);
          case 1:
            canvas.drawArc(
              Rect.fromCircle(center: rect.topLeft, radius: cell),
              0,
              math.pi / 2,
              true,
              paint,
            );
          case 2:
            canvas.drawCircle(rect.center, cell * 0.36, paint);
          case 3:
            canvas.drawPath(
              Path()
                ..moveTo(rect.left, rect.bottom)
                ..lineTo(rect.right, rect.bottom)
                ..lineTo(rect.right, rect.top)
                ..close(),
              paint,
            );
          default:
            canvas.drawArc(
              Rect.fromCircle(center: rect.bottomRight, radius: cell),
              math.pi,
              math.pi / 2,
              true,
              paint,
            );
        }
      }
    }
  }

  void _textile(Canvas canvas, Size size, math.Random random) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      _palette.fill(_palette.tone(0, 0.9, 0.3)),
    );
    for (var i = 0; i < 9; i++) {
      final y = h * (i + 0.5) / 9;
      final path = Path()..moveTo(0, y);
      final phase = random.nextDouble() * 6;
      for (var x = 0.0; x <= 1.001; x += 0.04) {
        path.lineTo(
          x * w,
          y +
              math.sin(x * 9 + phase) * h * 0.025 +
              math.sin(x * 23) * h * 0.008,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * (0.012 + random.nextDouble() * 0.045)
          ..color = _palette
              .tone(
                random.nextInt(3) * 12 - 12,
                0.8,
                0.4 + random.nextDouble() * 0.48,
              )
              .withValues(alpha: 0.85),
      );
    }
    final weave = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    final step = math.max(4.0, w / 46);
    for (var x = 0.0; x < w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), weave);
    }
  }

  /// Short strokes that give every surface some tooth.
  void _grain(Canvas canvas, Size size, math.Random random) {
    for (var i = 0; i < 90; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      canvas.drawLine(
        at,
        at.translate(size.width * 0.03, random.nextDouble() * 3 - 1.5),
        Paint()
          ..strokeWidth = 1 + random.nextDouble() * 1.4
          ..color = (random.nextBool() ? Colors.white : Colors.black)
              .withValues(alpha: 0.05),
      );
    }
  }

  @override
  bool shouldRepaint(PaintingPainter old) =>
      old.style != style || old.color != color || old.seed != seed;
}
