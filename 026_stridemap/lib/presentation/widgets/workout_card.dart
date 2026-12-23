import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../../domain/workout.dart';
import '../pages/workout_sheet.dart';
import 'metric.dart';
import 'run_context.dart';

class WorkoutCard extends StatelessWidget {
  const WorkoutCard({super.key, required this.workout, required this.match});

  final Workout workout;
  final Run? match;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    final status = workoutStatus(workout, match, DateTime.now());
    return InfoRow(
      onTap: () =>
          context.sheet<void>((_) => WorkoutSheet(workoutId: workout.id)),
      leading: RunTypeBadge(
        workout.type,
        muted: status == WorkoutStatus.skipped,
      ),
      title: '${workout.type.label}, ${unit.distance(workout.distanceKm)}',
      subtitle: [
        Fmt.weekday(workout.date),
        if (workout.targetPace != null)
          'target ${unit.pace(workout.targetPace!.toDouble())}'.replaceAll(
            ' ',
            '\u00A0',
          ),
        if (workout.note.isNotEmpty) workout.note,
      ].join('  ·  '),
      trailing: Pill(status.label, color: statusColor(context, status)),
    );
  }
}

Color statusColor(BuildContext context, WorkoutStatus status) =>
    switch (status) {
      WorkoutStatus.done => context.colors.tertiary,
      WorkoutStatus.today => context.colors.primary,
      WorkoutStatus.missed => context.colors.error,
      WorkoutStatus.upcoming ||
      WorkoutStatus.skipped => context.colors.onSurfaceVariant,
    };
