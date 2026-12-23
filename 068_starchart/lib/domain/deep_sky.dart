import 'package:starchart/core/core.dart';

import 'astronomy.dart';
import 'target.dart';

enum DeepSkyType {
  galaxy('Galaxy'),
  nebula('Nebula'),
  planetaryNebula('Planetary nebula'),
  openCluster('Open cluster'),
  globularCluster('Globular cluster');

  const DeepSkyType(this.label);
  final String label;
}

enum Instrument {
  eyes('Naked eye'),
  binoculars('Binoculars'),
  telescope('Telescope');

  const Instrument(this.label);
  final String label;
}

class DeepSkyObject extends Entity implements SkyTarget {
  const DeepSkyObject({
    required this.id,
    required this.name,
    required this.catalogue,
    required this.type,
    required this.constellation,
    required this.ra,
    required this.dec,
    required this.magnitude,
    required this.distance,
    required this.instrument,
    required this.description,
  });

  @override
  final String id;
  final String name;

  /// Catalogue number, for example `M31`.
  final String catalogue;
  final DeepSkyType type;
  final String constellation;
  final double ra;
  final double dec;
  final double magnitude;

  /// Readable distance, for example `2.5 million light years`.
  final String distance;

  /// Smallest instrument that shows it well.
  final Instrument instrument;
  final String description;

  @override
  String get targetId => 'deep:$id';
  @override
  String get title => name;
  @override
  String get subtitle => '$catalogue, ${type.label.toLowerCase()}';
  @override
  TargetKind get kind => TargetKind.deepSky;
  @override
  double get riseAltitude => -0.567;
  @override
  Equatorial positionAt(DateTime time) => (ra: ra, dec: dec, distance: 0);
  @override
  double magnitudeAt(DateTime time) => magnitude;

  @override
  List<Object?> get props => [id, name, type, ra, dec, magnitude];
}
