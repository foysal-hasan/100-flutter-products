import 'dart:math' as math;

import 'package:sleepwell/core/core.dart';

import 'night.dart';

const fallAsleepMinutes = 15;

/// Bedtimes, as minutes after midnight, giving 6 to 3 full cycles by [wakeMinutes].
List<(int cycles, int minutes)> bedtimesFor(int wakeMinutes) => [
  for (var cycles = 6; cycles >= 3; cycles--)
    (cycles, (wakeMinutes - cycles * 90 - fallAsleepMinutes) % 1440),
];

/// Wake times giving 3 to 6 full cycles when going to bed at [bedMinutes].
List<(int cycles, int minutes)> wakeTimesFor(int bedMinutes) => [
  for (var cycles = 6; cycles >= 3; cycles--)
    (cycles, (bedMinutes + cycles * 90 + fallAsleepMinutes) % 1440),
];

/// When the user wants to sleep. Times are minutes after midnight.
class SleepPlan extends Equatable {
  const SleepPlan({
    this.goalMinutes = 480,
    this.workWake = 420,
    this.freeWake = 480,
    this.freeDays = const {DateTime.saturday, DateTime.sunday},
    this.repayDebt = true,
  });

  final int goalMinutes;
  final int workWake;
  final int freeWake;

  /// Weekdays without an early start.
  final Set<int> freeDays;

  /// Moves bedtime earlier while there is sleep debt.
  final bool repayDebt;

  double get goalHours => goalMinutes / 60;

  bool isFree(DateTime day) => freeDays.contains(day.weekday);

  DateTime wakeOn(DateTime day) => DateTime(
    day.year,
    day.month,
    day.day,
    0,
    isFree(day) ? freeWake : workWake,
  );

  SleepPlan copyWith({
    int? goalMinutes,
    int? workWake,
    int? freeWake,
    Set<int>? freeDays,
    bool? repayDebt,
  }) => SleepPlan(
    goalMinutes: goalMinutes ?? this.goalMinutes,
    workWake: workWake ?? this.workWake,
    freeWake: freeWake ?? this.freeWake,
    freeDays: freeDays ?? this.freeDays,
    repayDebt: repayDebt ?? this.repayDebt,
  );

  @override
  List<Object?> get props => [
    goalMinutes,
    workWake,
    freeWake,
    freeDays,
    repayDebt,
  ];
}

/// The coming night: when to start winding down, sleep and wake.
class Tonight extends Equatable {
  const Tonight({
    required this.windDown,
    required this.bedtime,
    required this.wake,
    required this.extraMinutes,
  });

  final DateTime windDown;
  final DateTime bedtime;
  final DateTime wake;

  /// Added to the goal to pay back sleep debt.
  final int extraMinutes;

  bool isLate(DateTime now) => now.isAfter(bedtime);

  /// Sleep still possible when falling asleep after going to bed at [now].
  Duration stillPossible(DateTime now) =>
      wake.difference(now) - const Duration(minutes: fallAsleepMinutes);

  @override
  List<Object?> get props => [windDown, bedtime, wake, extraMinutes];
}

/// Plans the next wake-up after [now]. Before today's wake time that is this
/// morning, so a late evening still belongs to the running night. At most 45
/// minutes of [debtMinutes] are repaid at once.
Tonight planTonight(
  SleepPlan plan,
  DateTime now, {
  required int debtMinutes,
  required int routineMinutes,
}) {
  final today = plan.wakeOn(now);
  final wake = now.isBefore(today)
      ? today
      : plan.wakeOn(DateTime(now.year, now.month, now.day + 1));
  final extra = plan.repayDebt
      ? math.min(45, (debtMinutes / 4 / 5).round() * 5)
      : 0;
  final bedtime = wake.subtract(
    Duration(minutes: plan.goalMinutes + fallAsleepMinutes + extra),
  );
  return Tonight(
    windDown: bedtime.subtract(Duration(minutes: routineMinutes)),
    bedtime: bedtime,
    wake: wake,
    extraMinutes: extra,
  );
}

class RoutineStep extends Entity {
  const RoutineStep({
    required this.id,
    required this.title,
    required this.minutes,
    required this.position,
  });

  @override
  final String id;
  final String title;
  final int minutes;
  final int position;

  RoutineStep at(int value) =>
      RoutineStep(id: id, title: title, minutes: minutes, position: value);

  @override
  List<Object?> get props => [id, title, minutes, position];
}

/// Steps ticked off on one evening.
class RoutineLog extends Entity {
  const RoutineLog({required this.id, required this.done});

  /// Key of the wake-up day, `yyyy-MM-dd`.
  @override
  final String id;
  final List<String> done;

  @override
  List<Object?> get props => [id, done];
}

String dayKey(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

/// Turns a finished sleep-mode session into a night or, when short, a nap.
/// Sessions under ten minutes count as neither.
enum SessionKind {
  none,
  nap,
  night;

  static SessionKind of(DateTime start, DateTime end) =>
      switch (end.difference(start).inMinutes) {
        < 10 => none,
        < 180 => nap,
        _ => night,
      };
}

/// Night prefilled from a session, for the morning check-in.
Night nightFromSession(DateTime start, DateTime end) => Night(
  id: '',
  bedtime: start,
  wakeTime: end,
  quality: 4,
  latency: fallAsleepMinutes,
);
