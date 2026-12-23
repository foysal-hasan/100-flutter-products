import 'dart:math' as math;

import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';

class FacadePainter extends CustomPainter {
  const FacadePainter(this.type, this.seed, {this.large = false});

  final PropertyType type;
  final int seed;
  final bool large;

  static const _skies = [
    [Color(0xFF9CC9F0), Color(0xFFE8F3FB)],
    [Color(0xFFF7B787), Color(0xFFFDE9D0)],
    [Color(0xFF6C86C9), Color(0xFFF3C6B4)],
    [Color(0xFFA9D6E5), Color(0xFFF2F7EE)],
  ];
  static const _walls = [
    Color(0xFFF4EDE2),
    Color(0xFFE3E8EC),
    Color(0xFFEBD9C6),
    Color(0xFFD9E3DA),
  ];
  static const _roofs = [
    Color(0xFF475569),
    Color(0xFF7C3F2C),
    Color(0xFF334155),
    Color(0xFF5B4636),
  ];
  static const _bricks = [
    Color(0xFFA6543C),
    Color(0xFFB8735A),
    Color(0xFF8E4A3A),
  ];
  static const _glass = Color(0xFFBFDDEE);
  static const _lit = Color(0xFFFFE3A3);

  @override
  void paint(Canvas canvas, Size size) {
    final sky = _skies[seed % _skies.length];
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: sky,
          ).createShader(rect),
      )
      ..drawCircle(
        Offset(size.width * (seed.isEven ? 0.84 : 0.14), size.height * 0.22),
        size.height * 0.08,
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
    // Everything below is drawn on a 400 by 225 stage standing on the ground.
    final scale = math.max(size.width / 400, size.height / 225);
    canvas
      ..translate(size.width / 2, size.height)
      ..scale(scale)
      ..translate(-200, -225);
    _hills(canvas);
    switch (type) {
      case PropertyType.house:
        _house(canvas);
      case PropertyType.apartment:
        _tower(canvas);
      case PropertyType.townhouse:
        _row(canvas);
      case PropertyType.loft:
        _loft(canvas);
    }
  }

  void _box(Canvas c, double x, double y, double w, double h, Color color) =>
      c.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);

  void _hills(Canvas c) {
    c
      ..drawOval(
        const Rect.fromLTWH(-80, 142, 320, 130),
        Paint()..color = const Color(0xFFB9D3B0),
      )
      ..drawOval(
        const Rect.fromLTWH(190, 150, 330, 120),
        Paint()..color = const Color(0xFFA6C79C),
      );
    _box(c, -200, 192, 800, 60, const Color(0xFF8DB580));
    _box(c, -200, 211, 800, 40, const Color(0xFFCBD0D6));
  }

  void _tree(Canvas c, double x, double height) {
    _box(
      c,
      x - 2.5,
      196 - height * 0.4,
      5,
      height * 0.4,
      const Color(0xFF7A5C45),
    );
    final leaves = Paint()..color = const Color(0xFF5E9A5B);
    c
      ..drawCircle(Offset(x, 196 - height * 0.7), height * 0.32, leaves)
      ..drawCircle(
        Offset(x - height * 0.18, 196 - height * 0.5),
        height * 0.24,
        leaves,
      )
      ..drawCircle(
        Offset(x + height * 0.2, 196 - height * 0.52),
        height * 0.25,
        leaves,
      );
  }

  void _window(Canvas c, double x, double y, double w, double h, int n) {
    _box(c, x - 2, y - 2, w + 4, h + 4, Colors.white);
    _box(c, x, y, w, h, (seed + n) % 3 == 0 ? _lit : _glass);
    _box(c, x + w / 2 - 0.8, y, 1.6, h, Colors.white);
    _box(c, x, y + h * 0.45, w, 1.6, Colors.white);
  }

  void _roof(Canvas c, double x, double y, double w, double h, Color color) =>
      c.drawPath(
        Path()
          ..moveTo(x - 10, y)
          ..lineTo(x + w / 2, y - h)
          ..lineTo(x + w + 10, y)
          ..close(),
        Paint()..color = color,
      );

  void _house(Canvas c) {
    final wall = _walls[seed % _walls.length];
    final roof = _roofs[seed ~/ 3 % _roofs.length];
    _tree(c, 62, 74);
    if (large) {
      _box(c, 252, 138, 88, 62, Color.lerp(wall, Colors.black, 0.05)!);
      _roof(c, 252, 138, 88, 30, Color.lerp(roof, Colors.white, 0.08)!);
      _box(c, 266, 156, 60, 44, const Color(0xFFF8FAFC));
      for (var i = 1; i < 4; i++) {
        _box(c, 266, 156 + i * 11, 60, 1.4, const Color(0xFFCBD5E1));
      }
    }
    _box(c, 206, 60, 16, 40, const Color(0xFF9A5B45));
    _box(c, 110, 108, 142, 92, wall);
    _roof(c, 110, 108, 142, 58, roof);
    _window(c, 126, 120, 28, 26, 1);
    _window(c, 208, 120, 28, 26, 2);
    _window(c, 126, 160, 34, 26, 3);
    _window(c, 208, 160, 28, 26, 4);
    c.drawCircle(const Offset(181, 84), 8, Paint()..color = _glass);
    _box(c, 172, 156, 22, 44, _roofs[(seed + 1) % 4]);
    c.drawCircle(const Offset(189, 179), 1.8, Paint()..color = _lit);
    _box(c, 164, 152, 38, 4, roof);
    _box(c, 174, 200, 18, 12, const Color(0xFFE2E8F0));
    _tree(c, 366, 58);
    for (final x in const <double>[98, 116, 226, 244]) {
      c.drawCircle(Offset(x, 199), 9, Paint()..color = const Color(0xFF6FA66A));
    }
  }

  void _tower(Canvas c) {
    _box(c, 42, 96, 66, 104, const Color(0xFFB9C6D3));
    _box(c, 300, 74, 60, 126, const Color(0xFFC6CFD8));
    for (var i = 0; i < 8; i++) {
      _box(c, 50, 106.0 + i * 12, 50, 4, const Color(0xFFD9E3EC));
      _box(c, 308, 86.0 + i * 14, 44, 4, const Color(0xFFDDE5EC));
    }
    final wall = _walls[seed % _walls.length];
    _box(c, 134, 22, 132, 178, wall);
    _box(c, 134, 22, 10, 178, Color.lerp(wall, Colors.black, 0.12)!);
    _box(c, 150, 14, 44, 8, const Color(0xFF64748B));
    for (var row = 0; row < 7; row++) {
      final y = 34.0 + row * 22;
      for (var col = 0; col < 3; col++) {
        final x = 152.0 + col * 37;
        _box(
          c,
          x,
          y,
          28,
          13,
          (seed + row * 3 + col) % 4 == 0 ? _lit : const Color(0xFF9CC3D9),
        );
        if ((col + seed) % 3 != 1) {
          _box(c, x - 3, y + 13, 34, 3, const Color(0xFF64748B));
          _box(c, x - 3, y + 8, 34, 1, const Color(0x9964748B));
        }
      }
    }
    _box(c, 184, 184, 32, 16, const Color(0xFF334155));
    _tree(c, 118, 40);
    _tree(c, 284, 46);
  }

  void _row(Canvas c) {
    for (var i = -1; i < 4; i++) {
      final x = 28.0 + i * 92;
      final wall = i.isEven
          ? _bricks[(seed + i + 1) % _bricks.length]
          : _walls[(seed + i + 1) % _walls.length];
      _box(c, x, 88, 92, 112, wall);
      _box(c, x + 70, 48, 10, 30, const Color(0xFF7C4A3A));
      _roof(c, x + 8, 88, 76, 38, _roofs[(seed + i + 1) % 4]);
      _window(c, x + 14, 100, 24, 26, i + 1);
      _window(c, x + 54, 100, 24, 26, i + 2);
      _window(c, x + 14, 146, 28, 30, i + 3);
      _box(c, x + 56, 150, 22, 50, _roofs[(seed + i + 2) % 4]);
      _box(c, x + 60, 154, 14, 12, _glass);
      _box(c, x + 53, 200, 28, 5, const Color(0xFFE2E8F0));
    }
    _tree(c, 32, 60);
    _tree(c, 330, 54);
  }

  void _loft(Canvas c) {
    final brick = _bricks[seed % _bricks.length];
    for (var i = 0; i < 4; i++) {
      final x = 58.0 + i * 71;
      c.drawPath(
        Path()
          ..moveTo(x, 82)
          ..lineTo(x, 50)
          ..lineTo(x + 71, 82)
          ..close(),
        Paint()..color = Color.lerp(brick, Colors.black, 0.25)!,
      );
      _box(c, x, 52, 4, 30, _glass);
    }
    _box(c, 58, 80, 284, 120, brick);
    final seam = Paint()
      ..color = Colors.black.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var y = 86.0; y < 200; y += 6) {
      c.drawLine(Offset(58, y), Offset(342, y), seam);
    }
    _box(c, 58, 80, 284, 6, Color.lerp(brick, Colors.white, 0.35)!);
    for (var i = 0; i < 4; i++) {
      final x = 74.0 + i * 68;
      final arch = Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x, 100, 46, i == 2 ? 100 : 78),
            topLeft: const Radius.circular(23),
            topRight: const Radius.circular(23),
          ),
        );
      c
        ..drawPath(arch, Paint()..color = (seed + i) % 3 == 0 ? _lit : _glass)
        ..drawPath(
          arch,
          Paint()
            ..color = const Color(0xFF1F2937)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      for (var k = 1; k < 3; k++) {
        _box(
          c,
          x + k * 15.3,
          104,
          1.8,
          i == 2 ? 96 : 74,
          const Color(0xFF1F2937),
        );
      }
      _box(c, x, 138, 46, 1.8, const Color(0xFF1F2937));
    }
    _tree(c, 34, 62);
    _tree(c, 372, 70);
  }

  @override
  bool shouldRepaint(FacadePainter old) =>
      old.type != type || old.seed != seed || old.large != large;
}
