import 'dart:math' as math;

import 'package:fleetview/core/core.dart';

import '../../domain/geo.dart';

class DistrictPainter extends CustomPainter {
  const DistrictPainter({
    required this.dark,
    required this.label,
    required this.accent,
    this.path = const [],
    this.progress = 0,
  });

  final bool dark;
  final TextStyle label;
  final Color accent;
  final List<Point> path;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final land = dark ? const Color(0xFF14181D) : const Color(0xFFEDEBE6);
    final block = dark ? const Color(0xFF1C2229) : const Color(0xFFE2DFD8);
    final road = dark ? const Color(0xFF343D48) : Colors.white;
    final lane = dark ? const Color(0xFF242B34) : const Color(0xFFF7F5F1);
    final water = dark ? const Color(0xFF12344A) : const Color(0xFFB7DAEA);
    final green = dark ? const Color(0xFF17302A) : const Color(0xFFCFE3C8);
    Offset p(double x, double y) => Offset(x * size.width, y * size.height);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = land);
    final random = math.Random(5);
    final xs = [-0.05, ...roadsX, 1.05];
    final ys = [-0.05, ...roadsY, 1.05];
    for (var i = 1; i < xs.length; i++) {
      for (var j = 1; j < ys.length; j++) {
        final area = Rect.fromPoints(p(xs[i - 1], ys[j - 1]), p(xs[i], ys[j]));
        final isPark = (i * 3 + j * 5) % 11 == 0;
        if (isPark) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(area.deflate(7), const Radius.circular(8)),
            Paint()..color = green,
          );
          continue;
        }
        for (var k = 0; k < 7; k++) {
          final w = area.width * (0.18 + random.nextDouble() * 0.2);
          final h = area.height * (0.16 + random.nextDouble() * 0.2);
          canvas.drawRect(
            Rect.fromLTWH(
              area.left + 8 + random.nextDouble() * (area.width - w - 16).abs(),
              area.top + 8 + random.nextDouble() * (area.height - h - 16).abs(),
              w,
              h,
            ),
            Paint()..color = block,
          );
        }
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(p(0.62, -0.05).dx, p(0.62, -0.05).dy)
        ..cubicTo(
          p(0.58, 0.3).dx,
          p(0.58, 0.3).dy,
          p(0.86, 0.34).dx,
          p(0.86, 0.34).dy,
          p(0.80, 0.6).dx,
          p(0.80, 0.6).dy,
        )
        ..cubicTo(
          p(0.76, 0.8).dx,
          p(0.76, 0.8).dy,
          p(0.84, 0.9).dx,
          p(0.84, 0.9).dy,
          p(0.8, 1.05).dx,
          p(0.8, 1.05).dy,
        ),
      Paint()
        ..color = water
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.05,
    );
    final main = Paint()
      ..color = road
      ..strokeWidth = 6;
    final small = Paint()
      ..color = lane
      ..strokeWidth = 2;
    for (var i = 1; i < xs.length; i++) {
      final x = (xs[i - 1] + xs[i]) / 2;
      canvas.drawLine(p(x, 0), p(x, 1), small);
    }
    for (var j = 1; j < ys.length; j++) {
      final y = (ys[j - 1] + ys[j]) / 2;
      canvas.drawLine(p(0, y), p(1, y), small);
    }
    for (final x in roadsX) {
      canvas.drawLine(p(x, 0), p(x, 1), main);
    }
    for (final y in roadsY) {
      canvas.drawLine(p(0, y), p(1, y), main);
    }
    _drawRoute(canvas, p);
    for (final place in places) {
      _drawPlace(canvas, size, place, p(place.at.x, place.at.y));
    }
  }

  void _drawRoute(Canvas canvas, Offset Function(double, double) p) {
    if (path.length < 2) return;
    Path line(List<Point> points) {
      final result = Path()
        ..moveTo(p(points.first.x, 0).dx, p(0, points.first.y).dy);
      for (final o in points.skip(1)) {
        result.lineTo(p(o.x, 0).dx, p(0, o.y).dy);
      }
      return result;
    }

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(line(path), stroke(accent.withValues(alpha: 0.38), 6));
    if (progress <= 0) return;
    final here = pointAlong(path, progress);
    final total = routeKm(path);
    final done = <Point>[path.first];
    for (var i = 1; i < path.length; i++) {
      if (routeKm(path.sublist(0, i + 1)) / total >= progress) break;
      done.add(path[i]);
    }
    canvas.drawPath(line([...done, here]), stroke(accent, 6));
  }

  /// Names are left out of small previews, where they would collide.
  void _drawPlace(Canvas canvas, Size size, Place place, Offset at) {
    canvas
      ..drawCircle(
        at,
        5,
        Paint()..color = dark ? Colors.white : const Color(0xFF1F2937),
      )
      ..drawCircle(
        at,
        2.5,
        Paint()..color = dark ? const Color(0xFF1F2937) : Colors.white,
      );
    if (size.height < 220) return;
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: place.name,
        style: label.copyWith(
          fontWeight: FontWeight.w600,
          color: dark ? const Color(0xFFB4C0CD) : const Color(0xFF475569),
        ),
      ),
    )..layout();
    final x = (at.dx - text.width / 2).clamp(4.0, size.width - text.width - 4);
    text
      ..paint(canvas, Offset(x, math.min(at.dy + 18, size.height - 16)))
      ..dispose();
  }

  @override
  bool shouldRepaint(DistrictPainter old) =>
      old.dark != dark || old.path != path || old.progress != progress;
}
