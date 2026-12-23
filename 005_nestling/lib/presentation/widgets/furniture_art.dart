import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';

/// Front view of a piece, drawn to scale from its real size.
class FurnitureArt extends StatelessWidget {
  const FurnitureArt({super.key, required this.piece, required this.color});

  final Furniture piece;
  final Color color;

  /// Rugs hang flat, so their depth is the visible height.
  static double heightOf(Furniture piece) =>
      piece.kind.isFlat ? piece.depthCm * 0.5 : piece.heightCm.toDouble();

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: piece.widthCm / heightOf(piece),
    child: CustomPaint(painter: FurniturePainter(piece.kind, color)),
  );
}

class FurniturePainter extends CustomPainter {
  FurniturePainter(this.kind, this.color);

  final FurnitureKind kind;
  final Color color;

  static final _wood = Paint()..color = const Color(0xFF8A6445);

  late final _fill = Paint()..color = color;
  late final _shade = Paint()..color = Color.lerp(color, Colors.black, 0.18)!;
  late final _deep = Paint()..color = Color.lerp(color, Colors.black, 0.36)!;
  late final _light = Paint()..color = Color.lerp(color, Colors.white, 0.22)!;

  late Canvas _c;
  late Size _s;

  /// Rounded box in fractions of the canvas.
  void _box(
    double l,
    double t,
    double r,
    double b,
    Paint paint, [
    double radius = 0,
  ]) => _c.drawRRect(
    RRect.fromLTRBR(
      l * _s.width,
      t * _s.height,
      r * _s.width,
      b * _s.height,
      Radius.circular(radius * _s.shortestSide),
    ),
    paint,
  );

  @override
  void paint(Canvas canvas, Size size) {
    _c = canvas;
    _s = size;
    switch (kind) {
      case FurnitureKind.sofa:
        _sofa(cushions: 3);
      case FurnitureKind.armchair:
        _sofa(cushions: 1);
      case FurnitureKind.coffeeTable:
        _table(top: 0.17, leg: 0.05);
      case FurnitureKind.diningTable || FurnitureKind.bench:
        _table(top: 0.1, leg: kind == FurnitureKind.bench ? 0.04 : 0.045);
      case FurnitureKind.desk:
        _table(top: 0.08, leg: 0.04);
        _box(0.55, 0.08, 0.94, 0.26, _shade, 0.02);
        _box(0.7, 0.155, 0.79, 0.18, _deep, 0.02);
      case FurnitureKind.chair:
        _chair();
      case FurnitureKind.bed:
        _bed();
      case FurnitureKind.nightstand:
        _box(0.08, 0.86, 0.16, 1, _deep);
        _box(0.84, 0.86, 0.92, 1, _deep);
        _box(0, 0, 1, 0.88, _fill, 0.05);
        _box(0.07, 0.12, 0.93, 0.46, _light, 0.03);
        _box(0.42, 0.26, 0.58, 0.32, _deep, 0.03);
        _box(0.07, 0.54, 0.93, 0.82, _deep, 0.03);
      case FurnitureKind.wardrobe:
        _box(0.02, 0.96, 0.98, 1, _deep);
        _box(0, 0, 1, 0.97, _fill, 0.02);
        for (var i = 0; i < 4; i++) {
          _box(
            0.03 + i * 0.237,
            0.03,
            0.253 + i * 0.237,
            0.94,
            i.isEven ? _light : _shade,
            0.01,
          );
        }
        _box(0.463, 0.45, 0.478, 0.56, _deep, 0.01);
        _box(0.522, 0.45, 0.537, 0.56, _deep, 0.01);
      case FurnitureKind.bookcase:
        _bookcase();
      case FurnitureKind.sideboard:
        _box(0.06, 0.78, 0.09, 1, _deep);
        _box(0.91, 0.78, 0.94, 1, _deep);
        _box(0, 0, 1, 0.82, _fill, 0.04);
        _box(0.02, 0.1, 0.49, 0.74, _light, 0.02);
        _box(0.51, 0.1, 0.98, 0.74, _light, 0.02);
        for (var i = 1; i < 12; i++) {
          final x = 0.02 + i * 0.04;
          _box(x, 0.1, x + 0.004, 0.74, _shade);
          _box(x + 0.49, 0.1, x + 0.494, 0.74, _shade);
        }
      case FurnitureKind.floorLamp:
        _lamp();
      case FurnitureKind.rug:
        _box(0, 0, 1, 1, _shade, 0.03);
        _box(0.02, 0.05, 0.98, 0.95, _fill, 0.02);
        for (var i = 1; i < 7; i++) {
          _box(0.05, i / 7 - 0.012, 0.95, i / 7 + 0.012, _light, 0.01);
        }
    }
  }

  void _sofa({required int cushions}) {
    for (final x in [0.07, 0.89]) {
      _box(x, 0.86, x + (cushions == 1 ? 0.06 : 0.03), 1, _wood);
    }
    final arm = cushions == 1 ? 0.17 : 0.09;
    _box(arm * 0.6, 0, 1 - arm * 0.6, 0.7, _shade, 0.1);
    final width = (1 - arm * 2) / cushions;
    for (var i = 0; i < cushions; i++) {
      final left = arm + i * width;
      _box(left + 0.004, 0.08, left + width - 0.004, 0.58, _fill, 0.09);
      _box(left + 0.002, 0.5, left + width - 0.002, 0.72, _light, 0.07);
    }
    _box(0.02, 0.68, 0.98, 0.88, _fill, 0.04);
    _box(0, 0.32, arm, 0.88, _shade, 0.1);
    _box(1 - arm, 0.32, 1, 0.88, _shade, 0.1);
  }

  void _table({required double top, required double leg}) {
    for (final x in [0.05, 0.95 - leg]) {
      _c.drawPath(
        Path()
          ..moveTo(x * _s.width, top * _s.height)
          ..lineTo((x + leg) * _s.width, top * _s.height)
          ..lineTo((x + leg * (x < 0.5 ? 0.7 : 1)) * _s.width, _s.height)
          ..lineTo((x + leg * (x < 0.5 ? 0 : 0.3)) * _s.width, _s.height)
          ..close(),
        _shade,
      );
    }
    _box(0.08, top, 0.92, top + 0.09, _deep);
    _box(0, 0, 1, top, _fill, 0.04);
    _box(0.01, 0, 0.99, top * 0.35, _light, 0.02);
  }

  void _chair() {
    for (final x in [0.06, 0.86]) {
      _box(x, 0.02, x + 0.08, 1, _shade, 0.03);
    }
    _box(0.06, 0, 0.94, 0.12, _fill, 0.06);
    for (var i = 0; i < 4; i++) {
      _box(0.23 + i * 0.155, 0.1, 0.28 + i * 0.155, 0.52, _shade, 0.02);
    }
    _box(0, 0.5, 1, 0.6, _fill, 0.05);
    _box(0.1, 0.76, 0.9, 0.8, _deep, 0.02);
  }

  void _bed() {
    _box(0.03, 0.9, 0.08, 1, _deep);
    _box(0.92, 0.9, 0.97, 1, _deep);
    _box(0, 0, 1, 0.82, _fill, 0.05);
    for (var i = 0; i < 8; i++) {
      _box(0.06 + i * 0.113, 0.08, 0.15 + i * 0.113, 0.5, _shade, 0.02);
    }
    final linen = Paint()..color = const Color(0xFFF4EEE4);
    final fold = Paint()..color = const Color(0xFFE2D7C7);
    _box(0.03, 0.46, 0.97, 0.84, linen, 0.06);
    _box(0.1, 0.32, 0.47, 0.54, linen, 0.09);
    _box(0.53, 0.32, 0.9, 0.54, linen, 0.09);
    _box(0.03, 0.6, 0.97, 0.66, fold);
    _box(0, 0.8, 1, 0.92, _fill, 0.03);
  }

  void _bookcase() {
    const books = [
      Color(0xFFB5694B),
      Color(0xFF6B7F5E),
      Color(0xFFD9C2A7),
      Color(0xFF7D8A99),
      Color(0xFFCC8B3C),
    ];
    _box(0, 0, 1, 1, _shade, 0.02);
    _box(0.07, 0.02, 0.93, 0.98, _deep);
    for (var shelf = 0; shelf < 5; shelf++) {
      final bottom = 0.2 + shelf * 0.193;
      var x = shelf.isEven ? 0.1 : 0.42;
      for (var i = 0; i < 6; i++) {
        final width = 0.055 + (i * 7 + shelf * 3) % 4 * 0.012;
        final height = 0.1 + (i * 5 + shelf) % 4 * 0.014;
        if (x + width > 0.9) break;
        _box(
          x,
          bottom - height,
          x + width,
          bottom,
          Paint()..color = books[(i + shelf) % 5],
        );
        x += width + 0.008;
      }
      _box(0, bottom, 1, bottom + 0.018, _fill);
    }
    _box(0, 0, 1, 0.02, _fill);
  }

  void _lamp() {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _s.width * 0.035;
    final w = _s.width;
    final h = _s.height;
    _c.drawPath(
      Path()
        ..moveTo(w * 0.84, h * 0.97)
        ..lineTo(w * 0.84, h * 0.4)
        ..cubicTo(w * 0.84, -h * 0.02, w * 0.2, -h * 0.05, w * 0.18, h * 0.2),
      stroke,
    );
    _box(0.68, 0.965, 1, 1, _shade, 0.02);
    _c.drawPath(
      Path()
        ..moveTo(w * 0.02, h * 0.34)
        ..quadraticBezierTo(w * 0.04, h * 0.2, w * 0.18, h * 0.19)
        ..quadraticBezierTo(w * 0.32, h * 0.2, w * 0.34, h * 0.34)
        ..close(),
      _fill,
    );
    _c.drawOval(
      Rect.fromLTRB(w * 0.02, h * 0.325, w * 0.34, h * 0.355),
      Paint()..color = const Color(0xFFFFE9B8),
    );
  }

  @override
  bool shouldRepaint(FurniturePainter old) =>
      old.kind != kind || old.color != color;
}
