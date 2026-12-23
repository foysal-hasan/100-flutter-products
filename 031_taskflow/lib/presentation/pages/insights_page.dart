import 'package:taskflow/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import 'logbook_page.dart';
import 'project_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Insights'),
      actions: [
        IconButton(
          tooltip: 'Logbook',
          onPressed: () => context.push<void>(const LogbookPage()),
          icon: const Icon(Icons.history_rounded),
        ),
      ],
    ),
    body: CollectionView<Task>(
      builder: (context, tasks) {
        final now = DateTime.now();
        final settings = context.watch<PlannerCubit>().state;
        final done = completedWithin(tasks, now, _days);
        final before = completedWithin(
          tasks,
          DateTime(now.year, now.month, now.day - _days),
          _days,
        ).where((t) => !done.contains(t)).length;
        final minutes = done.fold<int>(0, (sum, t) => sum + t.estimate);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            ChoiceChips<int>(
              values: const [7, 30],
              selected: _days,
              labelOf: (d) => 'Last $d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: Gap.lg),
            _Trend(
              tasks: tasks,
              days: _days,
              total: done.length,
              previous: before,
              now: now,
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.md,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Streak',
                    value: '${goalStreak(tasks, now, settings.goal)} days',
                    icon: Icons.local_fire_department_rounded,
                    color: const Color(0xFFD97706),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'On time',
                    value: Fmt.percent(onTimeRate(done)),
                    icon: Icons.schedule_rounded,
                    color: const Color(0xFF16A34A),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Work done',
                    value: formatMinutes(minutes),
                    icon: Icons.timelapse_rounded,
                  ),
                ),
              ],
            ),
            const SectionHeader('Where the work went'),
            _ProjectSplit(done: done),
            const SectionHeader('Most productive days'),
            _Weekdays(
              tasks: completedWithin(tasks, now, 90),
              monday: settings.weekStartsMonday,
            ),
          ],
        );
      },
    ),
  );
}

class _Trend extends StatelessWidget {
  const _Trend({
    required this.tasks,
    required this.days,
    required this.total,
    required this.previous,
    required this.now,
  });

  final List<Task> tasks;
  final int days;
  final int total;
  final int previous;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final counts = completionsPerDay(tasks, now, days: days);
    final change = total - previous;
    DateTime day(int i) =>
        DateTime(now.year, now.month, now.day - days + 1 + i);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$total completed', style: context.text.headlineSmall),
          const SizedBox(height: 2),
          Text(
            change == 0
                ? 'Same as the $days days before'
                : '${change.abs()} ${change > 0 ? 'more' : 'fewer'} than the $days days before',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (days == 7)
            BarChart(
              height: 150,
              highlight: 6,
              format: (v) => v.toStringAsFixed(0),
              points: [
                for (final (i, count) in counts.indexed)
                  ChartPoint(Fmt.pattern('E', day(i)), count.toDouble()),
              ],
            )
          else
            LineChart(
              height: 130,
              values: [for (final count in counts) count.toDouble()],
              labels: [
                Fmt.dayMonth(day(0)),
                Fmt.dayMonth(day(days ~/ 2)),
                'Today',
              ],
            ),
        ],
      ),
    );
  }
}

class _ProjectSplit extends StatelessWidget {
  const _ProjectSplit({required this.done});

  final List<Task> done;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Project>>();
    final minutes = <String?, int>{};
    for (final task in done) {
      final id = cubit.byId(task.projectId ?? '')?.id;
      minutes[id] = (minutes[id] ?? 0) + task.estimate;
    }
    final entries = minutes.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) {
      return const AppCard(
        child: Text('Add estimates to see how your time is split.'),
      );
    }
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);
    Color color(String? id) => Color(cubit.byId(id ?? '')?.color ?? 0xFF8B8D98);
    return AppCard(
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              spacing: 2,
              children: [
                for (final e in entries)
                  Expanded(
                    flex: e.value,
                    child: Container(height: 12, color: color(e.key)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          for (final e in entries)
            InkWell(
              onTap: e.key == null
                  ? null
                  : () => context.push<void>(ProjectPage(projectId: e.key!)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color(e.key),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        cubit.byId(e.key ?? '')?.name ?? 'No project',
                      ),
                    ),
                    Text(
                      '${formatMinutes(e.value)}  ·  ${Fmt.percent(e.value / total)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Weekdays extends StatelessWidget {
  const _Weekdays({required this.tasks, required this.monday});

  final List<Task> tasks;
  final bool monday;

  @override
  Widget build(BuildContext context) {
    final counts = completionsByWeekday(tasks);
    final order = [for (var i = 0; i < 7; i++) (i + (monday ? 0 : 6)) % 7];
    final best = counts.indexed.reduce((a, b) => b.$2 > a.$2 ? b : a);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            best.$2 == 0
                ? 'Complete a few tasks to see a pattern.'
                : 'You finish most on ${Fmt.pattern('EEEE', DateTime(2024, 1, best.$1 + 1))}s.',
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: Gap.md),
          BarChart(
            height: 120,
            highlight: order.indexOf(best.$1),
            format: (v) => v.toStringAsFixed(0),
            points: [
              for (final i in order)
                ChartPoint(
                  Fmt.pattern('E', DateTime(2024, 1, i + 1)),
                  counts[i].toDouble(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
