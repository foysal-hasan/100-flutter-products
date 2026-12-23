import 'package:solemate/core/core.dart';

import '../../domain/sneaker.dart';

enum _Cut { runner, court, hoops, trail }

/// Side view of a sneaker. The silhouette follows the category.
class ShoeArt extends StatelessWidget {
  ShoeArt(Sneaker shoe, {super.key, this.tilt = 0})
    : color = Color(shoe.colorValue),
      accent = Color(shoe.accentValue),
      category = shoe.category;

  const ShoeArt.raw({
    super.key,
    required this.color,
    required this.accent,
    this.category = 'Running',
    this.tilt = 0,
  });

  final Color color;
  final Color accent;
  final String category;

  /// Rotation in radians.
  final double tilt;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: tilt,
    child: AspectRatio(
      aspectRatio: 1.7,
      child: CustomPaint(
        painter: _ShoePainter(color, accent, switch (category) {
          'Running' => _Cut.runner,
          'Basketball' => _Cut.hoops,
          'Trail' => _Cut.trail,
          _ => _Cut.court,
        }),
      ),
    ),
  );
}

class _ShoePainter extends CustomPainter {
  const _ShoePainter(this.color, this.accent, this.cut);

  final Color color;
  final Color accent;
  final _Cut cut;

  static const _foam = Color(0xFFF7F5F2);

  Path get _upper => switch (cut) {
    _Cut.runner =>
      Path()
        ..moveTo(16, 74)
        ..cubicTo(14, 56, 20, 44, 12, 22)
        ..cubicTo(20, 16, 28, 26, 44, 28)
        ..cubicTo(58, 28, 60, 22, 68, 18)
        ..cubicTo(82, 34, 98, 46, 124, 51)
        ..cubicTo(146, 55, 160, 62, 160, 76)
        ..close(),
    _Cut.court =>
      Path()
        ..moveTo(14, 78)
        ..cubicTo(12, 58, 16, 42, 15, 26)
        ..cubicTo(26, 20, 36, 30, 50, 29)
        ..cubicTo(60, 28, 62, 21, 71, 19)
        ..cubicTo(84, 36, 100, 46, 122, 49)
        ..cubicTo(148, 52, 158, 60, 157, 80)
        ..close(),
    _Cut.hoops =>
      Path()
        ..moveTo(14, 76)
        ..cubicTo(12, 56, 20, 34, 16, 6)
        ..cubicTo(26, 1, 36, 12, 48, 10)
        ..cubicTo(56, 8, 60, 1, 70, 2)
        ..cubicTo(74, 28, 96, 42, 122, 48)
        ..cubicTo(148, 52, 160, 60, 159, 78)
        ..close(),
    _Cut.trail =>
      Path()
        ..moveTo(15, 74)
        ..cubicTo(13, 54, 18, 38, 13, 16)
        ..cubicTo(24, 10, 32, 22, 48, 21)
        ..cubicTo(58, 20, 60, 14, 69, 12)
        ..cubicTo(82, 32, 98, 44, 124, 48)
        ..cubicTo(148, 51, 160, 60, 159, 76)
        ..close(),
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 170, size.height / 100);
    final dark = Color.lerp(color, Colors.black, 0.32)!;
    final light = Color.lerp(color, Colors.white, 0.28)!;
    canvas.drawOval(
      const Rect.fromLTWH(14, 91, 146, 8),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    final upper = _upper;
    canvas
      ..drawPath(
        upper,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light, color],
          ).createShader(const Rect.fromLTWH(10, 0, 150, 80)),
      )
      ..save()
      ..clipPath(upper);
    _details(canvas, dark);
    canvas.restore();
    _laces(canvas);
    _sole(canvas, dark);
  }

  void _details(Canvas canvas, Color dark) {
    final toe = Path()
      ..moveTo(122, 82)
      ..cubicTo(122, 62, 134, 54, 152, 50)
      ..lineTo(172, 82)
      ..close();
    final heel = Path()
      ..moveTo(4, 40)
      ..quadraticBezierTo(30, 46, 40, 84)
      ..lineTo(4, 84)
      ..close();
    canvas
      ..drawPath(toe, Paint()..color = cut == _Cut.court ? accent : dark)
      ..drawPath(heel, Paint()..color = dark);
    final mark = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.5;
    switch (cut) {
      case _Cut.runner:
        for (var i = 0; i < 3; i++) {
          final x = 60.0 + i * 13;
          canvas.drawLine(Offset(x, 70), Offset(x + 12, 50 + i * 2), mark);
        }
      case _Cut.court:
        canvas.drawLine(const Offset(52, 66), const Offset(98, 58), mark);
      case _Cut.hoops:
        canvas
          ..drawPath(
            Path()
              ..moveTo(50, 70)
              ..lineTo(70, 48)
              ..lineTo(92, 68),
            mark,
          )
          ..drawCircle(const Offset(33, 26), 7, Paint()..color = accent);
      case _Cut.trail:
        canvas.drawPath(
          Path()
            ..moveTo(46, 72)
            ..lineTo(62, 54)
            ..lineTo(74, 66)
            ..lineTo(88, 50)
            ..lineTo(106, 70),
          mark..strokeWidth = 4.5,
        );
    }
  }

  void _laces(Canvas canvas) {
    final lace = Paint()
      ..color = accent
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    final start = switch (cut) {
      _Cut.hoops => const Offset(70, 16),
      _Cut.trail => const Offset(72, 22),
      _ => const Offset(74, 29),
    };
    final step = cut == _Cut.hoops ? const Offset(9, 8.5) : const Offset(10, 7);
    for (var i = 0; i < 4; i++) {
      final at = start + step * i.toDouble();
      canvas.drawLine(at, at + const Offset(-9, 8), lace);
    }
  }

  void _sole(Canvas canvas, Color dark) {
    final foam = Paint()..color = _foam;
    final rubber = Paint()..color = dark;
    switch (cut) {
      case _Cut.runner:
        canvas
          ..drawPath(
            Path()
              ..moveTo(4, 70)
              ..cubicTo(30, 78, 60, 70, 100, 72)
              ..cubicTo(130, 74, 150, 74, 164, 70)
              ..cubicTo(168, 80, 156, 90, 138, 92)
              ..lineTo(22, 92)
              ..cubicTo(8, 90, 2, 80, 4, 70)
              ..close(),
            foam,
          )
          ..drawPath(
            Path()
              ..moveTo(6, 80)
              ..quadraticBezierTo(60, 88, 120, 80)
              ..quadraticBezierTo(60, 94, 12, 88)
              ..close(),
            Paint()..color = accent,
          )
          ..drawRRect(
            RRect.fromLTRBR(24, 89, 138, 93, const Radius.circular(3)),
            rubber,
          );
      case _Cut.court:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(9, 74, 161, 92, const Radius.circular(7)),
            foam,
          )
          ..drawLine(
            const Offset(12, 80),
            const Offset(158, 80),
            Paint()
              ..color = color.withValues(alpha: 0.7)
              ..strokeWidth = 1.6,
          );
      case _Cut.hoops:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(7, 73, 163, 88, const Radius.circular(8)),
            foam,
          )
          ..drawRRect(
            RRect.fromLTRBR(10, 85, 158, 92, const Radius.circular(4)),
            Paint()..color = accent,
          );
      case _Cut.trail:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(7, 72, 163, 86, const Radius.circular(8)),
            foam,
          )
          ..drawRect(const Rect.fromLTRB(9, 82, 161, 88), rubber);
        for (var x = 10.0; x < 156; x += 12) {
          canvas.drawRRect(
            RRect.fromLTRBR(x, 86, x + 8, 94, const Radius.circular(2)),
            rubber,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_ShoePainter old) =>
      old.color != color || old.accent != accent || old.cut != cut;
}
