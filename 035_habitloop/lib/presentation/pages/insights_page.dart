import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/insights.dart';
import '../../domain/schedule.dart';
import '../../domain/streaks.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/heatmap.dart';
import '../widgets/mood_cards.dart';
import 'habit_page.dart';
import 'week_review_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Habit>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing to show yet',
        message: 'Complete a few habits and patterns appear here.',
      ),
      builder: (context, all) {
        final today = context.today;
        final pauses = context.pauses;
        final habits = activeHabits(all);
        final checkIns = context.watch<CollectionCubit<CheckIn>>().state.items;
        final review = WeekReview.of(
          habits,
          checkIns,
          weekOf(today),
          today,
          pauses,
        );
        final streaks = [
          for (final h in habits) (h, currentStreak(h, today, pauses)),
        ]..sort((a, b) => _days(b.$2).compareTo(_days(a.$2)));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _ReviewCard(review: review),
            const SectionHeader('Last 16 weeks'),
            AppCard(
              child: Heatmap(
                color: context.colors.primary,
                today: today,
                valueOf: (day) {
                  final t = tally(habits, day, today, pauses);
                  return t.due == 0 ? null : t.done / t.due;
                },
              ),
            ),
            const SectionHeader('Mood and habits'),
            MoodLinksCard(links: moodLinks(habits, checkIns)),
            const SizedBox(height: Gap.md),
            MoodTrendCard(checkIns: checkIns, today: today),
            const SectionHeader('By weekday'),
            _WeekdayCard(rates: weekdayRates(habits, today, pauses)),
            const SectionHeader('Running streaks'),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final (habit, streak) in streaks.take(5))
                    ListTile(
                      leading: HabitBadge(habit: habit, size: 38),
                      title: Text(habit.name),
                      trailing: Text(
                        streak.label,
                        style: context.text.titleMedium,
                      ),
                      onTap: () =>
                          context.push<void>(HabitPage(habitId: habit.id)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  static int _days(Streak streak) => streak.length * (streak.inWeeks ? 7 : 1);
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final WeekReview review;

  @override
  Widget build(BuildContext context) {
    final change = review.change;
    return Material(
      color: const Color(0xFF14532D),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push<void>(const WeekReviewPage()),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This week',
                style: context.text.labelLarge?.copyWith(
                  color: const Color(0xFF86EFAC),
                ),
              ),
              Text(
                review.rate == null
                    ? 'No habits due'
                    : Fmt.percent(review.rate!),
                style: context.text.displayMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
              Text(
                [
                  if (change != null)
                    change.abs() < 0.005
                        ? 'Same as last week'
                        : '${(change.abs() * 100).round()} points ${change > 0 ? 'above' : 'below'} last week',
                  '${review.perfectDays} perfect ${review.perfectDays == 1 ? 'day' : 'days'}',
                ].join('  ·  '),
                style: context.text.bodyMedium?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: Gap.lg),
              Row(
                children: [
                  Text(
                    'Open weekly review',
                    style: context.text.labelLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekdayCard extends StatelessWidget {
  const _WeekdayCard({required this.rates});

  final List<double?> rates;

  @override
  Widget build(BuildContext context) {
    var best = -1;
    for (final (i, rate) in rates.indexed) {
      if (rate != null && (best < 0 || rate > rates[best]!)) best = i;
    }
    if (best < 0) {
      return const AppCard(child: Text('A week of history is needed.'));
    }
    String name(int i) => Fmt.pattern('EEEE', DateTime(2024, 1, i + 1));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${name(best)} is your strongest day.',
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: Gap.md),
          BarChart(
            height: 130,
            highlight: best,
            format: (v) => v == 0 ? '' : '${v.round()}%',
            points: [
              for (final (i, rate) in rates.indexed)
                ChartPoint(name(i).substring(0, 3), (rate ?? 0) * 100),
            ],
          ),
        ],
      ),
    );
  }
}
