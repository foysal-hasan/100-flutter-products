import 'package:taskflow/core/core.dart';

import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import 'task_actions.dart';

/// Offers common days for [task] and applies the choice.
Future<void> showRescheduleSheet(BuildContext context, Task task) async {
  final picked = await context.sheet<(DateTime?,)>(
    (_) => _RescheduleSheet(task: task),
  );
  if (picked != null && context.mounted) {
    context.rescheduleTask(task, picked.$1);
  }
}

/// First day of the week after the one containing [now].
DateTime startOfNextWeek(DateTime now, {required bool monday}) {
  final passed = monday ? now.weekday - 1 : now.weekday % 7;
  return DateTime(now.year, now.month, now.day - passed + 7);
}

class _RescheduleSheet extends StatelessWidget {
  const _RescheduleSheet({required this.task});

  final Task task;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final due = task.due ?? now;
    final first = DateTime(now.year - 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: due.isBefore(first) ? now : due,
      firstDate: first,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && context.mounted) context.pop((picked,));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);
    final toSaturday = (DateTime.saturday - now.weekday) % 7;
    final options = [
      ('Today', Icons.wb_sunny_outlined, day(0)),
      ('Tomorrow', Icons.wb_twilight_rounded, day(1)),
      (
        'Weekend',
        Icons.weekend_outlined,
        day(toSaturday == 0 ? 7 : toSaturday),
      ),
      (
        'Next week',
        Icons.next_week_outlined,
        startOfNextWeek(
          now,
          monday: context.read<PlannerCubit>().state.weekStartsMonday,
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Reschedule', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.md),
        for (final (label, icon, date) in options)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: Icon(icon, color: context.colors.primary),
            title: Text(label),
            trailing: Text(
              Fmt.weekday(date),
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            onTap: () => context.pop((date,)),
          ),
        const SizedBox(height: Gap.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: task.due == null
                    ? null
                    : () => context.pop<(DateTime?,)>((null,)),
                child: const Text('No date'),
              ),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: FilledButton(
                onPressed: () => _pick(context),
                child: const Text('Pick a day'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
