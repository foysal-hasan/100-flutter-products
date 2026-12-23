part of 'garment_art.dart';

extension _Separates on _GarmentPainter {
  void _shirt(Canvas c) {
    _sleeves(c, 88, spread: 22, cuff: 10);
    final body = Path()
      ..moveTo(41, 16)
      ..cubicTo(34, 18, 28, 19, 27, 23)
      ..cubicTo(29, 46, 30, 66, 28, 92)
      ..quadraticBezierTo(38, 102, 50, 97)
      ..quadraticBezierTo(62, 102, 72, 92)
      ..cubicTo(70, 66, 71, 46, 73, 23)
      ..cubicTo(72, 19, 66, 18, 59, 16)
      ..close();
    c
      ..drawPath(body, _fill)
      ..drawPath(
        Path()
          ..moveTo(42, 13)
          ..lineTo(50, 26)
          ..lineTo(58, 13)
          ..close(),
        _deep,
      );
    for (final side in [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(50 + side * 8, 12)
          ..lineTo(50 + side * 12, 19)
          ..lineTo(50 + side * 6, 31)
          ..lineTo(50, 25)
          ..close(),
        _shade,
      );
    }
    c
      ..drawLine(const Offset(47.5, 28), const Offset(47.5, 98), _seam)
      ..drawLine(const Offset(52.5, 28), const Offset(52.5, 98), _seam)
      ..drawRect(const Rect.fromLTWH(58, 42, 10, 11), _seam);
    for (var y = 34.0; y < 94; y += 12) {
      c.drawCircle(Offset(50, y), 0.9, _deep);
    }
  }

  void _knit(Canvas c) {
    _sleeves(c, 90, spread: 18, cuff: 10);
    final body = Path()
      ..moveTo(40, 14)
      ..cubicTo(34, 17, 27, 19, 26, 23)
      ..cubicTo(28, 46, 29, 66, 28, 94)
      ..quadraticBezierTo(50, 99, 72, 94)
      ..cubicTo(71, 66, 72, 46, 74, 23)
      ..cubicTo(73, 19, 66, 17, 60, 14)
      ..close();
    c
      ..drawPath(body, _fill)
      ..drawRRect(
        RRect.fromLTRBR(41, 5, 59, 17, const Radius.circular(4)),
        _shade,
      )
      ..save()
      ..clipPath(body);
    for (var x = 30.0; x < 72; x += 4) {
      c.drawLine(Offset(x, 20), Offset(x, 88), _seam..strokeWidth = 0.5);
    }
    c
      ..drawRect(const Rect.fromLTRB(20, 88, 80, 100), _shade)
      ..restore();
  }

  void _trousers(Canvas c) {
    final legs = Path()
      ..moveTo(33, 10)
      ..lineTo(67, 10)
      ..cubicTo(72, 34, 73, 60, 72, 140)
      ..lineTo(55, 141)
      ..lineTo(50, 52)
      ..lineTo(45, 141)
      ..lineTo(28, 140)
      ..cubicTo(27, 60, 28, 34, 33, 10)
      ..close();
    c
      ..drawPath(legs, _fill)
      ..save()
      ..clipPath(legs)
      ..drawPath(
        Path()
          ..moveTo(50, 40)
          ..lineTo(57, 145)
          ..lineTo(45, 145)
          ..close(),
        _shade,
      )
      ..drawRect(const Rect.fromLTRB(28, 8, 74, 17), _shade)
      ..restore()
      ..drawLine(const Offset(50, 17), const Offset(50, 50), _seam)
      ..drawLine(const Offset(39, 17), const Offset(37, 138), _seam)
      ..drawLine(const Offset(61, 17), const Offset(63, 138), _seam)
      ..drawLine(const Offset(33, 20), const Offset(30, 38), _seam)
      ..drawLine(const Offset(67, 20), const Offset(70, 38), _seam)
      ..drawCircle(const Offset(50, 12.5), 1.4, _button);
  }

  void _skirt(Canvas c) {
    final body = Path()
      ..moveTo(34, 24)
      ..lineTo(66, 24)
      ..cubicTo(74, 50, 78, 84, 80, 118)
      ..quadraticBezierTo(50, 126, 20, 118)
      ..cubicTo(22, 84, 26, 50, 34, 24)
      ..close();
    c
      ..drawPath(body, _fill)
      ..save()
      ..clipPath(body);
    for (var i = 0; i < 6; i++) {
      final top = 36.0 + i * 5.6;
      final bottom = 24.0 + i * 10.4;
      c.drawPath(
        Path()
          ..moveTo(top, 30)
          ..lineTo(bottom + 4.5, 126)
          ..lineTo(bottom, 126)
          ..close(),
        _shade,
      );
    }
    c
      ..drawRect(const Rect.fromLTRB(30, 22, 70, 31), _deep)
      ..restore();
  }

  void _boots(Canvas c) {
    for (final (dx, paint) in [(16.0, _shade), (0.0, _fill)]) {
      c
        ..save()
        ..translate(dx, dx * -0.5);
      final boot = Path()
        ..moveTo(26, 52)
        ..lineTo(48, 52)
        ..cubicTo(48, 72, 48, 80, 53, 86)
        ..cubicTo(62, 92, 74, 94, 77, 102)
        ..lineTo(77, 105)
        ..lineTo(50, 105)
        ..quadraticBezierTo(42, 96, 34, 100)
        ..lineTo(23, 100)
        ..cubicTo(22, 84, 27, 70, 26, 52)
        ..close();
      c
        ..drawPath(boot, paint)
        ..drawPath(
          Path()
            ..moveTo(23, 99)
            ..lineTo(35, 99)
            ..lineTo(33, 116)
            ..lineTo(27, 116)
            ..close(),
          _deep,
        )
        ..drawPath(
          Path()
            ..moveTo(40, 100)
            ..lineTo(50, 104)
            ..lineTo(78, 104)
            ..lineTo(77, 108)
            ..lineTo(49, 108)
            ..close(),
          _deep,
        )
        ..drawLine(const Offset(35, 54), const Offset(35, 92), _seam)
        ..restore();
    }
  }

  void _bag(Canvas c) {
    c
      ..drawPath(
        Path()
          ..moveTo(36, 68)
          ..cubicTo(36, 36, 64, 36, 64, 68),
        Paint()
          ..color = _deep.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4,
      )
      ..drawPath(
        Path()
          ..moveTo(20, 64)
          ..lineTo(80, 64)
          ..lineTo(85, 112)
          ..quadraticBezierTo(85, 116, 81, 116)
          ..lineTo(19, 116)
          ..quadraticBezierTo(15, 116, 15, 112)
          ..close(),
        _fill,
      )
      ..drawPath(
        Path()
          ..moveTo(20, 64)
          ..lineTo(80, 64)
          ..lineTo(82, 82)
          ..quadraticBezierTo(50, 96, 18, 82)
          ..close(),
        _shade,
      )
      ..drawRRect(
        RRect.fromLTRBR(45, 83, 55, 93, const Radius.circular(1.5)),
        _button,
      );
  }
}
