import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../../domain/mood_stats.dart';
import '../widgets/layout.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';
import '../widgets/year_grid.dart';
import 'day_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  bool _showsYear = false;

  /// Months, or years, back from now.
  int _back = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Calendar'),
      actions: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Month')),
            ButtonSegment(value: true, label: Text('Year')),
          ],
          selected: {_showsYear},
          onSelectionChanged: (value) => setState(() {
            _showsYear = value.first;
            _back = 0;
          }),
        ),
        const SizedBox(width: 16),
      ],
    ),
    body: CollectionView<MoodEntry>(
      builder: (context, entries) {
        final now = DateTime.now();
        final month = DateTime(now.year, now.month - _back);
        final year = now.year - _back;
        final days = dailyMood(entries);
        final period = entries
            .where(
              (e) =>
                  e.at.year == (_showsYear ? year : month.year) &&
                  (_showsYear || e.at.month == month.month),
            )
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _showsYear ? '$year' : Fmt.pattern('MMMM y', month),
                    style: context.text.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Earlier',
                  onPressed: _back < (_showsYear ? 5 : 60)
                      ? () => setState(() => _back++)
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  tooltip: 'Later',
                  onPressed: _back > 0 ? () => setState(() => _back--) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_showsYear)
              YearGrid(year: year, days: days)
            else
              _MonthGrid(month: month, days: days),
            const SizedBox(height: 18),
            _PeriodSummary(entries: period),
          ],
        );
      },
    ),
  );
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.days});

  final DateTime month;
  final Map<DateTime, double> days;

  @override
  Widget build(BuildContext context) {
    final lead = month.weekday - 1;
    final count = DateTime(month.year, month.month + 1, 0).day;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      child: Column(
        children: [
          Row(
            children: [
              for (final name in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var row = 0; row * 7 < lead + count; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: switch (row * 7 + col - lead + 1) {
                      final day when day >= 1 && day <= count => _Day(
                        day: DateTime(month.year, month.month, day),
                        score: days[DateTime(month.year, month.month, day)],
                      ),
                      _ => const SizedBox(height: 58),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.score});

  final DateTime day;
  final double? score;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isFuture = day.isAfter(now);
    final isToday = day.isSameDay(now);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: isFuture ? null : () => context.push<void>(DayPage(day: day)),
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 3,
          children: [
            if (score == null)
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.onSurface.withValues(
                    alpha: isFuture ? 0.03 : 0.07,
                  ),
                  border: isToday
                      ? Border.all(color: context.colors.primary, width: 2)
                      : null,
                ),
              )
            else
              MoodFace(Mood.ofScore(score!), size: 34),
            Text(
              '${day.day}',
              style: context.text.labelSmall?.copyWith(
                color: isToday
                    ? context.colors.primary
                    : isFuture
                    ? context.colors.outline
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodSummary extends StatelessWidget {
  const _PeriodSummary({required this.entries});

  final List<MoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    final average = averageMood(entries);
    if (average == null) {
      return const AppCard(child: Text('No check-ins in this period.'));
    }
    return AppCard(
      child: Column(
        children: [
          MetricGrid(
            metrics: [
              Metric(label: 'Average', value: average.toStringAsFixed(1)),
              Metric(label: 'Check-ins', value: '${entries.length}'),
              Metric(
                label: 'Days logged',
                value: '${dailyMood(entries).length}',
              ),
            ],
          ),
          const SizedBox(height: 16),
          MoodBar(entries: entries),
        ],
      ),
    );
  }
}

/// Proportional bar of all moods with counts.
class MoodBar extends StatelessWidget {
  const MoodBar({super.key, required this.entries});

  final List<MoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    final counts = {
      for (final mood in Mood.values)
        mood: entries.where((e) => e.mood == mood).length,
    };
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Row(
            spacing: 2,
            children: [
              for (final MapEntry(key: mood, value: count) in counts.entries)
                if (count > 0)
                  Expanded(
                    flex: count,
                    child: Container(
                      height: 20,
                      color: context.moodColor(mood),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final MapEntry(key: mood, value: count) in counts.entries)
              Row(
                spacing: 6,
                children: [
                  MoodFace(mood, size: 22),
                  Text('$count', style: context.text.labelLarge),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
