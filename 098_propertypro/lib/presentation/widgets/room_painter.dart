import 'dart:math' as math;

import 'package:propertypro/core/core.dart';

/// Interior scenes: 1 living room, 2 kitchen, 3 bedroom.
class RoomPainter extends CustomPainter {
  const RoomPainter(this.scene, this.seed);

  final int scene;
  final int seed;

  static const _wallColors = [
    Color(0xFFF1E9DD),
    Color(0xFFDDE6E3),
    Color(0xFFE8E3EE),
    Color(0xFFE4EAF1),
  ];
  static const _accents = [
    Color(0xFF3F6C8F),
    Color(0xFFB5654A),
    Color(0xFF5F7F5E),
    Color(0xFF8A5A83),
  ];
  static const _wood = Color(0xFFC89F74);
  static const _dark = Color(0xFF3B3F46);

  Color get _accent => _accents[seed % _accents.length];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final scale = math.max(size.width / 400, size.height / 225);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-200, -112.5);
    _box(canvas, -200, -200, 800, 372, _wallColors[(seed + scene) % 4]);
    _box(canvas, -200, 172, 800, 200, const Color(0xFFD8B58C));
    for (var x = -200.0; x < 600; x += 44) {
      _box(canvas, x, 172, 1.2, 200, const Color(0x22000000));
    }
    _box(canvas, -200, 166, 800, 6, Colors.white);
    switch (scene) {
      case 1:
        _living(canvas);
      case 2:
        _kitchen(canvas);
      default:
        _bedroom(canvas);
    }
  }

  void _box(Canvas c, double x, double y, double w, double h, Color color) =>
      c.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);

  void _round(
    Canvas c,
    double x,
    double y,
    double w,
    double h,
    double r,
    Color color,
  ) => c.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
    Paint()..color = color,
  );

  void _window(Canvas c, double x, double y, double w, double h) {
    _box(c, x - 4, y - 4, w + 8, h + 8, Colors.white);
    final rect = Rect.fromLTWH(x, y, w, h);
    c.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA7D0EE), Color(0xFFEAF5FA)],
        ).createShader(rect),
    );
    c
      ..save()
      ..clipRect(rect)
      ..drawOval(
        Rect.fromLTWH(x - 20, y + h * 0.7, w * 0.9, h * 0.7),
        Paint()..color = const Color(0xFF9CC592),
      )
      ..drawOval(
        Rect.fromLTWH(x + w * 0.4, y + h * 0.78, w, h * 0.6),
        Paint()..color = const Color(0xFF86B57F),
      )
      ..restore();
    _box(c, x + w / 2 - 1.5, y, 3, h, Colors.white);
  }

  void _plant(Canvas c, double x) {
    final leaf = Paint()..color = const Color(0xFF4F8A5B);
    for (final (dx, dy, turn) in const [
      (0.0, -34.0, 0.0),
      (-12.0, -26.0, -0.6),
      (12.0, -26.0, 0.6),
      (-7.0, -40.0, -0.3),
      (8.0, -42.0, 0.3),
    ]) {
      c
        ..save()
        ..translate(x + dx, 168 + dy)
        ..rotate(turn)
        ..drawOval(const Rect.fromLTWH(-6, -18, 12, 36), leaf)
        ..restore();
    }
    _round(c, x - 11, 158, 22, 24, 4, const Color(0xFFE7DED2));
  }

  void _living(Canvas c) {
    _window(c, 40, 34, 112, 84);
    c.drawOval(
      const Rect.fromLTWH(96, 180, 236, 34),
      Paint()..color = Color.lerp(_accent, Colors.white, 0.65)!,
    );
    _box(c, 212, 44, 52, 38, _dark);
    _box(c, 215, 47, 46, 32, Color.lerp(_accent, Colors.white, 0.4)!);
    c.drawCircle(const Offset(238, 62), 10, Paint()..color = Colors.white70);
    _box(c, 276, 52, 34, 28, _dark);
    _box(c, 279, 55, 28, 22, const Color(0xFFF3E2C7));
    _round(c, 172, 112, 156, 44, 12, _accent);
    _round(c, 164, 128, 24, 50, 10, Color.lerp(_accent, Colors.black, 0.12)!);
    _round(c, 312, 128, 24, 50, 10, Color.lerp(_accent, Colors.black, 0.12)!);
    _round(c, 184, 142, 64, 24, 7, Color.lerp(_accent, Colors.white, 0.14)!);
    _round(c, 252, 142, 64, 24, 7, Color.lerp(_accent, Colors.white, 0.14)!);
    _box(c, 184, 166, 132, 12, Color.lerp(_accent, Colors.black, 0.2)!);
    _round(c, 192, 126, 24, 24, 5, const Color(0xFFF2E6D4));
    _round(c, 206, 188, 82, 7, 3, _wood);
    _box(c, 214, 195, 4, 14, _dark);
    _box(c, 276, 195, 4, 14, _dark);
    _box(c, 362, 74, 3, 106, _dark);
    c.drawPath(
      Path()
        ..moveTo(350, 76)
        ..lineTo(356, 52)
        ..lineTo(371, 52)
        ..lineTo(377, 76)
        ..close(),
      Paint()..color = const Color(0xFFFFE7B0),
    );
    _plant(c, 24);
  }

  void _kitchen(Canvas c) {
    _window(c, 150, 36, 98, 62);
    final front = Color.lerp(_accent, Colors.white, 0.25)!;
    for (final x in const <double>[24.0, 76, 268, 320]) {
      _round(c, x, 30, 48, 58, 3, front);
      _box(c, x + 40, 76, 2.5, 8, Colors.white);
    }
    _box(c, 14, 116, 372, 7, const Color(0xFFF7F4EF));
    for (var i = 0; i < 6; i++) {
      final x = 20.0 + i * 61;
      if (i == 4) {
        _round(c, x, 124, 57, 50, 3, _dark);
        _round(c, x + 7, 136, 43, 28, 3, const Color(0xFF6B7280));
        _box(c, x + 7, 129, 43, 2, Colors.white70);
      } else {
        _round(c, x, 124, 57, 50, 3, front);
        _box(c, x + 20, 130, 18, 2.5, Colors.white);
      }
    }
    _box(c, 196, 100, 3, 16, const Color(0xFF9CA3AF));
    _box(c, 196, 100, 14, 3, const Color(0xFF9CA3AF));
    c.drawCircle(
      const Offset(62, 109),
      7,
      Paint()..color = const Color(0xFFE9B44C),
    );
    _round(c, 90, 98, 9, 18, 3, const Color(0xFF9CB8A0));
    _round(c, 86, 172, 228, 9, 2, _wood);
    _box(c, 96, 181, 208, 50, const Color(0xFFF7F4EF));
    for (final x in const <double>[140.0, 200, 260]) {
      _box(c, x - 0.8, 0, 1.6, 42, _dark);
      c.drawArc(
        Rect.fromCircle(center: Offset(x, 56), radius: 14),
        math.pi,
        math.pi,
        true,
        Paint()..color = _dark,
      );
      c.drawCircle(Offset(x, 57), 4, Paint()..color = const Color(0xFFFFE7B0));
    }
  }

  void _bedroom(Canvas c) {
    _window(c, 276, 34, 92, 84);
    _box(c, 262, 26, 16, 144, Color.lerp(_accent, Colors.white, 0.55)!);
    _box(c, 368, 26, 16, 144, Color.lerp(_accent, Colors.white, 0.55)!);
    _box(c, 104, 40, 72, 46, _dark);
    _box(c, 108, 44, 64, 38, const Color(0xFFF0E4D3));
    c.drawCircle(
      const Offset(140, 66),
      12,
      Paint()..color = Color.lerp(_accent, Colors.white, 0.3)!,
    );
    _round(c, 52, 98, 176, 70, 10, _wood);
    _round(c, 46, 144, 188, 50, 8, Colors.white);
    _round(c, 66, 124, 62, 28, 9, const Color(0xFFF8FAFC));
    _round(c, 152, 124, 62, 28, 9, const Color(0xFFF8FAFC));
    _round(c, 44, 158, 192, 44, 8, _accent);
    _box(c, 44, 164, 192, 8, Color.lerp(_accent, Colors.white, 0.35)!);
    _round(c, 6, 142, 32, 40, 4, _wood);
    _box(c, 20, 124, 3, 18, _dark);
    c.drawPath(
      Path()
        ..moveTo(9, 126)
        ..lineTo(14, 106)
        ..lineTo(29, 106)
        ..lineTo(34, 126)
        ..close(),
      Paint()..color = const Color(0xFFFFE7B0),
    );
    _plant(c, 252);
  }

  @override
  bool shouldRepaint(RoomPainter old) => old.scene != scene || old.seed != seed;
}
