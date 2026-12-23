import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/insights.dart';
import '../../domain/recurrence.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';
import 'calendar_detail_page.dart';

/// Weekly time report with a comparison to the week before.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _offset = 0;

  WeekInsights _week(BuildContext context, DateTime start) => weekInsights(
    occurrences: context.occurrences(start, addDays(start, 7)),
    weekStart: start,
    prefs: context.prefs,
  );

  @override
  Widget build(BuildContext context) {
    final start = addDays(
      startOfWeek(DateTime.now(), weekStart: context.prefs.weekStart),
      _offset * 7,
    );
    final week = _week(context, start);
    final change = week.total - _week(context, addDays(start, -7)).total;
    final focus = week.longestFocus;
    final calendars = context.watch<CollectionCubit<EventCalendar>>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time insights'),
        actions: [
          IconButton(
            tooltip: 'Previous week',
            onPressed: () => setState(() => _offset--),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'Next week',
            onPressed: _offset < 4 ? () => setState(() => _offset++) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${Fmt.dayMonth(start)} – ${Fmt.dayMonth(addDays(start, 6))}',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  minutesLabel(week.total),
                  style: context.text.headlineLarge,
                ),
                Text(
                  change == 0
                      ? 'Same as the week before'
                      : '${minutesLabel(change.abs())} '
                            '${change > 0 ? 'more' : 'less'} than the week before',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                BarChart(
                  height: 150,
                  highlight: week.busiest,
                  format: (m) =>
                      m == 0 ? '' : '${(m / 60).toStringAsFixed(1)}h',
                  points: [
                    for (final (i, minutes) in week.byDay.indexed)
                      ChartPoint(
                        weekdayNames[addDays(start, i).weekday - 1],
                        minutes.toDouble(),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StatTile(
                  label: 'With other people',
                  value: minutesLabel(week.withPeople),
                  icon: Icons.group_outlined,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Free working time',
                  value: minutesLabel(week.freeWork),
                  icon: Icons.spa_outlined,
                  color: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          if (focus != null) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  Icon(
                    Icons.center_focus_strong_rounded,
                    color: context.colors.tertiary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Longest gap: ${minutesLabel(focus.duration.inMinutes)}',
                          style: context.text.titleMedium,
                        ),
                        Text(
                          '${Fmt.weekday(focus.start)}, '
                          '${context.clock(focus.start)} – ${context.clock(focus.end)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SectionHeader('By calendar'),
          if (week.byCalendar.isEmpty)
            const AppCard(child: Text('No timed events this week')),
          if (week.byCalendar.isNotEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final MapEntry(key: id, value: minutes)
                      in week.byCalendar.entries)
                    _CalendarShare(
                      name: calendars.byId(id)?.name ?? 'Deleted calendar',
                      color: context.calendarColor(id),
                      minutes: minutes,
                      share: minutes / week.byCalendar.values.first,
                      onTap: () => context.push<void>(
                        CalendarDetailPage(calendarId: id),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CalendarShare extends StatelessWidget {
  const _CalendarShare({
    required this.name,
    required this.color,
    required this.minutes,
    required this.share,
    required this.onTap,
  });

  final String name;
  final Color color;
  final int minutes;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: context.text.titleSmall)),
              Text(minutesLabel(minutes), style: context.text.bodyMedium),
            ],
          ),
          LinearProgressIndicator(
            value: share,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: color,
            backgroundColor: color.withValues(alpha: 0.14),
          ),
        ],
      ),
    ),
  );
}
