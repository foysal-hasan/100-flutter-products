import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import 'city_painter.dart';
import 'route_painter.dart';

/// Painted city with an optional route, car, search pulse and tappable corners.
class CityMap extends StatelessWidget {
  const CityMap({
    super.key,
    this.route = const [],
    this.pins = const [],
    this.car,
    this.approaching = false,
    this.pulse,
    this.onTap,
  });

  /// Pickup, stops and destination in driving order.
  final List<Place> route;

  /// Extra labelled places.
  final List<Place> pins;

  /// Car position along the route, or along the approach road.
  final double? car;
  final bool approaching;

  /// Progress of the ripple around the pickup.
  final double? pulse;

  /// Receives the tapped position snapped to a street corner.
  final void Function(double x, double y)? onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => GestureDetector(
      onTapUp: onTap == null
          ? null
          : (details) {
              final (x, y) = CityGrid.snap(
                details.localPosition.dx / box.maxWidth,
                details.localPosition.dy / box.maxHeight,
              );
              onTap!(x, y);
            },
      child: ClipRect(
        child: CustomPaint(
          size: Size(box.maxWidth, box.maxHeight),
          painter: CityPainter(
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
          foregroundPainter: RoutePainter(
            route: route,
            pins: pins,
            car: car,
            approaching: approaching,
            pulse: pulse,
            accent: context.colors.tertiary,
            ink: context.colors.onSurface,
            paper: context.colors.surfaceContainerLowest,
            label: context.text.labelMedium!,
          ),
        ),
      ),
    ),
  );
}
