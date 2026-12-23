import 'dart:math' as math;

import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';

/// Sky and ridge colours per region.
List<Color> regionPalette(String region) => switch (region) {
  'Northern Teeth' => const [
    Color(0xFFBFD4E6),
    Color(0xFFE9EEF2),
    Color(0xFF8CA3B8),
    Color(0xFF55708A),
    Color(0xFF2F4559),
  ],
  'Rust Hills' => const [
    Color(0xFFF6C89F),
    Color(0xFFFBE8D3),
    Color(0xFFD9936A),
    Color(0xFFAE5B3C),
    Color(0xFF6B3325),
  ],
  'Mosswater' => const [
    Color(0xFFB9DDD2),
    Color(0xFFE8F4EC),
    Color(0xFF7DB5A3),
    Color(0xFF3F8272),
    Color(0xFF1F4D45),
  ],
  'Merrow Coast' => const [
    Color(0xFFA9D6EE),
    Color(0xFFF7EFD9),
    Color(0xFF7DB6CF),
    Color(0xFF6E9B62),
    Color(0xFF3B6448),
  ],
  _ => const [
    Color(0xFFD9E7A8),
    Color(0xFFF9F6DC),
    Color(0xFFA9C27A),
    Color(0xFF6D9146),
    Color(0xFF3A5A22),
  ],
};

/// Layered scenery whose nearest ridge is the trail's own elevation profile.
class Landscape extends StatelessWidget {
  const Landscape(this.trail, {super.key, this.radius = 0});

  final Trail trail;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _LandscapePainter(
          trail,
          dark: Theme.of(context).brightness == Brightness.dark,
        ),
      ),
    ),
  );
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter(this.trail, {required this.dark});

  final Trail trail;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final palette = [
      for (final c in regionPalette(trail.region))
        dark ? Color.lerp(c, const Color(0xFF0C1210), 0.45)! : c,
    ];
    final random = math.Random(trail.id.hashCode);
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: palette.sublist(0, 2),
          ).createShader(rect),
      )
      ..drawCircle(
        Offset(w * (0.18 + random.nextDouble() * 0.6), h * 0.3),
        h * 0.11,
        Paint()..color = Colors.white.withValues(alpha: dark ? 0.35 : 0.85),
      );
    for (final (layer, base) in [(2, 0.52), (3, 0.66)]) {
      final phase = random.nextDouble() * 6;
      final path = Path()..moveTo(0, h);
      for (var i = 0; i <= 40; i++) {
        final x = i / 40;
        final y =
            base -
            0.13 * math.sin(x * 5 + phase) -
            0.05 * math.sin(x * 13 + phase * 2) -
            0.02 * math.sin(x * 31 + phase);
        path.lineTo(x * w, y * h);
      }
      canvas.drawPath(
        path
          ..lineTo(w, h)
          ..close(),
        Paint()..color = palette[layer],
      );
    }
    if (trail.region == 'Merrow Coast') {
      canvas.drawRect(
        Rect.fromLTRB(0, h * 0.7, w, h),
        Paint()..color = palette[2],
      );
    }
    _profile(canvas, size, palette[4]);
  }

  void _profile(Canvas canvas, Size size, Color color) {
    final points = trail.elevation;
    if (points.length < 2) return;
    final low = points.reduce(math.min);
    final range = math.max(60, points.reduce(math.max) - low);
    Offset at(int i) => Offset(
      size.width * i / (points.length - 1),
      size.height * (0.93 - 0.4 * (points[i] - low) / range),
    );
    final path = Path()..moveTo(0, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      final a = at(i - 1);
      final b = at(i);
      final mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    canvas.drawPath(
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_LandscapePainter old) =>
      old.trail != trail || old.dark != dark;
}
