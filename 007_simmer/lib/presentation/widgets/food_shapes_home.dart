part of 'food_shapes.dart';

/// Home cooking.
extension _HomePlates on FoodShapes {
  void _pasta() {
    _dish(0xFFFFFFFF, 0xFFF7F0E2);
    for (final (i, r) in const [32.0, 27.0, 22.0, 17.0, 12.0, 7.0].indexed) {
      for (var a = 0; a < 5; a++) {
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(50 + (a.isEven ? 1.5 : -1.5), 50 + i % 2 * 1.5),
            radius: r,
          ),
          a * 1.26 + i * 0.5,
          1.1,
          false,
          _stroke(i.isEven ? 0xFFF3C868 : 0xFFE8B34B, 4),
        );
      }
    }
    for (final (x, y) in const [
      (42.0, 42.0),
      (58.0, 46.0),
      (48.0, 58.0),
      (60.0, 60.0),
    ]) {
      _circle(x, y, 7.5, 0xFFC4402C);
      _circle(x - 2, y - 2, 3, 0x44FFFFFF);
    }
    _leaf(50, 49, 0.5, 7, 0xFF3F8F46);
    _leaf(36, 60, -0.7, 6, 0xFF5FA845);
  }

  void _soup() {
    _dish(0xFF5A6E63, 0xFFF0A63C);
    canvas
      ..drawPath(
        Path()
          ..moveTo(28, 44)
          ..cubicTo(42, 24, 66, 34, 60, 50)
          ..cubicTo(56, 62, 40, 60, 42, 50),
        _stroke(0xE6FFF6E3, 3.5),
      )
      ..drawCircle(const Offset(50, 50), 38, _stroke(0x22FFFFFF, 2));
    for (final (x, y) in const [
      (66.0, 64.0),
      (58.0, 70.0),
      (34.0, 66.0),
      (70.0, 40.0),
      (44.0, 72.0),
    ]) {
      _circle(x, y, 4.6, 0xFFF9D489);
      _circle(x - 1, y - 1, 1.6, 0x77FFFFFF);
    }
    _leaf(52, 42, 0.4, 7, 0xFF3F8F46);
    _leaf(60, 46, -0.9, 6, 0xFF5FA845);
  }

  void _pan() {
    canvas
      ..save()
      ..translate(50, 50)
      ..rotate(-0.7);
    _round(36, -5, 24, 10, 5, 0xFF3A3F45);
    canvas.restore();
    _circle(48, 56, 42, 0x24000000);
    _circle(48, 52, 42, 0xFF30353B);
    _circle(48, 52, 36, 0xFF5E9A52);
    final random = math.Random(6);
    for (var i = 0; i < 20; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final r = random.nextDouble() * 30;
      _leaf(
        48 + math.cos(a) * r,
        52 + math.sin(a) * r,
        a,
        7,
        i.isEven ? 0xFF4A8743 : 0xFF7DB860,
      );
    }
    for (final (x, y) in const [(34.0, 42.0), (62.0, 42.0), (48.0, 68.0)]) {
      _circle(x, y, 12, 0xFFFFFDF6);
      _circle(x + 1, y, 5.6, 0xFFFFA92E);
    }
    for (final (x, y) in const [(48.0, 50.0), (30.0, 60.0), (66.0, 62.0)]) {
      _round(x - 3, y - 3, 7, 7, 1.5, 0xFFFFF7E0);
    }
  }

  void _oats() {
    _dish(0xFFE8D5BC, 0xFFFBF3E4);
    final random = math.Random(8);
    for (var i = 0; i < 50; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final r = random.nextDouble() * 34;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(50 + math.cos(a) * r, 50 + math.sin(a) * r),
          width: 5,
          height: 3,
        ),
        _fill(i.isEven ? 0xFFE6CFA3 : 0xFFD9BC86),
      );
    }
    for (final (x, y, c) in const [
      (36.0, 36.0, 0xFF46508F),
      (45.0, 31.0, 0xFF5B66AD),
      (38.0, 47.0, 0xFF3A437C),
      (62.0, 36.0, 0xFFD8334A),
      (69.0, 46.0, 0xFFE4526A),
    ]) {
      _circle(x, y, 6, c);
      _circle(x - 1.5, y - 2, 1.8, 0x66FFFFFF);
    }
    for (var i = 0; i < 4; i++) {
      _circle(38.0 + i * 8, 68 - (i - 1.5).abs() * 2, 6, 0xFFFFF0B8);
      _circle(38.0 + i * 8, 68 - (i - 1.5).abs() * 2, 2, 0xFFE3C879);
    }
  }

  void _fish() {
    _dish(0xFFFFFFFF, 0xFFF1F3EF);
    canvas
      ..save()
      ..translate(50, 48)
      ..rotate(-0.35)
      ..drawPath(
        Path()
          ..moveTo(-30, 0)
          ..cubicTo(-18, -20, 14, -20, 30, -4)
          ..cubicTo(34, 4, 16, 18, -8, 15)
          ..cubicTo(-20, 13, -28, 8, -30, 0),
        _fill(0xFFF08A66),
      );
    for (var i = 0; i < 5; i++) {
      canvas.drawArc(
        Rect.fromLTWH(-24 + i * 10, -13, 10, 26),
        -1.3,
        2.6,
        false,
        _stroke(0x88FFE3D6, 2),
      );
    }
    canvas.restore();
    _circle(34, 72, 9, 0xFFFFD84A);
    _circle(34, 72, 6.5, 0xFFFFF3B8);
    _leaf(62, 72, -0.4, 11, 0xFF5FA845);
    _leaf(72, 64, -0.9, 10, 0xFF3F8F46);
    _leaf(54, 77, 0.1, 9, 0xFF7DC258);
  }

  void _loaf() {
    canvas
      ..drawOval(const Rect.fromLTWH(8, 72, 84, 14), _fill(0x24000000))
      ..drawPath(
        Path()
          ..moveTo(12, 74)
          ..cubicTo(2, 40, 26, 26, 50, 26)
          ..cubicTo(74, 26, 98, 40, 88, 74)
          ..quadraticBezierTo(50, 84, 12, 74),
        _fill(0xFFCB7F3A),
      )
      ..drawPath(
        Path()
          ..moveTo(18, 70)
          ..cubicTo(10, 44, 30, 33, 50, 33)
          ..cubicTo(70, 33, 90, 44, 82, 70)
          ..quadraticBezierTo(50, 78, 18, 70),
        _fill(0xFFE3A35A),
      );
    for (var i = 0; i < 3; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(27 + i * 19, 62)
          ..quadraticBezierTo(32 + i * 19, 46, 42 + i * 16, 42),
        _stroke(0xFFFBE3BC, 5),
      );
    }
  }
}
