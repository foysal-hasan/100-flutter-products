import 'dart:math' as math;

import 'package:simmer/core/core.dart';

part 'food_shapes_small.dart';
part 'food_shapes_home.dart';
part 'food_shapes_oven.dart';

/// Draws dishes inside a 100 by 100 box.
class FoodShapes {
  const FoodShapes(this.canvas);

  final Canvas canvas;

  void draw(String kind) => switch (kind) {
    'burger' => _burger(),
    'pizza' => _pizza(),
    'ramen' => _ramen(),
    'curry' => _curry(),
    'bowl' => _bowl(),
    'taco' => _tacos(),
    'bao' => _bao(),
    'fries' => _fries(),
    'cake' => _cake(),
    'drink' => _drink(),
    'salad' => _salad(),
    'pasta' => _pasta(),
    'soup' => _soup(),
    'pan' => _pan(),
    'oats' => _oats(),
    'fish' => _fish(),
    'loaf' => _loaf(),
    'gnocchi' => _gnocchi(),
    'pie' => _pie(),
    'toast' => _toast(),
    'plums' => _plums(),
    'pot' => _pot(),
    _ => _plate(),
  };

  void _circle(double x, double y, double r, int color) =>
      canvas.drawCircle(Offset(x, y), r, _fill(color));

  void _round(
    double left,
    double top,
    double width,
    double height,
    double radius,
    int color,
  ) => canvas.drawRRect(
    RRect.fromLTRBR(
      left,
      top,
      left + width,
      top + height,
      Radius.circular(radius),
    ),
    _fill(color),
  );

  void _leaf(double x, double y, double angle, double size, int color) {
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(angle)
      ..drawPath(
        Path()
          ..moveTo(-size, 0)
          ..quadraticBezierTo(0, -size * 0.75, size, 0)
          ..quadraticBezierTo(0, size * 0.75, -size, 0),
        _fill(color),
      )
      ..drawLine(
        Offset(-size * 0.7, 0),
        Offset(size * 0.6, 0),
        _stroke(0x33FFFFFF, 1),
      )
      ..restore();
  }

  /// Dish rim with a soft shadow. Returns nothing; contents go on top.
  void _dish(int rim, int inner, {double radius = 46}) {
    _circle(50, 54, radius, 0x24000000);
    _circle(50, 50, radius, rim);
    _circle(50, 50, radius - 5, inner);
  }

  void _burger() {
    canvas.drawOval(const Rect.fromLTWH(12, 80, 76, 10), _fill(0x24000000));
    _round(15, 68, 70, 17, 9, 0xFFD98E3F);
    _round(12, 57, 76, 12, 6, 0xFF6B3A24);
    canvas.drawPath(
      Path()
        ..moveTo(14, 53)
        ..lineTo(86, 53)
        ..lineTo(74, 60)
        ..lineTo(64, 68)
        ..lineTo(54, 60)
        ..close(),
      _fill(0xFFFFC23D),
    );
    _round(16, 47, 68, 6, 3, 0xFFD8412F);
    final lettuce = Path()..moveTo(10, 44);
    for (var x = 10.0; x < 90; x += 16) {
      lettuce.quadraticBezierTo(x + 4, 53, x + 8, 46);
      lettuce.quadraticBezierTo(x + 12, 40, x + 16, 46);
    }
    canvas
      ..drawPath(lettuce, _stroke(0xFF6CB33F, 6))
      ..drawPath(
        Path()
          ..moveTo(13, 42)
          ..cubicTo(13, 8, 87, 8, 87, 42)
          ..close(),
        _fill(0xFFE9A24B),
      )
      ..drawPath(
        Path()
          ..moveTo(24, 29)
          ..quadraticBezierTo(32, 18, 46, 17),
        _stroke(0x55FFFFFF, 4),
      );
    for (final (x, y) in const [
      (42.0, 27.0),
      (55.0, 22.0),
      (66.0, 30.0),
      (52.0, 34.0),
      (32.0, 35.0),
      (76.0, 37.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 5, height: 3),
        _fill(0xFFFFF1D6),
      );
    }
  }

  void _pizza() {
    _circle(50, 54, 46, 0x24000000);
    _circle(50, 50, 46, 0xFFD99A4E);
    _circle(50, 50, 40, 0xFFD6452F);
    _circle(50, 50, 38, 0xFFFFD267);
    for (final (x, y) in const [
      (36.0, 32.0),
      (63.0, 28.0),
      (72.0, 52.0),
      (54.0, 50.0),
      (30.0, 58.0),
      (52.0, 75.0),
      (69.0, 72.0),
    ]) {
      _circle(x, y, 6.6, 0xFFB92E22);
      _circle(x - 1.5, y - 1.5, 3.4, 0x33FFFFFF);
    }
    _leaf(46, 38, 0.6, 6, 0xFF3F8F46);
    _leaf(40, 72, -0.5, 6, 0xFF3F8F46);
    _leaf(65, 61, 2.2, 6, 0xFF3F8F46);
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4 + 0.2;
      final d = Offset(math.cos(a), math.sin(a)) * 45;
      canvas.drawLine(
        const Offset(50, 50) - d,
        const Offset(50, 50) + d,
        _stroke(0x40A85B1C, 1.2),
      );
    }
  }

  void _ramen() {
    _dish(0xFF2E3A55, 0xFFE9A13B);
    final noodle = _stroke(0xFFFFE6A6, 3);
    for (var i = 0; i < 5; i++) {
      canvas.drawArc(
        Rect.fromCenter(
          center: const Offset(44, 60),
          width: 62 - i * 11,
          height: 44 - i * 8,
        ),
        0.1,
        math.pi * 0.95,
        false,
        noodle,
      );
    }
    _round(58, 14, 20, 26, 3, 0xFF22402F);
    _circle(36, 36, 13, 0xFFFFFFFF);
    _circle(36, 36, 7, 0xFFFF9F2E);
    _round(56, 44, 26, 15, 8, 0xFFC77B58);
    _round(60, 48, 18, 4, 2, 0xFFF0C2A2);
    for (final (x, y) in const [
      (50.0, 28.0),
      (54.0, 34.0),
      (47.0, 47.0),
      (70.0, 68.0),
      (62.0, 74.0),
      (27.0, 54.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 2.4, _stroke(0xFF5FA845, 1.6));
    }
  }

  void _curry() {
    _dish(0xFFFFFFFF, 0xFFE07A24);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 41)),
      )
      ..drawOval(const Rect.fromLTWH(-6, 8, 54, 90), _fill(0xFFFFF8EA));
    final random = math.Random(4);
    for (var i = 0; i < 26; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            11 + random.nextDouble() * 30,
            22 + random.nextDouble() * 56,
          ),
          width: 5,
          height: 2.2,
        ),
        _fill(0xFFE8DCC4),
      );
    }
    canvas.restore();
    for (final (x, y) in const [
      (60.0, 34.0),
      (74.0, 48.0),
      (58.0, 56.0),
      (68.0, 68.0),
    ]) {
      _round(x - 7, y - 6, 15, 12, 5, 0xFFB5521A);
      _round(x - 5, y - 4.5, 8, 3, 1.5, 0x55FFFFFF);
    }
    canvas.drawPath(
      Path()
        ..moveTo(54, 24)
        ..cubicTo(72, 26, 84, 40, 80, 60),
      _stroke(0xCCFFF3DC, 2.5),
    );
    _leaf(62, 45, 0.4, 5, 0xFF4E9B47);
    _leaf(68, 57, -0.8, 5, 0xFF4E9B47);
  }

  void _bowl() {
    _dish(0xFFF6EFE2, 0xFFF3E4C4);
    const colors = [
      0xFFFF8A5B,
      0xFF7DB647,
      0xFFFFC94A,
      0xFFA6426B,
      0xFFF6F1E4,
      0xFF4F9A54,
    ];
    final rect = Rect.fromCircle(center: const Offset(50, 50), radius: 38);
    for (final (i, c) in colors.indexed) {
      canvas.drawArc(rect, i * math.pi / 3, math.pi / 3 - 0.05, true, _fill(c));
    }
    final random = math.Random(9);
    for (var i = 0; i < 42; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final r = 14 + random.nextDouble() * 21;
      _circle(
        50 + math.cos(a) * r,
        50 + math.sin(a) * r,
        1.5,
        i.isEven ? 0x40FFFFFF : 0x26000000,
      );
    }
    _circle(50, 50, 12, 0xFFFFFFFF);
    _circle(50, 50, 6.5, 0xFFFFAE34);
  }
}

Paint _fill(int color) => Paint()..color = Color(color);

Paint _stroke(int color, double width) => Paint()
  ..color = Color(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;
