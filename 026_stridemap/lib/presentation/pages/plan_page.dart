import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../../domain/run_stats.dart';
import '../../domain/workout.dart';
import '../widgets/metric.dart';
import '../widgets/run_context.dart';
import '../widgets/workout_card.dart';
import 'plan_builder_page.dart';
import 'race_form_page.dart';
import 'race_page.dart';
import 'workout_form_page.dart';
import 'workout_sheet.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  /// Weeks from the current one.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final now = DateTime.now();
    final current = weekStart(now, prefs.firstDay);
    final start = DateTime(
      current.year,
      current.month,
      current.day + _offset * 7,
    );
    final end = DateTime(start.year, start.month, start.day + 7);
    final runs = context.runs;
    final workouts = context.workouts;
    final matches = matchWorkouts(workouts, runs);
    final week =
        workouts
            .where((w) => !w.date.isBefore(start) && w.date.isBefore(end))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final done = week.where((w) => matches.containsKey(w.id)).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Training plan'),
        actions: [
          IconButton(
            tooltip: 'Build a plan',
            icon: const Icon(Icons.auto_awesome_rounded),
            onPressed: () => context.push<void>(const PlanBuilderPage()),
          ),
          IconButton(
            tooltip: 'Add workout',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push<void>(WorkoutFormPage(date: now)),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Workout>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous week',
                  onPressed: () => setState(() => _offset--),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(switch (_offset) {
                        0 => 'This week',
                        1 => 'Next week',
                        -1 => 'Last week',
                        _ => 'Week of ${Fmt.dayMonth(start)}',
                      }, style: context.text.titleMedium),
                      Text(
                        week.isEmpty
                            ? 'Nothing planned'
                            : '$done of ${week.length} done, ${prefs.unit.distance(week.fold<double>(0, (s, w) => s + w.distanceKm))} planned',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Next week',
                  onPressed: () => setState(() => _offset++),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _WeekStrip(start: start, workouts: week, matches: matches),
            const SizedBox(height: 16),
            if (week.isEmpty)
              AppCard(
                child: Text(
                  'A free week. Add a workout, or build a plan towards a race.',
                  style: context.text.bodyMedium,
                ),
              ),
            for (final workout in week)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WorkoutCard(
                  workout: workout,
                  match: matches[workout.id],
                ),
              ),
            const _Races(),
          ],
        ),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.start,
    required this.workouts,
    required this.matches,
  });

  final DateTime start;
  final List<Workout> workouts;
  final Map<String, Run> matches;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (var i = 0; i < 7; i++)
        Expanded(
          child: _DayCell(
            day: DateTime(start.year, start.month, start.day + i),
            workouts: workouts,
            matches: matches,
          ),
        ),
    ],
  );
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.workouts,
    required this.matches,
  });

  final DateTime day;
  final List<Workout> workouts;
  final Map<String, Run> matches;

  @override
  Widget build(BuildContext context) {
    final workout = workouts.where((w) => w.date.isSameDay(day)).firstOrNull;
    final isToday = day.isSameDay(DateTime.now());
    final isDone = matches.containsKey(workout?.id);
    final color = workout == null ? null : runTypeColor(workout.type);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => workout == null
          ? context.push<void>(WorkoutFormPage(date: day))
          : context.sheet<void>((_) => WorkoutSheet(workoutId: workout.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isToday
                ? context.colors.primary
                : context.colors.outlineVariant,
            width: isToday ? 2 : 1,
          ),
        ),
        child: Column(
          spacing: 6,
          children: [
            Text(
              Fmt.pattern('EEEEE', day),
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Text('${day.day}', style: context.text.titleSmall),
            SizedBox.square(
              dimension: 20,
              child: color == null
                  ? null
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? color : color.withValues(alpha: 0.2),
                      ),
                      child: Icon(
                        isDone
                            ? Icons.check_rounded
                            : runTypeIcon(workout!.type),
                        size: 13,
                        color: isDone ? Colors.white : color,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Races extends StatelessWidget {
  const _Races();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final unit = context.prefs.unit;
    final races = [...context.races]..sort((a, b) => b.date.compareTo(a.date));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Races',
          actionLabel: 'Add race',
          onAction: () => context.push<void>(const RaceFormPage()),
        ),
        if (races.isEmpty)
          const AppCard(
            child: Text('Add a race to get a countdown and a predicted time.'),
          ),
        for (final race in races)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoRow(
              leading: RunTypeBadge(
                RunType.race,
                muted: race.daysLeft(now) < 0,
              ),
              title: race.name,
              subtitle:
                  '${Fmt.date(race.date)}  ·  ${unit.distance(race.distanceKm)}',
              trailing: Text(
                race.daysLeft(now) < 0 ? 'Finished' : '${race.daysLeft(now)}d',
                style: context.text.labelLarge,
              ),
              onTap: () => context.push<void>(RacePage(raceId: race.id)),
            ),
          ),
      ],
    );
  }
}
