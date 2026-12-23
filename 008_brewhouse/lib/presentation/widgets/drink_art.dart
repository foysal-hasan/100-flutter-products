import 'dart:math' as math;

import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../../domain/menu_item.dart';

part 'drink_painter.dart';
part 'bakery_painter.dart';

/// Picture of a menu item. Drinks show their layers in a glass and react to
/// size, milk and extra shots.
class ItemArt extends StatelessWidget {
  const ItemArt(
    this.item, {
    super.key,
    this.config = const DrinkConfig(),
    this.radius = 0,
    this.scale = 0.78,
    this.child,
  });

  final MenuItem item;
  final DrinkConfig config;
  final double radius;
  final double scale;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ArtPanel(
    art: item.art,
    color: Color(item.color),
    config: config,
    radius: radius,
    scale: scale,
    child: child,
  );
}

class ArtPanel extends StatelessWidget {
  const ArtPanel({
    super.key,
    required this.art,
    required this.color,
    this.config = const DrinkConfig(),
    this.radius = 0,
    this.scale = 0.78,
    this.child,
  });

  final String art;
  final Color color;
  final DrinkConfig config;
  final double radius;

  /// Size of the drawing relative to the shortest side.
  final double scale;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: TweenAnimationBuilder<double>(
      tween: Tween(
        end: switch (config.size) {
          CupSize.small => 0.82,
          CupSize.medium => 0.92,
          CupSize.large => 1.02,
        },
      ),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, size, child) => CustomPaint(
        painter: _ArtPainter(
          art: art,
          color: color,
          config: config,
          scale: scale * size,
          dark: Theme.of(context).brightness == Brightness.dark,
        ),
        child: child,
      ),
      child: child ?? const SizedBox.expand(),
    ),
  );
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter({
    required this.art,
    required this.color,
    required this.config,
    required this.scale,
    required this.dark,
  });

  final String art;
  final Color color;
  final DrinkConfig config;
  final double scale;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final hsl = HSLColor.fromColor(color);
    Color shade(double lightness) => hsl
        .withSaturation((hsl.saturation * 0.75).clamp(0.0, 1.0))
        .withLightness(lightness)
        .toColor();
    final side = size.shortestSide * scale;
    final center = size.center(Offset.zero);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = shade(dark ? 0.2 : 0.87))
      ..drawCircle(
        center + Offset(0, side * 0.12),
        side * 0.62,
        Paint()..color = shade(dark ? 0.26 : 0.8),
      )
      ..translate(center.dx - side / 2, center.dy - side / 2)
      ..scale(side / 100);
    if (!_BakeryPainter(canvas).draw(art)) {
      _DrinkPainter(canvas, config).draw(art);
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.art != art ||
      old.color != color ||
      old.config != config ||
      old.scale != scale ||
      old.dark != dark;
}

Paint _fill(int color) => Paint()..color = Color(color);

Paint _stroke(int color, double width) => Paint()
  ..color = Color(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;
