import 'dart:math' as math;

import 'package:medimate/core/core.dart';

import '../../domain/medication.dart';

/// Drawing of a medication in its form and colour.
class PillArt extends StatelessWidget {
  const PillArt({
    super.key,
    required this.form,
    required this.color,
    this.size = 48,
  });

  PillArt.of(Medication med, {super.key, this.size = 48})
    : form = med.form,
      color = med.color;

  final MedForm form;
  final int color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.17),
    decoration: BoxDecoration(
      color: Color.alphaBlend(
        Color(color).withValues(alpha: 0.2),
        context.colors.onSurface.withValues(alpha: 0.06),
      ),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: CustomPaint(painter: _PillPainter(form, Color(color))),
  );
}

class _PillPainter extends CustomPainter {
  const _PillPainter(this.form, this.color);

  final MedForm form;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32, size.height / 32);
    final fill = Paint()..color = color;
    final shade = Paint()
      ..color = Color.lerp(color, const Color(0xFF1F2937), 0.35)!;
    final edge = Paint()
      ..color = shade.color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final light = Paint()..color = Colors.white.withValues(alpha: 0.85);
    RRect box(double l, double t, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r));
    switch (form) {
      case MedForm.tablet:
        canvas
          ..drawCircle(const Offset(16, 16), 13, fill)
          ..drawCircle(const Offset(16, 16), 13, edge)
          ..drawLine(const Offset(16, 6), const Offset(16, 26), edge);
      case MedForm.capsule:
        canvas
          ..save()
          ..translate(16, 16)
          ..rotate(-math.pi / 4)
          ..drawRRect(box(-15, -7, 30, 14, 7), light)
          ..clipRRect(box(-15, -7, 30, 14, 7))
          ..drawRect(const Rect.fromLTWH(-15, -7, 15, 14), fill)
          ..drawRect(
            const Rect.fromLTWH(-11, -4, 8, 2.4),
            Paint()..color = Colors.white.withValues(alpha: 0.5),
          )
          ..restore()
          ..save()
          ..translate(16, 16)
          ..rotate(-math.pi / 4)
          ..drawRRect(box(-15, -7, 30, 14, 7), edge)
          ..restore();
      case MedForm.liquid:
        canvas
          ..drawRRect(box(11, 1, 10, 6, 2), shade)
          ..drawRRect(box(6, 7, 20, 24, 5), fill)
          ..drawRRect(box(6, 7, 20, 24, 5), edge)
          ..drawRRect(box(9, 14, 14, 10, 2), light);
      case MedForm.drops:
        final drop = Path()
          ..moveTo(16, 1)
          ..cubicTo(20, 9, 27, 14, 27, 21)
          ..arcToPoint(const Offset(5, 21), radius: const Radius.circular(11))
          ..cubicTo(5, 14, 12, 9, 16, 1)
          ..close();
        canvas
          ..drawPath(drop, fill)
          ..drawPath(drop, edge)
          ..drawCircle(const Offset(12, 22), 3, light);
      case MedForm.inhaler:
        canvas
          ..drawRRect(box(9, 1, 11, 12, 2.5), light)
          ..drawRRect(box(9, 1, 11, 12, 2.5), edge)
          ..drawRRect(box(6, 9, 17, 22, 4), fill)
          ..drawRRect(box(20, 21, 11, 10, 3), fill)
          ..drawRRect(box(27, 22.5, 3, 7, 1.5), shade);
      case MedForm.injection:
        canvas
          ..save()
          ..translate(16, 16)
          ..rotate(math.pi / 4)
          ..drawRRect(box(-9, -4.5, 17, 9, 2), light)
          ..drawRRect(box(-2, -4.5, 10, 9, 2), fill)
          ..drawRRect(box(-9, -4.5, 17, 9, 2), edge)
          ..drawRect(const Rect.fromLTWH(-15, -1, 6, 2), shade)
          ..drawRRect(box(-17, -5, 2.5, 10, 1), shade)
          ..drawRect(const Rect.fromLTWH(8, -0.8, 9, 1.6), shade)
          ..restore();
    }
  }

  @override
  bool shouldRepaint(_PillPainter old) =>
      old.form != form || old.color != color;
}
