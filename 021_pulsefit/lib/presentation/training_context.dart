import 'package:pulsefit/core/core.dart';

import '../domain/milestones.dart';
import '../domain/movement.dart';
import '../domain/plan.dart';
import '../domain/units.dart';
import '../domain/workout.dart';
import 'cubits/prefs_cubit.dart';

/// Shorthand for the collections most pages read.
extension TrainingContext on BuildContext {
  /// Watches the display unit.
  WeightUnit get unit => select((PrefsCubit c) => c.state.unit);

  int get weeklyGoal => select((PrefsCubit c) => c.state.weeklyGoal);

  /// Watches every workout, newest first.
  List<WorkoutLog> watchLogs() =>
      [...watch<CollectionCubit<WorkoutLog>>().items]
        ..sort((a, b) => b.date.compareTo(a.date));

  /// Muscle trained by each exercise, by name.
  Map<String, String> watchMuscles() => {
    for (final p in watch<CollectionCubit<Program>>().items)
      for (final e in p.exercises) e.name: e.muscle,
    for (final m in watch<CollectionCubit<Movement>>().items) m.name: m.muscle,
  };

  List<Notice> watchInbox() {
    final programs = watch<CollectionCubit<Program>>();
    return buildInbox(
      logs: watch<CollectionCubit<WorkoutLog>>().items,
      plan: watch<CollectionCubit<PlanDay>>().items,
      goal: weeklyGoal,
      now: DateTime.now(),
      format: unit.format,
      programName: (id) => programs.byId(id)?.title ?? 'Workout',
    );
  }

  /// Shows [message] with an action that reverts what just happened.
  void undoToast(String message, VoidCallback undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );
}
