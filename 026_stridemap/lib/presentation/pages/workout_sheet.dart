import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/workout.dart';
import '../cubits/live_run_cubit.dart';
import '../widgets/metric.dart';
import '../widgets/run_context.dart';
import '../widgets/workout_card.dart';
import 'run_detail_page.dart';
import 'workout_form_page.dart';

/// Details and actions of a planned workout.
class WorkoutSheet extends StatelessWidget {
  const WorkoutSheet({super.key, required this.workoutId});

  final String workoutId;

  Future<void> _move(BuildContext context, Workout workout) async {
    final now = DateTime.now();
    final today = now.dateOnly;
    final date = await showDatePicker(
      context: context,
      helpText: 'Move workout to',
      initialDate: workout.date.isBefore(today) ? today : workout.date,
      firstDate: today,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (date == null || !context.mounted) return;
    final saved = context.read<CollectionCubit<Workout>>().update(
      workout.copyWith(date: date, skipped: false),
    );
    context.pop<void>();
    await saved;
  }

  @override
  Widget build(BuildContext context) {
    final workouts = context.workouts;
    final runs = context.runs;
    final unit = context.prefs.unit;
    final workout = workouts.where((w) => w.id == workoutId).firstOrNull;
    if (workout == null) return const SizedBox();
    final match = matchWorkouts(workouts, runs)[workout.id];
    final status = workoutStatus(workout, match, DateTime.now());
    final cubit = context.read<CollectionCubit<Workout>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            RunTypeBadge(workout.type, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${workout.type.label} run',
                    style: context.text.headlineSmall,
                  ),
                  Text(Fmt.weekday(workout.date)),
                ],
              ),
            ),
            Pill(status.label, color: statusColor(context, status)),
          ],
        ),
        const SizedBox(height: 20),
        MetricGrid(
          columns: 2,
          metrics: [
            Metric(label: 'Distance', value: unit.distance(workout.distanceKm)),
            Metric(
              label: 'Target pace',
              value: workout.targetPace == null
                  ? 'By feel'
                  : unit.pace(workout.targetPace!.toDouble()),
            ),
          ],
        ),
        if (workout.note.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(workout.note, style: context.text.bodyLarge),
        ],
        const SizedBox(height: 20),
        if (match != null)
          InfoRow(
            leading: const Icon(Icons.check_circle_rounded),
            title: match.title,
            subtitle:
                '${unit.distance(match.distanceKm)} at ${unit.pace(match.paceSeconds)}',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context
              ..pop<void>()
              ..push<void>(RunDetailPage(runId: match.id)),
          )
        else if (status == WorkoutStatus.today)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start this workout'),
            onPressed: () {
              final setup = RunSetup(
                type: workout.type,
                goalKm: workout.distanceKm,
                targetPace: workout.targetPace,
                shoeId: defaultShoe(
                  context.read<CollectionCubit<Shoe>>().items,
                  runs,
                )?.id,
              );
              context
                ..pop<void>()
                ..startRun(setup);
            },
          ),
        const SizedBox(height: 8),
        if (match == null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_repeat_rounded),
            title: const Text('Move to another day'),
            onTap: () => _move(context, workout),
          ),
        if (match == null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              workout.skipped ? Icons.undo_rounded : Icons.block_rounded,
            ),
            title: Text(workout.skipped ? 'Put back in plan' : 'Skip'),
            onTap: () =>
                cubit.update(workout.copyWith(skipped: !workout.skipped)),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.edit_outlined),
          title: const Text('Edit'),
          onTap: () => context
            ..pop<void>()
            ..push<void>(WorkoutFormPage(date: workout.date, workout: workout)),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.delete_outline_rounded),
          title: const Text('Delete'),
          textColor: context.colors.error,
          iconColor: context.colors.error,
          onTap: () => context
            ..removeWithUndo<Workout>(workout, 'Workout deleted')
            ..pop<void>(),
        ),
      ],
    );
  }
}
