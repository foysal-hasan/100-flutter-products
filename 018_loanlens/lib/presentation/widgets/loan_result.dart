import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../lens.dart';

/// Principal, interest and fee seen through the lens ring.
class LoanLens extends StatelessWidget {
  const LoanLens({
    super.key,
    required this.loan,
    required this.caption,
    required this.headline,
  });

  final Loan loan;
  final String caption;
  final String headline;

  @override
  Widget build(BuildContext context) {
    final interest = loan.totalInterest;
    final parts = [
      ('Loan', loan.principal, context.colors.primary),
      ('Interest', interest, context.colors.tertiary),
      if (loan.fee > 0) ('Fee', loan.fee, const Color(0xFF8E4EC6)),
      ('In total', loan.principal + interest + loan.fee, null),
    ];
    return Column(
      children: [
        SizedBox(
          height: 206,
          child: CustomPaint(
            painter: _LensPainter(
              context.colors.surfaceContainerLow,
              context.colors.outlineVariant,
            ),
            child: Center(
              child: DonutChart(
                size: 186,
                thickness: 18,
                points: [
                  for (final (label, value, color) in parts)
                    if (color != null) ChartPoint(label, value, color: color),
                ],
                center: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        caption,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      FittedBox(
                        child: Text(
                          headline,
                          style: context.text.headlineMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final (label, value, color) in parts)
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      child: Text(
                        context.money(value, decimals: 0),
                        style: context.text.titleMedium,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 5,
                      children: [
                        if (color != null)
                          Icon(Icons.circle, size: 8, color: color),
                        Text(label, style: context.text.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Glass disc with a handle behind the ring.
class _LensPainter extends CustomPainter {
  const _LensPainter(this.glass, this.rim);

  final Color glass;
  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = 101.0;
    final direction = Offset.fromDirection(0.62);
    canvas
      ..drawLine(
        center + direction * radius,
        center + direction * (radius + 62),
        Paint()
          ..color = rim
          ..strokeWidth = 20
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(center, radius, Paint()..color = rim)
      ..drawCircle(center, radius - 2, Paint()..color = glass);
  }

  @override
  bool shouldRepaint(_LensPainter old) => old.glass != glass || old.rim != rim;
}
