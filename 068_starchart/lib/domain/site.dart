import 'package:starchart/core/core.dart';

import 'astronomy.dart';

/// An observing place. Times are shown with its fixed offset from UTC.
class Site extends Entity {
  const Site({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.utcOffsetMinutes,
    this.darkness = 5,
  });

  @override
  final String id;
  final String name;

  /// Degrees, positive to the north.
  final double latitude;

  /// Degrees, positive to the east.
  final double longitude;
  final int utcOffsetMinutes;

  /// Bortle class, 1 for a pristine sky to 9 for an inner city.
  final int darkness;

  /// Faintest star visible to the naked eye here, by Bortle class.
  double get limitingMagnitude =>
      const [7.6, 7.1, 6.6, 6.2, 5.8, 5.4, 5.0, 4.5, 4.0][darkness - 1];

  /// Local clock time. The result only carries fields, not a real time zone.
  DateTime local(DateTime time) =>
      time.toUtc().add(Duration(minutes: utcOffsetMinutes));

  /// The UTC instant of a local clock time.
  DateTime instant(DateTime local) => DateTime.utc(
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute,
  ).subtract(Duration(minutes: utcOffsetMinutes));

  Horizontal look(Equatorial position, DateTime time) => toHorizontal(
    position.ra,
    position.dec,
    time,
    latitude: latitude,
    longitude: longitude,
  );

  /// `38.7 N, 9.1 W`
  String get coordinates =>
      '${latitude.abs().toStringAsFixed(1)} ${latitude < 0 ? 'S' : 'N'}, '
      '${longitude.abs().toStringAsFixed(1)} ${longitude < 0 ? 'W' : 'E'}';

  String get offsetLabel {
    final sign = utcOffsetMinutes < 0 ? '-' : '+';
    final m = utcOffsetMinutes.abs();
    return 'UTC$sign${m ~/ 60}${m % 60 == 0 ? '' : ':${m % 60}'}';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    latitude,
    longitude,
    utcOffsetMinutes,
    darkness,
  ];
}

const _compass = [
  'north',
  'north-east',
  'east',
  'south-east',
  'south',
  'south-west',
  'west',
  'north-west',
];

String compassName(double azimuth) => _compass[(azimuth / 45).round() % 8];
