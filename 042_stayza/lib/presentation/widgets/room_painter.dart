import 'package:stayza/core/core.dart';

import 'room_art.dart';

class RoomPainter extends CustomPainter {
  const RoomPainter(this.room, this.color);

  final Room room;
  final Color color;

  static const _wood = Color(0xFFB98154);
  static const _cream = Color(0xFFFBF4E9);

  Paint _tone(double lightness, [double saturation = 0.32]) => Paint()
    ..color = HSLColor.fromAHSL(
      1,
      HSLColor.fromColor(color).hue,
      saturation,
      lightness,
    ).toColor();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, _tone(0.88))
      ..drawRect(
        Rect.fromLTRB(0, size.height * 0.76, size.width, size.height),
        Paint()..color = const Color(0xFFD9B48C),
      )
      ..save()
      ..translate(size.width / 2, size.height * 0.8);
    final u = size.height * 0.8;
    switch (room) {
      case Room.living:
        _living(canvas, u);
      case Room.bedroom:
        _bedroom(canvas, u);
      case Room.kitchen:
        _kitchen(canvas, u);
      case Room.bath:
        _bath(canvas, u);
    }
    canvas.restore();
  }

  void _box(
    Canvas c,
    double l,
    double t,
    double r,
    double b,
    Paint p, [
    double radius = 0.02,
  ]) {
    c.drawRRect(
      RRect.fromLTRBR(l, t, r, b, Radius.circular(radius * (b - t).abs() * 5)),
      p,
    );
  }

  void _view(Canvas canvas, double l, double t, double r, double b) {
    _box(canvas, l, t, r, b, Paint()..color = Colors.white, 0.01);
    final inset = (r - l) * 0.05;
    final glass = Rect.fromLTRB(l + inset, t + inset, r - inset, b - inset);
    canvas
      ..drawRect(glass, Paint()..color = const Color(0xFFBFE3F0))
      ..save()
      ..clipRect(glass)
      ..drawOval(
        Rect.fromCenter(
          center: Offset(glass.left + glass.width * 0.35, glass.bottom),
          width: glass.width * 1.3,
          height: glass.height * 0.7,
        ),
        _tone(0.52),
      )
      ..restore()
      ..drawRect(
        Rect.fromLTRB((l + r) / 2 - inset / 2, t, (l + r) / 2 + inset / 2, b),
        Paint()..color = Colors.white,
      );
  }

  void _plant(Canvas canvas, double x, double u) {
    _box(canvas, x - u * 0.05, -u * 0.14, x + u * 0.05, 0, _tone(0.45), 0.03);
    for (final dx in const [-0.07, 0.0, 0.07]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + dx * u, -u * (0.26 - dx.abs())),
          width: u * 0.08,
          height: u * 0.26,
        ),
        Paint()..color = const Color(0xFF3F7D58),
      );
    }
  }

  void _living(Canvas canvas, double u) {
    _view(canvas, -u * 0.62, -u * 0.86, u * 0.12, -u * 0.4);
    canvas.drawOval(
      Rect.fromLTRB(-u * 0.66, u * 0.02, u * 0.66, u * 0.14),
      _tone(0.72),
    );
    _box(canvas, -u * 0.5, -u * 0.36, u * 0.42, -u * 0.08, _tone(0.42), 0.05);
    _box(canvas, -u * 0.58, -u * 0.2, u * 0.5, u * 0.02, _tone(0.36), 0.05);
    _box(
      canvas,
      -u * 0.4,
      -u * 0.32,
      -u * 0.2,
      -u * 0.14,
      Paint()..color = _cream,
      0.04,
    );
    canvas.drawLine(
      Offset(u * 0.68, 0),
      Offset(u * 0.68, -u * 0.6),
      Paint()
        ..color = _wood
        ..strokeWidth = u * 0.02,
    );
    canvas.drawPath(
      Path()
        ..moveTo(u * 0.6, -u * 0.74)
        ..lineTo(u * 0.76, -u * 0.74)
        ..lineTo(u * 0.82, -u * 0.56)
        ..lineTo(u * 0.54, -u * 0.56)
        ..close(),
      Paint()..color = const Color(0xFFFFE2A0),
    );
    _plant(canvas, -u * 0.78, u);
  }

  void _bedroom(Canvas canvas, double u) {
    _box(canvas, -u * 0.5, -u * 0.5, u * 0.5, 0, Paint()..color = _wood, 0.02);
    _box(
      canvas,
      -u * 0.46,
      -u * 0.22,
      u * 0.46,
      u * 0.04,
      Paint()..color = _cream,
      0.03,
    );
    for (final x in const [-0.4, 0.06]) {
      _box(
        canvas,
        u * x,
        -u * 0.36,
        u * (x + 0.34),
        -u * 0.18,
        Paint()..color = Colors.white,
        0.06,
      );
    }
    _box(canvas, -u * 0.48, -u * 0.12, u * 0.48, u * 0.06, _tone(0.44), 0.03);
    _view(canvas, -u * 0.2, -u * 0.92, u * 0.2, -u * 0.58);
    for (final side in const [-1.0, 1.0]) {
      final x = side * u * 0.66;
      _box(
        canvas,
        x - u * 0.1,
        -u * 0.2,
        x + u * 0.1,
        0,
        Paint()..color = _wood,
        0.02,
      );
      canvas.drawCircle(
        Offset(x, -u * 0.29),
        u * 0.08,
        Paint()..color = const Color(0xFFFFE2A0),
      );
    }
  }

  void _kitchen(Canvas canvas, double u) {
    _box(canvas, -u * 0.8, -u * 0.86, -u * 0.2, -u * 0.6, _tone(0.55), 0.01);
    _view(canvas, -u * 0.1, -u * 0.86, u * 0.34, -u * 0.5);
    _box(
      canvas,
      u * 0.46,
      -u * 0.9,
      u * 0.8,
      0,
      Paint()..color = Colors.white,
      0.01,
    );
    canvas.drawLine(
      Offset(u * 0.46, -u * 0.52),
      Offset(u * 0.8, -u * 0.52),
      _tone(0.75)..strokeWidth = u * 0.012,
    );
    _box(canvas, -u * 0.8, -u * 0.34, u * 0.46, 0, _tone(0.46), 0.01);
    _box(
      canvas,
      -u * 0.83,
      -u * 0.38,
      u * 0.46,
      -u * 0.32,
      Paint()..color = _wood,
      0.01,
    );
    _box(canvas, -u * 0.56, -u * 0.46, -u * 0.34, -u * 0.38, _tone(0.28), 0.03);
    for (final x in const [-0.6, -0.36, -0.12, 0.12]) {
      canvas.drawCircle(
        Offset(u * x, -u * 0.18),
        u * 0.015,
        Paint()..color = Colors.white,
      );
    }
    _plant(canvas, u * 0.1, u * 0.5);
  }

  void _bath(Canvas canvas, double u) {
    final grout = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = u * 0.008;
    for (var i = -8; i <= 8; i++) {
      canvas.drawLine(Offset(i * u * 0.14, -u), Offset(i * u * 0.14, 0), grout);
    }
    for (var i = 1; i <= 6; i++) {
      canvas.drawLine(
        Offset(-u * 2, -i * u * 0.16),
        Offset(u * 2, -i * u * 0.16),
        grout,
      );
    }
    canvas.drawCircle(
      Offset(u * 0.45, -u * 0.62),
      u * 0.17,
      Paint()..color = _wood,
    );
    canvas.drawCircle(
      Offset(u * 0.45, -u * 0.62),
      u * 0.15,
      Paint()..color = const Color(0xFFD7EEF4),
    );
    _box(
      canvas,
      u * 0.24,
      -u * 0.32,
      u * 0.68,
      0,
      Paint()..color = _wood,
      0.01,
    );
    _box(
      canvas,
      u * 0.3,
      -u * 0.38,
      u * 0.62,
      -u * 0.3,
      Paint()..color = Colors.white,
      0.04,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-u * 0.72, -u * 0.32)
        ..lineTo(u * 0.08, -u * 0.32)
        ..quadraticBezierTo(u * 0.06, 0, -u * 0.12, 0)
        ..lineTo(-u * 0.52, 0)
        ..quadraticBezierTo(-u * 0.7, 0, -u * 0.72, -u * 0.32)
        ..close(),
      Paint()..color = Colors.white,
    );
    _box(canvas, -u * 0.76, -u * 0.36, u * 0.12, -u * 0.31, _tone(0.5), 0.03);
    _plant(canvas, -u * 0.86, u * 0.8);
  }

  @override
  bool shouldRepaint(RoomPainter old) => old.room != room || old.color != color;
}
