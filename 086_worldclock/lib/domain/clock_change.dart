import 'city.dart';

/// A moment when a city's clocks move.
class ClockChange {
  const ClockChange({
    required this.city,
    required this.at,
    required this.shiftMinutes,
  });

  final City city;

  /// UTC instant of the change.
  final DateTime at;

  /// Positive when clocks move forward.
  final int shiftMinutes;

  bool get isForward => shiftMinutes > 0;

  /// Wall-clock time just before the change, rounded to the hour it strikes.
  DateTime get wallBefore =>
      at.add(Duration(minutes: city.offsetAt(at) - shiftMinutes));

  DateTime get wallAfter => city.timeAt(at);
}

/// First clock change in [city] after [after], or null when it has none.
ClockChange? nextClockChange(City city, DateTime after) {
  if (city.dst == DstRule.none) return null;
  var low = after.toUtc();
  final start = city.offsetAt(low);
  var high = low;
  for (var day = 0; day < 370; day++) {
    high = high.add(const Duration(days: 1));
    if (city.offsetAt(high) != start) break;
    low = high;
  }
  if (city.offsetAt(high) == start) return null;
  while (high.difference(low) > const Duration(seconds: 1)) {
    final middle = low.add(high.difference(low) ~/ 2);
    city.offsetAt(middle) == start ? low = middle : high = middle;
  }
  final at = DateTime.utc(high.year, high.month, high.day, high.hour);
  return ClockChange(
    city: city,
    at: at,
    shiftMinutes: city.offsetAt(at) - start,
  );
}

/// Upcoming changes for [cities], soonest first.
List<ClockChange> upcomingChanges(Iterable<City> cities, DateTime after) =>
    [for (final city in cities) ?nextClockChange(city, after)]
      ..sort((a, b) => a.at.compareTo(b.at));
