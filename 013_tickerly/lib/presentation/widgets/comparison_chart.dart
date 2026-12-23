import 'dart:math' as math;

import 'package:tickerly/core/core.dart';

typedef ChartSeries = ({List<double> values, Color color});

/// Several price series drawn as relative change from a shared zero line.
class ComparisonChart extends StatelessWidget {
  const ComparisonChart({super.key, required this.series, this.height = 220});

  final List<ChartSeries> series;
  final double height;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(double.infinity, height),
    painter: _ComparisonPainter(
      series,
      context.colors.outlineVariant,
      context.text.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ) ??
          const TextStyle(),
    ),
  );
}

class _ComparisonPainter extends CustomPainter {
  const _ComparisonPainter(this.series, this.grid, this.labelStyle);

  final List<ChartSeries> series;
  final Color grid;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final changes = [
      for (final s in series)
        if (s.values.length > 1 && s.values.first != 0)
          (
            values: [for (final v in s.values) v / s.values.first - 1],
            color: s.color,
          ),
    ];
    if (changes.isEmpty) return;
    final all = [0.0, for (final c in changes) ...c.values];
    final low = all.reduce(math.min);
    final high = all.reduce(math.max);
    final range = high == low ? 1.0 : high - low;
    double y(double v) =>
        size.height - 6 - (v - low) / range * (size.height - 24);
    for (final v in {low, 0.0, high}) {
      canvas.drawLine(
        Offset(0, y(v)),
        Offset(size.width, y(v)),
        Paint()
          ..color = grid
          ..strokeWidth = v == 0 ? 1.6 : 1,
      );
      final isCrowded = v != 0 && (y(v) - y(0)).abs() < 18;
      if (isCrowded) continue;
      final label = TextPainter(
        text: TextSpan(text: Fmt.percent(v), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(0, y(v) - label.height - 1));
    }
    for (final c in changes) {
      final path = Path()..moveTo(0, y(c.values.first));
      for (var i = 1; i < c.values.length; i++) {
        path.lineTo(i * size.width / (c.values.length - 1), y(c.values[i]));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = c.color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.2,
      );
    }
  }

  @override
  bool shouldRepaint(_ComparisonPainter old) => old.series != series;
}
