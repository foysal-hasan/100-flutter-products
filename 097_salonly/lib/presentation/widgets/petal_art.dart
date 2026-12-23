import 'dart:math' as math;

import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';

/// The salon's house pattern: a bloom of overlapping petals on a soft wash.
class PetalArt extends StatelessWidget {
  const PetalArt({
    super.key,
    required this.color,
    this.seed = 0,
    this.radius = 0,
    this.icon,
    this.iconSize = 30,
    this.child,
  });

  /// Artwork in the colour and icon of [service]'s category.
  factory PetalArt.service(
    SalonService service, {
    Key? key,
    double radius = 0,
    double iconSize = 30,
    Widget? child,
  }) => PetalArt(
    key: key,
    color: service.category.color,
    seed: service.id.hashCode % 97,
    radius: radius,
    icon: service.category.icon,
    iconSize: iconSize,
    child: child,
  );

  final Color color;
  final int seed;
  final double radius;
  final IconData? icon;
  final double iconSize;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _PetalPainter(color, seed),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (icon != null)
            Center(
              child: Icon(icon, size: iconSize, color: Colors.white),
            ),
          ?child,
        ],
      ),
    ),
  );
}

class _PetalPainter extends CustomPainter {
  const _PetalPainter(this.color, this.seed);

  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final hsl = HSLColor.fromColor(color);
    final light = hsl
        .withLightness((hsl.lightness + 0.14).clamp(0.0, 0.7))
        .toColor();
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [light, color],
          ).createShader(rect),
      );
    final random = math.Random(seed * 131 + 7);
    _bloom(
      canvas,
      Offset(
        size.width * (0.72 + random.nextDouble() * 0.25),
        size.height * 0.2,
      ),
      size.longestSide * 0.42,
      random.nextDouble(),
    );
    _bloom(
      canvas,
      Offset(size.width * random.nextDouble() * 0.3, size.height * 1.02),
      size.longestSide * 0.3,
      random.nextDouble(),
    );
  }

  void _bloom(Canvas canvas, Offset center, double length, double turn) {
    final fill = Paint()..color = Colors.white.withValues(alpha: 0.09);
    final edge = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final petal = Path()
      ..moveTo(0, 0)
      ..cubicTo(length * 0.42, -length * 0.3, length * 0.3, -length, 0, -length)
      ..cubicTo(-length * 0.3, -length, -length * 0.42, -length * 0.3, 0, 0);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(turn * math.pi);
    for (var i = 0; i < 8; i++) {
      canvas
        ..drawPath(petal, fill)
        ..drawPath(petal, edge)
        ..rotate(math.pi / 4);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PetalPainter old) =>
      old.color != color || old.seed != seed;
}

/// Bloom with a booking card on top, for onboarding and sign-in.
class BookingArt extends StatelessWidget {
  const BookingArt({super.key});

  @override
  Widget build(BuildContext context) => PetalArt(
    color: context.colors.primary,
    seed: 4,
    radius: 28,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          width: 270,
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Row(
                spacing: 12,
                children: [
                  const Avatar('Rosa Villar', size: 42),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Nail Art Set', style: context.text.titleLarge),
                        const Text('with Rosa Villar'),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  for (final (time, active) in const [
                    ('10:30', false),
                    ('11:00', true),
                    ('14:30', false),
                  ])
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active ? context.colors.primary : null,
                        border: Border.all(
                          color: active
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                        ),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        time,
                        style: context.text.labelLarge?.copyWith(
                          color: active ? context.colors.onPrimary : null,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
