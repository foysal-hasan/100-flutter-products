import 'dart:math' as math;

import 'package:loanlens/core/core.dart';

import '../lens.dart';

class BalanceSeries {
  const BalanceSeries(this.label, this.values, this.color, {this.fill = false});

  final String label;

  /// Balance per month, starting with month zero.
  final List<double> values;
  final Color color;
  final bool fill;
}

/// Falling balances on a shared time and money axis, with a legend.
class BalanceChart extends StatelessWidget {
  const BalanceChart({
    super.key,
    required this.series,
    this.height = 170,
    this.start,
  });

  final List<BalanceSeries> series;
  final double height;

  /// Month zero. Without it the axis counts years.
  final DateTime? start;

  /// Next axis value above [value] with room for the caption, such as 250K
  /// for 214K.
  static double _roundUp(double value) {
    if (value <= 0) return 0;
    final digit = math.pow(10, (math.log(value) / math.ln10).floor());
    final step = digit / 2;
    return (value * 1.02 / step).ceil() * step.toDouble();
  }

  String _axis(int month) => start != null
      ? Fmt.pattern('MMM y', DateTime(start!.year, start!.month + month))
      : month == 0
      ? 'Start'
      : '${Fmt.number(month / 12, decimals: month % 12 == 0 ? 0 : 1)} years';

  @override
  Widget build(BuildContext context) {
    final longest = series.fold<int>(
      1,
      (m, s) => math.max(m, s.values.length - 1),
    );
    final top = _roundUp(
      series.expand((s) => s.values).fold<double>(0, math.max),
    );
    final muted = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final symbol = context.prefs.symbol;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            for (final s in series)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Container(
                    width: 14,
                    height: 4,
                    decoration: BoxDecoration(
                      color: s.color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Text(s.label, style: context.text.labelMedium),
                ],
              ),
          ],
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (_, t, child) => CustomPaint(
            size: Size(double.infinity, height),
            painter: _BalancePainter(
              series,
              longest,
              top,
              context.colors.outlineVariant,
              t,
              [
                for (final share in const [1.0, 0.5])
                  TextPainter(
                    text: TextSpan(
                      text: '$symbol${Fmt.compact(top * share)}',
                      style: muted,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final share in const [0.0, 0.5, 1.0])
              Text(_axis((longest * share).round()), style: muted),
          ],
        ),
      ],
    );
  }
}

class _BalancePainter extends CustomPainter {
  const _BalancePainter(
    this.series,
    this.longest,
    this.top,
    this.grid,
    this.progress,
    this.labels,
  );

  final List<BalanceSeries> series;
  final int longest;
  final double top;
  final Color grid;
  final double progress;

  /// Captions of the top and middle grid lines.
  final List<TextPainter> labels;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = grid;
    for (final share in const [0.0, 0.5, 1.0]) {
      final y = 1 + (size.height - 2) * share;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    for (final s in series) {
      final path = Path();
      for (final (i, value) in s.values.indexed) {
        final x = size.width * i / longest;
        final y = 2 + (size.height - 4) * (1 - (top <= 0 ? 0.0 : value / top));
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      if (s.fill && s.values.isNotEmpty) {
        final end = size.width * (s.values.length - 1) / longest;
        canvas.drawPath(
          Path.from(path)
            ..lineTo(end, size.height)
            ..lineTo(0, size.height)
            ..close(),
          Paint()..color = s.color.withValues(alpha: 0.13),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
    for (final (i, label) in labels.indexed) {
      label
        ..layout()
        ..paint(
          canvas,
          Offset(size.width - label.width, 4 + size.height * i / 2),
        );
    }
  }

  @override
  bool shouldRepaint(_BalancePainter old) =>
      old.progress != progress || old.series != series || old.grid != grid;
}
