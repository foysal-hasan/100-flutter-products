import 'package:stridemap/core/core.dart';

import '../../domain/race.dart';
import '../../domain/run_stats.dart';
import '../../domain/workout.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/metric.dart';
import '../widgets/run_context.dart';
import 'race_form_page.dart';

/// Previews and adds a generated plan towards a race.
class PlanBuilderPage extends StatefulWidget {
  const PlanBuilderPage({super.key, this.raceId});

  final String? raceId;

  @override
  State<PlanBuilderPage> createState() => _PlanBuilderPageState();
}

class _PlanBuilderPageState extends State<PlanBuilderPage> {
  late String? _raceId = widget.raceId;
  int _days = 4;
  late double _weeklyKm = context
      .read<PrefsCubit>()
      .state
      .weeklyGoalKm
      .clamp(10, 100)
      .toDouble();
  bool _replace = true;

  Future<void> _add(List<Workout> plan, List<Workout> existing) async {
    final cubit = context.read<CollectionCubit<Workout>>();
    final messenger = ScaffoldMessenger.of(context);
    final tomorrow = plan.first.date;
    final last = plan.last.date;
    final replaced = _replace
        ? existing
              .where((w) => !w.date.isBefore(tomorrow) && !w.date.isAfter(last))
              .toList()
        : const <Workout>[];
    context.pop<void>();
    await Future.wait([
      for (final workout in replaced) cubit.remove(workout.id),
      for (final workout in plan) cubit.add(workout),
    ]);
    messenger.showSnackBar(
      SnackBar(content: Text('${plan.length} workouts added to your plan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final unit = context.prefs.unit;
    final races = context.races.where((r) => r.daysLeft(now) > 1).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (races.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.flag_outlined,
          title: 'Pick a race first',
          message: 'A plan needs a date and distance to build towards.',
          actionLabel: 'Add race',
          onAction: () => context.push<void>(const RaceFormPage()),
        ),
      );
    }
    final Race race =
        races.where((r) => r.id == _raceId).firstOrNull ?? races.last;
    final plan = generatePlan(
      now: now,
      raceDay: race.date,
      raceKm: race.distanceKm,
      weeklyKm: _weeklyKm,
      daysPerWeek: _days,
      newId: newId,
    );
    final longest = plan.fold<double>(
      0,
      (m, w) => w.distanceKm > m ? w.distanceKm : m,
    );
    final weeks = <DateTime, double>{};
    for (final workout in plan) {
      final week = weekStart(workout.date, plan.first.date.weekday);
      weeks[week] = (weeks[week] ?? 0) + workout.distanceKm;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Build a plan')),
      bottomNavigationBar: BottomAction(
        label: 'Add ${plan.length} workouts',
        onPressed: () =>
            _add(plan, context.read<CollectionCubit<Workout>>().items),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const FieldLabel('Race'),
          ChoiceChips<Race>(
            values: races,
            selected: race,
            labelOf: (r) => r.name,
            onSelected: (r) => setState(() => _raceId = r.id),
          ),
          const FieldLabel('Runs per week'),
          ChoiceChips<int>(
            values: const [3, 4, 5],
            selected: _days,
            onSelected: (days) => setState(() => _days = days),
          ),
          FieldLabel('First week: ${unit.distance(_weeklyKm, decimals: 0)}'),
          Slider(
            value: _weeklyKm,
            min: 10,
            max: 100,
            divisions: 90,
            onChanged: (value) => setState(() => _weeklyKm = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Replace workouts already planned'),
            value: _replace,
            onChanged: (value) => setState(() => _replace = value),
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MetricGrid(
                  metrics: [
                    Metric(label: 'Weeks', value: '${weeks.length}'),
                    Metric(label: 'Workouts', value: '${plan.length}'),
                    Metric(label: 'Longest', value: unit.distance(longest)),
                  ],
                ),
                const SizedBox(height: 18),
                BarChart(
                  height: 120,
                  format: (v) => unit.fromKm(v).round().toString(),
                  points: [
                    for (final (i, km) in weeks.values.indexed)
                      ChartPoint('W${i + 1}', km),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Volume grows 8% a week. Every fourth week is easier and the last one tapers. Adjust any workout afterwards.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
