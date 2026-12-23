part of 'food_shapes.dart';

/// Sides, sweets and drinks.
extension _SmallPlates on FoodShapes {
  void _tacos() {
    canvas.drawOval(const Rect.fromLTWH(6, 78, 88, 10), _fill(0x24000000));
    for (final (dx, shell) in const [(-14.0, 0xFFE0A645), (14.0, 0xFFF0BC5E)]) {
      canvas
        ..save()
        ..translate(dx, dx < 0 ? -8 : 6);
      for (final (x, y, r, c) in const [
        (28.0, 44.0, 9.0, 0xFF73B043),
        (40.0, 34.0, 10.0, 0xFF8A4B2A),
        (54.0, 32.0, 10.0, 0xFF73B043),
        (67.0, 38.0, 9.0, 0xFFD8412F),
        (75.0, 48.0, 7.0, 0xFF73B043),
        (47.0, 30.0, 5.0, 0xFFE85FA0),
        (61.0, 32.0, 4.0, 0xFFFFFFFF),
      ]) {
        _circle(x, y, r, c);
      }
      canvas.drawPath(
        Path()
          ..moveTo(16, 74)
          ..cubicTo(16, 28, 84, 28, 84, 74)
          ..close(),
        _fill(shell),
      );
      for (final (x, y) in const [
        (36.0, 60.0),
        (52.0, 52.0),
        (66.0, 62.0),
        (50.0, 67.0),
      ]) {
        _circle(x, y, 2.4, 0x33955A14);
      }
      canvas.restore();
    }
  }

  void _bao() {
    _dish(0xFFB9824A, 0xFFDDB27B);
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(
        Offset(16 + i * 13.6, 22),
        Offset(16 + i * 13.6, 78),
        _stroke(0x22704314, 2),
      );
    }
    for (final (x, y) in const [(34.0, 38.0), (66.0, 38.0), (50.0, 65.0)]) {
      _circle(x, y + 2, 17, 0x22000000);
      _circle(x, y, 17, 0xFFFFFAF0);
      for (var i = 0; i < 7; i++) {
        final a = i * math.pi * 2 / 7;
        canvas.drawLine(
          Offset(x + math.cos(a) * 4, y + math.sin(a) * 4),
          Offset(x + math.cos(a + 0.4) * 11, y + math.sin(a + 0.4) * 11),
          _stroke(0xFFE6DAC3, 1.8),
        );
      }
      _circle(x, y, 2.6, 0xFFD98E3F);
    }
  }

  void _fries() {
    canvas.drawOval(const Rect.fromLTWH(22, 86, 56, 8), _fill(0x24000000));
    for (final (i, h) in const [
      26.0,
      12.0,
      20.0,
      8.0,
      16.0,
      10.0,
      24.0,
    ].indexed) {
      canvas
        ..save()
        ..translate(27 + i * 7.6, 60)
        ..rotate((i - 3) * 0.07);
      _round(-3.6, h - 60, 7.2, 62 - h, 2, i.isEven ? 0xFFFFC94A : 0xFFF2AE2E);
      canvas.restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(20, 46)
        ..quadraticBezierTo(50, 60, 80, 46)
        ..lineTo(72, 90)
        ..lineTo(28, 90)
        ..close(),
      _fill(0xFFD8412F),
    );
    canvas.drawPath(
      Path()
        ..moveTo(40, 55)
        ..lineTo(60, 55)
        ..lineTo(57, 90)
        ..lineTo(43, 90)
        ..close(),
      _fill(0x33FFFFFF),
    );
  }

  void _cake() {
    canvas.drawOval(const Rect.fromLTWH(8, 72, 84, 18), _fill(0x24000000));
    canvas.drawOval(const Rect.fromLTWH(8, 68, 84, 18), _fill(0xFFFFFFFF));
    _round(22, 60, 56, 15, 3, 0xFF9C6239);
    _round(22, 49, 56, 12, 2, 0xFFFFF0D6);
    _round(22, 38, 56, 12, 2, 0xFF9C6239);
    _round(22, 27, 56, 12, 4, 0xFFFFF7E8);
    _round(22, 24, 56, 7, 3, 0xFF5B3420);
    _circle(50, 19, 7, 0xFFD8334A);
    _circle(48, 17, 2, 0x88FFFFFF);
    _leaf(59, 15, -0.5, 6, 0xFF4E9B47);
  }

  void _drink() {
    canvas
      ..drawOval(const Rect.fromLTWH(28, 86, 44, 8), _fill(0x24000000))
      ..drawLine(
        const Offset(56, 40),
        const Offset(68, 6),
        _stroke(0xFFE23E3E, 4),
      );
    final glass = Path()
      ..moveTo(28, 22)
      ..lineTo(72, 22)
      ..lineTo(66, 90)
      ..lineTo(34, 90)
      ..close();
    canvas
      ..drawPath(glass, _fill(0x88FFFFFF))
      ..drawPath(
        Path()
          ..moveTo(29.5, 36)
          ..lineTo(70.5, 36)
          ..lineTo(66, 88)
          ..lineTo(34, 88)
          ..close(),
        _fill(0xFFFFB347),
      );
    _round(36, 42, 13, 13, 3, 0x77FFFFFF);
    _round(50, 52, 13, 13, 3, 0x66FFFFFF);
    _round(38, 62, 12, 12, 3, 0x55FFFFFF);
    _circle(30, 24, 11, 0xFFFFD84A);
    _circle(30, 24, 8, 0xFFFFF3B8);
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi / 3;
      final d = Offset(math.cos(a), math.sin(a)) * 8;
      canvas.drawLine(
        const Offset(30, 24) - d,
        const Offset(30, 24) + d,
        _stroke(0xFFFFD84A, 1.6),
      );
    }
  }

  void _salad() {
    _dish(0xFFFFFFFF, 0xFFE9F0DC);
    final random = math.Random(3);
    for (var i = 0; i < 24; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final r = random.nextDouble() * 30;
      _leaf(
        50 + math.cos(a) * r,
        50 + math.sin(a) * r,
        random.nextDouble() * 6,
        11,
        const [0xFF5FA845, 0xFF7DC258, 0xFF3F8F46][i % 3],
      );
    }
    for (final (x, y) in const [
      (36.0, 38.0),
      (62.0, 34.0),
      (68.0, 60.0),
      (42.0, 66.0),
    ]) {
      _circle(x, y, 7, 0xFFD8412F);
      _circle(x, y, 4.6, 0xFFF17A62);
    }
    for (final (x, y) in const [(50.0, 48.0), (30.0, 54.0), (56.0, 74.0)]) {
      _round(x - 4, y - 4, 9, 9, 2, 0xFFFFFDF4);
    }
  }

  void _plate() {
    _dish(0xFFFFFFFF, 0xFFF4F1EA);
    _round(26, 34, 44, 22, 11, 0xFF9A5A2E);
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(
        Offset(34 + i * 9, 38),
        Offset(30 + i * 9, 52),
        _stroke(0x66512A10, 2.4),
      );
    }
    for (final (x, y) in const [(34.0, 68.0), (44.0, 73.0), (54.0, 70.0)]) {
      _circle(x, y, 7, 0xFFF4C04E);
      _circle(x - 1.5, y - 1.5, 3, 0x55FFFFFF);
    }
    _circle(70, 64, 9, 0xFFFFFFFF);
    _circle(70, 64, 7, 0xFFDDEFC9);
    _leaf(38, 26, 0.3, 9, 0xFF5FA845);
    _leaf(52, 23, -0.2, 9, 0xFF3F8F46);
    _leaf(64, 27, 0.6, 8, 0xFF7DC258);
  }
}
