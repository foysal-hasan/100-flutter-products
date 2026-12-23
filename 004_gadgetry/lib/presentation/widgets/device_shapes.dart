part of 'device_art.dart';

extension _Shapes on _DevicePainter {
  void _phone() {
    _box(20, 12, 58, 88, 7, _dark);
    _box(20, 12, 56, 88, 7, _body);
    _box(25, 17, 39, 44, 6, _dark);
    _dot(32, 24, 4.6, _DevicePainter._ink);
    _dot(32, 36, 4.6, _DevicePainter._ink);
    _dot(30.6, 22.6, 1.3, _light);
    _dot(30.6, 34.6, 1.3, _light);
    _box(42, 14, 80, 92, 7, _DevicePainter._ink);
    _screen(44, 16, 78, 90, 5);
    _dot(61, 21, 1.5, _DevicePainter._ink);
  }

  void _headphones() {
    _c
      ..drawArc(
        const Rect.fromLTRB(20, 14, 80, 88),
        math.pi,
        math.pi,
        false,
        _stroke(_dark, 9),
      )
      ..drawArc(
        const Rect.fromLTRB(20, 14, 80, 88),
        math.pi * 1.15,
        math.pi * 0.7,
        false,
        _stroke(_light, 3),
      );
    for (final side in [-1.0, 1.0]) {
      _c
        ..save()
        ..translate(50 + side * 31, 68)
        ..rotate(side * 0.1);
      _box(-side * 11 - 6, -16, -side * 11 + 6, 16, 6, _DevicePainter._ink);
      _box(-10, -21, 10, 21, 9, _body);
      _box(-5, -14, 5, 14, 5, _light);
      _c.restore();
    }
  }

  void _buds() {
    _box(18, 48, 82, 88, 17, _body);
    _box(18, 48, 82, 60, 10, _light);
    _dot(50, 74, 2, _DevicePainter._metal);
    for (final (x, angle) in [(36.0, -0.12), (64.0, 0.12)]) {
      _c
        ..save()
        ..translate(x, 32)
        ..rotate(angle);
      _box(-4, 0, 4, 24, 4, _dark);
      _dot(0, 0, 10, _dark);
      _dot(-1.5, -1.5, 5.5, _DevicePainter._ink);
      _c.restore();
    }
    _box(18, 56, 82, 88, 14, _body);
    _dot(50, 72, 2, _DevicePainter._metal);
  }

  void _speaker() {
    _box(24, 10, 76, 92, 18, _dark);
    _box(28, 14, 72, 88, 15, _body);
    _dot(50, 62, 18, _DevicePainter._ink);
    _dot(50, 62, 13, _dark);
    _dot(50, 62, 5, _light);
    _dot(50, 30, 8.5, _DevicePainter._ink);
    _dot(50, 30, 4, _dark);
  }

  void _watch({required bool isBand}) {
    final half = isBand ? 11.0 : 16.0;
    _box(50 - half, 4, 50 + half, 96, 9, _body);
    for (final y in [80.0, 85.0, 90.0]) {
      _dot(50, y, 1.3, _dark);
    }
    if (isBand) {
      _box(36, 26, 64, 74, 13, _DevicePainter._ink);
      _screen(39, 29, 61, 71, 11);
      _c.drawLine(
        const Offset(45, 50),
        const Offset(55, 50),
        _stroke(Paint()..color = Colors.white, 2),
      );
      return;
    }
    _box(77, 44, 82, 54, 2, _DevicePainter._metal);
    _box(24, 24, 78, 76, 16, _DevicePainter._metal);
    _box(27, 27, 75, 73, 14, _DevicePainter._ink);
    _c
      ..drawArc(
        const Rect.fromLTRB(36, 35, 66, 65),
        -math.pi / 2,
        math.pi * 1.5,
        false,
        _stroke(_light, 4),
      )
      ..drawArc(
        const Rect.fromLTRB(43, 42, 59, 58),
        -math.pi / 2,
        math.pi * 1.1,
        false,
        _stroke(Paint()..color = const Color(0xFFF5A524), 4),
      );
  }

  void _camera() {
    _box(36, 22, 64, 40, 4, _DevicePainter._ink);
    _box(10, 32, 90, 82, 8, _body);
    _box(10, 44, 90, 72, 0, _DevicePainter._ink);
    _box(18, 27, 30, 34, 2, _DevicePainter._metal);
    _dot(52, 58, 22, _DevicePainter._metal);
    _dot(52, 58, 18.5, _DevicePainter._ink);
    _dot(52, 58, 12, _dark);
    _dot(52, 58, 6, _DevicePainter._ink);
    _dot(47, 53, 3, _light);
    _dot(80, 38, 2.4, Paint()..color = const Color(0xFFF26419));
  }
}
