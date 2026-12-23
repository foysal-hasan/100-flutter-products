import 'dart:math' as math;

import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import 'change_text.dart';

/// Marks a filled order on the chart.
typedef ChartMarker = ({DateTime date, bool isBuy});

/// Line or candle chart. Drag across it to read single sessions.
class PriceChart extends StatefulWidget {
  const PriceChart({
    super.key,
    required this.candles,
    required this.color,
    this.asCandles = false,
    this.average = const [],
    this.markers = const [],
    this.height = 220,
    this.onScrub,
  });

  final List<Candle> candles;
  final Color color;
  final bool asCandles;

  /// Moving average aligned with [candles]. Empty hides it.
  final List<double?> average;
  final List<ChartMarker> markers;
  final double height;

  /// Reports the session under the finger, null when it lifts.
  final ValueChanged<Candle?>? onScrub;

  @override
  State<PriceChart> createState() => _PriceChartState();
}

class _PriceChartState extends State<PriceChart> {
  int? _index;

  void _scrub(double dx, double width) {
    final last = widget.candles.length - 1;
    final index = (dx / width * last).round().clamp(0, last);
    if (index == _index) return;
    setState(() => _index = index);
    widget.onScrub?.call(widget.candles[index]);
  }

  void _end() {
    if (_index == null) return;
    setState(() => _index = null);
    widget.onScrub?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) =>
                _scrub(d.localPosition.dx, constraints.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _scrub(d.localPosition.dx, constraints.maxWidth),
            onHorizontalDragEnd: (_) => _end(),
            onHorizontalDragCancel: _end,
            child: CustomPaint(
              size: Size(constraints.maxWidth, widget.height),
              painter: _ChartPainter(
                candles: widget.candles,
                average: widget.average,
                markers: widget.markers,
                asCandles: widget.asCandles,
                selected: _index,
                color: widget.color,
                down: changeColor(context, -1),
                up: changeColor(context, 1),
                grid: context.colors.outlineVariant,
                ink: context.colors.onSurface,
                averageColor: const Color(0xFFE5A83B),
                labelStyle: muted ?? const TextStyle(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final c in [
              widget.candles.first,
              widget.candles[widget.candles.length ~/ 2],
              widget.candles.last,
            ])
              Text(Fmt.dayMonth(c.date), style: muted),
          ],
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.candles,
    required this.average,
    required this.markers,
    required this.asCandles,
    required this.selected,
    required this.color,
    required this.up,
    required this.down,
    required this.grid,
    required this.ink,
    required this.averageColor,
    required this.labelStyle,
  });

  final List<Candle> candles;
  final List<double?> average;
  final List<ChartMarker> markers;
  final bool asCandles;
  final int? selected;
  final Color color;
  final Color up;
  final Color down;
  final Color grid;
  final Color ink;
  final Color averageColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.length < 2) return;
    final values = [
      for (final c in candles) ...asCandles ? [c.low, c.high] : [c.close],
      ...average.nonNulls,
    ];
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final range = high == low ? 1.0 : high - low;
    double y(double v) =>
        size.height - 8 - (v - low) / range * (size.height - 24);
    double x(int i) => asCandles
        ? (i + 0.5) * size.width / candles.length
        : i * size.width / (candles.length - 1);

    for (final v in [low, (low + high) / 2, high]) {
      canvas.drawLine(
        Offset(0, y(v)),
        Offset(size.width, y(v)),
        Paint()..color = grid,
      );
      final label = TextPainter(
        text: TextSpan(
          text: v.toStringAsFixed(v < 100 ? 2 : 0),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(0, y(v) - label.height - 1));
    }
    asCandles ? _candles(canvas, size, x, y) : _line(canvas, size, x, y);
    _average(canvas, x, y);
    _markers(canvas, x, y);
    if (selected case final i? when i < candles.length) {
      final at = Offset(x(i), y(candles[i].close));
      canvas
        ..drawLine(
          Offset(at.dx, 0),
          Offset(at.dx, size.height),
          Paint()..color = ink.withValues(alpha: 0.5),
        )
        ..drawCircle(at, 5, Paint()..color = ink)
        ..drawCircle(at, 3, Paint()..color = color);
    }
  }

  void _line(
    Canvas canvas,
    Size size,
    double Function(int i) x,
    double Function(double v) y,
  ) {
    final path = Path()..moveTo(x(0), y(candles.first.close));
    for (var i = 1; i < candles.length; i++) {
      path.lineTo(x(i), y(candles[i].close));
    }
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2,
      );
  }

  void _candles(
    Canvas canvas,
    Size size,
    double Function(int i) x,
    double Function(double v) y,
  ) {
    final width = (size.width / candles.length * 0.62).clamp(1.0, 12.0);
    for (final (i, c) in candles.indexed) {
      final paint = Paint()
        ..color = c.isUp ? up : down
        ..strokeWidth = math.min(1.4, width);
      final top = math.min(y(c.open), y(c.close));
      final bottom = math.max(y(c.open), y(c.close));
      canvas
        ..drawLine(Offset(x(i), y(c.high)), Offset(x(i), y(c.low)), paint)
        ..drawRect(
          Rect.fromLTRB(
            x(i) - width / 2,
            top,
            x(i) + width / 2,
            math.max(bottom, top + 1),
          ),
          paint,
        );
    }
  }

  void _average(
    Canvas canvas,
    double Function(int i) x,
    double Function(double v) y,
  ) {
    final path = Path();
    var started = false;
    for (final (i, v) in average.indexed) {
      if (v == null) continue;
      started ? path.lineTo(x(i), y(v)) : path.moveTo(x(i), y(v));
      started = true;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = averageColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _markers(
    Canvas canvas,
    double Function(int i) x,
    double Function(double v) y,
  ) {
    for (final m in markers) {
      final i = candles.lastIndexWhere((c) => !c.date.isAfter(m.date));
      if (i < 0) continue;
      final at = Offset(x(i), y(candles[i].close));
      canvas
        ..drawCircle(at, 6, Paint()..color = ink)
        ..drawCircle(at, 4.5, Paint()..color = m.isBuy ? up : down);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.candles != candles ||
      old.selected != selected ||
      old.asCandles != asCandles ||
      old.average != average ||
      old.color != color;
}
