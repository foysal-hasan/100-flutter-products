import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';

/// Piece from above, its back towards the upper edge.
class PlanSymbolPainter extends CustomPainter {
  PlanSymbolPainter(this.kind, this.color);

  final FurnitureKind kind;
  final Color color;

  late final _fill = Paint()..color = color;
  late final _shade = Paint()..color = Color.lerp(color, Colors.black, 0.2)!;
  late final _light = Paint()..color = Color.lerp(color, Colors.white, 0.26)!;
  late final _edge = Paint()
    ..color = Color.lerp(color, Colors.black, 0.4)!
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    void box(
      double l,
      double t,
      double r,
      double b,
      Paint paint, [
      double radius = 2,
    ]) => canvas.drawRRect(
      RRect.fromLTRBR(
        l * size.width,
        t * size.height,
        r * size.width,
        b * size.height,
        Radius.circular(radius),
      ),
      paint,
    );
    switch (kind) {
      case FurnitureKind.sofa || FurnitureKind.armchair:
        final arm = kind == FurnitureKind.sofa ? 0.09 : 0.16;
        final seats = kind == FurnitureKind.sofa ? 3 : 1;
        box(0, 0, 1, 1, _shade, 6);
        for (var i = 0; i < seats; i++) {
          final width = (1 - arm * 2) / seats;
          box(
            arm + i * width + 0.006,
            0.24,
            arm + (i + 1) * width - 0.006,
            0.97,
            _light,
            4,
          );
        }
        box(0, 0, 1, 1, _edge, 6);
      case FurnitureKind.bed:
        final linen = Paint()..color = const Color(0xFFF4EEE4);
        box(0, 0, 1, 1, _shade, 3);
        box(0.03, 0.05, 0.97, 0.98, linen, 4);
        box(0.09, 0.07, 0.47, 0.22, _light, 4);
        box(0.53, 0.07, 0.91, 0.22, _light, 4);
        box(0.03, 0.34, 0.97, 0.98, _fill, 4);
        box(0, 0, 1, 1, _edge, 3);
      case FurnitureKind.chair:
        box(0.04, 0.1, 0.96, 1, _fill, 5);
        box(0, 0, 1, 0.18, _shade, 4);
        box(0.04, 0.1, 0.96, 1, _edge, 5);
      case FurnitureKind.floorLamp:
        final base = Offset(size.width * 0.86, size.height / 2);
        final head = Offset(size.width * 0.16, size.height / 2);
        canvas
          ..drawLine(head, base, _edge..strokeWidth = 2)
          ..drawCircle(base, size.shortestSide * 0.4, _shade)
          ..drawCircle(head, size.shortestSide * 0.48, _fill)
          ..drawCircle(
            head,
            size.shortestSide * 0.22,
            Paint()..color = const Color(0xFFFFE9B8),
          );
      case FurnitureKind.rug:
        box(0, 0, 1, 1, _fill);
        box(0.03, 0.05, 0.97, 0.95, _edge);
      case FurnitureKind.wardrobe ||
          FurnitureKind.bookcase ||
          FurnitureKind.sideboard ||
          FurnitureKind.nightstand:
        box(0, 0, 1, 1, _fill);
        box(0, 0.84, 1, 1, _shade);
        box(0, 0, 1, 1, _edge);
        if (kind == FurnitureKind.wardrobe) {
          canvas.drawLine(
            Offset(size.width / 2, size.height * 0.84),
            Offset(size.width / 2, size.height),
            _edge,
          );
        }
      case FurnitureKind.coffeeTable ||
          FurnitureKind.diningTable ||
          FurnitureKind.bench ||
          FurnitureKind.desk:
        final radius = size.width == size.height ? size.width / 2 : 5.0;
        box(0, 0, 1, 1, _fill, radius);
        box(0.06, 0.1, 0.94, 0.9, _light, radius);
        box(0, 0, 1, 1, _edge, radius);
    }
  }

  @override
  bool shouldRepaint(PlanSymbolPainter old) =>
      old.kind != kind || old.color != color;
}
