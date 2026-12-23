import 'package:velour/core/core.dart';

import '../../domain/garment.dart';

part 'garment_separates.dart';

/// Backdrop of every garment picture, in both themes.
const paper = Color(0xFFE9E0D2);

/// Flat illustration of a garment drawn in [colour], 100 x 150 units.
class GarmentArt extends StatelessWidget {
  const GarmentArt({super.key, required this.cut, required this.colour});

  final GarmentCut cut;
  final Color colour;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 100 / 150,
    child: CustomPaint(painter: _GarmentPainter(cut, colour)),
  );
}

class _GarmentPainter extends CustomPainter {
  _GarmentPainter(this.cut, this.colour);

  final GarmentCut cut;
  final Color colour;

  static const _brass = Color(0xFFB08D57);

  late final _fill = Paint()..color = colour;
  late final _shade = Paint()..color = Color.lerp(colour, Colors.black, 0.22)!;
  late final _deep = Paint()..color = Color.lerp(colour, Colors.black, 0.42)!;
  late final _seam = Paint()
    ..color = Color.lerp(
      colour,
      colour.computeLuminance() > 0.4 ? Colors.black : Colors.white,
      0.24,
    )!
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 0.9;
  late final _button = Paint()..color = _brass;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 150);
    switch (cut) {
      case GarmentCut.coat:
        _jacket(canvas, hem: 140, flare: 9, sleeve: 92, isLong: true);
      case GarmentCut.jacket:
        _jacket(canvas, hem: 98, flare: 3, sleeve: 90, isLong: false);
      case GarmentCut.dress:
        _dress(canvas);
      case GarmentCut.shirt:
        _shirt(canvas);
      case GarmentCut.knit:
        _knit(canvas);
      case GarmentCut.trousers:
        _trousers(canvas);
      case GarmentCut.skirt:
        _skirt(canvas);
      case GarmentCut.boots:
        _boots(canvas);
      case GarmentCut.bag:
        _bag(canvas);
    }
  }

  void _sleeves(
    Canvas c,
    double length, {
    double spread = 20,
    double cuff = 11,
  }) {
    for (final side in [-1.0, 1.0]) {
      double x(double v) => 50 + side * v;
      final sleeve = Path()
        ..moveTo(x(22), 21)
        ..cubicTo(x(30), 24, x(31), 38, x(30 + spread * 0.5), length)
        ..lineTo(x(30 + spread * 0.5 - cuff), length + 2)
        ..cubicTo(x(23), 72, x(21), 54, x(19), 44)
        ..close();
      c
        ..drawPath(sleeve, _shade)
        ..drawLine(
          Offset(x(30 + spread * 0.5 - 0.6), length - 6),
          Offset(x(30 + spread * 0.5 - cuff + 0.4), length - 4),
          _seam,
        );
    }
  }

  void _jacket(
    Canvas c, {
    required double hem,
    required double flare,
    required double sleeve,
    required bool isLong,
  }) {
    _sleeves(c, sleeve);
    final body = Path()
      ..moveTo(41, 15)
      ..cubicTo(34, 18, 28, 19, 26, 23)
      ..cubicTo(29, 44, 31, 54, 30, 68)
      ..lineTo(27 - flare, hem)
      ..quadraticBezierTo(50, hem + 4, 73 + flare, hem)
      ..lineTo(70, 68)
      ..cubicTo(69, 54, 71, 44, 74, 23)
      ..cubicTo(72, 19, 66, 18, 59, 15)
      ..close();
    c
      ..drawPath(body, _fill)
      ..drawPath(
        Path()
          ..moveTo(42, 14)
          ..lineTo(50, 52)
          ..lineTo(58, 14)
          ..close(),
        _deep,
      );
    for (final side in [-1.0, 1.0]) {
      double x(double v) => 50 + side * v;
      c
        ..drawPath(
          Path()
            ..moveTo(x(8), 13)
            ..lineTo(x(16), 21)
            ..lineTo(x(13), 30)
            ..lineTo(x(17), 32)
            ..lineTo(x(0), 54)
            ..lineTo(x(8), 20)
            ..close(),
          _shade,
        )
        ..drawLine(
          Offset(x(isLong ? 15 : 13), isLong ? 88 : 78),
          Offset(x(isLong ? 24 : 21), isLong ? 86 : 77),
          _seam,
        );
    }
    c.drawLine(const Offset(51, 54), Offset(52, hem + 1), _seam);
    if (isLong) {
      c
        ..drawPath(
          Path()
            ..moveTo(29.5, 65)
            ..quadraticBezierTo(50, 69, 70.5, 65)
            ..lineTo(70.5, 71)
            ..quadraticBezierTo(50, 75, 29.5, 71)
            ..close(),
          _shade,
        )
        ..drawRect(const Rect.fromLTWH(46, 66, 8, 8), _deep);
    }
    for (final y in isLong ? [60.0, 82.0, 98.0] : [60.0, 72.0]) {
      c
        ..drawCircle(Offset(46, y), 1.4, _button)
        ..drawCircle(Offset(56, y), 1.4, _button);
    }
  }

  void _dress(Canvas c) {
    final body = Path()
      ..moveTo(37, 12)
      ..cubicTo(36, 28, 32, 36, 34, 46)
      ..cubicTo(36, 56, 36, 62, 34, 70)
      ..cubicTo(30, 96, 20, 120, 16, 143)
      ..quadraticBezierTo(50, 150, 84, 143)
      ..cubicTo(80, 120, 70, 96, 66, 70)
      ..cubicTo(64, 62, 64, 56, 66, 46)
      ..cubicTo(68, 36, 64, 28, 63, 12)
      ..lineTo(59, 12)
      ..quadraticBezierTo(56, 30, 50, 34)
      ..quadraticBezierTo(44, 30, 41, 12)
      ..close();
    c
      ..drawPath(body, _fill)
      ..save()
      ..clipPath(body)
      ..drawPath(
        Path()
          ..moveTo(52, 66)
          ..cubicTo(60, 96, 66, 120, 70, 150)
          ..lineTo(90, 150)
          ..lineTo(68, 60)
          ..close(),
        _shade,
      )
      ..restore();
    for (final (from, to) in [(44.0, 36.0), (49.0, 50.0), (40.0, 26.0)]) {
      c.drawPath(
        Path()
          ..moveTo(from, 70)
          ..quadraticBezierTo(from - 1, 105, to, 143),
        _seam,
      );
    }
    c.drawPath(
      Path()
        ..moveTo(34, 62)
        ..quadraticBezierTo(50, 67, 66, 62)
        ..lineTo(66, 67)
        ..quadraticBezierTo(50, 72, 34, 67)
        ..close(),
      _deep,
    );
  }

  @override
  bool shouldRepaint(_GarmentPainter old) =>
      old.cut != cut || old.colour != colour;
}
