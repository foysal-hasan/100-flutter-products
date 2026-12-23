import 'package:worldclock/core/core.dart';

/// Daylight-saving calendars supported by the clock.
enum DstRule { none, europe, northAmerica, australia, newZealand }

enum WorldRegion {
  africa('Africa'),
  americas('Americas'),
  asia('Asia'),
  europe('Europe'),
  oceania('Oceania');

  const WorldRegion(this.label);

  final String label;
}

class City extends Entity {
  const City({
    required this.id,
    required this.name,
    required this.country,
    required this.offsetMinutes,
    required this.latitude,
    required this.longitude,
    required this.region,
    this.dst = DstRule.none,
    this.label = '',
    this.pinned = false,
  });

  @override
  final String id;
  final String name;
  final String country;

  /// Standard-time offset from UTC.
  final int offsetMinutes;
  final DstRule dst;
  final double latitude;
  final double longitude;
  final WorldRegion region;

  /// Personal note such as "Head office".
  final String label;

  /// Pinned cities lead the clock list.
  final bool pinned;

  City copyWith({String? label, bool? pinned}) => City(
    id: id,
    name: name,
    country: country,
    offsetMinutes: offsetMinutes,
    latitude: latitude,
    longitude: longitude,
    region: region,
    dst: dst,
    label: label ?? this.label,
    pinned: pinned ?? this.pinned,
  );

  int offsetAt(DateTime utc) => offsetMinutes + (isDst(utc) ? 60 : 0);

  /// Wall-clock time as a UTC-flagged value, so no device zone is applied.
  DateTime timeAt(DateTime utc) =>
      utc.toUtc().add(Duration(minutes: offsetAt(utc)));

  /// Converts a wall-clock time in this city to UTC.
  ///
  /// A time that occurs twice in autumn resolves to its first occurrence. A
  /// time skipped in spring moves forward by the size of the gap.
  DateTime toUtc(DateTime wall) {
    final asUtc = DateTime.utc(
      wall.year,
      wall.month,
      wall.day,
      wall.hour,
      wall.minute,
      wall.second,
    );
    if (dst != DstRule.none) {
      final summer = asUtc.subtract(Duration(minutes: offsetMinutes + 60));
      if (isDst(summer)) return summer;
    }
    return asUtc.subtract(Duration(minutes: offsetMinutes));
  }

  bool isDst(DateTime utc) {
    final y = utc.toUtc().year;
    final standard = Duration(minutes: offsetMinutes);
    bool within(DateTime start, DateTime end) =>
        !utc.isBefore(start) && utc.isBefore(end);
    return switch (dst) {
      DstRule.none => false,
      DstRule.europe => within(
        lastSunday(y, 3).add(const Duration(hours: 1)),
        lastSunday(y, 10).add(const Duration(hours: 1)),
      ),
      DstRule.northAmerica => within(
        nthSunday(y, 3, 2).add(const Duration(hours: 2)).subtract(standard),
        nthSunday(y, 11, 1).add(const Duration(hours: 1)).subtract(standard),
      ),
      DstRule.australia => !within(
        nthSunday(y, 4, 1).add(const Duration(hours: 2)).subtract(standard),
        nthSunday(y, 10, 1).add(const Duration(hours: 2)).subtract(standard),
      ),
      DstRule.newZealand => !within(
        nthSunday(y, 4, 1).add(const Duration(hours: 2)).subtract(standard),
        lastSunday(y, 9).add(const Duration(hours: 2)).subtract(standard),
      ),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    country,
    offsetMinutes,
    dst,
    latitude,
    longitude,
    region,
    label,
    pinned,
  ];
}

DateTime nthSunday(int year, int month, int n) {
  final first = DateTime.utc(year, month);
  return DateTime.utc(year, month, 1 + (7 - first.weekday) % 7 + (n - 1) * 7);
}

DateTime lastSunday(int year, int month) {
  final last = DateTime.utc(year, month + 1, 0);
  return DateTime.utc(year, month, last.day - last.weekday % 7);
}

String offsetLabel(int minutes) {
  final sign = minutes < 0 ? '-' : '+';
  final abs = minutes.abs();
  final rest = abs % 60;
  return 'UTC$sign${abs ~/ 60}${rest == 0 ? '' : ':${rest.toString().padLeft(2, '0')}'}';
}

/// Signed difference such as `+5:30 h`, or `Same time`.
String differenceLabel(int minutes) {
  if (minutes == 0) return 'Same time';
  final abs = minutes.abs();
  final rest = abs % 60;
  return '${minutes < 0 ? '-' : '+'}${abs ~/ 60}${rest == 0 ? '' : ':${rest.toString().padLeft(2, '0')}'} h';
}
