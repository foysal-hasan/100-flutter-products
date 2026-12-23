import 'package:trailmark/core/core.dart';

export 'trail_query.dart';

enum Difficulty {
  easy('Easy'),
  moderate('Moderate'),
  hard('Hard');

  const Difficulty(this.label);

  final String label;
}

enum TrailShape {
  loop('Loop'),
  outAndBack('Out and back'),
  oneWay('One way');

  const TrailShape(this.label);

  final String label;
}

enum TrailFeature {
  summit('Summit', Icons.terrain_rounded),
  waterfall('Waterfall', Icons.water_rounded),
  lake('Lake', Icons.pool_rounded),
  coast('Coast', Icons.waves_rounded),
  forest('Forest', Icons.forest_rounded),
  history('History', Icons.fort_rounded),
  family('Family', Icons.family_restroom_rounded),
  dogs('Dogs welcome', Icons.pets_rounded),
  exposed('Exposed', Icons.warning_amber_rounded);

  const TrailFeature(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum WaypointKind {
  water('Water', Icons.water_drop_rounded),
  view('Viewpoint', Icons.landscape_rounded),
  shelter('Shelter', Icons.cabin_rounded),
  hazard('Take care', Icons.warning_amber_rounded),
  food('Food', Icons.local_cafe_rounded),
  junction('Junction', Icons.signpost_rounded);

  const WaypointKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

class Waypoint extends Equatable {
  const Waypoint({required this.km, required this.name, required this.kind});

  final double km;
  final String name;
  final WaypointKind kind;

  @override
  List<Object?> get props => [km, name, kind];
}

enum LengthRange {
  any('Any length', 0, double.infinity),
  short('Under 5 km', 0, 5),
  medium('5 to 12 km', 5, 12),
  long('Over 12 km', 12, double.infinity);

  const LengthRange(this.label, this.min, this.max);

  final String label;
  final double min;
  final double max;

  bool contains(double km) => km >= min && km < max;
}

/// Walking speed on flat ground in km/h.
enum Pace {
  relaxed('Relaxed', 4),
  steady('Steady', 5),
  brisk('Brisk', 6);

  const Pace(this.label, this.kmh);

  final String label;
  final double kmh;
}

class Trail extends Entity {
  const Trail({
    required this.id,
    required this.name,
    required this.region,
    required this.about,
    required this.km,
    required this.difficulty,
    required this.elevation,
    this.shape = TrailShape.loop,
    this.features = const [],
    this.waypoints = const [],
    this.firstMonth = 1,
    this.lastMonth = 12,
    this.trailhead = '',
  });

  @override
  final String id;
  final String name;
  final String region;
  final String about;
  final double km;
  final Difficulty difficulty;
  final TrailShape shape;
  final List<TrailFeature> features;
  final List<Waypoint> waypoints;

  /// Best season, both months included. May wrap around the new year.
  final int firstMonth;
  final int lastMonth;
  final String trailhead;

  /// Altitude in metres at evenly spaced points along the trail.
  final List<double> elevation;

  /// Total climb: the sum of every uphill step.
  double get gain => gainUntil(km);

  double get summit => elevation.fold(0, (top, m) => m > top ? m : top);

  /// Altitude after walking [distance] km.
  double altitudeAt(double distance) {
    if (elevation.isEmpty) return 0;
    if (elevation.length == 1 || km <= 0) return elevation.first;
    final at = (distance / km).clamp(0.0, 1.0) * (elevation.length - 1);
    final i = at.floor().clamp(0, elevation.length - 2);
    return elevation[i] + (elevation[i + 1] - elevation[i]) * (at - i);
  }

  /// Metres climbed during the first [distance] km.
  double gainUntil(double distance) {
    if (elevation.length < 2 || km <= 0) return 0;
    final step = km / (elevation.length - 1);
    var total = 0.0;
    for (var i = 1; i < elevation.length; i++) {
      if ((i - 1) * step >= distance) break;
      final rise = altitudeAt((i * step).clamp(0, distance)) - elevation[i - 1];
      if (rise > 0) total += rise;
    }
    return total;
  }

  /// Average slope of the segment around [distance], as a ratio.
  double gradeAt(double distance) {
    if (elevation.length < 2 || km <= 0) return 0;
    final step = km / (elevation.length - 1);
    final i = (distance / step).floor().clamp(0, elevation.length - 2);
    return (elevation[i + 1] - elevation[i]) / (step * 1000);
  }

  /// Naismith's rule: flat walking time plus one hour per 600 m climbed.
  Duration estimate([Pace pace = Pace.steady]) =>
      Duration(minutes: (km / pace.kmh * 60 + gain / 600 * 60).round());

  bool inSeason(int month) => firstMonth <= lastMonth
      ? month >= firstMonth && month <= lastMonth
      : month >= firstMonth || month <= lastMonth;

  Waypoint? nextWaypoint(double distance) =>
      waypoints.where((w) => w.km > distance).firstOrNull;

  @override
  List<Object?> get props => [
    id,
    name,
    region,
    about,
    km,
    difficulty,
    elevation,
    shape,
    features,
    waypoints,
    firstMonth,
    lastMonth,
    trailhead,
  ];
}
