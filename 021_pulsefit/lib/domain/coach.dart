import 'package:pulsefit/core/core.dart';

import 'workout.dart';

/// Load recommended for the next session of an exercise.
class LoadAdvice extends Equatable {
  const LoadAdvice(this.weight, this.reason, {this.change = 0});

  final double weight;
  final String reason;

  /// Positive when progressing, negative when backing off.
  final int change;

  @override
  List<Object?> get props => [weight, reason, change];
}

/// Working sets of [exercise] per workout, most recent workout first.
List<(WorkoutLog, List<SetLog>)> exerciseHistory(
  List<WorkoutLog> logs,
  String exercise,
) => [
  for (final log in [...logs]..sort((a, b) => b.date.compareTo(a.date)))
    if (log.workingSets.any((s) => s.exercise == exercise))
      (log, log.workingSets.where((s) => s.exercise == exercise).toList()),
];

/// Double progression: add load once every planned set hits its target, repeat
/// the load when reps were missed, and drop 10% after two misses in a row.
LoadAdvice adviseLoad(Exercise plan, List<WorkoutLog> logs) {
  final history = exerciseHistory(logs, plan.name);
  if (history.isEmpty) {
    return LoadAdvice(plan.weight, 'First time: start with the planned load');
  }
  double top(List<SetLog> sets) =>
      sets.fold(0, (m, s) => s.weight > m ? s.weight : m);
  bool hit(List<SetLog> sets) {
    final weight = top(sets);
    return sets
            .where((s) => s.weight >= weight && s.reps >= plan.reps)
            .length >=
        plan.sets;
  }

  final last = history.first.$2;
  final weight = top(last);
  if (weight == 0) {
    return hit(last)
        ? const LoadAdvice(0, 'All reps hit: aim for one more rep', change: 1)
        : const LoadAdvice(0, 'Match your last session, then add reps');
  }
  if (hit(last)) {
    final step = plan.muscle == 'Legs' ? 5.0 : 2.5;
    return LoadAdvice(
      weight + step,
      'Every set hit ${plan.reps} reps: go heavier',
      change: 1,
    );
  }
  final missedTwice =
      history.length > 1 && top(history[1].$2) >= weight && !hit(history[1].$2);
  if (missedTwice) {
    return LoadAdvice(
      (weight * 0.9 / 2.5).round() * 2.5,
      'Two misses in a row: reset and rebuild',
      change: -1,
    );
  }
  return LoadAdvice(weight, 'Repeat until every set hits ${plan.reps} reps');
}

class NewRecord extends Equatable {
  const NewRecord(this.exercise, this.weight, this.reps, this.previous);

  final String exercise;
  final double weight;
  final int reps;

  /// Earlier best load in kilograms.
  final double previous;

  @override
  List<Object?> get props => [exercise, weight, reps, previous];
}

/// Loads in [log] that beat everything logged before it. A first attempt sets a
/// baseline and is not a record.
List<NewRecord> recordsIn(WorkoutLog log, List<WorkoutLog> logs) {
  final earlier = <String, double>{};
  for (final other in logs) {
    if (other.id == log.id || !other.date.isBefore(log.date)) continue;
    for (final set in other.workingSets) {
      if (set.weight > (earlier[set.exercise] ?? 0)) {
        earlier[set.exercise] = set.weight;
      }
    }
  }
  final best = <String, SetLog>{};
  for (final set in log.workingSets) {
    if (set.weight > (best[set.exercise]?.weight ?? 0)) {
      best[set.exercise] = set;
    }
  }
  return [
    for (final set in best.values)
      if (earlier.containsKey(set.exercise) &&
          set.weight > earlier[set.exercise]!)
        NewRecord(set.exercise, set.weight, set.reps, earlier[set.exercise]!),
  ];
}
