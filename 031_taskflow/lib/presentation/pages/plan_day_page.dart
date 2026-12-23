import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import '../widgets/task_row.dart';
import '../widgets/workload_meter.dart';
import 'task_detail_page.dart';

/// Walks through overdue, undated and today's tasks one at a time until the
/// day fits the user's capacity.
class PlanDayPage extends StatefulWidget {
  const PlanDayPage({super.key});

  @override
  State<PlanDayPage> createState() => _PlanDayPageState();
}

class _PlanDayPageState extends State<PlanDayPage> {
  late final List<String> _queue = _candidates();

  /// Positions and original tasks of the steps taken, for undo.
  final List<(int, Task)> _history = [];
  int _index = 0;

  List<String> _candidates() {
    final now = DateTime.now();
    final tasks = context.read<CollectionCubit<Task>>().items;
    return {
      for (final t in overdueTasks(tasks, now)) t.id,
      for (final t in tasksOn(tasks, now))
        if (!t.isDone) t.id,
      for (final t in tasks)
        if (!t.isDone && t.due == null) t.id,
    }.toList();
  }

  /// The next task that is still open; details may have completed or deleted it.
  int _position(CollectionCubit<Task> cubit) {
    var position = _index;
    while (position < _queue.length &&
        (cubit.byId(_queue[position])?.isDone ?? true)) {
      position++;
    }
    return position;
  }

  void _decide(int position, Task before, Task after) {
    context.read<CollectionCubit<Task>>().update(after);
    setState(() {
      _history.add((position, before));
      _index = position + 1;
    });
  }

  void _back() {
    final (position, original) = _history.removeLast();
    context.read<CollectionCubit<Task>>().update(original);
    setState(() => _index = position);
  }

  void _setEstimate(Task task, int minutes) => context
      .read<CollectionCubit<Task>>()
      .update(task.copyWith(estimate: minutes));

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Task>>();
    final now = DateTime.now();
    final load = Workload.of(
      cubit.state.items,
      now,
      now,
      context.select((PlannerCubit c) => c.state.capacity),
    );
    final position = _position(cubit);
    final task = position < _queue.length ? cubit.byId(_queue[position]) : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan my day'),
        actions: [
          if (_history.isNotEmpty)
            TextButton(onPressed: _back, child: const Text('Undo step')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(child: WorkloadMeter(load: load)),
          const SizedBox(height: Gap.lg),
          if (task != null) ...[
            Text(
              '${position + 1} of ${_queue.length}',
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.sm),
            _DecisionCard(
              task: task,
              onEstimate: (minutes) => _setEstimate(task, minutes),
              onToday: () => _decide(
                position,
                task,
                task.isOverdue(now)
                    ? task.copyWith(due: () => now.dateOnly, hasTime: false)
                    : task.rescheduled(now),
              ),
              onLater: (day) => _decide(position, task, task.rescheduled(day)),
            ),
          ] else
            _Summary(load: load, reviewed: _history.length),
        ],
      ),
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.task,
    required this.onEstimate,
    required this.onToday,
    required this.onLater,
  });

  final Task task;
  final ValueChanged<int> onEstimate;
  final VoidCallback onToday;
  final ValueChanged<DateTime?> onLater;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = task.isOverdue(now);
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Pill(
                overdue
                    ? 'Overdue since ${Fmt.dayMonth(task.due!)}'
                    : task.due == null
                    ? 'No date yet'
                    : 'Planned today',
                color: overdue ? context.colors.error : null,
                icon: Icons.event_rounded,
              ),
              const Spacer(),
              if (task.priority != TaskPriority.none)
                Icon(
                  Icons.flag_rounded,
                  color: task.priority.color,
                  semanticLabel: '${task.priority.label} priority',
                ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Text(task.title, style: context.text.headlineSmall),
          if (task.notes.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            Text(
              task.notes,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: Gap.xl),
          Text('How long will it take?', style: context.text.titleSmall),
          const SizedBox(height: Gap.sm),
          ChoiceChips<int>(
            values: ({
              10,
              15,
              30,
              45,
              60,
              90,
              120,
              task.estimate,
            }..remove(0)).toList()..sort(),
            selected: task.estimate,
            labelOf: formatMinutes,
            onSelected: onEstimate,
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: onToday, child: const Text('Do it today')),
          const SizedBox(height: Gap.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      onLater(DateTime(now.year, now.month, now.day + 1)),
                  child: const Text('Tomorrow'),
                ),
              ),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onLater(null),
                  child: const Text('Someday'),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () =>
                context.push<void>(TaskDetailPage(taskId: task.id)),
            child: const Text('Open details'),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.load, required this.reviewed});

  final Workload load;
  final int reviewed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.xl),
    child: EmptyState(
      icon: load.isOverbooked
          ? Icons.speed_rounded
          : Icons.check_circle_outline_rounded,
      title: load.isOverbooked ? 'Still a full day' : 'Your day is planned',
      message: load.isOverbooked
          ? 'You are ${formatMinutes(-load.left)} over your limit. Undo a step '
                'and move something to tomorrow.'
          : '$reviewed ${reviewed == 1 ? 'task' : 'tasks'} reviewed, '
                '${formatMinutes(load.planned)} of focused work ahead.',
      actionLabel: 'Start the day',
      onAction: () => context.pop<void>(),
    ),
  );
}
