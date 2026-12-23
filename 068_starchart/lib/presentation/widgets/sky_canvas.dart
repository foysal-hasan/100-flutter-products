import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/constellation.dart';

/// Night sky with the stars and lines of one constellation.
class SkyCanvas extends StatelessWidget {
  const SkyCanvas({
    super.key,
    required this.constellation,
    this.showLines = true,
    this.selected,
    this.onStarTap,
  });

  final Constellation constellation;
  final bool showLines;
  final Star? selected;
  final ValueChanged<Star?>? onStarTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => GestureDetector(
      onTapUp: onStarTap == null
          ? null
          : (d) {
              final side = box.biggest.shortestSide;
              onStarTap!(
                constellation.starAt(
                  (d.localPosition.dx - (box.maxWidth - side) / 2) / side,
                  (d.localPosition.dy - (box.maxHeight - side) / 2) / side,
                ),
              );
            },
      child: CustomPaint(
        size: box.biggest,
        painter: _SkyPainter(constellation, showLines, selected),
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.constellation, this.showLines, this.selected);

  final Constellation constellation;
  final bool showLines;
  final Star? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0D2A), Color(0xFF2B2A6B)],
          ).createShader(rect),
      );
    final random = Random(constellation.id.length * 7919 + 5);
    for (var i = 0; i < 70; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        random.nextDouble() * 0.9 + 0.2,
        Paint()
          ..color = Colors.white.withValues(alpha: random.nextDouble() * 0.5),
      );
    }
    final side = size.shortestSide;
    final inset = Offset((size.width - side) / 2, (size.height - side) / 2);
    final points = [
      for (final p in constellation.chart)
        inset + Offset(p.x * side, p.y * side),
    ];
    if (showLines) {
      final line = Paint()
        ..color = const Color(0xFFA5B4FC).withValues(alpha: 0.6)
        ..strokeWidth = 1.3;
      for (final (a, b) in constellation.lines) {
        canvas.drawLine(points[a], points[b], line);
      }
    }
    for (final (i, star) in constellation.stars.indexed) {
      final r = side * (0.021 - 0.003 * star.magnitude.clamp(-1.5, 5.0));
      final tint = Color(star.color.tint);
      canvas
        ..drawCircle(
          points[i],
          r * 2.4,
          Paint()..color = tint.withValues(alpha: 0.16),
        )
        ..drawCircle(points[i], r, Paint()..color = tint);
      if (star == selected) {
        canvas.drawCircle(
          points[i],
          r + side * 0.03,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xFFFBBF24),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.showLines != showLines ||
      old.selected != selected ||
      old.constellation != constellation;
}
