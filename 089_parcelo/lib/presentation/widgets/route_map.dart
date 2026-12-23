import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:parcelo/core/core.dart';

import '../../domain/town.dart';

/// Illustrated map of the region with the parcel's road highlighted.
class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.from,
    required this.to,
    required this.progress,
    required this.color,
    this.height = 190,
  });

  final Town from;
  final Town to;
  final double progress;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Route from ${from.name} to ${to.name}',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _MapPainter(
          from: from,
          to: to,
          progress: progress,
          color: color,
          isDark: Theme.of(context).brightness == Brightness.dark,
          label: context.text.labelMedium!,
        ),
      ),
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.from,
    required this.to,
    required this.progress,
    required this.color,
    required this.isDark,
    required this.label,
  });

  final Town from;
  final Town to;
  final double progress;
  final Color color;
  final bool isDark;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      for (final t in [from, sortingHub, to]) Offset(t.x, t.y),
    ];
    // Fits the route with room for town names.
    final left = points.map((p) => p.dx).reduce(math.min) - 60;
    final right = points.map((p) => p.dx).reduce(math.max) + 60;
    final top = points.map((p) => p.dy).reduce(math.min) - 42;
    final bottom = points.map((p) => p.dy).reduce(math.max) + 48;
    final scale = math.min(
      size.width / (right - left),
      size.height / (bottom - top),
    );
    final origin = Offset(
      (size.width - (left + right) * scale) / 2,
      (size.height - (top + bottom) * scale) / 2,
    );
    Offset at(num x, num y) => origin + Offset(x * scale, y * scale);

    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..color = isDark ? const Color(0xFF232A28) : const Color(0xFFE9EBD6),
      );
    final hills = Paint()
      ..color = isDark ? const Color(0xFF2B3632) : const Color(0xFFDCE3C2);
    for (final (x, y, r) in const [
      (120, 110, 70),
      (270, 180, 60),
      (390, 120, 80),
      (150, 260, 65),
      (380, 330, 75),
      (260, 390, 60),
      (60, 40, 60),
      (480, 290, 70),
    ]) {
      canvas.drawCircle(at(x, y), r * scale, hills);
    }
    final river = Path()
      ..moveTo(at(230, -60).dx, at(230, -60).dy)
      ..cubicTo(
        at(260, 120).dx,
        at(260, 120).dy,
        at(120, 220).dx,
        at(120, 220).dy,
        at(200, 520).dx,
        at(200, 520).dy,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = isDark ? const Color(0xFF27475A) : const Color(0xFFB9DAE6)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 16 * scale,
    );

    Path road(Town a, Town b) {
      final p = at(a.x, a.y);
      final q = at(b.x, b.y);
      final bend = Offset(-(q - p).dy, (q - p).dx) * 0.14;
      final middle = (p + q) / 2 + bend;
      return Path()
        ..moveTo(p.dx, p.dy)
        ..quadraticBezierTo(middle.dx, middle.dy, q.dx, q.dy);
    }

    final minor = Paint()
      ..color = isDark ? const Color(0xFF46504D) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    for (final town in towns) {
      canvas.drawPath(road(town, sortingHub), minor);
    }

    final route = Path()
      ..addPath(road(from, sortingHub), Offset.zero)
      ..extendWithPath(_reversed(road(to, sortingHub)), Offset.zero);
    final metric = route.computeMetrics().first;
    final reached = metric.length * progress.clamp(0.0, 1.0);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(
        metric.extractPath(0, metric.length),
        line
          ..strokeWidth = 5
          ..color = color.withValues(alpha: 0.32),
      )
      ..drawPath(
        metric.extractPath(0, reached),
        line
          ..strokeWidth = 5
          ..color = color,
      );

    for (final town in towns) {
      final isEnd = town.name == from.name || town.name == to.name;
      final spot = at(town.x, town.y);
      if ((Offset.zero & size).contains(spot)) {
        _town(canvas, size, spot, town.name, isEnd: isEnd);
      }
    }
    final marker = metric.getTangentForOffset(reached)!.position;
    canvas
      ..drawCircle(marker, 13, Paint()..color = Colors.white)
      ..drawCircle(marker, 11, Paint()..color = color);
    _icon(
      canvas,
      marker,
      progress >= 1 ? Icons.check_rounded : Icons.local_shipping_rounded,
    );
  }

  static Path _reversed(Path path) {
    final metric = path.computeMetrics().first;
    final result = Path();
    for (var i = 24; i >= 0; i--) {
      final p = metric.getTangentForOffset(metric.length * i / 24)!.position;
      i == 24 ? result.moveTo(p.dx, p.dy) : result.lineTo(p.dx, p.dy);
    }
    return result;
  }

  void _town(
    Canvas canvas,
    Size size,
    Offset at,
    String name, {
    required bool isEnd,
  }) {
    final ink = isDark ? const Color(0xFFD9DED6) : const Color(0xFF3C4637);
    canvas
      ..drawCircle(at, isEnd ? 6 : 3.5, Paint()..color = ink)
      ..drawCircle(
        at,
        isEnd ? 3 : 1.6,
        Paint()..color = isDark ? Colors.black : Colors.white,
      );
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: label.copyWith(
          color: ink.withValues(alpha: isEnd ? 1 : 0.6),
          fontWeight: isEnd ? FontWeight.w700 : FontWeight.w500,
          fontSize: isEnd ? 12.5 : 10.5,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter
      ..paint(
        canvas,
        Offset(
          (at.dx - painter.width / 2).clamp(
            4,
            math.max(4, size.width - painter.width - 4),
          ),
          at.dy + (isEnd ? 14 : 6),
        ),
      )
      ..dispose();
  }

  void _icon(Canvas canvas, Offset center, IconData icon) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 14,
          color: Colors.white,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.from != from ||
      old.to != to ||
      old.progress != progress ||
      old.color != color ||
      old.isDark != isDark;
}
