import 'dart:math';

const _rad = pi / 180;

double sinDeg(double d) => sin(d * _rad);
double cosDeg(double d) => cos(d * _rad);

/// Brings an angle into 0 to 360 degrees.
double wrapDegrees(double degrees) => (degrees % 360 + 360) % 360;

/// Equatorial position for the epoch J2000: right ascension and declination in
/// degrees. [distance] is in astronomical units, or kilometres for the Moon.
typedef Equatorial = ({double ra, double dec, double distance});

/// Position in the local sky in degrees. Azimuth runs from north over east.
typedef Horizontal = ({double altitude, double azimuth});

/// Days since the epoch J2000 (1 January 2000, 12:00 UTC).
double daysSinceJ2000(DateTime time) =>
    time.toUtc().difference(DateTime.utc(2000, 1, 1, 12)).inMilliseconds /
    Duration.millisecondsPerDay;

/// Local sidereal time in degrees. [longitude] is positive to the east.
double siderealTime(DateTime time, double longitude) => wrapDegrees(
  280.46061837 + 360.98564736629 * daysSinceJ2000(time) + longitude,
);

Horizontal toHorizontal(
  double ra,
  double dec,
  DateTime time, {
  required double latitude,
  required double longitude,
}) {
  final hourAngle = siderealTime(time, longitude) - ra;
  final sinAlt =
      sinDeg(latitude) * sinDeg(dec) +
      cosDeg(latitude) * cosDeg(dec) * cosDeg(hourAngle);
  final altitude = asin(sinAlt.clamp(-1.0, 1.0)) / _rad;
  final azimuth =
      atan2(
        -cosDeg(dec) * sinDeg(hourAngle),
        sinDeg(dec) * cosDeg(latitude) -
            cosDeg(dec) * sinDeg(latitude) * cosDeg(hourAngle),
      ) /
      _rad;
  return (altitude: altitude, azimuth: wrapDegrees(azimuth));
}

/// Angle between two sky positions in degrees.
double separation(Equatorial a, Equatorial b) {
  final cosine =
      sinDeg(a.dec) * sinDeg(b.dec) +
      cosDeg(a.dec) * cosDeg(b.dec) * cosDeg(a.ra - b.ra);
  return acos(cosine.clamp(-1.0, 1.0)) / _rad;
}

/// Point on the plane of the Milky Way at galactic [longitude] in degrees;
/// zero is the centre of the galaxy.
Equatorial milkyWayAt(double longitude) {
  const poleRa = 192.859, poleDec = 27.128, offset = 122.932;
  final angle = offset - longitude;
  return (
    ra: wrapDegrees(
      poleRa + atan2(sinDeg(angle), -sinDeg(poleDec) * cosDeg(angle)) / _rad,
    ),
    dec: asin(cosDeg(poleDec) * cosDeg(angle)) / _rad,
    distance: 0,
  );
}

const _obliquity = 23.43928;

/// Converts ecliptic coordinates in degrees.
Equatorial fromEcliptic(double longitude, double latitude, double distance) {
  final x = cosDeg(latitude) * cosDeg(longitude);
  final y = cosDeg(latitude) * sinDeg(longitude);
  final z = sinDeg(latitude);
  final yq = y * cosDeg(_obliquity) - z * sinDeg(_obliquity);
  final zq = y * sinDeg(_obliquity) + z * cosDeg(_obliquity);
  return (
    ra: wrapDegrees(atan2(yq, x) / _rad),
    dec: asin(zq.clamp(-1.0, 1.0)) / _rad,
    distance: distance,
  );
}

/// Ecliptic longitude of the Sun, good to about 0.01 degrees.
double sunLongitude(DateTime time) {
  final d = daysSinceJ2000(time);
  final anomaly = 357.529 + 0.98560028 * d;
  return wrapDegrees(
    280.459 +
        0.98564736 * d +
        1.915 * sinDeg(anomaly) +
        0.020 * sinDeg(2 * anomaly),
  );
}

Equatorial sunPosition(DateTime time) {
  final anomaly = 357.529 + 0.98560028 * daysSinceJ2000(time);
  return fromEcliptic(
    sunLongitude(time),
    0,
    1.00014 - 0.01671 * cosDeg(anomaly) - 0.00014 * cosDeg(2 * anomaly),
  );
}

/// Ecliptic longitude and latitude of the Moon, good to about 0.3 degrees.
({double longitude, double latitude}) moonEcliptic(DateTime time) {
  final t = daysSinceJ2000(time) / 36525;
  return (
    longitude: wrapDegrees(
      218.32 +
          481267.881 * t +
          6.29 * sinDeg(135.0 + 477198.87 * t) -
          1.27 * sinDeg(259.3 - 413335.36 * t) +
          0.66 * sinDeg(235.7 + 890534.22 * t) +
          0.21 * sinDeg(269.9 + 954397.74 * t) -
          0.19 * sinDeg(357.5 + 35999.05 * t) -
          0.11 * sinDeg(186.5 + 966404.03 * t),
    ),
    latitude:
        5.13 * sinDeg(93.3 + 483202.02 * t) +
        0.28 * sinDeg(228.2 + 960400.89 * t) -
        0.28 * sinDeg(318.3 + 6003.15 * t) -
        0.17 * sinDeg(217.6 - 407332.21 * t),
  );
}

/// Geocentric Moon position with its distance in kilometres.
Equatorial moonPosition(DateTime time) {
  final t = daysSinceJ2000(time) / 36525;
  final parallax =
      0.9508 +
      0.0518 * cosDeg(135.0 + 477198.87 * t) +
      0.0095 * cosDeg(259.3 - 413335.36 * t) +
      0.0078 * cosDeg(235.7 + 890534.22 * t) +
      0.0028 * cosDeg(269.9 + 954397.74 * t);
  final e = moonEcliptic(time);
  return fromEcliptic(e.longitude, e.latitude, 6378.14 / sinDeg(parallax));
}
