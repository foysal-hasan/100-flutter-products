import 'dart:math' as math;

import 'package:calcify/core/core.dart';

class GraphCurve {
  const GraphCurve(this.at, this.color);

  final double? Function(double x) at;
  final Color color;
}

/// Visible part of the plane. [unit] is the width of the view in x units; the
/// height follows the aspect ratio so circles stay round.
class GraphWindow extends Equatable {
  const GraphWindow({this.centerX = 0, this.centerY = 0, this.unit = 12});

  /// A window showing a parabola's turning point and the x axis.
  factory GraphWindow.around(double x, double y) =>
      GraphWindow(centerX: x, centerY: y / 2, unit: math.max(10, y.abs() * 3));

  final double centerX;
  final double centerY;
  final double unit;

  double get left => centerX - unit / 2;
  double get right => centerX + unit / 2;

  @override
  List<Object?> get props => [centerX, centerY, unit];
}

/// Draws curves on a grid. Pans and zooms when [onChanged] is given, and
/// reports taps as x positions through [onTrace].
class GraphView extends StatefulWidget {
  const GraphView({
    super.key,
    required this.curves,
    required this.window,
    this.points = const [],
    this.onChanged,
    this.onTrace,
  });

  final List<GraphCurve> curves;
  final GraphWindow window;

  /// Highlighted points, such as zeros.
  final List<(double, double, Color)> points;
  final ValueChanged<GraphWindow>? onChanged;
  final ValueChanged<double>? onTrace;

  @override
  State<GraphView> createState() => _GraphViewState();
}

class _GraphViewState extends State<GraphView> {
  late GraphWindow _start = widget.window;
  Offset _focal = Offset.zero;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final onChanged = widget.onChanged;
      final onTrace = widget.onTrace;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: onChanged == null
            ? null
            : (details) {
                _start = widget.window;
                _focal = details.localFocalPoint;
              },
        onScaleUpdate: onChanged == null
            ? null
            : (details) {
                final unit = (_start.unit / details.scale).clamp(0.05, 1e6);
                final perPixel = unit / box.maxWidth;
                final move = details.localFocalPoint - _focal;
                onChanged(
                  GraphWindow(
                    centerX: _start.centerX - move.dx * perPixel,
                    centerY: _start.centerY + move.dy * perPixel,
                    unit: unit,
                  ),
                );
              },
        onTapUp: onTrace == null
            ? null
            : (details) => onTrace(
                widget.window.left +
                    details.localPosition.dx /
                        box.maxWidth *
                        widget.window.unit,
              ),
        child: ClipRect(
          child: CustomPaint(
            size: Size.infinite,
            painter: _GraphPainter(
              curves: widget.curves,
              window: widget.window,
              points: widget.points,
              grid: context.colors.outlineVariant,
              axis: context.colors.onSurfaceVariant,
              label: context.text.labelSmall!.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A round grid step (1, 2 or 5 times a power of ten) giving about six lines.
double gridStep(double unit) {
  final rough = unit / 6;
  final power = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
  final ratio = rough / power;
  return power * (ratio < 1.5 ? 1 : (ratio < 3.5 ? 2 : (ratio < 7.5 ? 5 : 10)));
}

class _GraphPainter extends CustomPainter {
  const _GraphPainter({
    required this.curves,
    required this.window,
    required this.points,
    required this.grid,
    required this.axis,
    required this.label,
  });

  final List<GraphCurve> curves;
  final GraphWindow window;
  final List<(double, double, Color)> points;
  final Color grid;
  final Color axis;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / window.unit;
    double px(double x) => (x - window.left) * scale;
    double py(double y) => size.height / 2 - (y - window.centerY) * scale;
    final top = window.centerY + size.height / 2 / scale;
    final bottom = window.centerY - size.height / 2 / scale;
    _paintGrid(canvas, size, px, py, top, bottom);

    for (final curve in curves) {
      final path = Path();
      var isDrawing = false;
      double? last;
      for (var i = 0.0; i <= size.width; i += 1.5) {
        final y = curve.at(window.left + i / scale);
        // A leap taller than the view is an asymptote, not a line.
        final leaps =
            y != null && last != null && (y - last).abs() * scale > size.height;
        if (y == null || leaps) isDrawing = false;
        if (y != null) {
          final at = py(y).clamp(-size.height, size.height * 2).toDouble();
          isDrawing ? path.lineTo(i, at) : path.moveTo(i, at);
          isDrawing = true;
        }
        last = y;
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = curve.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (final (x, y, color) in points) {
      final at = Offset(px(x), py(y));
      canvas
        ..drawCircle(at, 7, Paint()..color = Colors.white)
        ..drawCircle(at, 4.5, Paint()..color = color);
    }
  }

  void _paintGrid(
    Canvas canvas,
    Size size,
    double Function(double) px,
    double Function(double) py,
    double top,
    double bottom,
  ) {
    final step = gridStep(window.unit);
    final thin = Paint()..color = grid;
    final thick = Paint()
      ..color = axis
      ..strokeWidth = 1.5;
    String text(double v) => step >= 1
        ? v.round().toString()
        : v.toStringAsFixed((-math.log(step) / math.ln10).ceil());
    final axisY = py(0).clamp(0.0, size.height - 16);
    final axisX = px(0).clamp(0.0, size.width - 28);
    for (var i = (window.left / step).ceil(); i * step <= window.right; i++) {
      final x = px(i * step);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        i == 0 ? thick : thin,
      );
      if (i != 0) _label(canvas, text(i * step), Offset(x + 3, axisY + 2));
    }
    for (var i = (bottom / step).ceil(); i * step <= top; i++) {
      final y = py(i * step);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i == 0 ? thick : thin,
      );
      if (i != 0) _label(canvas, text(i * step), Offset(axisX + 4, y + 2));
    }
  }

  void _label(Canvas canvas, String text, Offset at) {
    TextPainter(
        text: TextSpan(text: text, style: label),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, at)
      ..dispose();
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}
