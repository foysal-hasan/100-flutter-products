import 'package:invoicely/core/core.dart';

/// A stamped invoice on a blue desk, used by onboarding and sign-in.
class PaidInvoiceArt extends StatelessWidget {
  const PaidInvoiceArt({super.key});

  static const _ink = Color(0xFF0F172A);
  static const _soft = Color(0xFFCBD5E1);

  Widget _bar(double width, {double height = 7, Color color = _soft}) =>
      Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: const Color(0xFF1D4ED8),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Transform.rotate(
              angle: -0.05,
              child: Container(
                width: 230,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _bar(70, height: 10, color: const Color(0xFF2563EB)),
                        Text(
                          'INV-1052',
                          style: context.text.labelSmall?.copyWith(color: _ink),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    for (final (label, amount) in const [
                      ('Brand guidelines', r'$2,400'),
                      ('Icon set', r'$340'),
                      ('Workshop', r'$540'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                style: context.text.bodySmall?.copyWith(
                                  color: _ink,
                                ),
                              ),
                            ),
                            Text(
                              amount,
                              style: context.text.labelMedium?.copyWith(
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    _bar(190, height: 1.5),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Transform.rotate(
                          angle: -0.18,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFF0F9F6E),
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'PAID',
                              style: context.text.titleLarge?.copyWith(
                                color: const Color(0xFF0F9F6E),
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          r'$3,280',
                          style: context.text.titleLarge?.copyWith(color: _ink),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A running timer turning into an invoice line.
class TimerArt extends StatelessWidget {
  const TimerArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: const Color(0xFFDBEAFE),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              spacing: 18,
              children: [
                SizedBox.square(
                  dimension: 170,
                  child: CustomPaint(
                    painter: const _DialPainter(),
                    child: Center(
                      child: Text(
                        '2:40:18',
                        style: context.text.headlineSmall?.copyWith(
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_downward_rounded,
                  color: Color(0xFF2563EB),
                ),
                Container(
                  width: 260,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Email templates\n2.67 x \$85.00',
                          style: context.text.bodyMedium?.copyWith(
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      Text(
                        r'$226.95',
                        style: context.text.titleMedium?.copyWith(
                          color: const Color(0xFF2563EB),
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

class _DialPainter extends CustomPainter {
  const _DialPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(9);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, 0, 6.2832, false, paint..color = Colors.white)
      ..drawArc(
        rect,
        -1.5708,
        4.1,
        false,
        paint..color = const Color(0xFF2563EB),
      );
  }

  @override
  bool shouldRepaint(_DialPainter old) => false;
}
