import 'package:habitloop/core/core.dart';

import 'pause.dart';
import 'schedule.dart';

export 'pause.dart';

enum HabitIcon {
  water,
  run,
  read,
  meditate,
  sleep,
  music,
  food,
  write,
  walk,
  gym,
  study,
  clean,
  phone,
  coffee,
  plant,
  money,
}

enum HabitKind {
  check('Do it', 'Done or not done'),
  amount('Reach an amount', 'Such as 8 glasses or 20 pages'),
  limit('Stay under a limit', 'Such as at most 2 coffees');

  const HabitKind(this.label, this.hint);

  final String label;
  final String hint;
}

enum DayPart {
  morning('Morning'),
  afternoon('Afternoon'),
  evening('Evening'),
  anytime('Any time');

  const DayPart(this.label);

  final String label;
}

enum DayStatus { notDue, open, done, missed, skipped }

class Habit extends Entity {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    this.kind = HabitKind.check,
    this.target = 1,
    this.unit = '',
    this.schedule = Schedule.daily,
    this.part = DayPart.anytime,
    this.cue = '',
    this.log = const {},
    this.skips = const {},
    this.position = 0,
    this.archived = false,
  });

  @override
  final String id;
  final String name;
  final HabitIcon icon;
  final int color;
  final HabitKind kind;

  /// Amount to reach, or the most allowed for a limit.
  final int target;
  final String unit;
  final Schedule schedule;
  final DayPart part;

  /// What triggers the habit, as in "after brushing my teeth".
  final String cue;

  /// Amounts by day, without a time component.
  final Map<DateTime, int> log;

  /// Days excused by the user.
  final Set<DateTime> skips;
  final DateTime createdAt;
  final int position;
  final bool archived;

  int amountOn(DateTime day) => log[day.dateOnly] ?? 0;

  /// Whether [day] was a success. For a limit, a day without an entry is one.
  bool isDone(DateTime day) => switch (kind) {
    HabitKind.check => amountOn(day) > 0,
    HabitKind.amount => amountOn(day) >= target,
    HabitKind.limit => amountOn(day) <= target,
  };

  /// Progress of [day], 0 to 1. Limits count down as they are used up.
  double progressOn(DateTime day) => switch (kind) {
    HabitKind.check => isDone(day) ? 1 : 0,
    HabitKind.amount => (amountOn(day) / target).clamp(0, 1),
    HabitKind.limit =>
      target == 0
          ? (isDone(day) ? 1 : 0)
          : (1 - amountOn(day) / target).clamp(0, 1),
  };

  bool isDue(DateTime day) {
    if (day.dateOnly.isBefore(createdAt.dateOnly)) return false;
    return switch (schedule.type) {
      ScheduleType.weekdays => schedule.days.contains(day.weekday),
      ScheduleType.interval =>
        daysBetween(createdAt, day) % schedule.count == 0,
      // Due until the other days of the week have met the quota.
      ScheduleType.perWeek => doneInWeek(day, except: day) < schedule.count,
    };
  }

  int doneInWeek(DateTime day, {DateTime? except}) {
    final monday = weekOf(day);
    var count = 0;
    for (var i = 0; i < 7; i++) {
      final other = addDays(monday, i);
      if (other != except?.dateOnly && isDone(other)) count++;
    }
    return count;
  }

  /// Days still [needed] this week, and days [left] to do them, counting
  /// [today] unless it is done already.
  ({int needed, int left}) weeklyQuota(DateTime today) {
    final needed = schedule.count - doneInWeek(today);
    final left = 8 - today.weekday - (isDone(today) ? 1 : 0);
    return (needed: needed < 0 ? 0 : needed, left: left);
  }

  /// Whether the habit may wait for another day of this week.
  bool canWait(DateTime today) {
    if (schedule.type != ScheduleType.perWeek) return false;
    final (:needed, :left) = weeklyQuota(today);
    return needed < left;
  }

  bool isSkipped(DateTime day, List<Pause> pauses) =>
      skips.contains(day.dateOnly) || pauses.any((p) => p.covers(day));

  DayStatus statusOn(DateTime day, DateTime today, List<Pause> pauses) {
    if (!isDue(day) || day.dateOnly.isAfter(today.dateOnly)) {
      return DayStatus.notDue;
    }
    // Work done during a pause still counts, except for limits, which would
    // succeed without any effort.
    if (isDone(day) && !(kind == HabitKind.limit && isSkipped(day, pauses))) {
      return DayStatus.done;
    }
    if (isSkipped(day, pauses)) return DayStatus.skipped;
    // A free day within a weekly quota is not a miss; the week as a whole is
    // judged by the streak and the review.
    if (schedule.type == ScheduleType.perWeek && !day.isSameDay(today)) {
      return DayStatus.notDue;
    }
    return day.isSameDay(today) && kind != HabitKind.limit
        ? DayStatus.open
        : DayStatus.missed;
  }

  Habit copyWith({
    Map<DateTime, int>? log,
    Set<DateTime>? skips,
    int? position,
    bool? archived,
  }) => Habit(
    id: id,
    name: name,
    icon: icon,
    color: color,
    kind: kind,
    target: target,
    unit: unit,
    schedule: schedule,
    part: part,
    cue: cue,
    log: log ?? this.log,
    skips: skips ?? this.skips,
    createdAt: createdAt,
    position: position ?? this.position,
    archived: archived ?? this.archived,
  );

  /// Records [amount] for [day] and removes an excuse for it.
  Habit logged(DateTime day, int amount) {
    final date = day.dateOnly;
    return copyWith(
      log: {
        for (final e in log.entries)
          if (e.key != date) e.key: e.value,
        if (amount > 0) date: amount,
      },
      skips: skips.difference({date}),
    );
  }

  /// The quick action: ticks a check, or adds one to an amount or limit. A
  /// reached amount starts over.
  Habit advanced(DateTime day) => switch (kind) {
    HabitKind.check => logged(day, isDone(day) ? 0 : 1),
    HabitKind.amount => logged(day, isDone(day) ? 0 : amountOn(day) + 1),
    HabitKind.limit => logged(day, amountOn(day) + 1),
  };

  Habit toggleSkip(DateTime day) {
    final date = day.dateOnly;
    return copyWith(
      skips: skips.contains(date) ? skips.difference({date}) : {...skips, date},
    );
  }

  String describe(int amount) => unit.isEmpty ? '$amount' : '$amount $unit';

  int get totalDone => log.keys.where(isDone).length;

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    color,
    kind,
    target,
    unit,
    schedule,
    part,
    cue,
    log,
    skips,
    createdAt,
    position,
    archived,
  ];
}

/// Active habits in the user's order.
List<Habit> activeHabits(Iterable<Habit> habits) =>
    habits.where((h) => !h.archived).toList()
      ..sort((a, b) => a.position.compareTo(b.position));

/// Finished and expected habits of [day]. Excused habits count for neither, nor
/// do weekly habits that can still wait.
({int done, int due}) tally(
  Iterable<Habit> habits,
  DateTime day,
  DateTime today,
  List<Pause> pauses,
) {
  var done = 0;
  var due = 0;
  for (final habit in habits) {
    switch (habit.statusOn(day, today, pauses)) {
      case DayStatus.done:
        done++;
        due++;
      case DayStatus.open || DayStatus.missed:
        if (!habit.canWait(day)) due++;
      case DayStatus.notDue || DayStatus.skipped:
        break;
    }
  }
  return (done: done, due: due);
}

double completionOn(
  Iterable<Habit> habits,
  DateTime day,
  DateTime today,
  List<Pause> pauses,
) {
  final (:done, :due) = tally(habits, day, today, pauses);
  return due == 0 ? 0 : done / due;
}
