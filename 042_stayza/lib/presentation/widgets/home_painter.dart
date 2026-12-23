import 'package:stayza/core/core.dart';
import 'dart:math' as math;

class HomePainter extends CustomPainter {
  const HomePainter(this.color, this.type, this.seed);

  final Color color;
  final String type;
  final int seed;

  static const _glow = Color(0xFFFFE2A0);

  bool get _isDusk => seed.isOdd;

  Color _tone(double lightness, {double hue = 0, double saturation = 0.5}) =>
      HSLColor.fromAHSL(
        1,
        (HSLColor.fromColor(color).hue + hue) % 360,
        saturation,
        lightness,
      ).toColor();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed * 53 + 7);
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _isDusk
                ? [
                    _tone(0.30, hue: 10),
                    _tone(0.58, hue: 20),
                    _tone(0.84, hue: 40),
                  ]
                : [_tone(0.72), _tone(0.90, hue: 14), _tone(0.95, hue: 30)],
          ).createShader(rect),
      );
    canvas.drawCircle(
      Offset(w * (0.16 + random.nextDouble() * 0.12), h * 0.34),
      h * 0.07,
      Paint()..color = const Color(0xFFFFF4DA),
    );
    _hill(canvas, size, 0.58, 1.3, _tone(_isDusk ? 0.42 : 0.70));
    _hill(canvas, size, 0.68, 3.1, _tone(_isDusk ? 0.32 : 0.56));
    final ground = h * 0.84;
    canvas.drawRect(
      Rect.fromLTRB(0, ground, w, h),
      Paint()..color = _tone(_isDusk ? 0.20 : 0.36),
    );
    _trees(canvas, size, random, ground);
    canvas
      ..save()
      ..translate(w / 2, ground);
    switch (type) {
      case 'Cabin':
        _cabin(canvas, h * 0.62);
      case 'Villa':
        _villa(canvas, h * 0.5);
      case 'Loft':
        _loft(canvas, h * 0.66);
      default:
        _studio(canvas, h * 0.54);
    }
    canvas.restore();
  }

  void _hill(Canvas canvas, Size size, double base, double phase, Color tone) {
    final path = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 20; i++) {
      final x = i / 20;
      path.lineTo(
        x * size.width,
        size.height * (base - math.sin(x * 4 + phase + seed) * 0.07),
      );
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = tone);
  }

  void _trees(Canvas canvas, Size size, math.Random random, double ground) {
    for (final side in const [0.06, 0.17, 0.85, 0.95]) {
      final height = size.height * (0.22 + random.nextDouble() * 0.2);
      final x = size.width * side;
      final paint = Paint()..color = _tone(_isDusk ? 0.16 : 0.30);
      if (type == 'Cabin') {
        for (var i = 0; i < 3; i++) {
          final top = ground - height + i * height * 0.22;
          final half = height * (0.14 + i * 0.07);
          canvas.drawPath(
            Path()
              ..moveTo(x, top)
              ..lineTo(x + half, top + height * 0.44)
              ..lineTo(x - half, top + height * 0.44)
              ..close(),
            paint,
          );
        }
      } else {
        canvas
          ..drawRect(
            Rect.fromLTRB(
              x - height * 0.03,
              ground - height * 0.6,
              x + height * 0.03,
              ground,
            ),
            paint,
          )
          ..drawOval(
            Rect.fromCenter(
              center: Offset(x, ground - height * 0.7),
              width: height * 0.5,
              height: height * 0.72,
            ),
            paint,
          );
      }
    }
  }

  void _window(Canvas canvas, Rect rect, {int columns = 2}) {
    canvas.drawRect(rect, Paint()..color = _isDusk ? _glow : _tone(0.82));
    final bar = Paint()
      ..color = _tone(0.22)
      ..strokeWidth = rect.height * 0.05;
    for (var i = 1; i < columns; i++) {
      final x = rect.left + rect.width * i / columns;
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), bar);
    }
    canvas.drawLine(rect.centerLeft, rect.centerRight, bar);
  }

  void _door(Canvas canvas, double x, double unit) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(x, -unit * 0.3, x + unit * 0.15, 0),
      Radius.circular(unit * 0.03),
    ),
    Paint()..color = color,
  );

  void _cabin(Canvas canvas, double unit) {
    final half = unit * 0.56;
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, -unit)
          ..lineTo(half * 1.14, unit * 0.02)
          ..lineTo(-half * 1.14, unit * 0.02)
          ..close(),
        Paint()..color = _tone(0.18),
      )
      ..drawPath(
        Path()
          ..moveTo(0, -unit * 0.87)
          ..lineTo(half * 0.94, 0)
          ..lineTo(-half * 0.94, 0)
          ..close(),
        Paint()..color = const Color(0xFFB98154),
      )
      ..save()
      ..clipPath(
        Path()
          ..moveTo(0, -unit * 0.76)
          ..lineTo(half * 0.62, -unit * 0.3)
          ..lineTo(-half * 0.62, -unit * 0.3)
          ..close(),
      );
    _window(
      canvas,
      Rect.fromLTRB(-half * 0.62, -unit * 0.76, half * 0.62, -unit * 0.3),
      columns: 4,
    );
    canvas.restore();
    _window(
      canvas,
      Rect.fromLTWH(-unit * 0.32, -unit * 0.24, unit * 0.2, unit * 0.15),
    );
    _door(canvas, unit * 0.12, unit * 0.8);
  }

  void _villa(Canvas canvas, double unit) {
    final wall = Paint()..color = const Color(0xFFFDF8F0);
    final shade = Paint()..color = const Color(0xFFE6DCCB);
    canvas
      ..drawRect(Rect.fromLTRB(-unit * 1.0, -unit * 0.58, unit * 0.5, 0), wall)
      ..drawRect(
        Rect.fromLTRB(-unit * 0.45, -unit, unit * 0.36, -unit * 0.58),
        wall,
      )
      ..drawRect(Rect.fromLTRB(unit * 0.5, -unit * 0.46, unit * 1.05, 0), shade)
      ..drawRect(
        Rect.fromLTRB(-unit * 1.04, -unit * 0.62, unit * 0.54, -unit * 0.57),
        shade,
      );
    _window(
      canvas,
      Rect.fromLTWH(-unit * 0.32, -unit * 0.9, unit * 0.22, unit * 0.22),
    );
    _window(
      canvas,
      Rect.fromLTWH(unit * 0.03, -unit * 0.9, unit * 0.22, unit * 0.22),
    );
    for (final x in const [-0.86, -0.5]) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(unit * x, -unit * 0.42, unit * 0.24, unit * 0.42),
          topLeft: Radius.circular(unit * 0.12),
          topRight: Radius.circular(unit * 0.12),
        ),
        Paint()..color = _isDusk ? _glow : _tone(0.78),
      );
    }
    _door(canvas, unit * 0.06, unit * 1.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-unit * 0.7, unit * 0.1, unit * 1.2, unit * 0.22),
        Radius.circular(unit * 0.06),
      ),
      Paint()..color = const Color(0xFF5CC6DA),
    );
  }

  void _loft(Canvas canvas, double unit) {
    final half = unit * 0.5;
    canvas
      ..drawRect(
        Rect.fromLTRB(-half, -unit, half, 0),
        Paint()..color = _tone(0.38, saturation: 0.42),
      )
      ..drawRect(
        Rect.fromLTRB(-half * 1.06, -unit * 1.04, half * 1.06, -unit * 0.98),
        Paint()..color = _tone(0.22),
      );
    for (var row = 0; row < 3; row++) {
      for (var column = 0; column < 3; column++) {
        _window(
          canvas,
          Rect.fromLTWH(
            -half * 0.84 + column * half * 0.6,
            -unit * 0.92 + row * unit * 0.24,
            half * 0.46,
            unit * 0.17,
          ),
        );
      }
    }
    _door(canvas, half * 0.4, unit * 0.64);
  }

  void _studio(Canvas canvas, double unit) {
    for (final (x, width, height, lightness) in [
      (-0.92, 0.56, 0.86, 0.74),
      (-0.34, 0.68, 1.0, 0.90),
      (0.36, 0.56, 0.80, 0.66),
    ]) {
      final left = unit * x;
      final right = left + unit * width;
      final top = -unit * height;
      canvas
        ..drawRect(
          Rect.fromLTRB(left, top, right, 0),
          Paint()..color = _tone(lightness, saturation: 0.45),
        )
        ..drawPath(
          Path()
            ..moveTo(left - unit * 0.03, top)
            ..lineTo((left + right) / 2, top - unit * 0.26)
            ..lineTo(right + unit * 0.03, top)
            ..close(),
          Paint()..color = _tone(0.30, hue: 8),
        );
      for (final fraction in const [0.16, 0.56]) {
        _window(
          canvas,
          Rect.fromLTWH(
            left + unit * width * fraction,
            top + unit * 0.14,
            unit * width * 0.28,
            unit * 0.2,
          ),
        );
      }
      _door(canvas, left + unit * width * 0.36, unit * 0.9);
    }
  }

  @override
  bool shouldRepaint(HomePainter old) =>
      old.color != color || old.type != type || old.seed != seed;
}
