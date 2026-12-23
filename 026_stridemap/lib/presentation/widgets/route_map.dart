import 'dart:math' as math;

import 'package:stridemap/core/core.dart';

/// Stylised street map with a deterministic looping route.
class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.seed,
    this.progress = 1,
    this.splits = const [],
    this.showRoute = true,
  });

  final int seed;

  /// Share of the loop drawn, from 0 to 1.
  final double progress;

  /// Colours the line by pace, one section per kilometre.
  final List<int> splits;
  final bool showRoute;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      child: CustomPaint(
        size: Size.infinite,
        painter: _RoutePainter(
          seed: seed,
          progress: progress.clamp(0.0, 1.0),
          splits: splits,
          showRoute: showRoute,
          line: context.colors.primary,
          fast: context.colors.tertiary,
          land: isDark ? const Color(0xFF1B1E24) : const Color(0xFFEFEDE8),
          road: isDark ? const Color(0xFF2C313A) : Colors.white,
          water: isDark ? const Color(0xFF16324A) : const Color(0xFFBBDDF0),
          park: isDark ? const Color(0xFF1D3328) : const Color(0xFFCFE6C8),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.seed,
    required this.progress,
    required this.splits,
    required this.showRoute,
    required this.line,
    required this.fast,
    required this.land,
    required this.road,
    required this.water,
    required this.park,
  });

  final int seed;
  final double progress;
  final List<int> splits;
  final bool showRoute;
  final Color line;
  final Color fast;
  final Color land;
  final Color road;
  final Color water;
  final Color park;

  void _paintGround(Canvas canvas, Size size, math.Random random) {
    final scale = size.shortestSide / 240;
    canvas.drawRect(Offset.zero & size, Paint()..color = land);
    for (var i = 0; i < 3; i++) {
      final center = Offset(
        size.width * random.nextDouble(),
        size.height * random.nextDouble(),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center,
            width: size.width * (0.18 + random.nextDouble() * 0.2),
            height: size.height * (0.16 + random.nextDouble() * 0.2),
          ),
          Radius.circular(14 * scale),
        ),
        Paint()..color = park,
      );
    }
    final tilt = (random.nextDouble() * 60 - 30) * scale;
    final roads = Paint()..color = road;
    for (var i = 0; i < 11; i++) {
      roads.strokeWidth = (i % 3 == 0 ? 7 : 3) * scale;
      final x = size.width * i / 10;
      final y = size.height * i / 10;
      canvas
        ..drawLine(Offset(x - tilt, 0), Offset(x + tilt, size.height), roads)
        ..drawLine(
          Offset(0, y + tilt / 2),
          Offset(size.width, y - tilt / 2),
          roads,
        );
    }
    final bend = 0.15 + random.nextDouble() * 0.2;
    canvas.drawPath(
      Path()
        ..moveTo(-20, size.height * (0.75 + bend / 2))
        ..cubicTo(
          size.width * 0.3,
          size.height * (0.95 - bend),
          size.width * 0.55,
          size.height * (0.8 + bend),
          size.width + 20,
          size.height * (0.55 + bend / 2),
        ),
      Paint()
        ..color = water
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24 * scale,
    );
  }

  /// Closed loop from a few random harmonics, so every seed has its own shape.
  Path _loop(Size size, math.Random random) {
    final start = random.nextDouble() * math.pi * 2;
    final waves = [
      for (final n in const [2, 3, 4, 7])
        (
          n: n,
          size: (0.06 + random.nextDouble() * 0.2) / math.sqrt(n),
          phase: random.nextDouble() * math.pi * 2,
        ),
    ];
    Offset at(double t) {
      final a = start + t * math.pi * 2;
      final r = waves.fold<double>(
        0.31,
        (r, w) => r + 0.7 * w.size * math.sin(w.n * a + w.phase),
      );
      return Offset(
        size.width * (0.5 + r * math.cos(a)),
        size.height * (0.5 + r * math.sin(a)),
      );
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 160; i++) {
      path.lineTo(at(i / 160).dx, at(i / 160).dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    _paintGround(canvas, size, random);
    if (!showRoute) return;
    final scale = (size.shortestSide / 240).clamp(0.45, 1.2);
    final metric = _loop(size, random).computeMetrics().first;
    final length = metric.length * progress;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      metric.extractPath(0, length),
      stroke
        ..color = line.withValues(alpha: 0.24)
        ..strokeWidth = 13 * scale,
    );
    stroke.strokeWidth = 5 * scale;
    if (splits.length < 2) {
      canvas.drawPath(metric.extractPath(0, length), stroke..color = line);
    } else {
      final quickest = splits.reduce(math.min);
      final range = math.max(1, splits.reduce(math.max) - quickest);
      for (final (i, split) in splits.indexed) {
        canvas.drawPath(
          metric.extractPath(
            length * i / splits.length,
            length * (i + 1) / splits.length,
          ),
          stroke..color = Color.lerp(fast, line, (split - quickest) / range)!,
        );
      }
    }
    void marker(double at, Color color) {
      final position = metric.getTangentForOffset(at)?.position;
      if (position == null) return;
      canvas
        ..drawCircle(position, 9 * scale, Paint()..color = Colors.white)
        ..drawCircle(position, 5.5 * scale, Paint()..color = color);
    }

    if (progress < 1) marker(0, const Color(0xFF2B2F36));
    marker(length, fast);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.progress != progress ||
      old.seed != seed ||
      old.land != land ||
      old.splits != splits;
}
