import 'package:fastwindow/core/core.dart';

enum FastingPlan {
  gentle(12, 'Gentle', 'An overnight fast that suits most routines.'),
  starter(14, 'Starter', 'A late breakfast and an early dinner.'),
  classic(16, 'Classic', 'Lunch to dinner. The most popular rhythm.'),
  focused(18, 'Focused', 'Two meals in a shorter window.');

  const FastingPlan(this.fastHours, this.title, this.summary);

  final int fastHours;
  final String title;
  final String summary;

  String get ratio => '$fastHours:${24 - fastHours}';
}

/// Shortest and longest fast a schedule accepts.
const minPlanHours = 10;
const maxPlanHours = 20;

/// The fast planned to start on one weekday.
class DayPlan extends Entity {
  const DayPlan({
    required this.weekday,
    required this.fastHours,
    required this.startMinutes,
    this.isRest = false,
  });

  @override
  String get id => '$weekday';

  /// 1 is Monday.
  final int weekday;
  final int fastHours;

  /// Start in minutes after midnight.
  final int startMinutes;

  /// No fast starts on this day.
  final bool isRest;

  /// Minutes after midnight when eating starts, on the next day.
  int get endMinutes => (startMinutes + fastHours * 60) % 1440;

  DayPlan copyWith({int? fastHours, int? startMinutes, bool? isRest}) =>
      DayPlan(
        weekday: weekday,
        fastHours: fastHours ?? this.fastHours,
        startMinutes: startMinutes ?? this.startMinutes,
        isRest: isRest ?? this.isRest,
      );

  @override
  List<Object?> get props => [weekday, fastHours, startMinutes, isRest];
}

/// A planned fast on a real date.
class PlannedFast extends Equatable {
  const PlannedFast({required this.start, required this.hours});

  final DateTime start;
  final int hours;

  DateTime get end => start.add(Duration(hours: hours));

  @override
  List<Object?> get props => [start, hours];
}

PlannedFast? plannedOn(Iterable<DayPlan> schedule, DateTime day) {
  final plan = schedule.where((p) => p.weekday == day.weekday).firstOrNull;
  if (plan == null || plan.isRest) return null;
  return PlannedFast(
    start: DateTime(day.year, day.month, day.day, 0, plan.startMinutes),
    hours: plan.fastHours,
  );
}

/// First planned fast that starts after [now], within a week.
PlannedFast? nextPlanned(Iterable<DayPlan> schedule, DateTime now) {
  for (var i = 0; i <= 7; i++) {
    final planned = plannedOn(
      schedule,
      DateTime(now.year, now.month, now.day + i),
    );
    if (planned != null && planned.start.isAfter(now)) return planned;
  }
  return null;
}

/// The planned fast that should be running at [now], or null.
PlannedFast? currentPlanned(Iterable<DayPlan> schedule, DateTime now) {
  for (var i = 0; i <= 1; i++) {
    final planned = plannedOn(
      schedule,
      DateTime(now.year, now.month, now.day - i),
    );
    if (planned != null &&
        !planned.start.isAfter(now) &&
        planned.end.isAfter(now)) {
      return planned;
    }
  }
  return null;
}

/// Weekdays whose fast would still be running when the next one starts.
Set<int> scheduleConflicts(Iterable<DayPlan> schedule) {
  final byDay = {for (final p in schedule) p.weekday: p};
  final conflicts = <int>{};
  for (final plan in schedule) {
    final next = byDay[plan.weekday % 7 + 1];
    if (plan.isRest || next == null || next.isRest) continue;
    if (plan.startMinutes + plan.fastHours * 60 > next.startMinutes + 1440) {
      conflicts.add(plan.weekday);
    }
  }
  return conflicts;
}
