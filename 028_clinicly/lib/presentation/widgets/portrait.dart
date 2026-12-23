import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';
import 'care_context.dart';

/// Illustrated doctor portrait, stable per doctor.
class Portrait extends StatelessWidget {
  const Portrait({super.key, required this.doctor, this.size = 64});

  final Doctor doctor;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.28),
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: PortraitPainter(
          seed: int.tryParse(doctor.id.replaceAll(RegExp(r'\D'), '')) ?? 0,
          accent: specialtyColor(doctor.specialty),
        ),
      ),
    ),
  );
}

class PortraitPainter extends CustomPainter {
  const PortraitPainter({required this.seed, required this.accent});

  final int seed;
  final Color accent;

  static const _skin = [
    Color(0xFFF3C9A9),
    Color(0xFF8D5A3B),
    Color(0xFFC98F66),
    Color(0xFFF0BE9B),
    Color(0xFFDDA57C),
    Color(0xFF6F4530),
  ];
  static const _hair = [
    Color(0xFFC98A3A),
    Color(0xFF231A17),
    Color(0xFF3A2620),
    Color(0xFF7A4A2A),
    Color(0xFF2B2B33),
    Color(0xFF9EA3AA),
  ];

  /// Doctors drawn with short hair; the others have long hair.
  static const _short = {1, 3, 5, 7, 9, 11, 13};

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final skin = Paint()..color = _skin[(seed * 5 + seed ~/ 6) % _skin.length];
    final hair = Paint()
      ..color = _hair[(seed * 7 + seed ~/ 6 * 3 + 1) % _hair.length];
    final isShort = _short.contains(seed % 14);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      Paint()..color = Color.lerp(accent, Colors.white, 0.72)!,
    );
    if (!isShort) {
      final long = seed % 4 == 0 ? 78.0 : 62.0;
      canvas.drawRRect(
        RRect.fromLTRBR(25, 16, 75, long, const Radius.circular(25)),
        hair,
      );
    }
    final coat = Path()
      ..moveTo(8, 100)
      ..cubicTo(8, 80, 24, 73, 40, 70)
      ..lineTo(60, 70)
      ..cubicTo(76, 73, 92, 80, 92, 100)
      ..close();
    canvas
      ..drawPath(coat, Paint()..color = Colors.white)
      ..drawPath(
        Path()
          ..moveTo(39, 70)
          ..lineTo(50, 90)
          ..lineTo(61, 70)
          ..close(),
        Paint()..color = accent,
      )
      ..drawRRect(
        RRect.fromLTRBR(42, 56, 58, 77, const Radius.circular(8)),
        Paint()..color = Color.lerp(skin.color, Colors.black, 0.12)!,
      )
      ..drawOval(const Rect.fromLTRB(31, 20, 69, 66), skin);
    final fringe = Path();
    if (isShort) {
      fringe
        ..moveTo(29, 42)
        ..cubicTo(26, 14, 46, 10, 58, 13)
        ..cubicTo(72, 15, 74, 30, 71, 42)
        ..cubicTo(67, 32, 62, 28, 54, 29)
        ..cubicTo(44, 30, 36, 30, 29, 42);
    } else {
      fringe
        ..moveTo(29, 44)
        ..cubicTo(27, 12, 73, 12, 71, 44)
        ..cubicTo(68, 30, 58, 26, 44, 24)
        ..cubicTo(38, 30, 33, 34, 29, 44);
    }
    canvas.drawPath(fringe..close(), hair);
    final line = Paint()
      ..color = const Color(0xFF2B2B33)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(const Offset(42, 45), 2, Paint()..color = line.color)
      ..drawCircle(const Offset(58, 45), 2, Paint()..color = line.color)
      ..drawArc(const Rect.fromLTRB(43, 47, 57, 58), 0.4, 2.3, false, line);
    if (seed % 3 == 1) {
      canvas
        ..drawCircle(const Offset(42, 45), 6, line)
        ..drawCircle(const Offset(58, 45), 6, line)
        ..drawLine(const Offset(48, 45), const Offset(52, 45), line);
    }
    final tube = Paint()
      ..color = const Color(0xFF475569)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas
      ..drawPath(
        Path()
          ..moveTo(35, 73)
          ..cubicTo(34, 88, 44, 92, 45, 98),
        tube,
      )
      ..drawPath(
        Path()
          ..moveTo(65, 73)
          ..cubicTo(67, 82, 66, 86, 66, 88),
        tube,
      )
      ..drawCircle(const Offset(66, 91), 3.4, tube);
  }

  @override
  bool shouldRepaint(PortraitPainter old) =>
      old.seed != seed || old.accent != accent;
}
