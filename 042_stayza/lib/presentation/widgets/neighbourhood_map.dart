import 'dart:math' as math;

import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';

/// Schematic area map. The home is somewhere inside the circle.
class NeighbourhoodMap extends StatelessWidget {
  const NeighbourhoodMap({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Approximate area in ${listing.place}',
    child: SizedBox(
      height: 190,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: CustomPaint(
          painter: _MapPainter(
            seed: listing.id.hashCode,
            pin: context.colors.primary,
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
          child: Center(
            child: CircleAvatar(
              radius: 20,
              backgroundColor: context.colors.primary,
              child: Icon(Icons.home_rounded, color: context.colors.onPrimary),
            ),
          ),
        ),
      ),
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.seed,
    required this.pin,
    required this.isDark,
  });

  final int seed;
  final Color pin;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final land = isDark ? const Color(0xFF23272E) : const Color(0xFFF0EDE6);
    final road = isDark ? const Color(0xFF3A404A) : Colors.white;
    final park = isDark ? const Color(0xFF274034) : const Color(0xFFCFE6C8);
    final water = isDark ? const Color(0xFF21405A) : const Color(0xFFB5D9EC);
    canvas.drawRect(Offset.zero & size, Paint()..color = land);
    for (var i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            random.nextDouble() * size.width * 0.8,
            random.nextDouble() * size.height * 0.7,
            size.width * (0.14 + random.nextDouble() * 0.16),
            size.height * (0.2 + random.nextDouble() * 0.2),
          ),
          const Radius.circular(10),
        ),
        Paint()..color = park,
      );
    }
    final bend = size.height * (0.1 + random.nextDouble() * 0.25);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.78)
        ..cubicTo(
          size.width * 0.3,
          size.height * 0.78 - bend,
          size.width * 0.6,
          size.height * 0.7 + bend,
          size.width,
          size.height * 0.74,
        ),
      Paint()
        ..color = water
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * 0.16,
    );
    final roads = Paint()
      ..color = road
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      roads.strokeWidth = i.isEven ? 7 : 4;
      final x = size.width * (i + random.nextDouble()) / 7;
      final slant = (random.nextDouble() - 0.5) * 60;
      canvas.drawLine(Offset(x, 0), Offset(x + slant, size.height), roads);
    }
    for (var i = 0; i < 4; i++) {
      roads.strokeWidth = i.isEven ? 7 : 4;
      final y = size.height * (i + random.nextDouble()) / 4;
      final slant = (random.nextDouble() - 0.5) * 40;
      canvas.drawLine(Offset(0, y), Offset(size.width, y + slant), roads);
    }
    final center = size.center(Offset.zero);
    canvas
      ..drawCircle(center, 58, Paint()..color = pin.withValues(alpha: 0.16))
      ..drawCircle(
        center,
        58,
        Paint()
          ..color = pin.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.seed != seed || old.pin != pin || old.isDark != isDark;
}
