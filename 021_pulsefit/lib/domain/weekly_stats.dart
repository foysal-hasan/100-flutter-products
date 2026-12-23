import 'package:pulsefit/core/core.dart';

import 'workout.dart';

DateTime startOfWeek(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - 1));

/// Training totals for the Monday-based week containing [now].
class WeeklyStats {
  WeeklyStats(List<WorkoutLog> logs, DateTime now)
    : start = startOfWeek(now),
      logs = [
        for (final log in logs)
          if (startOfWeek(log.date) == startOfWeek(now)) log,
      ];

  final DateTime start;
  final List<WorkoutLog> logs;

  int get workouts => logs.length;
  int get minutes => logs.fold<int>(0, (sum, l) => sum + l.seconds) ~/ 60;
  double get volume => logs.fold(0, (sum, l) => sum + l.volume);

  bool trainedOn(int weekday) => logs.any((l) => l.date.weekday == weekday);

  /// Minutes trained per weekday, Monday first.
  List<double> get minutesByDay => [
    for (var day = 1; day <= 7; day++)
      logs
          .where((l) => l.date.weekday == day)
          .fold<double>(0, (s, l) => s + l.seconds / 60),
  ];
}

/// The last [weeks] weeks ending with the one containing [now], oldest first.
List<WeeklyStats> recentWeeks(List<WorkoutLog> logs, DateTime now, int weeks) =>
    [
      for (var i = weeks - 1; i >= 0; i--)
        WeeklyStats(logs, DateTime(now.year, now.month, now.day - 7 * i)),
    ];

/// Consecutive weeks that reached [goal] workouts. The current week adds to the
/// streak once it is reached and never breaks it.
int goalStreak(List<WorkoutLog> logs, DateTime now, int goal) {
  final counts = <DateTime, int>{};
  for (final log in logs) {
    final week = startOfWeek(log.date);
    counts[week] = (counts[week] ?? 0) + 1;
  }
  bool reached(DateTime week) => (counts[week] ?? 0) >= goal;
  var week = startOfWeek(now);
  var streak = reached(week) ? 1 : 0;
  while (true) {
    week = DateTime(week.year, week.month, week.day - 7);
    if (!reached(week)) return streak;
    streak++;
  }
}

/// Heaviest completed set for each exercise, heaviest first.
List<SetLog> personalRecords(List<WorkoutLog> logs) {
  final best = <String, SetLog>{};
  for (final set in logs.expand((l) => l.workingSets)) {
    final current = best[set.exercise];
    if (set.weight > 0 && (current == null || set.weight > current.weight)) {
      best[set.exercise] = set;
    }
  }
  return best.values.toList()..sort((a, b) => b.weight.compareTo(a.weight));
}

/// Working sets per muscle in the seven days up to [now]. Full-body work counts
/// as half a set for legs, back and core.
Map<String, double> weeklyMuscleSets(
  List<WorkoutLog> logs,
  Map<String, String> muscleOf,
  DateTime now,
) {
  final from = DateTime(now.year, now.month, now.day - 6);
  final result = <String, double>{
    for (final m in const [
      'Chest',
      'Back',
      'Shoulders',
      'Arms',
      'Core',
      'Legs',
    ])
      m: 0,
  };
  for (final log in logs) {
    if (log.date.isBefore(from) || log.date.isAfter(now)) continue;
    for (final set in log.workingSets) {
      final muscle = muscleOf[set.exercise];
      if (muscle == 'Full body') {
        for (final m in const ['Legs', 'Back', 'Core']) {
          result[m] = result[m]! + 0.5;
        }
      } else if (result.containsKey(muscle)) {
        result[muscle!] = result[muscle]! + 1;
      }
    }
  }
  return result;
}

enum MuscleLoad {
  low('Needs work'),
  good('On target'),
  high('Ease off');

  const MuscleLoad(this.label);

  final String label;

  static const minSets = 6;
  static const maxSets = 20;

  static MuscleLoad of(double sets) => sets < minSets
      ? low
      : sets > maxSets
      ? high
      : good;
}

String workoutsCsv(List<WorkoutLog> logs) {
  String quote(String value) => '"${value.replaceAll('"', '""')}"';
  return [
    'date,workout,exercise,set,weight_kg,reps,warm_up',
    for (final log in logs)
      for (final (i, s) in log.sets.indexed)
        [
          Fmt.pattern('yyyy-MM-dd', log.date),
          quote(log.title),
          quote(s.exercise),
          i + 1,
          s.weight,
          s.reps,
          s.warmUp,
        ].join(','),
  ].join('\n');
}
