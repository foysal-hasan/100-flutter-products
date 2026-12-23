import 'dart:math' as math;

import 'package:satoshi_view/core/core.dart';

/// Large coin with orbiting smaller ones on a warm backdrop.
class OrbitArtwork extends StatelessWidget {
  const OrbitArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: const CustomPaint(
      painter: _OrbitPainter(),
      child: SizedBox.expand(),
    ),
  );
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter();

  static const _satellites = <(double, double, double, Color)>[
    (0.62, -0.9, 0.16, Color(0xFF627EEA)),
    (0.62, 2.2, 0.13, Color(0xFF14B8A6)),
    (0.92, 0.5, 0.11, Color(0xFF16A34A)),
    (0.92, 3.7, 0.14, Color(0xFFEC4899)),
    (0.92, -2.1, 0.09, Color(0xFF8B5CF6)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A2413), Color(0xFF17100A)],
        ).createShader(rect),
    );
    final centre = size.center(Offset.zero);
    final unit = math.min(size.width, size.height) * 0.48;
    for (final radius in const [0.62, 0.92]) {
      canvas.drawCircle(
        centre,
        unit * radius,
        Paint()
          ..color = const Color(0x40F7B267)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.drawCircle(
      centre,
      unit * 0.62,
      Paint()
        ..color = const Color(0x55F7931A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );
    _coin(canvas, centre, unit * 0.36, const Color(0xFFF7931A), true);
    for (final (orbit, angle, radius, color) in _satellites) {
      final at =
          centre + Offset(math.cos(angle), math.sin(angle)) * unit * orbit;
      _coin(canvas, at, unit * radius, color, false);
    }
  }

  void _coin(Canvas canvas, Offset at, double r, Color color, bool isBitcoin) {
    final rect = Rect.fromCircle(center: at, radius: r);
    canvas
      ..drawCircle(
        at + Offset(0, r * 0.12),
        r,
        Paint()..color = Color.lerp(color, Colors.black, 0.45)!,
      )
      ..drawCircle(
        at,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, 0.45)!, color],
          ).createShader(rect),
      )
      ..drawCircle(
        at,
        r * 0.8,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.05,
      );
    if (!isBitcoin) return;
    const icon = Icons.currency_bitcoin_rounded;
    final text = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          color: Colors.white,
          fontFamily: icon.fontFamily,
          fontSize: r * 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => false;
}

/// Onboarding scene: the steps of a savings plan as growing stacks.
class StackArtwork extends StatelessWidget {
  const StackArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: const Color(0xFFFFE3BF),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 14,
              children: [
                for (final (i, month) in const [
                  'Jan',
                  'Feb',
                  'Mar',
                  'Apr',
                  'May',
                ].indexed)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var n = 0; n <= i + (i ~/ 2); n++)
                        Container(
                          width: 46,
                          height: 17,
                          margin: const EdgeInsets.only(bottom: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFB454), Color(0xFFF0830A)],
                            ),
                            border: Border.all(color: const Color(0xFFFFD9A3)),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        month,
                        style: context.text.labelLarge?.copyWith(
                          color: const Color(0xFF5B3A14),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
