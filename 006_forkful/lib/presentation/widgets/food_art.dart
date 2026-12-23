import 'dart:math' as math;

import 'package:forkful/core/core.dart';

import 'food_shapes.dart';

/// Vector illustration of a dish on a tinted backdrop.
class FoodArt extends StatelessWidget {
  const FoodArt(
    this.kind, {
    super.key,
    required this.color,
    this.radius = 0,
    this.scale = 0.82,
    this.alignment = Alignment.center,
    this.sides = const [],
    this.child,
  });

  /// One of the keys used by the menu, for example `pizza`.
  final String kind;
  final Color color;
  final double radius;

  /// Size of the dish relative to the shortest side.
  final double scale;
  final Alignment alignment;

  /// Smaller dishes drawn left and right of the main one on wide banners.
  final List<String> sides;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _FoodPainter(
        kind,
        color,
        scale,
        alignment,
        sides,
        Theme.of(context).brightness == Brightness.dark,
      ),
      child: child ?? const SizedBox.expand(),
    ),
  );
}

class _FoodPainter extends CustomPainter {
  const _FoodPainter(
    this.kind,
    this.color,
    this.scale,
    this.alignment,
    this.sides,
    this.dark,
  );

  final String kind;
  final Color color;
  final double scale;
  final Alignment alignment;
  final List<String> sides;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final hsl = HSLColor.fromColor(color);
    final tint = hsl
        .withSaturation((hsl.saturation * 0.8).clamp(0.0, 1.0))
        .withLightness(dark ? 0.22 : 0.86)
        .toColor();
    final ring = hsl
        .withSaturation((hsl.saturation * 0.85).clamp(0.0, 1.0))
        .withLightness(dark ? 0.28 : 0.79)
        .toColor();
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = tint);
    final side = size.shortestSide * scale;
    final center = alignment.alongSize(
      Size(math.max(0, size.width - side), math.max(0, size.height - side)),
    );
    final middle = center + Offset(side / 2, side / 2);
    canvas.drawCircle(middle, side * 0.78, Paint()..color = ring);
    if (size.width > size.height * 1.7) {
      for (final (i, dish) in sides.take(2).indexed) {
        final small = side * 0.66;
        final offset = side * 1.02 * (i == 0 ? -1 : 1);
        _dish(
          canvas,
          dish,
          middle + Offset(offset - small / 2, side * 0.08 - small / 2),
          small,
        );
      }
    }
    _dish(canvas, kind, center, side);
  }

  void _dish(Canvas canvas, String dish, Offset origin, double side) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(side / 100);
    FoodShapes(canvas).draw(dish);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FoodPainter old) =>
      old.kind != kind || old.color != color || old.dark != dark;
}
