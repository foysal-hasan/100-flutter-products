part of 'food_shapes.dart';

/// Baked dishes and small plates.
extension _OvenPlates on FoodShapes {
  void _gnocchi() {
    _dish(0xFFFFFFFF, 0xFFF3E2C0);
    for (final (x, y, angle) in const [
      (34.0, 36.0, 0.4),
      (54.0, 30.0, -0.5),
      (68.0, 44.0, 0.9),
      (30.0, 56.0, -0.8),
      (48.0, 48.0, 0.2),
      (64.0, 62.0, -0.3),
      (46.0, 68.0, 0.7),
    ]) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(angle);
      _round(-10, -6.5, 20, 14, 7, 0x33704314);
      _round(-10, -7.5, 20, 14, 7, 0xFFF9E3AE);
      for (var i = -1; i < 2; i++) {
        canvas.drawLine(
          Offset(i * 4.5 - 1, -4),
          Offset(i * 4.5 + 1, 4),
          _stroke(0xFFE3BC72, 1.4),
        );
      }
      canvas.restore();
    }
    _leaf(42, 42, 0.8, 8, 0xFF6F9A62);
    _leaf(60, 52, -0.6, 8, 0xFF557F4B);
    _leaf(38, 62, 0.1, 7, 0xFF6F9A62);
    _leaf(56, 40, 2.4, 6, 0xFF557F4B);
  }

  void _pie() {
    _circle(50, 54, 46, 0x24000000);
    _circle(50, 50, 46, 0xFF3E6C8F);
    _circle(50, 50, 40, 0xFFE8B75A);
    for (var ring = 0; ring < 4; ring++) {
      canvas.drawCircle(
        const Offset(50, 50),
        36 - ring * 9,
        _stroke(ring.isEven ? 0xFFF8DD9A : 0xFFD99A3C, 5),
      );
    }
    for (final (x, y) in const [
      (32.0, 40.0),
      (62.0, 32.0),
      (70.0, 58.0),
      (44.0, 70.0),
      (52.0, 48.0),
    ]) {
      _circle(x, y, 4, 0x66A65A1C);
    }
    _leaf(47, 47, 0.6, 7, 0xFF4E9B47);
    _leaf(56, 51, -0.6, 7, 0xFF3F8F46);
  }

  void _toast() {
    _dish(0xFFFFFFFF, 0xFFF1F3EF);
    for (final (dx, dy) in const [(0.0, 0.0), (24.0, 12.0)]) {
      canvas
        ..save()
        ..translate(dx - 6, dy - 4);
      _round(24, 22, 34, 48, 13, 0xFFB9722F);
      _round(27, 25, 28, 42, 10, 0xFFEFC98A);
      _round(29, 28, 24, 35, 10, 0xFFFFFBF0);
      for (final (x, y) in const [(37.0, 36.0), (46.0, 45.0), (36.0, 54.0)]) {
        _circle(x, y, 6, 0xFFD8412F);
        _circle(x - 1.5, y - 1.5, 2, 0x77FFFFFF);
      }
      canvas.restore();
    }
    _leaf(30, 74, 0.4, 7, 0xFF5FA845);
  }

  void _plums() {
    canvas.drawRRect(
      RRect.fromLTRBXY(6, 20, 94, 88, 22, 22),
      _fill(0x24000000),
    );
    _round(6, 16, 88, 68, 22, 0xFFF4EDE1);
    _round(12, 22, 76, 56, 17, 0xFFD98A9A);
    for (final (x, y) in const [
      (28.0, 38.0),
      (50.0, 38.0),
      (72.0, 38.0),
      (28.0, 62.0),
      (50.0, 62.0),
      (72.0, 62.0),
    ]) {
      _circle(x, y, 10.5, 0xFF5A1F45);
      _circle(x, y, 8.6, 0xFFB8405E);
      _circle(x, y, 5, 0xFFF1D9A8);
      _circle(x + 1.5, y - 1, 1.6, 0xFFC79A58);
      _circle(x - 2, y + 1, 1.4, 0xFFC79A58);
    }
  }

  void _pot() {
    canvas
      ..drawOval(const Rect.fromLTWH(14, 76, 72, 12), _fill(0x24000000))
      ..drawPath(
        Path()
          ..moveTo(18, 40)
          ..lineTo(82, 40)
          ..lineTo(74, 82)
          ..lineTo(26, 82)
          ..close(),
        _fill(0xFFFFFFFF),
      );
    for (var i = 0; i < 7; i++) {
      canvas.drawLine(
        Offset(27 + i * 7.7, 52),
        Offset(31 + i * 6.4, 78),
        _stroke(0x18000000, 2.4),
      );
    }
    canvas
      ..drawOval(const Rect.fromLTWH(16, 28, 68, 26), _fill(0xFFFFFFFF))
      ..drawOval(const Rect.fromLTWH(21, 31, 58, 20), _fill(0xFF4A2A1E))
      ..drawOval(const Rect.fromLTWH(30, 33, 26, 7), _fill(0x33FFFFFF));
    for (final (x, y) in const [(52.0, 43.0), (60.0, 40.0), (46.0, 46.0)]) {
      _round(x, y, 3, 3, 1, 0xFFFFFFFF);
    }
    _circle(66, 28, 7, 0xFFD8334A);
    _circle(64, 26, 2, 0x88FFFFFF);
    _leaf(74, 24, -0.6, 6, 0xFF4E9B47);
  }
}
