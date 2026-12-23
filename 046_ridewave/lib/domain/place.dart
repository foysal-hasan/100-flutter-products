import 'package:ridewave/core/core.dart';

enum PlaceKind { home, work, favourite }

/// A point in the city. [x] and [y] are map coordinates from 0 to 1.
class Place extends Entity {
  const Place({
    required this.id,
    required this.name,
    required this.address,
    required this.x,
    required this.y,
    this.kind = PlaceKind.favourite,
  });

  static const pickup = Place(
    id: 'pickup',
    name: 'Current location',
    address: '14 Harbour Street',
    x: 0.3,
    y: 0.6,
  );

  /// Width of the mapped city in kilometres.
  static const _cityKm = 18.0;

  @override
  final String id;
  final String name;
  final String address;
  final double x;
  final double y;
  final PlaceKind kind;

  /// Driving distance along the street grid.
  double distanceTo(Place other) =>
      ((x - other.x).abs() + (y - other.y).abs()) * _cityKm;

  bool sameSpot(Place other) => x == other.x && y == other.y;

  Place copyWith({
    String? id,
    String? name,
    String? address,
    double? x,
    double? y,
    PlaceKind? kind,
  }) => Place(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    x: x ?? this.x,
    y: y ?? this.y,
    kind: kind ?? this.kind,
  );

  @override
  List<Object?> get props => [id, name, address, x, y, kind];
}

/// A searchable address in the city directory.
class Landmark extends Entity {
  const Landmark({required this.place, required this.category});

  final Place place;
  final String category;

  @override
  String get id => place.id;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        '${place.name} ${place.address} $category'.toLowerCase().contains(q);
  }

  @override
  List<Object?> get props => [place, category];
}

/// The street grid every address sits on.
abstract final class CityGrid {
  static const columns = [0.14, 0.3, 0.5, 0.7, 0.88];
  static const rows = [0.12, 0.26, 0.42, 0.6, 0.8];

  /// Snaps a tapped map position to the nearest street corner.
  static (double, double) snap(double x, double y) =>
      (_nearest(columns, x), _nearest(rows, y));

  static double _nearest(List<double> lines, double v) =>
      lines.reduce((a, b) => (a - v).abs() <= (b - v).abs() ? a : b);

  /// Length in kilometres of a trip visiting [points] in order.
  static double length(List<Place> points) {
    var km = 0.0;
    for (var i = 1; i < points.length; i++) {
      km += points[i - 1].distanceTo(points[i]);
    }
    return km;
  }
}
