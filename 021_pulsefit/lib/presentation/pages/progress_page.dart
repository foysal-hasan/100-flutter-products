import 'package:pulsefit/core/core.dart';

import '../../domain/body.dart';
import '../../domain/milestones.dart';
import '../../domain/weekly_stats.dart';
import '../../domain/workout.dart';
import '../training_context.dart';
import 'body_page.dart';
import 'exercise_page.dart';
import 'history_page.dart';
import 'milestones_page.dart';
import 'muscle_balance_page.dart';

enum _Metric {
  minutes('Minutes'),
  volume('Volume'),
  workouts('Workouts');

  const _Metric(this.label);

  final String label;
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  _Metric _metric = _Metric.volume;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Progress'),
      actions: [
        IconButton(
          tooltip: 'History',
          onPressed: () => context.push<void>(const HistoryPage()),
          icon: const Icon(Icons.calendar_month_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<WorkoutLog>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'No workouts yet',
        message: 'Finish a session to see your stats.',
      ),
      builder: (context, logs) {
        final now = DateTime.now();
        final weeks = recentWeeks(logs, now, 8);
        double value(WeeklyStats w) => switch (_metric) {
          _Metric.minutes => w.minutes / 1,
          _Metric.volume => context.unit.fromKg(w.volume),
          _Metric.workouts => w.workouts / 1,
        };
        final full = weeks.sublist(0, 7);
        final average = full.fold<double>(0, (s, w) => s + value(w)) / 7;
        final records = personalRecords(logs);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            ChoiceChips<_Metric>(
              values: _Metric.values,
              selected: _metric,
              labelOf: (m) => m.label,
              onSelected: (m) => setState(() => _metric = m),
            ),
            const SizedBox(height: Gap.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Average per week',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(switch (_metric) {
                    _Metric.minutes => '${average.round()} min',
                    _Metric.volume => context.unit.volume(
                      context.unit.toKg(average),
                    ),
                    _Metric.workouts => average.toStringAsFixed(1),
                  }, style: context.text.headlineMedium),
                  const SizedBox(height: Gap.lg),
                  BarChart(
                    height: 170,
                    highlight: 7,
                    points: [
                      for (final w in weeks)
                        ChartPoint(Fmt.pattern('d/M', w.start), value(w)),
                    ],
                    format: (v) => v == 0
                        ? ''
                        : v >= 1000
                        ? '${(v / 1000).toStringAsFixed(1)}k'
                        : '${v.round()}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            const _Shortcuts(),
            const SectionHeader('Personal records'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  for (final (i, record) in records.take(6).indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () => context.push<void>(
                        ExercisePage(name: record.exercise),
                      ),
                      leading: Icon(
                        Icons.workspace_premium_rounded,
                        color: context.colors.tertiary,
                      ),
                      title: Text(record.exercise),
                      subtitle: Text('${record.reps} reps'),
                      trailing: Text(
                        context.unit.format(record.weight),
                        style: context.text.titleMedium,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final logs = context.watchLogs();
    final body = [...context.watch<CollectionCubit<BodyEntry>>().items]
      ..sort((a, b) => b.date.compareTo(a.date));
    final earned = milestones(
      logs,
      now,
      context.weeklyGoal,
    ).where((m) => m.earned).length;
    final sets = weeklyMuscleSets(logs, context.watchMuscles(), now);
    final good = sets.values.where((v) => v >= MuscleLoad.minSets).length;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _Shortcut(
            icon: Icons.accessibility_new_rounded,
            title: 'Muscle balance',
            detail: '$good of ${sets.length} groups on target',
            page: const MuscleBalancePage(),
          ),
          const Divider(indent: 56),
          _Shortcut(
            icon: Icons.monitor_weight_outlined,
            title: 'Body',
            detail: body.isEmpty
                ? 'Log your first weigh-in'
                : '${context.unit.format(body.first.weight)} · ${Fmt.ago(body.first.date)}',
            page: const BodyPage(),
          ),
          const Divider(indent: 56),
          _Shortcut(
            icon: Icons.military_tech_outlined,
            title: 'Milestones',
            detail: '$earned earned',
            page: const MilestonesPage(),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.title,
    required this.detail,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.colors.primary),
    title: Text(title),
    subtitle: Text(detail),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(page),
  );
}
