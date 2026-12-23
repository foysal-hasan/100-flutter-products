import 'dart:math';

import 'astronomy.dart';

/// Mean length of a lunar month in days.
const synodicMonth = 29.530588853;

/// Phase of the Moon from the angle between Moon and Sun. Phase times are good
/// to about an hour.
class MoonPhase {
  MoonPhase(this.date) : fraction = _elongation(date) / 360;

  final DateTime date;

  /// 0 at new moon, 0.5 at full moon.
  final double fraction;

  static double _elongation(DateTime t) =>
      (moonEcliptic(t).longitude - sunLongitude(t) + 360) % 360;

  /// Approximate days since new moon.
  double get age => fraction * synodicMonth;

  /// Illuminated part of the disc, 0 to 1.
  double get illumination => (1 - cos(2 * pi * fraction)) / 2;

  bool get isWaxing => fraction < 0.5;

  String get name => const [
    'New Moon',
    'Waxing Crescent',
    'First Quarter',
    'Waxing Gibbous',
    'Full Moon',
    'Waning Gibbous',
    'Last Quarter',
    'Waning Crescent',
  ][(fraction * 8).round() % 8];

  DateTime get nextFull => next(0.5);
  DateTime get nextNew => next(0);

  /// First moment after [date] when the phase reaches [target], 0 to 1.
  DateTime next(double target) {
    var ahead = (target - fraction) % 1;
    if (ahead < 1e-4) ahead += 1;
    var time = date.toUtc().add(_days(ahead * synodicMonth));
    for (var i = 0; i < 6; i++) {
      var error = (_elongation(time) / 360 - target) % 1;
      if (error > 0.5) error -= 1;
      time = time.subtract(_days(error * synodicMonth));
    }
    return time;
  }

  static Duration _days(double days) =>
      Duration(seconds: (days * Duration.secondsPerDay).round());
}
