import 'package:loanlens/core/core.dart';

/// A magnifying glass over a repayment chart.
class LensArt extends StatelessWidget {
  const LensArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: CustomPaint(
      painter: _LensArtPainter(
        TextPainter(
          text: TextSpan(
            text: r'$825.50',
            style: context.text.headlineMedium?.copyWith(
              color: const Color(0xFF0B3B47),
            ),
          ),
          textDirection: TextDirection.ltr,
        ),
        TextPainter(
          text: TextSpan(
            text: 'every month',
            style: context.text.bodyMedium?.copyWith(
              color: const Color(0xFF0E7490),
            ),
          ),
          textDirection: TextDirection.ltr,
        ),
      ),
    ),
  );
}

class _LensArtPainter extends CustomPainter {
  const _LensArtPainter(this.amount, this.caption);

  final TextPainter amount;
  final TextPainter caption;

  static const _teal = Color(0xFF0E7490);
  static const _orange = Color(0xFFF2994A);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = _teal);
    const bars = 14;
    final step = size.width / bars;
    for (var i = 0; i < bars; i++) {
      final share = i / (bars - 1);
      final height = size.height * 0.62;
      final interest = height * (1 - share) * 0.45;
      final x = i * step + step * 0.18;
      final width = step * 0.64;
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, size.height - height + interest, width, height),
            const Radius.circular(6),
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.17),
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, size.height - height, width, interest),
            const Radius.circular(6),
          ),
          Paint()..color = _orange.withValues(alpha: 0.75),
        );
    }
    final radius = (size.shortestSide * 0.33).clamp(60.0, 116.0);
    final center = Offset(size.width * 0.47, size.height * 0.42);
    final direction = Offset.fromDirection(0.85);
    canvas
      ..drawLine(
        center + direction * radius,
        center + direction * radius * 2,
        Paint()
          ..color = const Color(0xFF0B3B47)
          ..strokeWidth = radius * 0.26
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(center, radius, Paint()..color = Colors.white)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius - 9),
        -1.57,
        4.3,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round
          ..color = _teal,
      )
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius - 9),
        2.95,
        1.55,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round
          ..color = _orange,
      );
    final scale = radius / 104;
    amount.layout();
    caption.layout();
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(scale);
    amount.paint(canvas, Offset(-amount.width / 2, -amount.height / 2 - 6));
    caption.paint(canvas, Offset(-caption.width / 2, amount.height / 2 - 6));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LensArtPainter old) => false;
}

/// Loans lined up in the order they disappear.
class PayoffArt extends StatelessWidget {
  const PayoffArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: ColoredBox(
      color: const Color(0xFFFDEBD9),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              spacing: 12,
              children: [
                for (final (icon, name, date, share, color) in const [
                  (Icons.credit_card_rounded, 'Card', 'Mar', 1.0, 0xFFD6336C),
                  (Icons.handyman_rounded, 'Kitchen', 'Nov', 0.72, 0xFFE0662F),
                  (
                    Icons.directions_car_rounded,
                    'Car',
                    '2028',
                    0.46,
                    0xFF4F6BED,
                  ),
                  (Icons.home_rounded, 'House', '2039', 0.18, 0xFF0E7490),
                ])
                  Container(
                    width: 280,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        Icon(icon, color: Color(color)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 7,
                            children: [
                              Text(
                                name,
                                style: context.text.titleSmall?.copyWith(
                                  color: const Color(0xFF14151A),
                                ),
                              ),
                              LinearProgressIndicator(
                                value: share,
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(6),
                                color: Color(color),
                                backgroundColor: Color(
                                  color,
                                ).withValues(alpha: 0.15),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          date,
                          style: context.text.titleSmall?.copyWith(
                            color: const Color(0xFF14151A),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
