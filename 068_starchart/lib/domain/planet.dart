import 'package:starchart/core/core.dart';

import 'astronomy.dart';
import 'orbits.dart';
import 'target.dart';

class Planet extends Entity implements SkyTarget {
  const Planet({
    required this.id,
    required this.name,
    required this.tagline,
    required this.color,
    required this.bandColor,
    required this.hasRings,
    required this.isBanded,
    required this.gravity,
    required this.distanceAu,
    required this.diameterKm,
    required this.dayHours,
    required this.yearDays,
    required this.moons,
    required this.temperature,
    required this.tilt,
    required this.escapeVelocity,
    required this.facts,
    required this.howToSee,
  });

  @override
  final String id;
  final String name;
  final String tagline;
  final int color;
  final int bandColor;
  final bool hasRings;
  final bool isBanded;

  /// Surface gravity in m/s2.
  final double gravity;

  /// Average distance from the Sun.
  final double distanceAu;
  final int diameterKm;

  /// Solar day, from noon to noon.
  final double dayHours;
  final double yearDays;
  final int moons;

  /// Average in degrees Celsius.
  final int temperature;

  /// Tilt of the axis in degrees; above 90 the planet spins backwards.
  final double tilt;

  /// In km/s.
  final double escapeVelocity;
  final List<String> facts;
  final String howToSee;

  bool get isEarth => id == 'earth';

  /// What a scale calibrated on Earth would read here.
  double weightOf(double earthWeight) => earthWeight * gravity / 9.81;

  /// Minutes sunlight needs to reach the planet.
  double get lightMinutes => distanceAu * 8.317;

  /// Age in years of this planet for someone born on [birth].
  double ageOf(DateTime birth, DateTime now) =>
      now.difference(birth).inDays / yearDays;

  /// Next time [birth] comes round in years of this planet.
  DateTime nextBirthday(DateTime birth, DateTime now) {
    final years = ageOf(birth, now).floor() + 1;
    return birth.add(Duration(hours: (years * yearDays * 24).round()));
  }

  @override
  String get targetId => 'planet:$id';
  @override
  String get title => name;
  @override
  String get subtitle => tagline;
  @override
  TargetKind get kind => TargetKind.planet;
  @override
  double get riseAltitude => -0.567;
  @override
  Equatorial positionAt(DateTime time) => planetPosition(id, time);
  @override
  double magnitudeAt(DateTime time) => planetMagnitude(id, time);

  @override
  List<Object?> get props => [id, name, gravity, distanceAu, moons, facts];
}
