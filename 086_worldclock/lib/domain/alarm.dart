import 'package:worldclock/core/core.dart';

import 'city.dart';

class Alarm extends Entity {
  const Alarm({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    required this.cityId,
    this.weekdays = const [],
    this.isEnabled = true,
  });

  @override
  final String id;
  final String label;
  final int hour;
  final int minute;

  /// The alarm follows the wall clock of this city.
  final String cityId;

  /// ISO weekdays in that city. Empty rings once.
  final List<int> weekdays;
  final bool isEnabled;

  bool get isOneOff => weekdays.isEmpty;

  /// Next ring strictly after [after], ignoring [isEnabled].
  DateTime nextRing(City city, DateTime after) {
    final local = city.timeAt(after);
    for (var day = 0; ; day++) {
      final wall = DateTime.utc(
        local.year,
        local.month,
        local.day + day,
        hour,
        minute,
      );
      if (!isOneOff && !weekdays.contains(wall.weekday)) continue;
      final ring = city.toUtc(wall);
      if (ring.isAfter(after)) return ring;
    }
  }

  Alarm copyWith({bool? isEnabled}) => Alarm(
    id: id,
    label: label,
    hour: hour,
    minute: minute,
    cityId: cityId,
    weekdays: weekdays,
    isEnabled: isEnabled ?? this.isEnabled,
  );

  @override
  List<Object?> get props => [
    id,
    label,
    hour,
    minute,
    cityId,
    weekdays,
    isEnabled,
  ];
}

const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String weekdayName(int weekday) => _names[weekday - 1];

/// `Weekdays`, `Weekends`, `Every day`, `Once` or `Mon, Wed`.
String weekdaysLabel(List<int> days) {
  final sorted = [...days]..sort();
  return switch (sorted.join()) {
    '' => 'Once',
    '1234567' => 'Every day',
    '12345' => 'Weekdays',
    '67' => 'Weekends',
    _ => sorted.map(weekdayName).join(', '),
  };
}

/// `in 45 min`, `in 6 h 10 min` or `in 3 days`.
String untilLabel(DateTime from, DateTime to) {
  // Rounds up so an alarm 30 seconds away reads "in 1 min".
  final minutes = (to.difference(from).inSeconds / 60).ceil();
  if (minutes < 60) return 'in $minutes min';
  if (minutes < 24 * 60) {
    final rest = minutes % 60;
    return 'in ${minutes ~/ 60} h${rest == 0 ? '' : ' $rest min'}';
  }
  final days = (minutes / (24 * 60)).round();
  return days == 1 ? 'in 1 day' : 'in $days days';
}
