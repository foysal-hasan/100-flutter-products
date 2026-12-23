import 'dart:math' as math;

enum Zone {
  local('Local', 1),
  national('National', 1.35),
  remote('Remote', 1.9);

  const Zone(this.label, this.factor);

  final String label;

  /// Multiplies the price per kilogram.
  final double factor;
}

/// A place on the fictional map, in kilometres.
class Town {
  const Town(this.name, this.x, this.y);

  final String name;
  final double x;
  final double y;

  double distanceTo(Town other) =>
      math.sqrt(math.pow(x - other.x, 2) + math.pow(y - other.y, 2));
}

const towns = [
  Town('Maple Heights', 250, 300),
  Town('Port Alder', 60, 330),
  Town('Eastbrook', 445, 210),
  Town('Kilnford', 180, 170),
  Town('Westmere', 70, 180),
  Town('Linwood', 330, 385),
  Town('Greenholt', 300, 95),
  Town('Northvale', 150, 50),
  Town('Harrow Bay', 420, 400),
  Town('Stonebridge', 345, 250),
  Town('Coldwater', 460, 60),
];

/// Main sorting centre every parcel passes through.
const sortingHub = Town('Stonebridge hub', 340, 245);

/// Unknown names resolve to the first town, so stale data still renders.
Town townNamed(String name) =>
    towns.firstWhere((t) => t.name == name, orElse: () => towns.first);

Zone zoneBetween(Town from, Town to) => switch (from.distanceTo(to)) {
  < 140 => Zone.local,
  < 270 => Zone.national,
  _ => Zone.remote,
};
