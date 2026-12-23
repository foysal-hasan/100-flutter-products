import 'package:habitloop/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/schedule.dart';
import '../pages/habit_page.dart';
import 'habit_visuals.dart';

/// Habits that go together with better or worse days.
class MoodLinksCard extends StatelessWidget {
  const MoodLinksCard({super.key, required this.links});

  final List<MoodLink> links;

  @override
  Widget build(BuildContext context) => links.isEmpty
      ? const AppCard(
          child: Text(
            'Check in on a few more days to see which habits go with a good '
            'mood.',
          ),
        )
      : AppCard(
          padding: const EdgeInsets.fromLTRB(0, 6, 0, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final link in links.take(3))
                ListTile(
                  leading: HabitBadge(habit: link.habit, size: 38),
                  title: Text(link.habit.name),
                  subtitle: Text(
                    link.difference > 0
                        ? 'Better mood on these days'
                        : 'Lower mood on these days',
                  ),
                  trailing: Text(
                    '${link.difference > 0 ? '+' : ''}${link.difference.toStringAsFixed(1)}',
                    style: context.text.titleLarge?.copyWith(
                      color: context.readable(
                        link.difference > 0
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFEA580C),
                      ),
                    ),
                  ),
                  onTap: () =>
                      context.push<void>(HabitPage(habitId: link.habit.id)),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(
                  'On a scale of five. A link, not proof of a cause.',
                  style: context.text.bodySmall?.copyWith(color: context.muted),
                ),
              ),
            ],
          ),
        );
}

/// Mood of the last two weeks as a row of faces.
class MoodTrendCard extends StatelessWidget {
  const MoodTrendCard({super.key, required this.checkIns, required this.today});

  final List<CheckIn> checkIns;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final c in checkIns) c.id: c};
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 13; i >= 0; i--)
            Expanded(
              child: Builder(
                builder: (context) {
                  final day = addDays(today, -i);
                  final mood = byId[CheckIn.idFor(day)]?.mood;
                  return Semantics(
                    label:
                        '${Fmt.dayMonth(day)}: ${mood == null ? 'no check-in' : moodNames[mood - 1]}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Container(
                          height: 14.0 + (mood ?? 0) * 11,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: mood == null
                                ? context.colors.outlineVariant
                                : moodColors[mood - 1],
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${day.day}',
                          style: context.text.labelSmall?.copyWith(
                            fontSize: 10,
                            color: context.muted,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
