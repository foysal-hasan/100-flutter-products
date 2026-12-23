import 'dart:math' as math;

import 'package:metricly/core/core.dart';

import '../../domain/period.dart';
import 'trend_chart.dart';

/// Round axis limits. The axis starts at zero unless every value is far from
/// it.
class AxisScale {
  const AxisScale(this.min, this.max, this.step);

  factory AxisScale.of(List<double> values) {
    final high = values.fold<double>(0, math.max);
    final low = values.fold<double>(high, math.min);
    if (high <= 0) return const AxisScale(0, 1, 0.25);
    final from = low > high * 0.55 ? low : 0.0;
    final rough = (high - from) / 3;
    if (rough <= 0) return AxisScale(0, high * 1.25, high / 3);
    final power = math.pow(10, (math.log(rough) / math.ln10).floor());
    final step = [
      1,
      2,
      2.5,
      5,
      10,
    ].map((f) => f * power).firstWhere((s) => s >= rough * 0.999).toDouble();
    return AxisScale(
      (from / step).floor() * step,
      (high / step).ceil() * step,
      step,
    );
  }

  final double min;
  final double max;
  final double step;

  List<double> get ticks => [
    for (var v = min; v <= max + step / 2; v += step) v,
  ];
}

class TrendPainter extends CustomPainter {
  const TrendPainter({
    required this.lines,
    required this.before,
    required this.forecast,
    required this.notes,
    required this.scale,
    required this.index,
    required this.axisWidth,
    required this.labelOf,
    required this.label,
    required this.grid,
    required this.ink,
    required this.faded,
    required this.surface,
  });

  final List<ChartLine> lines;
  final List<Point> before;
  final List<Point> forecast;
  final List<int> notes;
  final AxisScale scale;
  final int? index;
  final double axisWidth;
  final String Function(double value) labelOf;
  final TextStyle label;
  final Color grid;
  final Color ink;
  final Color faded;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0;
    const bottom = 6.0;
    final length = lines.first.points.length;
    final count = length + forecast.length;
    final width = size.width - axisWidth - 6;
    double x(int i) => axisWidth + width * i / (count - 1);
    double y(double v) =>
        size.height -
        bottom -
        (v - scale.min) /
            (scale.max - scale.min) *
            (size.height - top - bottom);

    for (final tick in scale.ticks) {
      canvas.drawLine(
        Offset(axisWidth, y(tick)),
        Offset(size.width, y(tick)),
        Paint()
          ..color = grid
          ..strokeWidth = 1,
      );
      final text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(text: labelOf(tick), style: label),
      )..layout(maxWidth: axisWidth - 6);
      text
        ..paint(canvas, Offset(0, y(tick) - text.height / 2))
        ..dispose();
    }

    for (final i in notes) {
      canvas
        ..drawLine(
          Offset(x(i), top),
          Offset(x(i), size.height - bottom),
          Paint()
            ..color = faded.withValues(alpha: 0.35)
            ..strokeWidth = 1,
        )
        ..drawPath(
          Path()
            ..moveTo(x(i) - 5, 0)
            ..lineTo(x(i) + 5, 0)
            ..lineTo(x(i), 8)
            ..close(),
          Paint()..color = faded,
        );
    }

    Path path(List<Point> points, {int from = 0}) {
      final result = Path()..moveTo(x(from), y(points.first.value));
      for (var i = 1; i < points.length && from + i < count; i++) {
        result.lineTo(x(from + i), y(points[i].value));
      }
      return result;
    }

    Paint stroke(Color color, [double width = 2]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    if (before.length > 1) {
      _dashed(canvas, path(before), stroke(faded.withValues(alpha: 0.75), 1.5));
    }
    if (lines.length == 1) {
      canvas.drawPath(
        path(lines.first.points)
          ..lineTo(x(length - 1), size.height - bottom)
          ..lineTo(x(0), size.height - bottom)
          ..close(),
        Paint()..color = lines.first.color.withValues(alpha: 0.10),
      );
    }
    for (final l in lines) {
      canvas.drawPath(path(l.points), stroke(l.color));
    }
    if (forecast.isNotEmpty) {
      _dashed(
        canvas,
        path([lines.first.points.last, ...forecast], from: length - 1),
        stroke(lines.first.color),
      );
    }

    final i = index;
    if (i == null) return;
    canvas.drawLine(
      Offset(x(i), top),
      Offset(x(i), size.height - bottom),
      Paint()
        ..color = ink.withValues(alpha: 0.6)
        ..strokeWidth = 1,
    );
    void dot(double value, Color color) => canvas
      ..drawCircle(Offset(x(i), y(value)), 6, Paint()..color = surface)
      ..drawCircle(Offset(x(i), y(value)), 4, Paint()..color = color);
    if (i >= length) {
      dot(forecast[i - length].value, lines.first.color);
      return;
    }
    if (i < before.length) dot(before[i].value, faded);
    for (final l in lines) {
      dot(l.points[i].value, l.color);
    }
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final part in path.computeMetrics()) {
      for (var at = 0.0; at < part.length; at += 8) {
        canvas.drawPath(
          part.extractPath(at, math.min(at + 4, part.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(TrendPainter old) =>
      old.index != index ||
      old.lines != lines ||
      old.before != before ||
      old.ink != ink;
}

/// Small line without axis for cards.
class Spark extends StatelessWidget {
  const Spark(this.values, {super.key, required this.color, this.height = 30});

  final List<double> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(double.infinity, height),
      painter: _SparkPainter(values, color),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final low = values.reduce(math.min);
    final range = math.max(values.reduce(math.max) - low, 1e-9);
    Offset at(int i) => Offset(
      size.width * i / (values.length - 1),
      size.height - 3 - (values[i] - low) / range * (size.height - 6),
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(at(values.length - 1), 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.values != values || old.color != color;
}
