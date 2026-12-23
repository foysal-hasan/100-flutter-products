import 'dart:math' as math;

import 'city.dart';

/// Position of the sun and daylight, from the NOAA low-accuracy formulas.
/// Times are good to about two minutes away from the poles.
class SunDay {
  const SunDay._({this.sunrise, this.sunset, required this.daylight});

  /// UTC instants; null during polar day and polar night.
  final DateTime? sunrise;
  final DateTime? sunset;
  final Duration daylight;

  bool get isPolarDay => sunrise == null && daylight > Duration.zero;
  bool get isPolarNight => sunrise == null && daylight == Duration.zero;

  /// Daylight on the calendar day [localDate] in [city].
  factory SunDay.of(City city, DateTime localDate) {
    final midnight = DateTime.utc(
      localDate.year,
      localDate.month,
      localDate.day,
    );
    final sun = _Sun(midnight.add(const Duration(hours: 12)));
    final latitude = _radians(city.latitude);
    final cosHour =
        math.cos(_radians(90.833)) /
            (math.cos(latitude) * math.cos(sun.declination)) -
        math.tan(latitude) * math.tan(sun.declination);
    if (cosHour <= -1) return const SunDay._(daylight: Duration(hours: 24));
    if (cosHour >= 1) return const SunDay._(daylight: Duration.zero);
    final half = math.acos(cosHour) * 180 / math.pi * 4;
    final noon = 720 - 4 * city.longitude - sun.equationOfTime;
    DateTime at(double minutes) =>
        midnight.add(Duration(seconds: (minutes * 60).round()));
    return SunDay._(
      sunrise: at(noon - half),
      sunset: at(noon + half),
      daylight: Duration(seconds: (half * 120).round()),
    );
  }
}

/// Whether the sun is above the horizon in [city].
bool isDaylight(City city, DateTime utc) =>
    SunPoint.at(utc).altitudeAt(city.latitude, city.longitude) >
    -_radians(0.833);

/// The place on Earth where the sun is overhead.
class SunPoint {
  const SunPoint(this._latitude, this._longitude);

  factory SunPoint.at(DateTime utc) {
    final sun = _Sun(utc);
    final minutes = utc.hour * 60 + utc.minute + utc.second / 60;
    return SunPoint(
      sun.declination,
      _radians((720 - sun.equationOfTime - minutes) / 4),
    );
  }

  final double _latitude;
  final double _longitude;

  double get latitude => _latitude * 180 / math.pi;
  double get longitude => _longitude * 180 / math.pi;

  /// Altitude of the sun in radians, seen from the given degrees.
  double altitudeAt(double latitude, double longitude) {
    final lat = _radians(latitude);
    return math.asin(
      math.sin(lat) * math.sin(_latitude) +
          math.cos(lat) *
              math.cos(_latitude) *
              math.cos(_radians(longitude) - _longitude),
    );
  }
}

class _Sun {
  factory _Sun(DateTime utc) {
    final day =
        utc.difference(DateTime.utc(utc.year)).inMinutes /
        Duration.minutesPerDay;
    final g = 2 * math.pi / 365 * (day - 0.5);
    return _Sun._(
      0.006918 -
          0.399912 * math.cos(g) +
          0.070257 * math.sin(g) -
          0.006758 * math.cos(2 * g) +
          0.000907 * math.sin(2 * g) -
          0.002697 * math.cos(3 * g) +
          0.00148 * math.sin(3 * g),
      229.18 *
          (0.000075 +
              0.001868 * math.cos(g) -
              0.032077 * math.sin(g) -
              0.014615 * math.cos(2 * g) -
              0.040849 * math.sin(2 * g)),
    );
  }

  const _Sun._(this.declination, this.equationOfTime);

  /// Radians.
  final double declination;

  /// Minutes.
  final double equationOfTime;
}

double _radians(double degrees) => degrees * math.pi / 180;
