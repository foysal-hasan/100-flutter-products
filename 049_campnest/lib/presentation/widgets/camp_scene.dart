import 'dart:math' as math;

import 'package:campnest/core/core.dart';

/// Painted campsite: sky, hills, water or forest, and a glowing tent.
class CampScene extends StatelessWidget {
  const CampScene({
    super.key,
    required this.region,
    required this.seed,
    this.radius = 0,
  });

  final String region;
  final int seed;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ScenePainter(region, seed),
      ),
    ),
  );
}

typedef _Look = ({
  Color high,
  Color low,
  Color far,
  Color near,
  Color ground,
  Color? water,
  bool night,
  bool pines,
});

_Look _lookOf(String region) => switch (region) {
  'Willow River' => (
    high: const Color(0xFF7FA8B8),
    low: const Color(0xFFF9D9A8),
    far: const Color(0xFF8AA57F),
    near: const Color(0xFF54754C),
    ground: const Color(0xFF2F4A2C),
    water: const Color(0xFF9CC4CC),
    night: false,
    pines: false,
  ),
  'Hollow Forest' => (
    high: const Color(0xFF1F3B3A),
    low: const Color(0xFF6F9A7A),
    far: const Color(0xFF3C6350),
    near: const Color(0xFF25463A),
    ground: const Color(0xFF14291F),
    water: null,
    night: true,
    pines: true,
  ),
  'High Lakes' => (
    high: const Color(0xFF4C5F9C),
    low: const Color(0xFFF3B9A2),
    far: const Color(0xFF7A7FAE),
    near: const Color(0xFF4A5A86),
    ground: const Color(0xFF25304E),
    water: const Color(0xFFB7A8C4),
    night: false,
    pines: true,
  ),
  'Merrow Coast' => (
    high: const Color(0xFFEE9B7B),
    low: const Color(0xFFFCE2B3),
    far: const Color(0xFFC98A73),
    near: const Color(0xFFD9B27C),
    ground: const Color(0xFF8A6A42),
    water: const Color(0xFF6FA8B4),
    night: false,
    pines: false,
  ),
  'Red Plateau' => (
    high: const Color(0xFF161B3A),
    low: const Color(0xFF7A4560),
    far: const Color(0xFF7E3F3B),
    near: const Color(0xFF5A2B2B),
    ground: const Color(0xFF2E1719),
    water: null,
    night: true,
    pines: false,
  ),
  _ => (
    high: const Color(0xFF8CB9D6),
    low: const Color(0xFFFFF0C4),
    far: const Color(0xFFA7BF72),
    near: const Color(0xFF7D9E4A),
    ground: const Color(0xFF4B6A2B),
    water: null,
    night: false,
    pines: false,
  ),
};

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.region, this.seed);

  final String region;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final look = _lookOf(region);
    final random = math.Random(seed * 31 + 7);
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    final unit = math.min(h, w * 0.62);
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: const Alignment(0, 0.4),
            colors: [look.high, look.low],
          ).createShader(rect),
      );
    if (look.night) {
      for (var i = 0; i < 46; i++) {
        canvas.drawCircle(
          Offset(random.nextDouble() * w, random.nextDouble() * h * 0.5),
          0.5 + random.nextDouble() * 1.1,
          Paint()
            ..color = Colors.white.withValues(
              alpha: 0.4 + random.nextDouble() * 0.5,
            ),
        );
      }
    }
    final sun = Offset(w * (0.62 + random.nextDouble() * 0.26), h * 0.27);
    final light = look.night
        ? const Color(0xFFF4EFD9)
        : const Color(0xFFFFF6DC);
    canvas
      ..drawCircle(
        sun,
        unit * 0.17,
        Paint()..color = light.withValues(alpha: 0.18),
      )
      ..drawCircle(sun, unit * 0.095, Paint()..color = light);
    _hills(canvas, size, look.far, 0.5, 0.1, random.nextDouble() * 6);
    if (look.water != null) {
      canvas.drawRect(
        Rect.fromLTRB(0, h * 0.58, w, h),
        Paint()..color = look.water!,
      );
      for (var i = 0; i < 7; i++) {
        final y = h * (0.61 + i * 0.022);
        final x = sun.dx + (random.nextDouble() - 0.5) * unit * 0.3;
        canvas.drawLine(
          Offset(x - unit * 0.09, y),
          Offset(x + unit * 0.09, y),
          Paint()
            ..color = light.withValues(alpha: 0.5)
            ..strokeWidth = 1.5,
        );
      }
    } else {
      _hills(canvas, size, look.near, 0.62, 0.07, random.nextDouble() * 6);
    }
    if (look.pines) {
      for (var i = 0; i < 12; i++) {
        final x = w * i / 11 + (random.nextDouble() - 0.5) * 18;
        if ((x - w * 0.36).abs() < unit * 0.2) continue;
        _pine(
          canvas,
          Offset(x, h * 0.84),
          unit * (0.26 + random.nextDouble() * 0.24),
          look.near,
        );
      }
    }
    _hills(canvas, size, look.ground, 0.81, 0.025, 1.4);
    _tent(canvas, Offset(w * 0.36, h * 0.86), unit * 0.3);
  }

  void _hills(
    Canvas canvas,
    Size size,
    Color color,
    double base,
    double swing,
    double phase,
  ) {
    final path = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 36; i++) {
      final x = i / 36;
      final y =
          base -
          swing * math.sin(x * 5.2 + phase) -
          swing * 0.4 * math.sin(x * 12 + phase * 1.7);
      path.lineTo(x * size.width, y * size.height);
    }
    canvas.drawPath(
      path
        ..lineTo(size.width, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  void _pine(Canvas canvas, Offset base, double height, Color color) {
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final top = base.dy - height * (1 - i * 0.24);
      final bottom = base.dy - height * (0.5 - i * 0.24);
      final half = height * (0.13 + i * 0.05);
      path
        ..moveTo(base.dx, top)
        ..lineTo(base.dx + half, bottom)
        ..lineTo(base.dx - half, bottom)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  void _tent(Canvas canvas, Offset base, double size) {
    canvas.drawOval(
      Rect.fromCenter(center: base, width: size * 2.6, height: size * 0.5),
      Paint()
        ..color = const Color(0xFFFFC46B).withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    final top = base.translate(0, -size * 0.92);
    canvas
      ..drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..lineTo(base.dx + size * 0.95, base.dy)
          ..lineTo(base.dx - size * 0.72, base.dy)
          ..close(),
        Paint()..color = const Color(0xFFE08A2E),
      )
      ..drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..lineTo(base.dx + size * 0.3, base.dy)
          ..lineTo(base.dx - size * 0.72, base.dy)
          ..close(),
        Paint()..color = const Color(0xFFF7B955),
      )
      ..drawPath(
        Path()
          ..moveTo(top.dx - size * 0.05, top.dy + size * 0.25)
          ..lineTo(base.dx - size * 0.02, base.dy)
          ..lineTo(base.dx - size * 0.38, base.dy)
          ..close(),
        Paint()..color = const Color(0xFFFFF0C2),
      );
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.region != region || old.seed != seed;
}
