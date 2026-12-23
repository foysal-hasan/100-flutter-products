import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/habit.dart';
import '../../domain/progress.dart';
import '../library_context.dart';
import '../widgets/book_cover.dart';
import '../widgets/reading_heatmap.dart';
import 'book_page.dart';

/// Reading habit: today, streaks, the last weeks and finished books.
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<ReadingDay>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'No reading yet',
        message: 'Your habit shows up here after the first page.',
      ),
      builder: (context, days) {
        final now = DateTime.now();
        final goal = context.settings.dailyGoal;
        final week = lastDays(now, 7);
        final minutes = [for (final day in week) minutesOn(days, day)];
        final total = minutes.fold<double>(0, (a, b) => a + b).round();
        final before = lastDays(
          DateTime(now.year, now.month, now.day - 7),
          7,
        ).fold<double>(0, (sum, day) => sum + minutesOn(days, day)).round();
        final books = {for (final b in context.all<Book>()) b.id: b};
        final finished = [
          for (final p in context.all<ReadingProgress>())
            if (p.finishedAt?.year == now.year) ?books[p.id],
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Row(
              spacing: Gap.md,
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.local_fire_department_rounded,
                    value: '${readingStreak(days, goal, now)} days',
                    label: 'Streak',
                    caption: 'Best ${longestStreak(days, goal)}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    icon: Icons.speed_rounded,
                    color: context.colors.tertiary,
                    value: '${readingSpeed(days)}',
                    label: 'Words a minute',
                    caption: 'Last 14 days',
                  ),
                ),
              ],
            ),
            const SectionHeader('This week'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(readingTime(total), style: context.text.headlineSmall),
                  Text(
                    before == 0
                        ? 'Goal: $goal minutes a day'
                        : total >= before
                        ? '${readingTime(total - before)} more than the week before'
                        : '${readingTime(before - total)} less than the week before',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  BarChart(
                    height: 140,
                    format: (v) => v == 0 ? '' : '${v.round()}',
                    points: [
                      for (final (i, day) in week.indexed)
                        ChartPoint(
                          Fmt.pattern('E', day),
                          minutes[i],
                          color: minutes[i] >= goal
                              ? context.colors.tertiary
                              : context.colors.primary.withValues(alpha: .4),
                        ),
                    ],
                  ),
                  const SizedBox(height: Gap.md),
                  Row(
                    spacing: 6,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: context.colors.tertiary,
                      ),
                      Text(
                        '$goal minutes or more',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SectionHeader('Last 12 weeks'),
            ReadingHeatmap(days: days, goal: goal),
            SectionHeader(
              '${finished.length} of ${context.settings.yearlyGoal} books in '
              '${now.year}',
            ),
            LinearProgressIndicator(
              value: (finished.length / context.settings.yearlyGoal).clamp(
                0,
                1,
              ),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: Gap.lg),
            if (finished.isEmpty)
              const Text('Finished books line up here.')
            else
              Wrap(
                spacing: Gap.lg,
                runSpacing: Gap.lg,
                children: [
                  for (final book in finished)
                    InkWell(
                      onTap: () =>
                          context.push<void>(BookPage(bookId: book.id)),
                      child: SizedBox(width: 84, child: BookCover(book)),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}
