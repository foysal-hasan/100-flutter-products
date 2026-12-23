import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../pages/shoe_page.dart';
import 'run_context.dart';

class ShoeCard extends StatelessWidget {
  const ShoeCard({super.key, required this.shoe});

  final Shoe shoe;

  @override
  Widget build(BuildContext context) {
    final runs = context.runs;
    final km = shoeKm(shoe, runs);
    final unit = context.prefs.unit;
    final wear = shoeWear(shoe, km);
    return AppCard(
      onTap: () => context.push<void>(ShoePage(shoeId: shoe.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 72,
                height: 46,
                child: CustomPaint(painter: ShoePainter(Color(shoe.color))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shoe.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(shoe.brand, style: context.text.bodySmall),
                  ],
                ),
              ),
              if (!shoe.retired)
                Pill(wear.label, color: wearColor(context, wear)),
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: (km / shoe.limitKm).clamp(0.0, 1.0),
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: wearColor(context, wear),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${unit.distance(km, decimals: 0)} used',
                  style: context.text.labelLarge,
                ),
              ),
              Text(
                'of ${unit.distance(shoe.limitKm, decimals: 0)}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Color wearColor(BuildContext context, ShoeWear wear) => switch (wear) {
  ShoeWear.fresh => context.colors.tertiary,
  ShoeWear.worn => const Color(0xFFD97706),
  ShoeWear.replace => context.colors.error,
};

/// Side view of a running shoe.
class ShoePainter extends CustomPainter {
  const ShoePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 72, size.height / 46);
    final upper = Path()
      ..moveTo(5, 32)
      ..cubicTo(3, 20, 6, 12, 10, 6)
      ..quadraticBezierTo(17, 14, 27, 6)
      ..cubicTo(36, 16, 46, 21, 60, 23)
      ..cubicTo(69, 25, 70, 30, 69, 33)
      ..close();
    canvas.drawPath(upper, Paint()..color = color);
    final lace = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final x = 31.0 + i * 6;
      final y = 11.0 + i * 4;
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 5), lace);
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(13, 26)
          ..quadraticBezierTo(27, 30, 40, 22),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()
          ..moveTo(3, 32)
          ..lineTo(70, 32)
          ..quadraticBezierTo(71, 41, 60, 42)
          ..lineTo(10, 42)
          ..quadraticBezierTo(2, 41, 3, 32)
          ..close(),
        Paint()..color = const Color(0xFFE8EAED),
      )
      ..drawRRect(
        RRect.fromLTRBR(8, 40, 64, 43.5, const Radius.circular(2)),
        Paint()..color = const Color(0xFF4B5563),
      );
  }

  @override
  bool shouldRepaint(ShoePainter old) => old.color != color;
}
