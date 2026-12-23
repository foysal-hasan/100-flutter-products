import 'dart:math' as math;

import 'package:stockroom/core/core.dart';

import 'blocks.dart';

/// Units in above the axis, units out below. Heights use a square-root scale so
/// one large delivery does not flatten ordinary days.
class FlowChart extends StatelessWidget {
  const FlowChart(this.days, {super.key, this.height = 130});

  final List<(DateTime, int, int)> days;
  final double height;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        height: height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _FlowPainter(
            days,
            context.colors.primary,
            context.colors.tertiary,
            context.colors.outlineVariant,
          ),
        ),
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          Text(Fmt.dayMonth(days.first.$1), style: context.text.labelSmall),
          const Spacer(),
          Text('Today', style: context.text.labelSmall),
        ],
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 16,
        children: [
          Legend(
            'In ${Fmt.number(days.fold<int>(0, (s, d) => s + d.$2))}',
            context.colors.primary,
          ),
          Legend(
            'Out ${Fmt.number(days.fold<int>(0, (s, d) => s + d.$3))}',
            context.colors.tertiary,
          ),
        ],
      ),
    ],
  );
}

class _FlowPainter extends CustomPainter {
  const _FlowPainter(this.days, this.incoming, this.outgoing, this.axis);

  final List<(DateTime, int, int)> days;
  final Color incoming;
  final Color outgoing;
  final Color axis;

  static double _root(int units) =>
      units <= 0 ? 0 : math.sqrt(units.toDouble());

  @override
  void paint(Canvas canvas, Size size) {
    final up = days.fold<double>(0, (m, d) => math.max(m, _root(d.$2)));
    final down = days.fold<double>(0, (m, d) => math.max(m, _root(d.$3)));
    final total = up + down;
    if (total == 0) return;
    final middle = size.height * up / total;
    final slot = size.width / days.length;
    final width = math.min(slot * 0.6, 18.0);
    for (final (i, (_, units, out)) in days.indexed) {
      final x = slot * i + (slot - width) / 2;
      final above = size.height * _root(units) / total;
      final below = size.height * _root(out) / total;
      void bar(double top, double height, Color color) {
        if (height < 2) return;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, top, width, height - 1),
            const Radius.circular(3),
          ),
          Paint()..color = color,
        );
      }

      bar(middle - above, above, incoming);
      bar(middle + 1, below, outgoing);
    }
    canvas.drawLine(
      Offset(0, middle),
      Offset(size.width, middle),
      Paint()
        ..color = axis
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_FlowPainter old) => old.days != days;
}
