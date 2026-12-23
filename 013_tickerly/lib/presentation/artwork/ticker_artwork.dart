import 'dart:math' as math;

import 'package:tickerly/core/core.dart';

/// Rising candles with a glowing average line, drawn on a terminal grid.
class CandleArtwork extends StatelessWidget {
  const CandleArtwork({super.key, this.count = 14});

  final int count;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: CustomPaint(
      painter: _CandlePainter(count),
      child: const SizedBox.expand(),
    ),
  );
}

class _CandlePainter extends CustomPainter {
  const _CandlePainter(this.count);

  final int count;

  static const _up = Color(0xFF2FD07A);
  static const _down = Color(0xFFFF6B63);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10251A), Color(0xFF06100B)],
        ).createShader(rect),
    );
    final grid = Paint()..color = const Color(0x1F7DFFB5);
    for (var x = 0.0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final random = math.Random(21);
    final step = size.width / (count + 1);
    final line = Path();
    var level = 0.78;
    for (var i = 0; i < count; i++) {
      final open = level;
      level = (level - 0.045 + (random.nextDouble() - 0.42) * 0.13).clamp(
        0.12,
        0.86,
      );
      final x = step * (i + 1);
      final top = math.min(open, level) * size.height;
      final bottom = math.max(open, level) * size.height;
      final paint = Paint()
        ..color = level <= open ? _up : _down
        ..strokeWidth = 2;
      final wick = size.height * (0.02 + random.nextDouble() * 0.04);
      canvas
        ..drawLine(Offset(x, top - wick), Offset(x, bottom + wick), paint)
        ..drawRRect(
          RRect.fromLTRBR(
            x - step * 0.3,
            top,
            x + step * 0.3,
            math.max(bottom, top + 4),
            const Radius.circular(3),
          ),
          paint,
        );
      final middle = (top + bottom) / 2;
      i == 0 ? line.moveTo(x, middle) : line.lineTo(x, middle);
    }
    canvas
      ..drawPath(
        line,
        Paint()
          ..color = const Color(0x55E5A83B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawPath(
        line,
        Paint()
          ..color = const Color(0xFFE5A83B)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.5,
      );
  }

  @override
  bool shouldRepaint(_CandlePainter old) => old.count != count;
}

/// Onboarding scene: a limit order waiting below the price.
class OrderArtwork extends StatelessWidget {
  const OrderArtwork({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const CandleArtwork(count: 9),
      Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            width: 270,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xF20D1A13),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x402FD07A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Buy 6 QBIT',
                  style: context.text.titleLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 14),
                for (final (label, value) in const [
                  ('Now', r'$318.20'),
                  ('Your limit', r'$295.90'),
                  ('Cash held', r'$1,775.40'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: context.text.bodyMedium?.copyWith(
                              color: const Color(0xFF9DB5A7),
                            ),
                          ),
                        ),
                        Text(
                          value,
                          style: context.text.titleSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                const Pill('Waiting for your price', color: Color(0xFFE5A83B)),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
