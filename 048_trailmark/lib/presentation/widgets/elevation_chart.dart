import 'dart:math' as math;

import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';

/// Filled altitude profile with waypoint ticks. Drag to inspect a distance.
class ElevationChart extends StatelessWidget {
  const ElevationChart({
    super.key,
    required this.trail,
    this.km,
    this.onChanged,
    this.height = 150,
  });

  final Trail trail;
  final double? km;
  final ValueChanged<double>? onChanged;
  final double height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      void inspect(Offset p) =>
          onChanged!((p.dx / box.maxWidth).clamp(0.0, 1.0) * trail.km);
      return Semantics(
        label:
            'Elevation profile, highest point ${trail.summit.round()} metres',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: onChanged == null ? null : (d) => inspect(d.localPosition),
          onHorizontalDragUpdate: onChanged == null
              ? null
              : (d) => inspect(d.localPosition),
          child: CustomPaint(
            size: Size(box.maxWidth, height),
            painter: _ElevationPainter(
              trail: trail,
              km: km,
              color: context.colors.primary,
              accent: context.colors.tertiary,
              grid: context.colors.outlineVariant,
              surface: context.colors.surface,
            ),
          ),
        ),
      );
    },
  );
}

class _ElevationPainter extends CustomPainter {
  const _ElevationPainter({
    required this.trail,
    required this.km,
    required this.color,
    required this.accent,
    required this.grid,
    required this.surface,
  });

  final Trail trail;
  final double? km;
  final Color color;
  final Color accent;
  final Color grid;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final values = trail.elevation;
    if (values.length < 2) return;
    final low = values.reduce(math.min);
    final range = math.max(40, values.reduce(math.max) - low);
    Offset at(double distance) => Offset(
      size.width * distance / trail.km,
      size.height -
          14 -
          (trail.altitudeAt(distance) - low) / range * (size.height - 34),
    );
    final line = Paint()..color = grid;
    for (var i = 0; i < 4; i++) {
      final y = 10 + (size.height - 24) * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 100; i++) {
      final p = at(trail.km * i / 100);
      path.lineTo(p.dx, p.dy);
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
            colors: [
              color.withValues(alpha: 0.38),
              color.withValues(alpha: 0.05),
            ],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    for (final w in trail.waypoints) {
      canvas
        ..drawCircle(at(w.km), 5, Paint()..color = surface)
        ..drawCircle(at(w.km), 3.5, Paint()..color = color);
    }
    if (km != null) {
      final p = at(km!);
      canvas
        ..drawLine(
          Offset(p.dx, 0),
          Offset(p.dx, size.height),
          Paint()
            ..color = accent
            ..strokeWidth = 1.5,
        )
        ..drawCircle(p, 8, Paint()..color = surface)
        ..drawCircle(p, 5.5, Paint()..color = accent);
    }
  }

  @override
  bool shouldRepaint(_ElevationPainter old) =>
      old.km != km || old.trail != trail || old.color != color;
}
