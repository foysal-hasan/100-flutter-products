import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import 'bits.dart';

/// Route, pins, search pulse and the moving car.
class RoutePainter extends CustomPainter {
  const RoutePainter({
    required this.route,
    required this.pins,
    required this.car,
    required this.approaching,
    required this.pulse,
    required this.accent,
    required this.ink,
    required this.paper,
    required this.label,
  });

  final List<Place> route;
  final List<Place> pins;
  final double? car;
  final bool approaching;
  final double? pulse;
  final Color accent;
  final Color ink;
  final Color paper;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Place p) => Offset(p.x * size.width, p.y * size.height);
    for (final pin in pins) {
      if (pins.length > 1) {
        _glyph(canvas, at(pin), placeIcon(pin.kind));
      } else {
        _square(canvas, at(pin), 8);
        _label(canvas, size, at(pin), pin.name);
      }
    }
    if (route.isEmpty) return;
    final path = Path()..moveTo(at(route.first).dx, at(route.first).dy);
    for (var i = 1; i < route.length; i++) {
      final a = at(route[i - 1]);
      final b = at(route[i]);
      path
        ..lineTo(b.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(
        path,
        stroke
          ..color = paper
          ..strokeWidth = 9,
      )
      ..drawPath(
        path,
        stroke
          ..color = accent
          ..strokeWidth = 5,
      );
    final start = at(route.first);
    for (final stop in route.skip(1)) {
      _square(canvas, at(stop), stop == route.last ? 10 : 7);
    }
    if (pulse != null) {
      canvas.drawCircle(
        start,
        14 + 54 * ((pulse! * 3) % 1),
        Paint()
          ..color = accent.withValues(alpha: 0.28 * (1 - (pulse! * 3) % 1)),
      );
    }
    canvas
      ..drawCircle(start, 11, Paint()..color = paper)
      ..drawCircle(start, 7, Paint()..color = accent);
    if (route.length > 1) _label(canvas, size, at(route.last), route.last.name);
    if (car != null) {
      final approach = Path()
        ..moveTo(start.dx < size.width / 2 ? size.width : 0, start.dy)
        ..lineTo(start.dx, start.dy);
      _car(canvas, approaching ? approach : path, car!);
    }
  }

  void _square(Canvas canvas, Offset p, double r) => canvas
    ..drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: p, radius: r),
        Radius.circular(r * 0.45),
      ),
      Paint()..color = ink,
    )
    ..drawCircle(p, r * 0.35, Paint()..color = paper);

  void _glyph(Canvas canvas, Offset p, IconData icon) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 16,
          color: paper,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..drawCircle(p, 16, Paint()..color = paper)
      ..drawCircle(p, 14, Paint()..color = ink);
    painter
      ..paint(canvas, p - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  void _label(Canvas canvas, Size size, Offset p, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: label.copyWith(color: ink, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 150);
    final width = painter.width + 16;
    final left = (p.dx - width / 2).clamp(6.0, size.width - width - 6);
    final top = p.dy > size.height * 0.3 ? p.dy - 40 : p.dy + 15;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, painter.height + 8),
      const Radius.circular(8),
    );
    canvas
      ..drawShadow(Path()..addRRect(box), Colors.black, 3, false)
      ..drawRRect(box, Paint()..color = paper);
    painter
      ..paint(canvas, Offset(left + 8, top + 4))
      ..dispose();
  }

  void _car(Canvas canvas, Path path, double t) {
    final metric = path.computeMetrics().firstOrNull;
    final tangent = metric?.getTangentForOffset(metric.length * t);
    if (tangent == null) return;
    canvas
      ..save()
      ..translate(tangent.position.dx, tangent.position.dy)
      ..rotate(tangent.vector.direction)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-17, -10, 17, 10),
          const Radius.circular(8),
        ),
        Paint()..color = Colors.white,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-15, -8, 15, 8),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFF111827),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-8, -6, 7, 6),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF93C5FD),
      )
      ..drawRect(
        const Rect.fromLTRB(-4, -6, 2, 6),
        Paint()..color = const Color(0xFF111827),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(RoutePainter old) =>
      old.route != route ||
      old.pins != pins ||
      old.car != car ||
      old.pulse != pulse ||
      old.approaching != approaching ||
      old.ink != ink;
}
