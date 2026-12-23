import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/insights.dart';
import '../../domain/schedule.dart';
import '../widgets/habit_visuals.dart';
import 'habit_page.dart';

/// Results of one week, with the weeks before one tap away.
class WeekReviewPage extends StatefulWidget {
  const WeekReviewPage({super.key});

  @override
  State<WeekReviewPage> createState() => _WeekReviewPageState();
}

class _WeekReviewPageState extends State<WeekReviewPage> {
  int _weeksAgo = 0;

  String _advice(WeekReview review) {
    final weakest = review.rows.lastOrNull;
    if (weakest == null) return 'Nothing was due this week.';
    final (habit, done, due) = weakest;
    if (done == due) return 'Everything done. Change nothing.';
    return done / due < 0.5
        ? '${habit.name} is struggling. Make it smaller, or tie it to a trigger.'
        : '${habit.name} has the most room to grow.';
  }

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final start = addDays(weekOf(today), -7 * _weeksAgo);
    final review = WeekReview.of(
      activeHabits(context.watch<CollectionCubit<Habit>>().state.items),
      context.watch<CollectionCubit<CheckIn>>().state.items,
      start,
      today,
      context.pauses,
    );
    final change = review.change;
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly review')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Week before',
                onPressed: _weeksAgo >= 26
                    ? null
                    : () => setState(() => _weeksAgo++),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '${Fmt.dayMonth(start)} to ${Fmt.dayMonth(addDays(start, 6))}',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Week after',
                onPressed: _weeksAgo == 0
                    ? null
                    : () => setState(() => _weeksAgo--),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Completed',
                  value: review.rate == null
                      ? 'None'
                      : Fmt.percent(review.rate!),
                  caption: change == null
                      ? null
                      : '${change >= 0 ? '+' : ''}${(change * 100).round()} points',
                  color: (change ?? 0) >= 0
                      ? context.colors.primary
                      : context.colors.error,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Perfect days',
                  value: '${review.perfectDays}',
                  caption: 'of 7',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Mood',
                  value: review.mood == null
                      ? 'None'
                      : review.mood!.toStringAsFixed(1),
                  caption: review.mood == null
                      ? 'no check-ins'
                      : moodNames[review.mood!.round() - 1],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.tips_and_updates_outlined),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(_advice(review), style: context.text.bodyLarge),
                ),
              ],
            ),
          ),
          if (review.rows.isNotEmpty) const SectionHeader('Habit by habit'),
          for (final (habit, done, due) in review.rows)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push<void>(HabitPage(habitId: habit.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    HabitBadge(habit: habit, size: 40),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(habit.name, style: context.text.titleSmall),
                          const SizedBox(height: 7),
                          LinearProgressIndicator(
                            value: done / due,
                            minHeight: 7,
                            color: Color(habit.color),
                            backgroundColor: context.colors.outlineVariant,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text(
                        '$done/$due',
                        textAlign: TextAlign.end,
                        style: context.text.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
