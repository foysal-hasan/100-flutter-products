import 'package:sleepwell/core/core.dart';

import '../../domain/analysis.dart';
import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/night_row.dart';
import '../widgets/moon.dart';

/// Weekly report with the week before for comparison.
class WeekPage extends StatefulWidget {
  const WeekPage({super.key, required this.day});

  /// Any day of the first week shown.
  final DateTime day;

  @override
  State<WeekPage> createState() => _WeekPageState();
}

class _WeekPageState extends State<WeekPage> {
  late DateTime _day = widget.day;

  void _move(int weeks) => setState(
    () => _day = DateTime(_day.year, _day.month, _day.day + 7 * weeks),
  );

  @override
  Widget build(BuildContext context) {
    final goal = context.plan.goalHours;
    final nights = context.watchNights();
    final week = WeekReport(nights, _day, goal);
    final before = WeekReport(
      nights,
      DateTime(week.start.year, week.start.month, week.start.day - 7),
      goal,
    );
    final end = DateTime(week.start.year, week.start.month, week.start.day + 6);
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly report')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous week',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '${Fmt.dayMonth(week.start)} to ${Fmt.dayMonth(end)}',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Next week',
                onPressed: end.isBefore(DateTime.now().dateOnly)
                    ? () => _move(1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          if (week.isEmpty)
            const EmptyState(
              icon: Icons.nightlight_outlined,
              title: 'Nothing logged this week',
            )
          else ...[
            const SizedBox(height: Gap.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hoursMinutes(week.averageSleep),
                    style: context.text.displaySmall,
                  ),
                  Text(
                    before.isEmpty
                        ? 'a night on average'
                        : _change(week, before),
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  BarChart(
                    height: 150,
                    format: (v) => v == 0 ? '' : v.toStringAsFixed(1),
                    points: [
                      for (final (i, h) in week.hoursByDay.indexed)
                        ChartPoint(
                          'MTWTFSS'[i],
                          h,
                          color: h >= goal - 0.5 ? null : context.amber,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: 10,
              children: [
                for (final (label, value) in [
                  ('Score', '${week.averageScore}'),
                  ('Efficiency', Fmt.percent(week.efficiency)),
                  ('Near goal', '${week.onGoal} of ${week.nights.length}'),
                ])
                  Expanded(
                    child: StatTile(label: label, value: value),
                  ),
              ],
            ),
            const SectionHeader('Best night'),
            NightRow(week.best),
            if (week.nights.length > 1) ...[
              const SectionHeader('Hardest night'),
              NightRow(week.worst),
            ],
          ],
        ],
      ),
    );
  }

  static String _change(WeekReport week, WeekReport before) {
    final minutes = week.averageSleep.inMinutes - before.averageSleep.inMinutes;
    if (minutes == 0) return 'a night, the same as the week before';
    return 'a night, ${minutes.abs()} min ${minutes > 0 ? 'more' : 'less'} than the week before';
  }
}
