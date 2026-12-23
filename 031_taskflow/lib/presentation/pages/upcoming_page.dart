import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import '../widgets/month_grid.dart';
import '../widgets/task_row.dart';
import '../widgets/workload_meter.dart';
import 'task_form_page.dart';

class UpcomingPage extends StatefulWidget {
  const UpcomingPage({super.key});

  @override
  State<UpcomingPage> createState() => _UpcomingPageState();
}

class _UpcomingPageState extends State<UpcomingPage> {
  bool _showMonth = false;
  late DateTime _selected = _tomorrow();
  late DateTime _month = DateTime(_selected.year, _selected.month);

  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  void _select(DateTime day) => setState(() {
    _selected = day;
    _month = DateTime(day.year, day.month);
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Upcoming'),
      actions: [
        IconButton(
          tooltip: _showMonth ? 'Agenda view' : 'Month view',
          onPressed: () => setState(() => _showMonth = !_showMonth),
          icon: Icon(
            _showMonth
                ? Icons.view_agenda_outlined
                : Icons.calendar_month_outlined,
          ),
        ),
        IconButton(
          tooltip: 'Add task',
          onPressed: () =>
              context.push<void>(TaskFormPage(initialDue: _selected)),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Task>(
      builder: (context, tasks) => _showMonth
          ? _MonthView(
              tasks: tasks,
              selected: _selected,
              month: _month,
              onSelect: _select,
              onMonth: (month) => setState(() => _month = month),
            )
          : _Agenda(tasks: tasks),
    ),
  );
}

class _MonthView extends StatelessWidget {
  const _MonthView({
    required this.tasks,
    required this.selected,
    required this.month,
    required this.onSelect,
    required this.onMonth,
  });

  final List<Task> tasks;
  final DateTime selected;
  final DateTime month;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<PlannerCubit>().state;
    final now = DateTime.now();
    final due = tasksOn(tasks, selected);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        MonthGrid(
          month: month,
          selected: selected,
          tasks: tasks,
          capacity: settings.capacity,
          weekStartsMonday: settings.weekStartsMonday,
          onSelect: onSelect,
          onMonth: onMonth,
        ),
        SectionHeader(Fmt.pattern('EEEE, d MMMM', selected)),
        if (due.any((t) => !t.isDone))
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: WorkloadMeter(
              load: Workload.of(tasks, selected, now, settings.capacity),
            ),
          ),
        for (final task in due) TaskRow(key: ValueKey(task.id), task: task),
        if (due.isEmpty)
          const AppCard(child: Text('Nothing planned. Keep it that way?')),
      ],
    );
  }
}

/// The next days with work on them, each with its load.
class _Agenda extends StatelessWidget {
  const _Agenda({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final capacity = context.select((PlannerCubit c) => c.state.capacity);
    final now = DateTime.now();
    final last = DateTime(now.year, now.month, now.day + 14);
    final days = [
      for (var i = 1; i <= 14; i++) DateTime(now.year, now.month, now.day + i),
    ].where((day) => tasksOn(tasks, day).isNotEmpty).toList();
    final later = sortTasks(
      tasks.where((t) => t.due != null && t.due!.dateOnly.isAfter(last)),
    );
    if (days.isEmpty && later.isEmpty) {
      return const EmptyState(
        icon: Icons.event_available_rounded,
        title: 'Nothing scheduled',
        message: 'Tasks with future due dates appear here.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final day in days)
          _AgendaDay(
            day: day,
            tasks: tasksOn(tasks, day),
            load: Workload.of(tasks, day, now, capacity),
          ),
        if (later.isNotEmpty) ...[
          const SectionHeader('Later'),
          for (final task in later)
            TaskRow(key: ValueKey(task.id), task: task, showDate: true),
        ],
      ],
    );
  }
}

class _AgendaDay extends StatelessWidget {
  const _AgendaDay({
    required this.day,
    required this.tasks,
    required this.load,
  });

  final DateTime day;
  final List<Task> tasks;
  final Workload load;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Fmt.pattern('EEE', day),
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Text('${day.day}', style: context.text.headlineSmall),
                if (load.planned > 0)
                  Text(
                    formatMinutes(load.planned),
                    style: context.text.labelSmall?.copyWith(
                      color: load.isOverbooked
                          ? context.colors.error
                          : context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              for (final task in tasks)
                TaskRow(key: ValueKey(task.id), task: task),
            ],
          ),
        ),
      ],
    ),
  );
}
