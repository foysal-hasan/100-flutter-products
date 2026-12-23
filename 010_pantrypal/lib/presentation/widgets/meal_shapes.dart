part of 'product_art.dart';

extension _MealShapes on _Pen {
  /// Draws a finished dish. Returns false when [art] is not one.
  bool meal(String art) {
    final paint = switch (art) {
      'pan' => _pan,
      'soup' => _soup,
      'stack' => _stack,
      'toast' => _toast,
      'glass' => _glass,
      'bowl' => _bowl,
      'plate' => _plate,
      _ => null,
    };
    paint?.call();
    return paint != null;
  }

  void _disc(double radius, int rim, int inner) {
    dot(50, 53, radius, 0x22000000);
    dot(50, 50, radius, rim);
    dot(50, 50, radius * 0.86, inner);
  }

  void _pan() {
    box(72, 44, 28, 11, 0xFF3A4247, 5);
    _disc(42, 0xFF2F363B, 0xFFF6C955);
    for (final (x, y, a, c) in const [
      (36.0, 36.0, 0.4, 0xFF4E9B45),
      (58.0, 34.0, 1.8, 0xFF73B75F),
      (40.0, 62.0, -0.6, 0xFF4E9B45),
      (62.0, 58.0, 2.6, 0xFF73B75F),
    ]) {
      leaf(x, y, a, 17, c);
    }
    for (final (x, y) in const [(50.0, 46.0), (32.0, 50.0), (56.0, 70.0)]) {
      dot(x, y, 6, 0xFFDB4437);
      dot(x - 1.5, y - 1.5, 2, 0x88FFFFFF);
    }
  }

  void _soup() {
    _disc(44, 0xFF5B8C7B, 0xFFEE9A3A);
    canvas.drawPath(
      Path()
        ..moveTo(28, 50)
        ..cubicTo(38, 26, 66, 34, 62, 50)
        ..cubicTo(58, 64, 42, 60, 44, 50),
      line(0xE6FFF6E3, 4),
    );
    leaf(56, 40, 0.5, 14, 0xFF4E9B45);
    leaf(48, 66, -0.4, 13, 0xFF73B75F);
    for (final (x, y) in const [(66.0, 62.0), (34.0, 66.0), (68.0, 46.0)]) {
      dot(x, y, 5, 0xFFF9D489);
    }
  }

  void _stack() {
    oval(4, 82, 92, 18, 0xFFFFFFFF);
    for (var i = 0; i < 4; i++) {
      final y = 78.0 - i * 13;
      box(16, y, 68, 14, 0xFFC87F3C, 7);
      box(16, y, 68, 8, 0xFFEDBE76, 5);
    }
    box(40, 28, 20, 12, 0xFFFFE28A, 3);
    canvas.drawPath(
      Path()
        ..moveTo(24, 42)
        ..quadraticBezierTo(28, 66, 32, 44)
        ..quadraticBezierTo(60, 34, 72, 44)
        ..quadraticBezierTo(75, 76, 79, 42)
        ..close(),
      fill(0xCCB5651D),
    );
  }

  void _toast() {
    canvas.drawPath(
      Path()
        ..moveTo(18, 96)
        ..lineTo(18, 46)
        ..cubicTo(6, 20, 40, 14, 50, 22)
        ..cubicTo(60, 14, 94, 20, 82, 46)
        ..lineTo(82, 96)
        ..close(),
      fill(0xFFB9722F),
    );
    box(24, 34, 52, 56, 0xFFF1CE93, 8);
    leaf(28, 48, 0.5, 26, 0xFF4E9B45);
    leaf(72, 52, 2.5, 26, 0xFF73B75F);
    oval(32, 48, 36, 30, 0xFFFFFFFF);
    dot(50, 62, 8, 0xFFFFA92E);
    dot(34, 80, 6, 0xFFDB4437);
    dot(66, 80, 6, 0xFFDB4437);
  }

  void _glass() {
    canvas.drawLine(
      const Offset(58, 34),
      const Offset(70, 4),
      line(0xFFE05A3E, 5),
    );
    shape(const [(24, 20), (76, 20), (68, 100), (32, 100)], 0x99FFFFFF);
    shape(const [(26, 34), (74, 34), (68, 98), (32, 98)], 0xFF8CC465);
    for (final (x, y, r) in const [
      (40.0, 50.0, 4.0),
      (58.0, 62.0, 5.0),
      (46.0, 76.0, 3.5),
    ]) {
      dot(x, y, r, 0x55FFFFFF);
    }
    leaf(30, 22, -0.5, 22, 0xFF4E9B45);
  }

  void _bowl() {
    canvas.drawArc(
      const Rect.fromLTWH(14, 18, 72, 60),
      math.pi,
      math.pi,
      true,
      fill(0xFFFFF9EC),
    );
    for (final (x, y, c) in const [
      (32.0, 40.0, 0xFF73B75F),
      (46.0, 30.0, 0xFFF6923A),
      (58.0, 38.0, 0xFF73B75F),
      (68.0, 42.0, 0xFFFFC94A),
      (44.0, 42.0, 0xFFFFC94A),
      (56.0, 26.0, 0xFF73B75F),
    ]) {
      dot(x, y, 4.6, c);
    }
    canvas.drawPath(
      Path()
        ..moveTo(6, 48)
        ..lineTo(94, 48)
        ..cubicTo(92, 82, 74, 96, 50, 96)
        ..cubicTo(26, 96, 8, 82, 6, 48),
      fill(0xFF3F6F9E),
    );
    box(6, 46, 88, 6, 0xFF2F587F, 3);
  }

  void _plate() {
    _disc(46, 0xFFFFFFFF, 0xFFF1F4F1);
    box(26, 34, 46, 24, 0xFFF08A66, 12);
    for (var i = 0; i < 4; i++) {
      canvas.drawArc(
        Rect.fromLTWH(32 + i * 9.0, 35, 9, 22),
        -1.2,
        2.4,
        false,
        line(0xAAFFE3D6, 2.4),
      );
    }
    dot(36, 72, 8, 0xFFFFD84A);
    dot(36, 72, 5.5, 0xFFFFF3B8);
    leaf(50, 74, -0.2, 24, 0xFF4E9B45);
    leaf(54, 68, 0.3, 22, 0xFF73B75F);
  }
}
