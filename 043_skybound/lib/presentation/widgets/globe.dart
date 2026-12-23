import 'dart:math' as math;

import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';

/// Rotated globe with the great-circle route between two airports.
class RouteGlobe extends StatelessWidget {
  const RouteGlobe({
    super.key,
    required this.from,
    required this.to,
    this.progress,
    this.child,
  });

  final Airport from;
  final Airport to;

  /// Position of the aircraft, 0 to 1; hidden when null.
  final double? progress;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Route from ${from.city} to ${to.city}',
    child: CustomPaint(
      painter: _GlobePainter(from, to, progress),
      child: child ?? const SizedBox.expand(),
    ),
  );
}

/// Unit vector on the sphere.
typedef _Vector = (double x, double y, double z);

class _GlobePainter extends CustomPainter {
  const _GlobePainter(this.from, this.to, this.progress);

  final Airport from;
  final Airport to;
  final double? progress;

  static const _tilt = 0.5;
  static const _amber = Color(0xFFF59E0B);

  static _Vector _vector(double lat, double lon) {
    final a = lat * math.pi / 180;
    final b = lon * math.pi / 180;
    return (math.cos(a) * math.sin(b), math.sin(a), math.cos(a) * math.cos(b));
  }

  static double _dot(_Vector a, _Vector b) =>
      a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

  static _Vector _slerp(_Vector a, _Vector b, double t) {
    final angle = math.acos(_dot(a, b).clamp(-1.0, 1.0));
    final wa = math.sin((1 - t) * angle) / math.sin(angle);
    final wb = math.sin(t * angle) / math.sin(angle);
    return (
      a.$1 * wa + b.$1 * wb,
      a.$2 * wa + b.$2 * wb,
      a.$3 * wa + b.$3 * wb,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B1B4D), Color(0xFF1E40AF)],
          ).createShader(rect),
      );
    final start = _vector(from.lat, from.lon);
    final end = _vector(to.lat, to.lon);
    final middle = _slerp(start, end, 0.5);
    // Looking from below the midpoint bends the route into an arc.
    final lat0 = math.asin(middle.$2.clamp(-1.0, 1.0)) - _tilt;
    final lon0 = math.atan2(middle.$1, middle.$3);
    final span = math.acos(_dot(start, end).clamp(-1.0, 1.0));
    // Zoom so the route fits both ways.
    final reach = math.sin(math.min(span / 2, math.pi / 2));
    final radius = [
      size.width * 0.34 / reach,
      size.height * 0.40 / reach,
      size.width * 1.1,
    ].reduce(math.min);
    final center = Offset(
      size.width / 2,
      size.height * 0.44 + math.sin(_tilt) * radius,
    );

    Offset? project(_Vector v) {
      final x = v.$1 * math.cos(lon0) - v.$3 * math.sin(lon0);
      final depth = v.$1 * math.sin(lon0) + v.$3 * math.cos(lon0);
      final y = v.$2 * math.cos(lat0) - depth * math.sin(lat0);
      final z = v.$2 * math.sin(lat0) + depth * math.cos(lat0);
      return z < -0.05 ? null : center + Offset(x, -y) * radius;
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: [const Color(0xFF3B6BE8), const Color(0xFF17307F)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke;
    void line(Iterable<_Vector> points, Paint paint) {
      final path = Path();
      var isDrawing = false;
      for (final point in points.map(project)) {
        if (point == null) {
          isDrawing = false;
        } else {
          isDrawing
              ? path.lineTo(point.dx, point.dy)
              : path.moveTo(point.dx, point.dy);
          isDrawing = true;
        }
      }
      canvas.drawPath(path, paint);
    }

    for (var lat = -75; lat <= 75; lat += 15) {
      line([
        for (var lon = -180; lon <= 180; lon += 6)
          _vector(lat.toDouble(), lon.toDouble()),
      ], grid);
    }
    for (var lon = -180; lon < 180; lon += 15) {
      line([
        for (var lat = -90; lat <= 90; lat += 6)
          _vector(lat.toDouble(), lon.toDouble()),
      ], grid);
    }
    for (final a in Airport.all) {
      final point = project(_vector(a.lat, a.lon));
      if (point != null) {
        canvas.drawCircle(point, 2.2, Paint()..color = Colors.white54);
      }
    }
    line(
      [for (var i = 0; i <= 48; i++) _slerp(start, end, i / 48)],
      Paint()
        ..color = _amber
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3,
    );
    for (final (airport, v) in [(from, start), (to, end)]) {
      final point = project(v);
      if (point == null) continue;
      canvas
        ..drawCircle(point, 6, Paint()..color = Colors.white)
        ..drawCircle(point, 3, Paint()..color = _amber);
      _label(canvas, size, airport.code, point);
    }
    if (progress != null) {
      final t = progress!.clamp(0.0, 1.0);
      final here = project(_slerp(start, end, t));
      final next = project(_slerp(start, end, math.min(t + 0.02, 1.02)));
      if (here != null && next != null) _plane(canvas, here, next - here);
    }
  }

  void _label(Canvas canvas, Size size, String text, Offset at) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Sora',
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        (at.dx - painter.width / 2).clamp(4, size.width - painter.width - 4),
        at.dy + 10,
      ),
    );
  }

  void _plane(Canvas canvas, Offset at, Offset heading) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..drawCircle(Offset.zero, 15, Paint()..color = Colors.white)
      ..rotate(heading.direction + math.pi / 2)
      ..drawPath(
        Path()
          ..moveTo(0, -10)
          ..lineTo(2, -3)
          ..lineTo(9, 3)
          ..lineTo(2, 2)
          ..lineTo(1.5, 7)
          ..lineTo(4, 9)
          ..lineTo(-4, 9)
          ..lineTo(-1.5, 7)
          ..lineTo(-2, 2)
          ..lineTo(-9, 3)
          ..lineTo(-2, -3)
          ..close(),
        Paint()..color = const Color(0xFF1E40AF),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_GlobePainter old) =>
      old.from != from || old.to != to || old.progress != progress;
}
