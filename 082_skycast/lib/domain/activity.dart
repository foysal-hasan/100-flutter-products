import 'package:skycast/core/core.dart';

import 'astronomy.dart';
import 'weather.dart';

enum ActivityIcon { run, bike, picnic, stars, laundry, beach, hike, garden }

enum Light {
  any('Any time'),
  day('Daylight'),
  night('After dark');

  const Light(this.label);

  final String label;
}

/// An outdoor plan and the weather it needs.
class Activity extends Entity {
  const Activity({
    required this.id,
    required this.name,
    required this.icon,
    required this.minCelsius,
    required this.maxCelsius,
    required this.maxWindKmh,
    required this.maxRainChance,
    required this.hours,
    this.light = Light.day,
  });

  @override
  final String id;
  final String name;
  final ActivityIcon icon;
  final int minCelsius;
  final int maxCelsius;
  final int maxWindKmh;
  final int maxRainChance;

  /// How long it takes.
  final int hours;
  final Light light;

  /// 0 to 100. The wrong light rules an hour out; other limits reduce it
  /// gradually.
  int score(Hour hour, SunTimes sun) {
    final isDay = sun.isDaylight(hour.time);
    if (light == Light.day && !isDay) return 0;
    if (light == Light.night && isDay) return 0;
    if (hour.sky == Sky.storm) return 0;
    var score = 100.0;
    final t = hour.feelsLike;
    if (t < minCelsius) score -= (minCelsius - t) * 7;
    if (t > maxCelsius) score -= (t - maxCelsius) * 7;
    if (hour.windKmh > maxWindKmh) score -= (hour.windKmh - maxWindKmh) * 3;
    if (hour.rainChance > maxRainChance) {
      score -= (hour.rainChance - maxRainChance) * 1.5;
    }
    // A dark sky needs few clouds.
    if (light == Light.night) {
      score -= switch (hour.sky) {
        Sky.sunny => 0,
        Sky.partly => 25,
        _ => 70,
      };
    }
    return score.clamp(0, 100).round();
  }

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    minCelsius,
    maxCelsius,
    maxWindKmh,
    maxRainChance,
    hours,
    light,
  ];
}

String? activityError(Activity activity) {
  if (activity.name.trim().isEmpty) return 'Give it a name';
  if (activity.minCelsius >= activity.maxCelsius) {
    return 'The warmest limit must be above the coldest';
  }
  return null;
}

/// A stretch of hours long enough for the activity.
class TimeWindow extends Equatable {
  const TimeWindow({
    required this.start,
    required this.hours,
    required this.score,
  });

  final DateTime start;
  final List<Hour> hours;
  final int score;

  DateTime get end =>
      DateTime(start.year, start.month, start.day, start.hour + hours.length);

  @override
  List<Object?> get props => [start, hours, score];
}

String scoreLabel(int score) => switch (score) {
  >= 85 => 'Great',
  >= 65 => 'Good',
  >= 40 => 'Fair',
  _ => 'Poor',
};

/// The best window of each remaining day, scoring at least [minimum]. A window
/// is only as good as its worst hour.
List<TimeWindow> bestWindows(
  Activity activity,
  Forecast forecast,
  City city,
  DateTime local, {
  int minimum = 40,
}) {
  final result = <TimeWindow>[];
  for (final day in forecast.days) {
    if (day.date.isBefore(local.dateOnly)) continue;
    final sun = SunTimes.of(city, day.date);
    TimeWindow? best;
    for (var i = 0; i + activity.hours <= day.hours.length; i++) {
      final hours = day.hours.sublist(i, i + activity.hours);
      if (hours.first.time.isBefore(
        DateTime(local.year, local.month, local.day, local.hour),
      )) {
        continue;
      }
      final score = hours
          .map((h) => activity.score(h, sun))
          .reduce((a, b) => a < b ? a : b);
      if (score >= minimum && (best == null || score > best.score)) {
        best = TimeWindow(start: hours.first.time, hours: hours, score: score);
      }
    }
    if (best != null) result.add(best);
  }
  return result;
}
