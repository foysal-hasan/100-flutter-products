import 'dart:math' as math;

import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';

/// Schematic shape of a trail in a unit square.
class TrailGeometry {
  TrailGeometry(this.trail) : _phase = (trail.id.hashCode % 628) / 100;

  final Trail trail;
  final double _phase;

  /// Position after [ratio] of the total distance.
  Offset at(double ratio) {
    final t = ratio.clamp(0.0, 1.0);
    return switch (trail.shape) {
      TrailShape.loop => _loop(t),
      TrailShape.outAndBack => _line(t < 0.5 ? t * 2 : 2 - t * 2),
      TrailShape.oneWay => _line(t),
    };
  }

  Offset _loop(double t) {
    final angle = t * math.pi * 2 + _phase;
    final radius =
        0.29 +
        0.06 * math.sin(angle * 3 + _phase) +
        0.035 * math.sin(angle * 5 + _phase * 2);
    return Offset(
      0.5 + radius * 1.15 * math.cos(angle),
      0.5 + radius * math.sin(angle),
    );
  }

  Offset _line(double t) => Offset(
    0.12 + 0.76 * t + 0.03 * math.sin(t * 17 + _phase) * math.sin(t * math.pi),
    0.76 -
        0.5 * t +
        0.13 * math.sin(t * 7 + _phase) * math.sin(t * math.pi) +
        0.04 * math.sin(t * 19) * math.sin(t * math.pi),
  );

  Path path(Size size, {double from = 0, double to = 1}) {
    const steps = 160;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final p = at(from + (to - from) * i / steps);
      i == 0
          ? path.moveTo(p.dx * size.width, p.dy * size.height)
          : path.lineTo(p.dx * size.width, p.dy * size.height);
    }
    return path;
  }
}

/// Contour map with the route, its waypoints and an optional position.
class TopoMap extends StatelessWidget {
  const TopoMap({super.key, required this.trail, this.km, this.radius = 0});

  final Trail trail;

  /// Walked or inspected distance.
  final double? km;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _ContourPainter(trail, dark: dark)),
          ),
          CustomPaint(
            painter: _RoutePainter(
              geometry: TrailGeometry(trail),
              km: km,
              accent: context.colors.tertiary,
              ink: dark ? Colors.white : const Color(0xFF1C2413),
              paper: dark ? const Color(0xFF1C2413) : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContourPainter extends CustomPainter {
  const _ContourPainter(this.trail, {required this.dark});

  final Trail trail;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final palette = regionTint(trail.region, dark: dark);
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.$1);
    final random = math.Random(trail.id.hashCode + 5);
    final hills = [
      for (var i = 0; i < 7; i++)
        (
          random.nextDouble(),
          random.nextDouble(),
          0.4 + random.nextDouble() * 0.6,
          0.1 + random.nextDouble() * 0.16,
        ),
    ];
    double height(double x, double y) {
      var sum = 0.0;
      for (final (cx, cy, amount, spread) in hills) {
        final d = (x - cx) * (x - cx) + (y - cy) * (y - cy);
        sum += amount * math.exp(-d / (2 * spread * spread));
      }
      return sum;
    }

    const n = 44;
    final grid = [
      for (var j = 0; j <= n; j++)
        [for (var i = 0; i <= n; i++) height(i / n, j / n)],
    ];
    for (var level = 1; level <= 14; level++) {
      final path = Path();
      final value = level * 0.12;
      for (var j = 0; j < n; j++) {
        for (var i = 0; i < n; i++) {
          final corners = [
            (i, j, grid[j][i]),
            (i + 1, j, grid[j][i + 1]),
            (i + 1, j + 1, grid[j + 1][i + 1]),
            (i, j + 1, grid[j + 1][i]),
          ];
          final cuts = <Offset>[];
          for (var k = 0; k < 4; k++) {
            final (ax, ay, a) = corners[k];
            final (bx, by, b) = corners[(k + 1) % 4];
            if ((a < value) == (b < value)) continue;
            final t = (value - a) / (b - a);
            cuts.add(
              Offset(
                (ax + (bx - ax) * t) / n * size.width,
                (ay + (by - ay) * t) / n * size.height,
              ),
            );
          }
          for (var k = 0; k + 1 < cuts.length; k += 2) {
            path
              ..moveTo(cuts[k].dx, cuts[k].dy)
              ..lineTo(cuts[k + 1].dx, cuts[k + 1].dy);
          }
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = level % 5 == 0 ? 1.6 : 0.8
          ..color = palette.$2,
      );
    }
  }

  @override
  bool shouldRepaint(_ContourPainter old) =>
      old.trail.id != trail.id || old.dark != dark;
}

/// Ground and contour colours of the topographic map.
(Color, Color) regionTint(String region, {required bool dark}) {
  final (ground, line) = switch (region) {
    'Northern Teeth' => (const Color(0xFFE6ECEF), const Color(0xFFA9BAC6)),
    'Rust Hills' => (const Color(0xFFF7EADB), const Color(0xFFDDB593)),
    'Mosswater' => (const Color(0xFFDFEEE4), const Color(0xFF9FC7B2)),
    'Merrow Coast' => (const Color(0xFFE4F0F0), const Color(0xFFA3CBCB)),
    _ => (const Color(0xFFECF1DA), const Color(0xFFBCCB94)),
  };
  if (!dark) return (ground, line);
  return (
    Color.lerp(ground, const Color(0xFF12160D), 0.88)!,
    Color.lerp(line, const Color(0xFF12160D), 0.6)!,
  );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.geometry,
    required this.km,
    required this.accent,
    required this.ink,
    required this.paper,
  });

  final TrailGeometry geometry;
  final double? km;
  final Color accent;
  final Color ink;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final trail = geometry.trail;
    Offset at(double distance) {
      final p = geometry.at(distance / trail.km);
      return Offset(p.dx * size.width, p.dy * size.height);
    }

    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;
    final route = geometry.path(size);
    canvas
      ..drawPath(route, stroke(paper, 8))
      ..drawPath(
        route,
        stroke(km == null ? accent : accent.withValues(alpha: 0.4), 4),
      );
    if (km != null && km! > 0) {
      canvas.drawPath(
        geometry.path(size, to: km! / trail.km),
        stroke(accent, 5),
      );
    }
    for (final w in trail.waypoints) {
      final p = at(w.km);
      canvas
        ..drawCircle(p, 12, Paint()..color = paper)
        ..drawCircle(p, 10.5, Paint()..color = ink);
      final icon = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(w.kind.icon.codePoint),
          style: TextStyle(
            fontFamily: w.kind.icon.fontFamily,
            package: w.kind.icon.fontPackage,
            fontSize: 13,
            color: paper,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      icon
        ..paint(canvas, p - Offset(icon.width / 2, icon.height / 2))
        ..dispose();
    }
    final start = at(0);
    canvas
      ..drawCircle(start, 9, Paint()..color = paper)
      ..drawCircle(start, 6, Paint()..color = const Color(0xFF16A34A));
    if (km != null) {
      final here = at(km!);
      canvas
        ..drawCircle(here, 20, Paint()..color = accent.withValues(alpha: 0.25))
        ..drawCircle(here, 11, Paint()..color = Colors.white)
        ..drawCircle(here, 8, Paint()..color = accent);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.km != km || old.geometry.trail != geometry.trail || old.ink != ink;
}
