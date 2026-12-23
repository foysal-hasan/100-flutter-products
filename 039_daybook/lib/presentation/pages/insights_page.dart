import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/diary_search.dart';
import '../../domain/letter.dart';
import '../../domain/writing_stats.dart';
import '../diary_context.dart';
import '../widgets/mood_charts.dart';
import 'milestones_page.dart';
import 'search_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your words')),
    body: CollectionView<DiaryEntry>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing to count yet',
        message: 'Patterns appear after a few entries.',
      ),
      builder: (context, items) {
        final now = DateTime.now();
        final words = items.fold<int>(0, (s, e) => s + e.wordCount);
        final months = wordsByMonth(items, now);
        final rated = newestFirst(
          items.where((e) => e.mood != null),
        ).take(20).toList().reversed.toList();
        final goals = milestones(
          items,
          letters: context.watch<CollectionCubit<Letter>>().state.items.length,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text(Fmt.number(words), style: context.text.displayLarge),
            Text(
              'words in ${countLabel(items.length, 'entry', 'entries')}',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              spacing: 10,
              children: [
                for (final (label, value) in [
                  ('Day streak', '${writingStreak(items, now)}'),
                  ('Longest', '${longestStreak(items)}'),
                  ('Words each', '${(words / items.length).round()}'),
                ])
                  Expanded(
                    child: StatTile(label: label, value: value),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            AppCard(
              onTap: () => context.push<void>(MilestonesPage(goals: goals)),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_outlined,
                    color: context.colors.tertiary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${goals.where((g) => g.reached).length} of '
                      '${goals.length} milestones',
                      style: context.text.titleSmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            if (rated.length > 1) ...[
              const SectionHeader('Mood, last 20 entries'),
              MoodTrend(entries: rated),
              const SectionHeader('Best days of the week'),
              WeekdayMoods(scores: moodByWeekday(items)),
              const SectionHeader('What goes with a good day'),
              TagMoods(
                tags: moodByTag(items),
                onTag: (tag) => context.push<void>(
                  SearchPage(initial: DiaryQuery(tags: {tag})),
                ),
              ),
            ],
            const SectionHeader('Words per month'),
            BarChart(
              highlight: months.length - 1,
              format: (v) => v == 0 ? '' : '${v.round()}',
              points: [
                for (final (month, count) in months)
                  ChartPoint(Fmt.pattern('MMM', month), count.toDouble()),
              ],
            ),
            const SectionHeader('Words you return to'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (word, count) in topWords(items))
                  ActionChip(
                    label: Text('$word  $count'),
                    onPressed: () => context.push<void>(
                      SearchPage(initial: DiaryQuery(text: word)),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
