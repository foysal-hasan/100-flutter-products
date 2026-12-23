import 'package:pulsefit/core/core.dart';

/// One planned movement inside a [Program].
class Exercise extends Equatable {
  const Exercise({
    required this.name,
    required this.muscle,
    required this.sets,
    required this.reps,
    required this.weight,
    required this.restSeconds,
  });

  final String name;
  final String muscle;
  final int sets;
  final int reps;

  /// Suggested load in kilograms; zero for bodyweight moves.
  final double weight;
  final int restSeconds;

  Exercise copyWith({int? sets, int? reps, double? weight, int? restSeconds}) =>
      Exercise(
        name: name,
        muscle: muscle,
        sets: sets ?? this.sets,
        reps: reps ?? this.reps,
        weight: weight ?? this.weight,
        restSeconds: restSeconds ?? this.restSeconds,
      );

  @override
  List<Object?> get props => [name, muscle, sets, reps, weight, restSeconds];
}

class Program extends Entity {
  const Program({
    required this.id,
    required this.title,
    required this.level,
    required this.focus,
    required this.color,
    required this.exercises,
    this.summary = '',
    this.custom = false,
  });

  static const levels = ['Beginner', 'Intermediate', 'Advanced'];
  static const focuses = ['Strength', 'Conditioning', 'Core'];

  @override
  final String id;
  final String title;
  final String level;
  final String focus;
  final int color;
  final List<Exercise> exercises;
  final String summary;

  /// Only programs the user created can be edited or deleted.
  final bool custom;

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets);

  /// Assumes 40 seconds of work per set plus the prescribed rest.
  int get estimatedMinutes =>
      (exercises.fold<int>(0, (sum, e) => sum + e.sets * (40 + e.restSeconds)) /
              60)
          .ceil();

  Program duplicate(String newId) => Program(
    id: newId,
    title: '$title copy',
    level: level,
    focus: focus,
    color: color,
    exercises: exercises,
    summary: summary,
    custom: true,
  );

  /// Explains why a draft cannot be saved, or null when it is valid.
  static String? problem(String title, List<Exercise> exercises) {
    if (title.trim().isEmpty) return 'Give your program a name';
    if (exercises.isEmpty) return 'Add at least one exercise';
    if (exercises.map((e) => e.name).toSet().length != exercises.length) {
      return 'Each exercise can appear once';
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    level,
    focus,
    color,
    exercises,
    summary,
    custom,
  ];
}

class SetLog extends Equatable {
  const SetLog({
    required this.exercise,
    required this.weight,
    required this.reps,
    this.warmUp = false,
  });

  final String exercise;
  final double weight;
  final int reps;

  /// Warm-up sets never count towards volume, targets or records.
  final bool warmUp;

  double get volume => warmUp ? 0 : weight * reps;

  /// Epley estimate of the one-repetition maximum.
  double get oneRepMax => reps <= 1 ? weight : weight * (1 + reps / 30);

  @override
  List<Object?> get props => [exercise, weight, reps, warmUp];
}

class WorkoutLog extends Entity {
  const WorkoutLog({
    required this.id,
    required this.title,
    required this.date,
    required this.seconds,
    required this.sets,
    this.programId,
    this.notes = '',
    this.effort = 0,
  });

  @override
  final String id;
  final String title;
  final DateTime date;
  final int seconds;
  final List<SetLog> sets;
  final String? programId;
  final String notes;

  /// Perceived effort from 1 to 5; zero when not rated.
  final int effort;

  int get minutes => (seconds / 60).round();
  double get volume => sets.fold(0, (sum, s) => sum + s.volume);
  Iterable<SetLog> get workingSets => sets.where((s) => !s.warmUp);
  Set<String> get exerciseNames => {for (final s in sets) s.exercise};

  WorkoutLog copyWith({String? notes, int? effort}) => WorkoutLog(
    id: id,
    title: title,
    date: date,
    seconds: seconds,
    sets: sets,
    programId: programId,
    notes: notes ?? this.notes,
    effort: effort ?? this.effort,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    date,
    seconds,
    sets,
    programId,
    notes,
    effort,
  ];
}
