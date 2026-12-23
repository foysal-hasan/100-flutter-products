import 'package:pulsefit/core/core.dart';

import 'workout.dart';

const muscles = [
  'Chest',
  'Back',
  'Shoulders',
  'Arms',
  'Core',
  'Legs',
  'Full body',
];

const equipmentTypes = [
  'Barbell',
  'Dumbbell',
  'Kettlebell',
  'Cable',
  'Machine',
  'Bodyweight',
];

/// An entry of the exercise library.
class Movement extends Entity {
  const Movement({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    this.cues = const [],
    this.custom = false,
  });

  @override
  final String id;
  final String name;
  final String muscle;
  final String equipment;

  /// Short technique reminders.
  final List<String> cues;
  final bool custom;

  /// A sensible starting prescription when added to a program.
  Exercise prescribe({int restSeconds = 60}) => Exercise(
    name: name,
    muscle: muscle,
    sets: 3,
    reps: 10,
    weight: switch (equipment) {
      'Barbell' => 40,
      'Dumbbell' => 12.5,
      'Kettlebell' => 16,
      'Cable' || 'Machine' => 25,
      _ => 0,
    },
    restSeconds: restSeconds,
  );

  @override
  List<Object?> get props => [id, name, muscle, equipment, cues, custom];
}

enum MovementSort {
  name('Name'),
  mostTrained('Most trained'),
  recent('Recently trained');

  const MovementSort(this.label);

  final String label;
}

/// Searches by name, muscle or equipment and orders by [sort].
List<Movement> findMovements(
  List<Movement> all, {
  String query = '',
  String? muscle,
  MovementSort sort = MovementSort.name,
  List<WorkoutLog> logs = const [],
}) {
  final words = query.toLowerCase().split(' ').where((w) => w.isNotEmpty);
  final counts = <String, int>{};
  final latest = <String, DateTime>{};
  for (final log in logs) {
    for (final name in log.exerciseNames) {
      counts[name] = (counts[name] ?? 0) + 1;
      final seen = latest[name];
      if (seen == null || log.date.isAfter(seen)) latest[name] = log.date;
    }
  }
  final never = DateTime(1970);
  int byName(Movement a, Movement b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return [
    for (final m in all)
      if ((muscle == null || m.muscle == muscle) &&
          words.every(
            '${m.name} ${m.muscle} ${m.equipment}'.toLowerCase().contains,
          ))
        m,
  ]..sort((a, b) {
    final order = switch (sort) {
      MovementSort.name => 0,
      MovementSort.mostTrained => (counts[b.name] ?? 0).compareTo(
        counts[a.name] ?? 0,
      ),
      MovementSort.recent => (latest[b.name] ?? never).compareTo(
        latest[a.name] ?? never,
      ),
    };
    return order == 0 ? byName(a, b) : order;
  });
}

/// Names identify movements in the training log, so they must be unique.
String? movementNameProblem(String? name, List<Movement> all, {String? id}) {
  final value = name?.trim().toLowerCase() ?? '';
  if (value.isEmpty) return 'Required';
  return all.any((m) => m.id != id && m.name.toLowerCase() == value)
      ? 'You already have this exercise'
      : null;
}
