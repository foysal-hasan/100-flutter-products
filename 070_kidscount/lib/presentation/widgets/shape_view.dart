import 'dart:math';

import 'package:kidscount/core/core.dart';

const _colors = [
  Color(0xFFEC4899),
  Color(0xFF0EA5E9),
  Color(0xFF10B981),
  Color(0xFFF59E0B),
  Color(0xFFEF4444),
  Color(0xFF8B5CF6),
  Color(0xFF14B8A6),
  Color(0xFFF97316),
];

/// Painted shape for an index in `shapeNames`.
class ShapeView extends StatelessWidget {
  const ShapeView(this.index, {super.key, required this.size});

  final int index;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ShapePainter(index));
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.index);

  final int index;

  Path _polygon(Offset c, double r, int sides, double start) =>
      Path()..addPolygon([
        for (var i = 0; i < sides; i++)
          c +
              Offset(
                cos(start + i * 2 * pi / sides) * r,
                sin(start + i * 2 * pi / sides) * r,
              ),
      ], true);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = size.center(Offset.zero);
    final path = switch (index) {
      0 => Path()..addOval(Rect.fromCircle(center: c, radius: s * 0.42)),
      1 =>
        Path()..addRect(
          Rect.fromCenter(center: c, width: s * 0.76, height: s * 0.76),
        ),
      2 => _polygon(c.translate(0, s * 0.09), s * 0.48, 3, -pi / 2),
      3 =>
        Path()..addPolygon([
          for (var i = 0; i < 10; i++)
            c.translate(0, s * 0.03) +
                Offset(cos(-pi / 2 + i * pi / 5), sin(-pi / 2 + i * pi / 5)) *
                    s *
                    (i.isEven ? 0.48 : 0.22),
        ], true),
      4 =>
        Path()
          ..moveTo(c.dx, s * 0.88)
          ..cubicTo(-s * 0.18, s * 0.46, s * 0.2, -s * 0.06, c.dx, s * 0.3)
          ..cubicTo(s * 0.8, -s * 0.06, s * 1.18, s * 0.46, c.dx, s * 0.88),
      5 => _polygon(c, s * 0.45, 6, 0),
      6 =>
        Path()..addPolygon([
          Offset(c.dx, s * 0.05),
          Offset(s * 0.83, c.dy),
          Offset(c.dx, s * 0.95),
          Offset(s * 0.17, c.dy),
        ], true),
      _ =>
        Path()..addOval(
          Rect.fromCenter(center: c, width: s * 0.94, height: s * 0.6),
        ),
    };
    final color = _colors[index % _colors.length];
    canvas
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = s * 0.07,
      );
  }

  @override
  bool shouldRepaint(_ShapePainter old) => old.index != index;
}
