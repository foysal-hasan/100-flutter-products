part of 'drink_art.dart';

/// Draws baked goods in a 100 by 100 box.
class _BakeryPainter {
  const _BakeryPainter(this.canvas);

  final Canvas canvas;

  /// Returns false when [art] is not a baked good.
  bool draw(String art) {
    final paint = switch (art) {
      'croissant' => _croissant,
      'bun' => _bun,
      'slice' => _slice,
      'cookie' => _cookie,
      'toastie' => _toastie,
      _ => null,
    };
    if (paint == null) return false;
    canvas
      ..drawOval(const Rect.fromLTWH(8, 74, 84, 16), _fill(0x22000000))
      ..drawOval(const Rect.fromLTWH(6, 66, 88, 20), _fill(0xFFFFFFFF))
      ..drawOval(const Rect.fromLTWH(18, 69, 64, 12), _fill(0xFFF0ECE6));
    paint();
    return true;
  }

  void _croissant() {
    final body = Path()
      ..moveTo(12, 66)
      ..cubicTo(10, 44, 28, 26, 50, 26)
      ..cubicTo(72, 26, 90, 44, 88, 66)
      ..cubicTo(86, 74, 76, 72, 73, 64)
      ..cubicTo(66, 52, 34, 52, 27, 64)
      ..cubicTo(24, 72, 14, 74, 12, 66)
      ..close();
    canvas.drawPath(body, _fill(0xFFDD9A45));
    for (final (x1, y1, x2, y2) in const [
      (24.0, 38.0, 31.0, 57.0),
      (37.0, 29.0, 41.0, 53.0),
      (50.0, 26.0, 50.0, 53.0),
      (63.0, 29.0, 59.0, 53.0),
      (76.0, 38.0, 69.0, 57.0),
    ]) {
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke(0xFFB36F25, 3));
    }
    canvas.drawPath(
      Path()
        ..moveTo(24, 46)
        ..quadraticBezierTo(36, 32, 52, 31),
      _stroke(0x66FFF0D0, 4),
    );
  }

  void _bun() {
    canvas.drawCircle(const Offset(50, 50), 28, _fill(0xFFC27C34));
    for (final (dx, dy, start) in const [
      (-9.0, -4.0, 0.4),
      (9.0, -4.0, 2.4),
      (0.0, 9.0, 4.4),
    ]) {
      canvas
        ..drawArc(
          Rect.fromCircle(center: Offset(50 + dx, 50 + dy), radius: 15),
          start,
          4.4,
          false,
          _stroke(0xFFE7AE62, 8),
        )
        ..drawArc(
          Rect.fromCircle(center: Offset(50 + dx, 50 + dy), radius: 15),
          start,
          4.4,
          false,
          _stroke(0x558A4B17, 1.6),
        );
    }
    final random = math.Random(5);
    for (var i = 0; i < 18; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final r = random.nextDouble() * 23;
      canvas.drawCircle(
        Offset(50 + math.cos(a) * r, 50 + math.sin(a) * r),
        1.5,
        _fill(0xFFFFFBF0),
      );
    }
  }

  void _slice() {
    final loaf = Path()
      ..moveTo(26, 76)
      ..lineTo(26, 44)
      ..cubicTo(20, 26, 40, 24, 50, 28)
      ..cubicTo(60, 24, 80, 26, 74, 44)
      ..lineTo(74, 76)
      ..close();
    canvas
      ..drawPath(loaf, _fill(0xFFE2B873))
      ..drawPath(loaf, _stroke(0xFF8A5426, 5));
    for (final (x, y) in const [
      (38.0, 44.0),
      (56.0, 40.0),
      (62.0, 56.0),
      (44.0, 60.0),
      (36.0, 68.0),
      (58.0, 68.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 3, _fill(0xFF8A5426));
    }
    canvas
      ..drawCircle(const Offset(49, 50), 6, _fill(0xFFF7E3A6))
      ..drawCircle(const Offset(49, 50), 2, _fill(0xFFC79A58));
  }

  void _cookie() {
    canvas
      ..drawCircle(const Offset(50, 50), 29, _fill(0xFF6B3F26))
      ..drawCircle(const Offset(49, 48), 27, _fill(0xFF8A5434));
    for (final (x, y, r) in const [
      (38.0, 38.0, 5.0),
      (58.0, 34.0, 4.0),
      (64.0, 52.0, 5.5),
      (46.0, 54.0, 6.0),
      (34.0, 56.0, 3.5),
      (54.0, 66.0, 4.5),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: Offset(x, y), radius: r),
          const Radius.circular(3),
        ),
        _fill(0xFF35190E),
      );
    }
    for (final (x, y) in const [
      (48.0, 42.0),
      (42.0, 64.0),
      (66.0, 42.0),
      (56.0, 58.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 1.5, _fill(0xFFFFFFFF));
    }
  }

  void _toastie() {
    void half(double dx, double dy) {
      canvas
        ..save()
        ..translate(dx, dy)
        ..drawPath(
          Path()
            ..moveTo(18, 72)
            ..lineTo(70, 72)
            ..lineTo(18, 34)
            ..close(),
          _fill(0xFFB9702B),
        )
        ..drawPath(
          Path()
            ..moveTo(18, 66)
            ..lineTo(70, 66)
            ..lineTo(66, 72)
            ..lineTo(56, 70)
            ..lineTo(48, 78)
            ..lineTo(38, 70)
            ..lineTo(18, 72)
            ..close(),
          _fill(0xFFFFC94A),
        )
        ..drawPath(
          Path()
            ..moveTo(18, 62)
            ..lineTo(66, 62)
            ..lineTo(18, 28)
            ..close(),
          _fill(0xFFE8AE5C),
        )
        ..drawPath(
          Path()
            ..moveTo(23, 56)
            ..lineTo(50, 56)
            ..moveTo(23, 48)
            ..lineTo(39, 48),
          _stroke(0xFFA8621F, 2.6),
        )
        ..restore();
    }

    half(12, -4);
    half(2, 4);
  }
}
