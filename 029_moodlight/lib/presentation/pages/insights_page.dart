import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../../domain/mood_stats.dart';
import '../widgets/insight_cards.dart';
import '../widgets/layout.dart';
import '../widgets/mood_face.dart';
import 'activities_page.dart';
import 'calendar_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 30;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Insights'),
      actions: [
        IconButton(
          tooltip: 'Activities',
          onPressed: () => context.push<void>(const ActivitiesPage()),
          icon: const Icon(Icons.category_outlined),
        ),
        const SizedBox(width: 6),
      ],
    ),
    body: CollectionView<MoodEntry>(
      builder: (context, all) {
        final now = DateTime.now();
        DateTime daysAgo(int n) => DateTime(now.year, now.month, now.day - n);
        final entries = entriesSince(all, daysAgo(_days - 1));
        final before = all.where(
          (e) =>
              e.at.isBefore(daysAgo(_days - 1)) &&
              !e.at.isBefore(daysAgo(_days * 2 - 1)),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<int>(
              values: const [30, 90, 330],
              selected: _days,
              labelOf: (d) => d == 330 ? 'Eleven months' : '$d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: 14),
            if (dailyMood(entries).length < 3)
              const EmptyState(
                icon: Icons.auto_graph_rounded,
                title: 'Not enough check-ins',
                message: 'Three days are enough to draw a first picture.',
              )
            else ...[
              _Overview(entries: entries, previous: averageMood(before)),
              const SectionHeader('What moves your mood'),
              EffectsCard(effects: activityEffects(entries)),
              const SectionHeader('Days of the week'),
              WeekdayCard(moods: moodByWeekday(entries)),
              if (moodBySleep(entries) case final sleep
                  when sleep.length > 1) ...[
                const SectionHeader('After sleeping'),
                SleepCard(moods: sleep),
              ],
              const SectionHeader('Words you use most'),
              EmotionsCard(emotions: topEmotions(entries)),
              const SizedBox(height: 16),
              Text(
                'These are patterns in what you wrote, not causes and not a diagnosis.',
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _Overview extends StatelessWidget {
  const _Overview({required this.entries, required this.previous});

  final List<MoodEntry> entries;
  final double? previous;

  @override
  Widget build(BuildContext context) {
    final average = averageMood(entries)!;
    final change = previous == null ? null : average - previous!;
    final days = dailyMood(entries);
    final ordered = days.keys.toList()..sort();
    // Weekly buckets keep long ranges readable.
    final step = ordered.length > 60 ? 7 : 1;
    final values = [
      for (var i = 0; i < ordered.length; i += step)
        () {
          final part = ordered.skip(i).take(step).map((d) => days[d]!);
          return part.reduce((a, b) => a + b) / part.length;
        }(),
    ];
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              MoodFace(Mood.ofScore(average), size: 68),
              const SizedBox(width: 16),
              Expanded(
                child: MetricGrid(
                  columns: 2,
                  metrics: [
                    Metric(
                      label: 'Average of 5',
                      value: average.toStringAsFixed(1),
                    ),
                    Metric(
                      label: 'Since before',
                      value: change == null
                          ? '--'
                          : '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LineChart(
            values: values,
            height: 120,
            labels: [Fmt.dayMonth(ordered.first), Fmt.dayMonth(ordered.last)],
          ),
          const SizedBox(height: 18),
          MoodBar(entries: entries),
        ],
      ),
    );
  }
}
