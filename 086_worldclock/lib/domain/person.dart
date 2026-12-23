import 'package:worldclock/core/core.dart';

import 'city.dart';

enum Availability {
  working('Working'),
  offHours('Off hours'),
  dayOff('Day off'),
  asleep('Likely asleep');

  const Availability(this.label);

  final String label;
}

/// A teammate, client or relative in another time zone.
class Person extends Entity {
  const Person({
    required this.id,
    required this.name,
    required this.role,
    required this.cityId,
    this.workStart = 9 * 60,
    this.workEnd = 17 * 60,
    this.workdays = const [1, 2, 3, 4, 5],
    this.notes = '',
  });

  @override
  final String id;
  final String name;
  final String role;
  final String cityId;

  /// Minutes after local midnight. An end at or before the start is a night
  /// shift that finishes the next morning.
  final int workStart;
  final int workEnd;

  /// ISO weekdays, Monday is 1.
  final List<int> workdays;
  final String notes;

  bool get isNightShift => workEnd <= workStart;

  Availability availabilityAt(City city, DateTime utc) {
    final local = city.timeAt(utc);
    final minute = local.hour * 60 + local.minute;
    final yesterday = local.weekday == 1 ? 7 : local.weekday - 1;
    final worksToday = workdays.contains(local.weekday);
    final isWorking = isNightShift
        ? worksToday && minute >= workStart ||
              workdays.contains(yesterday) && minute < workEnd
        : worksToday && minute >= workStart && minute < workEnd;
    if (isWorking) return Availability.working;
    if (minute < 7 * 60 || minute >= 22 * 60) return Availability.asleep;
    return worksToday ? Availability.offHours : Availability.dayOff;
  }

  /// UTC start of the next shift, or null when no workdays are set.
  DateTime? nextShift(City city, DateTime utc) {
    final local = city.timeAt(utc);
    for (var day = 0; day <= 7; day++) {
      final date = DateTime.utc(local.year, local.month, local.day + day);
      if (!workdays.contains(date.weekday)) continue;
      final start = city.toUtc(date.add(Duration(minutes: workStart)));
      if (start.isAfter(utc)) return start;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    role,
    cityId,
    workStart,
    workEnd,
    workdays,
    notes,
  ];
}
