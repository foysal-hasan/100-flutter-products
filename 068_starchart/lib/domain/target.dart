import 'astronomy.dart';

enum TargetKind {
  planet('Planet'),
  moon('Moon'),
  constellation('Constellation'),
  star('Star'),
  deepSky('Deep sky');

  const TargetKind(this.label);
  final String label;
}

/// Anything that can be looked up, planned and logged.
abstract interface class SkyTarget {
  /// Unique across all kinds, for example `planet:mars`.
  String get targetId;
  String get title;
  String get subtitle;
  TargetKind get kind;
  Equatorial positionAt(DateTime time);

  /// Smaller is brighter; the naked eye reaches about 6.
  double magnitudeAt(DateTime time);

  /// Altitude at which it appears on the horizon, allowing for refraction.
  double get riseAltitude;
}

class MoonTarget implements SkyTarget {
  const MoonTarget();

  @override
  String get targetId => 'moon:moon';
  @override
  String get title => 'Moon';
  @override
  String get subtitle => 'Our nearest neighbour';
  @override
  TargetKind get kind => TargetKind.moon;
  @override
  double get riseAltitude => 0.125;
  @override
  Equatorial positionAt(DateTime time) => moonPosition(time);
  @override
  double magnitudeAt(DateTime time) => -10;
}
