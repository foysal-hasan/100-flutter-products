import 'dart:math' as math;

import 'package:stridemap/core/core.dart';

import 'run.dart';

class Workout extends Entity {
  const Workout({
    required this.id,
    required this.date,
    required this.type,
    required this.distanceKm,
    this.targetPace,
    this.note = '',
    this.skipped = false,
  });

  @override
  final String id;
  final DateTime date;
  final RunType type;
  final double distanceKm;

  /// Seconds per kilometre.
  final int? targetPace;
  final String note;
  final bool skipped;

  Workout copyWith({DateTime? date, bool? skipped}) => Workout(
    id: id,
    date: date ?? this.date,
    type: type,
    distanceKm: distanceKm,
    targetPace: targetPace,
    note: note,
    skipped: skipped ?? this.skipped,
  );

  @override
  List<Object?> get props => [
    id,
    date,
    type,
    distanceKm,
    targetPace,
    note,
    skipped,
  ];
}

enum WorkoutStatus {
  done('Done'),
  today('Today'),
  upcoming('Upcoming'),
  missed('Missed'),
  skipped('Skipped');

  const WorkoutStatus(this.label);

  final String label;
}

/// Share of the planned distance that completes a workout.
const completionShare = 0.8;

/// Pairs workouts with the runs that completed them: same day and at least
/// [completionShare] of the distance. Each run completes one workout.
Map<String, Run> matchWorkouts(Iterable<Workout> workouts, Iterable<Run> runs) {
  final free = [...runs];
  final matches = <String, Run>{};
  final ordered = [...workouts]
    ..sort((a, b) => b.distanceKm.compareTo(a.distanceKm));
  for (final workout in ordered) {
    final index = free.indexWhere(
      (r) =>
          r.startedAt.isSameDay(workout.date) &&
          r.distanceKm >= workout.distanceKm * completionShare,
    );
    if (index >= 0) matches[workout.id] = free.removeAt(index);
  }
  return matches;
}

WorkoutStatus workoutStatus(Workout workout, Run? match, DateTime now) {
  if (match != null) return WorkoutStatus.done;
  if (workout.skipped) return WorkoutStatus.skipped;
  final today = now.dateOnly;
  if (workout.date.isSameDay(today)) return WorkoutStatus.today;
  return workout.date.isBefore(today)
      ? WorkoutStatus.missed
      : WorkoutStatus.upcoming;
}

/// Builds a plan of [daysPerWeek] runs per week from tomorrow until the day
/// before [raceDay]. Volume grows 8% a week, every fourth week is easier, and
/// the last week tapers.
List<Workout> generatePlan({
  required DateTime now,
  required DateTime raceDay,
  required double raceKm,
  required double weeklyKm,
  required int daysPerWeek,
  required String Function() newId,
}) {
  final start = DateTime(now.year, now.month, now.day + 1);
  final end = raceDay.dateOnly;
  final days = DateTime.utc(
    end.year,
    end.month,
    end.day,
  ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
  if (days < 1) return const [];
  final weeks = (days / 7).ceil();
  final offsets = switch (daysPerWeek) {
    <= 3 => const [0, 2, 5],
    4 => const [0, 2, 3, 5],
    _ => const [0, 1, 3, 4, 5],
  };
  final longCap = math.max(raceKm * 1.1, 8);
  final plan = <Workout>[];
  var volume = math.max(weeklyKm, 10);
  for (var week = 0; week < weeks; week++) {
    final isTaper = week == weeks - 1;
    final isEasy = week % 4 == 3;
    final target = isTaper
        ? volume * 0.5
        : isEasy
        ? volume * 0.75
        : volume;
    final long = math.min(target * 0.38, longCap).toDouble();
    final rest = (target - long) / (offsets.length - 1);
    for (final (i, offset) in offsets.indexed) {
      final day = week * 7 + offset;
      if (day >= days) continue;
      final isLong = i == offsets.length - 1 && !isTaper;
      plan.add(
        Workout(
          id: newId(),
          date: DateTime(start.year, start.month, start.day + day),
          type: isLong
              ? RunType.long
              : i == 1
              ? (week.isEven ? RunType.tempo : RunType.intervals)
              : i == 2
              ? RunType.recovery
              : RunType.easy,
          distanceKm: _half(isLong ? long : rest),
        ),
      );
    }
    if (!isEasy && !isTaper) volume *= 1.08;
  }
  return plan;
}

/// Rounds to half a kilometre, at least 2 km.
double _half(double km) => math.max(2, (km * 2).round() / 2).toDouble();
