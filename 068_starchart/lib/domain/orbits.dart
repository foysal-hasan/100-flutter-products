import 'dart:math';

import 'astronomy.dart';

const _rad = pi / 180;

/// Keplerian elements at J2000 and their change per century: semi-major axis,
/// eccentricity, inclination, mean longitude, longitude of perihelion and of
/// the ascending node. Source: JPL approximate positions, valid 1800 to 2050.
const _elements = <String, (List<double>, List<double>)>{
  'mercury': (
    [0.38709927, 0.20563593, 7.00497902, 252.2503235, 77.45779628, 48.33076593],
    [
      0.00000037,
      0.00001906,
      -0.00594749,
      149472.67411175,
      0.16047689,
      -0.12534081,
    ],
  ),
  'venus': (
    [
      0.72333566,
      0.00677672,
      3.39467605,
      181.9790995,
      131.60246718,
      76.67984255,
    ],
    [
      0.0000039,
      -0.00004107,
      -0.0007889,
      58517.81538729,
      0.00268329,
      -0.27769418,
    ],
  ),
  'earth': (
    [1.00000261, 0.01671123, -0.00001531, 100.46457166, 102.93768193, 0],
    [0.00000562, -0.00004392, -0.01294668, 35999.37244981, 0.32327364, 0],
  ),
  'mars': (
    [1.52371034, 0.0933941, 1.84969142, -4.55343205, -23.94362959, 49.55953891],
    [
      0.00001847,
      0.00007882,
      -0.00813131,
      19140.30268499,
      0.44441088,
      -0.29257343,
    ],
  ),
  'jupiter': (
    [5.202887, 0.04838624, 1.30439695, 34.39644051, 14.72847983, 100.47390909],
    [
      -0.00011607,
      -0.00013253,
      -0.00183714,
      3034.74612775,
      0.21252668,
      0.20469106,
    ],
  ),
  'saturn': (
    [
      9.53667594,
      0.05386179,
      2.48599187,
      49.95424423,
      92.59887831,
      113.66242448,
    ],
    [
      -0.0012506,
      -0.00050991,
      0.00193609,
      1222.49362201,
      -0.41897216,
      -0.28867794,
    ],
  ),
  'uranus': (
    [
      19.18916464,
      0.04725744,
      0.77263783,
      313.23810451,
      170.9542763,
      74.01692503,
    ],
    [
      -0.00196176,
      -0.00004397,
      -0.00242939,
      428.48202785,
      0.40805281,
      0.04240589,
    ],
  ),
  'neptune': (
    [
      30.06992276,
      0.00859048,
      1.77004347,
      -55.12002969,
      44.96476227,
      131.78422574,
    ],
    [
      0.00026291,
      0.00005105,
      0.00035372,
      218.45945325,
      -0.32241464,
      -0.00508664,
    ],
  ),
};

typedef Vector = ({double x, double y, double z});

double _length(Vector v) => sqrt(v.x * v.x + v.y * v.y + v.z * v.z);

/// Position around the Sun in the plane of the ecliptic, in AU.
Vector heliocentric(String planetId, DateTime time) {
  final (base, rate) = _elements[planetId]!;
  final t = daysSinceJ2000(time) / 36525;
  double e(int i) => base[i] + rate[i] * t;
  final eccentricity = e(1);
  final perihelion = e(4) - e(5);
  final anomaly = (wrapDegrees(e(3) - e(4) + 180) - 180) * _rad;
  var eccentric = anomaly + eccentricity * sin(anomaly);
  for (var i = 0; i < 8; i++) {
    eccentric -=
        (eccentric - eccentricity * sin(eccentric) - anomaly) /
        (1 - eccentricity * cos(eccentric));
  }
  final x = e(0) * (cos(eccentric) - eccentricity);
  final y = e(0) * sqrt(1 - eccentricity * eccentricity) * sin(eccentric);
  final cw = cosDeg(perihelion), sw = sinDeg(perihelion);
  final co = cosDeg(e(5)), so = sinDeg(e(5));
  final ci = cosDeg(e(2)), si = sinDeg(e(2));
  return (
    x: (cw * co - sw * so * ci) * x + (-sw * co - cw * so * ci) * y,
    y: (cw * so + sw * co * ci) * x + (-sw * so + cw * co * ci) * y,
    z: sw * si * x + cw * si * y,
  );
}

/// Position of a planet other than Earth as seen from Earth.
Equatorial planetPosition(String planetId, DateTime time) {
  final p = heliocentric(planetId, time);
  final earth = heliocentric('earth', time);
  final v = (x: p.x - earth.x, y: p.y - earth.y, z: p.z - earth.z);
  final distance = _length(v);
  return fromEcliptic(
    atan2(v.y, v.x) / _rad,
    asin(v.z / distance) / _rad,
    distance,
  );
}

/// Apparent magnitude; smaller is brighter. Saturn is without its rings.
double planetMagnitude(String planetId, DateTime time) {
  final sun = _length(heliocentric(planetId, time));
  final earth = heliocentric('earth', time);
  final r = _length(earth);
  final d = planetPosition(planetId, time).distance;
  final phase =
      acos(((sun * sun + d * d - r * r) / (2 * sun * d)).clamp(-1.0, 1.0)) /
      _rad;
  final base = 5 * log(sun * d) / ln10;
  return base +
      switch (planetId) {
        'mercury' =>
          -0.42 +
              0.038 * phase -
              0.000273 * phase * phase +
              0.000002 * phase * phase * phase,
        'venus' =>
          -4.4 +
              0.0009 * phase +
              0.000239 * phase * phase -
              0.00000065 * phase * phase * phase,
        'mars' => -1.52 + 0.016 * phase,
        'jupiter' => -9.4 + 0.005 * phase,
        'saturn' => -8.88 + 0.044 * phase,
        'uranus' => -7.19,
        _ => -6.87,
      };
}
