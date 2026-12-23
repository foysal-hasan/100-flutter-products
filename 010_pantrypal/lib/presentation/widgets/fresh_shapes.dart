part of 'product_art.dart';

extension _FreshShapes on _Pen {
  void bread() {
    canvas.drawPath(
      Path()
        ..moveTo(6, 96)
        ..cubicTo(-4, 58, 22, 44, 50, 44)
        ..cubicTo(78, 44, 104, 58, 94, 96)
        ..quadraticBezierTo(50, 104, 6, 96),
      fill(0xFFC87F3C),
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(20 + i * 17, 84)
          ..quadraticBezierTo(24 + i * 17, 64, 36 + i * 13, 56),
        line(0xFFF6DDB4, 5),
      );
    }
  }

  void bananas() {
    for (final (dx, dy, c) in const [
      (0.0, 0.0, 0xFFE9B32A),
      (6.0, -11.0, 0xFFFFD34E),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(8 + dx, 70 + dy)
          ..cubicTo(20 + dx, 108 + dy, 74 + dx, 108 + dy, 86 + dx, 54 + dy)
          ..lineTo(78 + dx, 50 + dy)
          ..cubicTo(66 + dx, 82 + dy, 36 + dx, 84 + dy, 16 + dx, 66 + dy)
          ..close(),
        fill(c),
      );
    }
    box(82, 34, 9, 14, 0xFF7A5A22, 3);
  }

  void apple() {
    canvas.drawPath(
      Path()
        ..moveTo(50, 40)
        ..cubicTo(30, 28, 10, 42, 14, 68)
        ..cubicTo(18, 94, 36, 104, 50, 96)
        ..cubicTo(64, 104, 82, 94, 86, 68)
        ..cubicTo(90, 42, 70, 28, 50, 40),
      fill(0xFFDB4437),
    );
    canvas.drawLine(
      const Offset(50, 42),
      const Offset(54, 22),
      line(0xFF6B4423, 4.5),
    );
    leaf(54, 28, -0.4, 24, 0xFF5BA84F);
    oval(24, 52, 9, 18, 0x55FFFFFF);
  }

  void lemons() {
    for (final (x, y, c) in const [
      (34.0, 76.0, 0xFFF2C62B),
      (64.0, 74.0, 0xFFFFD84A),
    ]) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(-0.35);
      oval(-27, -20, 54, 40, c);
      oval(-32, -6, 12, 12, c);
      oval(20, -6, 12, 12, c);
      oval(-14, -13, 14, 7, 0x66FFFFFF);
      canvas.restore();
    }
    leaf(58, 54, -0.8, 26, 0xFF5BA84F);
  }

  void tomatoes() {
    for (final (x, y, r) in const [
      (30.0, 76.0, 24.0),
      (70.0, 77.0, 23.0),
      (50.0, 56.0, 23.0),
    ]) {
      dot(x, y, r, y < 60 ? 0xFFEB5B45 : 0xFFD63F31);
      oval(x - 13, y - 12, 9, 13, 0x55FFFFFF);
      for (var i = 0; i < 5; i++) {
        leaf(x, y - r + 6, i * 1.256 - 0.4, 11, 0xFF4E9B45);
      }
    }
  }

  void carrots() {
    for (final (x, a, c) in const [
      (34.0, 0.24, 0xFFE8781F),
      (66.0, -0.24, 0xFFE8781F),
      (50.0, 0.0, 0xFFF6923A),
    ]) {
      canvas
        ..save()
        ..translate(x, 100)
        ..rotate(a);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-15, -36, -11, -58)
          ..quadraticBezierTo(0, -66, 11, -58)
          ..quadraticBezierTo(15, -36, 0, 0),
        fill(c),
      );
      for (final y in const [-24.0, -38.0, -50.0]) {
        canvas.drawLine(Offset(-6, y), Offset(1, y), line(0x44A64A08, 2));
      }
      leaf(0, -60, -1.57, 32, 0xFF4E9B45);
      leaf(0, -60, -1.1, 26, 0xFF73B75F);
      leaf(0, -60, -2.04, 26, 0xFF73B75F);
      canvas.restore();
    }
  }

  void leaves() {
    for (final (x, y, a, l, c) in const [
      (50.0, 98.0, -2.5, 58.0, 0xFF3B7F45),
      (50.0, 98.0, -0.64, 58.0, 0xFF3B7F45),
      (50.0, 100.0, -2.05, 74.0, 0xFF559F54),
      (50.0, 100.0, -1.09, 74.0, 0xFF559F54),
      (50.0, 100.0, -1.57, 84.0, 0xFF7BBE68),
    ]) {
      leaf(x, y, a, l, c);
      canvas.drawLine(
        Offset(x, y),
        Offset(x, y) + Offset.fromDirection(a, l * 0.8),
        line(0x66E6F5D5, 2),
      );
    }
    box(36, 90, 28, 10, 0xFFE05A3E, 4);
  }

  void onion() {
    canvas.drawPath(
      Path()
        ..moveTo(50, 24)
        ..cubicTo(52, 46, 88, 46, 86, 74)
        ..cubicTo(84, 96, 62, 100, 50, 98)
        ..cubicTo(38, 100, 16, 96, 14, 74)
        ..cubicTo(12, 46, 48, 46, 50, 24),
      fill(0xFFD08A45),
    );
    for (final x in const [-22.0, -9.0, 9.0, 22.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(50 + x * 0.2, 42)
          ..quadraticBezierTo(50 + x * 1.5, 66, 50 + x * 0.6, 96),
        line(0x668A4F1C, 2.4),
      );
    }
    canvas.drawLine(
      const Offset(50, 28),
      const Offset(47, 14),
      line(0xFFA9702F, 4),
    );
  }
}
