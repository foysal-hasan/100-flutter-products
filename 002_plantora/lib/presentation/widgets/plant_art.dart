import 'dart:math' as math;

import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';

part 'plant_forms.dart';

/// Potted plant illustration, 100 x 130 units, standing on its lower edge.
class PlantArt extends StatelessWidget {
  PlantArt(Plant plant, {super.key})
    : form = plant.form,
      pot = Color(plant.potColor);

  const PlantArt.raw({super.key, required this.form, required this.pot});

  final PlantForm form;
  final Color pot;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 100 / 130,
    child: CustomPaint(painter: _PlantPainter(form, pot)),
  );
}

class _PlantPainter extends CustomPainter {
  const _PlantPainter(this.form, this.pot);

  final PlantForm form;
  final Color pot;

  static const _deep = Color(0xFF24553F);
  static const _mid = Color(0xFF3A8361);
  static const _fresh = Color(0xFF62B485);
  static const _greens = [_deep, _mid, _fresh];

  static final _vein = Paint()
    ..color = const Color(0x59FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;

  static Path _leaf(double length, double width) => Path()
    ..moveTo(0, 0)
    ..cubicTo(-width, -length * 0.3, -width, -length * 0.78, 0, -length)
    ..cubicTo(width, -length * 0.78, width, -length * 0.3, 0, 0)
    ..close();

  /// Draws [paint] rotated around ([x], [y]).
  void _at(Canvas c, double x, double y, double angle, VoidCallback paint) {
    c
      ..save()
      ..translate(x, y)
      ..rotate(angle);
    paint();
    c.restore();
  }

  void _stem(Canvas c, Offset from, Offset to, {double width = 1.8}) =>
      c.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(from.dx, (from.dy + to.dy) / 2, to.dx, to.dy),
        Paint()
          ..color = _deep
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width,
      );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 130);
    canvas.drawOval(
      const Rect.fromLTWH(24, 125, 52, 7),
      Paint()..color = const Color(0x22000000),
    );
    switch (form) {
      case PlantForm.split:
        _split(canvas);
      case PlantForm.blade:
        _blades(canvas);
      case PlantForm.tree:
        _tree(canvas);
      case PlantForm.fern:
        _fronds(canvas, count: 11, spread: 1.5, length: 58, leaflet: 7);
      case PlantForm.palm:
        _fronds(canvas, count: 7, spread: 1.15, length: 78, leaflet: 15);
      case PlantForm.round:
        _round(canvas);
      case PlantForm.rosette:
        _rosette(canvas);
      case PlantForm.lily:
        _lily(canvas);
      case PlantForm.trailing:
        break;
    }
    _pot(canvas);
    if (form == PlantForm.trailing) _trailing(canvas);
  }

  void _split(Canvas c) {
    const leaves = [
      (22.0, 46.0, -0.75, 34.0, 0),
      (80.0, 42.0, 0.7, 34.0, 0),
      (34.0, 24.0, -0.3, 36.0, 1),
      (66.0, 20.0, 0.3, 38.0, 1),
      (50.0, 48.0, 0.05, 34.0, 2),
    ];
    for (final (x, y, angle, length, tone) in leaves) {
      _stem(c, const Offset(50, 92), Offset(x, y + 10));
      _at(c, x, y + 14, angle, () {
        final leaf = _leaf(length, length * 0.52);
        final cuts = Path();
        for (var i = 0; i < 3; i++) {
          final cy = -length * (0.3 + i * 0.2);
          for (final side in [-1.0, 1.0]) {
            cuts.addPath(
              Path()
                ..moveTo(side * 5, cy)
                ..lineTo(side * length * 0.6, cy - 7)
                ..lineTo(side * length * 0.6, cy - 2)
                ..close(),
              Offset.zero,
            );
          }
        }
        c
          ..drawPath(
            Path.combine(PathOperation.difference, leaf, cuts),
            Paint()..color = _greens[tone],
          )
          ..drawLine(Offset.zero, Offset(0, -length * 0.9), _vein);
      });
    }
  }

  void _blades(Canvas c) {
    for (var i = 0; i < 8; i++) {
      final t = i / 7 * 2 - 1;
      final length = 84 - 26 * t.abs() - (i.isOdd ? 12 : 0);
      _at(c, 50 + t * 13, 93, t * 0.28, () {
        final leaf = _leaf(length, 6.5);
        c
          ..drawPath(leaf, Paint()..color = const Color(0xFFD9C35B))
          ..save()
          ..scale(0.68, 0.98)
          ..drawPath(leaf, Paint()..color = i.isEven ? _deep : _mid)
          ..restore();
      });
    }
  }

  void _pot(Canvas c) {
    final body = Path()
      ..moveTo(28, 92)
      ..lineTo(72, 92)
      ..lineTo(67, 125)
      ..quadraticBezierTo(66, 129, 62, 129)
      ..lineTo(38, 129)
      ..quadraticBezierTo(34, 129, 33, 125)
      ..close();
    c
      ..drawPath(body, Paint()..color = pot)
      ..save()
      ..clipPath(body)
      ..drawRect(
        const Rect.fromLTWH(56, 90, 20, 42),
        Paint()..color = const Color(0x1A000000),
      )
      ..restore()
      ..drawRRect(
        RRect.fromLTRBR(25, 88, 75, 97, const Radius.circular(3)),
        Paint()..color = Color.lerp(pot, Colors.white, 0.16)!,
      );
  }

  @override
  bool shouldRepaint(_PlantPainter old) => old.form != form || old.pot != pot;
}
