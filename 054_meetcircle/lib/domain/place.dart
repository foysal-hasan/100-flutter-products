import 'dart:math' as math;

import 'package:meetcircle/core/core.dart';

/// Venue on the city grid. Coordinates are kilometres from the city centre,
/// east and south positive.
class Place extends Equatable {
  const Place({
    required this.name,
    required this.address,
    required this.x,
    required this.y,
  });

  final String name;
  final String address;
  final double x;
  final double y;

  double distanceTo(Area area) =>
      math.sqrt(math.pow(x - area.x, 2) + math.pow(y - area.y, 2));

  @override
  List<Object?> get props => [name, address, x, y];
}

/// Neighbourhoods a member can call home.
enum Area {
  harbour('Harbour', 2.4, 2.2),
  oldTown('Old Town', 0.2, -0.3),
  canal('Canal Side', -2.1, 0.9),
  heights('North Heights', 0.8, -3.1),
  gardens('Linden Gardens', -1.4, -2.0);

  const Area(this.label, this.x, this.y);

  final String label;
  final double x;
  final double y;
}

const _kmPerMile = 1.609344;

/// `850 m`, `2.4 km` or `1.5 mi`.
String distanceLabel(double km, {required bool isMetric}) {
  if (!isMetric) return '${(km / _kmPerMile).toStringAsFixed(1)} mi';
  return km < 1 ? '${(km * 20).round() * 50} m' : '${km.toStringAsFixed(1)} km';
}
