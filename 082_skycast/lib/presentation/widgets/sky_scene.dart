import 'dart:math' as math;

import 'package:skycast/core/core.dart';

import '../../domain/weather.dart';

List<Color> skyColors(Sky sky, {bool isNight = false}) => switch (sky) {
  Sky.sunny when isNight => const [Color(0xFF0B1437), Color(0xFF27407E)],
  Sky.partly when isNight => const [Color(0xFF111C3F), Color(0xFF354B80)],
  Sky.sunny => const [Color(0xFF1D5FD8), Color(0xFF4E9BF0)],
  Sky.partly => const [Color(0xFF2C66BE), Color(0xFF6A9BD4)],
  Sky.cloudy ||
  Sky.fog when isNight => const [Color(0xFF1C2638), Color(0xFF3B4A63)],
  Sky.cloudy => const [Color(0xFF475A75), Color(0xFF6E84A3)],
  Sky.fog => const [Color(0xFF56647A), Color(0xFF7F8FA6)],
  Sky.rain => const [Color(0xFF1E3A5F), Color(0xFF3F6C94)],
  Sky.storm => const [Color(0xFF1E1B4B), Color(0xFF4C4885)],
  Sky.snow when isNight => const [Color(0xFF1B2D4B), Color(0xFF43618A)],
  Sky.snow => const [Color(0xFF3B5B85), Color(0xFF5F82AD)],
};

/// Animated painted sky behind [child].
class SkyScene extends StatefulWidget {
  const SkyScene({
    super.key,
    required this.sky,
    required this.child,
    this.isNight = false,
  });

  final Sky sky;
  final bool isNight;
  final Widget child;

  @override
  State<SkyScene> createState() => _SkySceneState();
}

class _SkySceneState extends State<SkyScene>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _SkyPainter(widget.sky, widget.isNight, _controller),
      child: widget.child,
    ),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.sky, this.isNight, this.animation)
    : super(repaint: animation);

  final Sky sky;
  final bool isNight;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final t = animation.value;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: skyColors(sky, isNight: isNight),
          ).createShader(rect),
      );
    final isOpen = sky == Sky.sunny || sky == Sky.partly;
    if (isOpen && isNight) _paintNight(canvas, size, t);
    if (isOpen && !isNight) _paintSun(canvas, size, t);
    if (sky != Sky.sunny) _paintClouds(canvas, size, t);
    if (sky == Sky.fog) _paintFog(canvas, size, t);
    if (sky == Sky.rain || sky == Sky.storm) _paintRain(canvas, size, t);
    if (sky == Sky.snow) _paintSnow(canvas, size, t);
    if (sky == Sky.storm && (t * 5) % 1 < 0.05) {
      canvas.drawRect(
        rect,
        Paint()..color = Colors.white.withValues(alpha: 0.18),
      );
    }
  }

  void _paintSun(Canvas canvas, Size size, double t) {
    final center = Offset(size.width * 0.8, size.height * 0.3);
    final pulse = math.sin(t * math.pi * 4) * 4;
    for (final (radius, alpha) in [(92.0, 0.10), (68.0, 0.18), (44.0, 1.0)]) {
      canvas.drawCircle(
        center,
        radius + pulse,
        Paint()..color = const Color(0xFFFBBF24).withValues(alpha: alpha),
      );
    }
    final ray = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.6)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final direction = Offset.fromDirection((i / 12 + t / 12) * math.pi * 2);
      canvas.drawLine(center + direction * 58, center + direction * 70, ray);
    }
  }

  void _paintNight(Canvas canvas, Size size, double t) {
    final random = math.Random(9);
    for (var i = 0; i < 48; i++) {
      final twinkle = 0.45 + 0.4 * math.sin(t * math.pi * 8 + i);
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.8,
        ),
        0.7 + random.nextDouble() * 1.3,
        Paint()..color = Colors.white.withValues(alpha: twinkle.clamp(0, 1)),
      );
    }
    final center = Offset(size.width * 0.8, size.height * 0.3);
    canvas
      ..drawCircle(
        center,
        66,
        Paint()..color = const Color(0xFFDCE6FF).withValues(alpha: 0.10),
      )
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: center, radius: 40)),
          Path()..addOval(
            Rect.fromCircle(
              center: center + const Offset(-20, -10),
              radius: 36,
            ),
          ),
        ),
        Paint()..color = const Color(0xFFF1F4FF),
      );
  }

  void _paintFog(Canvas canvas, Size size, double t) {
    for (var i = 0; i < 5; i++) {
      final shift = math.sin(t * math.pi * 2 + i) * 24;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            shift - 30,
            size.height * (0.3 + i * 0.13),
            size.width + 60,
            18,
          ),
          const Radius.circular(18),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.10),
      );
    }
  }

  void _paintClouds(Canvas canvas, Size size, double t) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.16);
    for (var i = 0; i < 3; i++) {
      final x =
          size.width * (0.75 - i * 0.28) + math.sin(t * math.pi * 2 + i) * 16;
      final y = size.height * (0.2 + i * 0.15);
      canvas
        ..drawCircle(Offset(x, y), 34, paint)
        ..drawCircle(Offset(x + 36, y - 10), 42, paint)
        ..drawCircle(Offset(x + 78, y + 2), 30, paint);
    }
  }

  void _paintRain(Canvas canvas, Size size, double t) {
    final random = math.Random(3);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 1.6;
    for (var i = 0; i < 60; i++) {
      final x = random.nextDouble() * size.width;
      final y = ((random.nextDouble() + t * 12) % 1) * size.height;
      canvas.drawLine(Offset(x, y), Offset(x - 3, y + 13), paint);
    }
  }

  void _paintSnow(Canvas canvas, Size size, double t) {
    final random = math.Random(5);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    for (var i = 0; i < 50; i++) {
      final x =
          random.nextDouble() * size.width + math.sin(t * math.pi * 4 + i) * 8;
      final y = ((random.nextDouble() + t * 2) % 1) * size.height;
      canvas.drawCircle(Offset(x, y), 1.5 + random.nextDouble() * 2, paint);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.sky != sky || old.isNight != isNight;
}
