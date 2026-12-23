import 'dart:math' as math;

import 'package:skycast/core/core.dart';

import 'weather.dart';

/// Sunrise and sunset in minutes after local midnight.
class SunTimes extends Equatable {
  const SunTimes({
    required this.sunrise,
    required this.sunset,
    this.isPolarDay = false,
    this.isPolarNight = false,
  });

  /// Accurate to a few minutes, which is enough for planning.
  factory SunTimes.of(City city, DateTime date) {
    final day =
        DateTime.utc(
          date.year,
          date.month,
          date.day,
        ).difference(DateTime.utc(date.year)).inDays +
        1;
    final b = 2 * math.pi * (day - 81) / 364;
    final equationOfTime =
        9.87 * math.sin(2 * b) - 7.53 * math.cos(b) - 1.5 * math.sin(b);
    final declination =
        -23.44 * math.pi / 180 * math.cos(2 * math.pi / 365 * (day + 10));
    final phi = city.latitude * math.pi / 180;
    final cosine =
        (math.sin(-0.833 * math.pi / 180) -
            math.sin(phi) * math.sin(declination)) /
        (math.cos(phi) * math.cos(declination));
    final noon = 720 - 4 * city.longitude - equationOfTime + city.offsetMinutes;
    if (cosine <= -1) {
      return const SunTimes(sunrise: 0, sunset: 1440, isPolarDay: true);
    }
    if (cosine >= 1) {
      final at = noon.round();
      return SunTimes(sunrise: at, sunset: at, isPolarNight: true);
    }
    final half = math.acos(cosine) * 720 / math.pi;
    return SunTimes(
      sunrise: (noon - half).round(),
      sunset: (noon + half).round(),
    );
  }

  final int sunrise;
  final int sunset;
  final bool isPolarDay;
  final bool isPolarNight;

  Duration get dayLength => Duration(minutes: sunset - sunrise);

  bool isDaylight(DateTime local) {
    final minute = local.hour * 60 + local.minute;
    return minute >= sunrise && minute < sunset;
  }

  /// Part of the day that has passed, clamped to 0 and 1.
  double progress(DateTime local) {
    if (sunset <= sunrise) return 0;
    final minute = local.hour * 60 + local.minute;
    return ((minute - sunrise) / (sunset - sunrise)).clamp(0, 1);
  }

  static DateTime at(DateTime date, int minute) =>
      DateTime(date.year, date.month, date.day, 0, minute);

  @override
  List<Object?> get props => [sunrise, sunset, isPolarDay, isPolarNight];
}

class MoonPhase {
  const MoonPhase(this.age);

  factory MoonPhase.on(DateTime date) {
    final days =
        DateTime.utc(
          date.year,
          date.month,
          date.day,
          12,
        ).difference(DateTime.utc(2000, 1, 6, 18, 14)).inMinutes /
        1440;
    return MoonPhase(days % month);
  }

  static const month = 29.530588;

  /// Days since the new moon.
  final double age;

  /// Lit part of the disc, 0 to 1.
  double get illumination => (1 - math.cos(2 * math.pi * age / month)) / 2;

  bool get isWaxing => age < month / 2;

  String get name => const [
    'New moon',
    'Waxing crescent',
    'First quarter',
    'Waxing gibbous',
    'Full moon',
    'Waning gibbous',
    'Last quarter',
    'Waning crescent',
  ][(age / month * 8).round() % 8];
}
