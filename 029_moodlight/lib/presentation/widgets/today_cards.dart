import 'package:moodlight/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/mood_entry.dart';
import '../../domain/mood_stats.dart';
import '../../domain/reflection.dart';
import '../pages/day_page.dart';
import '../pages/goals_page.dart';
import '../pages/reflection_page.dart';
import '../pages/support_page.dart';
import 'layout.dart';
import 'mood_context.dart';
import 'mood_face.dart';

/// Faces of the last seven days and the check-in streak.
class WeekFaces extends StatelessWidget {
  const WeekFaces({super.key, required this.entries});

  final List<MoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = dailyMood(entries);
    final streak = checkInStreak(entries, now);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 6; i >= 0; i--)
                Expanded(
                  child: _DayFace(
                    day: DateTime(now.year, now.month, now.day - i),
                    score: days[DateTime(now.year, now.month, now.day - i)],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: context.colors.tertiary,
              ),
              Text(
                streak == 1 ? '1 day in a row' : '$streak days in a row',
                style: context.text.labelLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayFace extends StatelessWidget {
  const _DayFace({required this.day, required this.score});

  final DateTime day;
  final double? score;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => context.push<void>(DayPage(day: day)),
    child: Column(
      spacing: 6,
      children: [
        Text(
          Fmt.pattern('E', day).substring(0, 2),
          style: context.text.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (score == null)
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.onSurface.withValues(alpha: 0.06),
            ),
            child: Icon(
              Icons.add_rounded,
              size: 18,
              color: context.colors.onSurfaceVariant,
            ),
          )
        else
          MoodFace(Mood.ofScore(score!), size: 34),
      ],
    ),
  );
}

/// Question of the day, or today's answer.
class PromptCard extends StatelessWidget {
  const PromptCard({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final written = context.reflections
        .where((r) => r.at.isSameDay(now))
        .firstOrNull;
    final color = context.colors.tertiary;
    return AppCard(
      color: Color.alphaBlend(
        color.withValues(alpha: 0.14),
        context.colors.surfaceContainerLow,
      ),
      padding: const EdgeInsets.all(18),
      onTap: () => context.push<void>(
        ReflectionPage(
          prompt: written?.prompt ?? promptFor(now),
          reflection: written,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  written == null ? 'A question for today' : 'Written today',
                  style: context.text.labelLarge?.copyWith(color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  written?.prompt ?? promptFor(now),
                  style: context.text.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: color,
            child: Icon(
              written == null ? Icons.edit_rounded : Icons.check_rounded,
              color: context.colors.onTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class GoalsSection extends StatelessWidget {
  const GoalsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final goals = context.goals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'This week',
          actionLabel: goals.isEmpty ? 'Set a goal' : 'All goals',
          onAction: () => context.push<void>(const GoalsPage()),
        ),
        if (goals.isEmpty)
          const AppCard(
            child: Text('Pick something that lifts you and do it on purpose.'),
          ),
        for (final goal in goals.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GoalRow(goal: goal),
          ),
      ],
    );
  }
}

/// Weekly dots of one goal.
class GoalRow extends StatelessWidget {
  const GoalRow({super.key, required this.goal, this.onTap});

  final Goal goal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final activity = context.activity(goal.activityId);
    final done = goalDays(goal, context.entries, DateTime.now());
    final isMet = done >= goal.perWeek;
    return InfoRow(
      leading: TintedIcon(
        activity == null ? Icons.star_rounded : activityIcon(activity),
        color: context.colors.tertiary,
      ),
      title: activity?.name ?? 'Deleted activity',
      subtitle: isMet
          ? 'Done for this week'
          : '${goal.perWeek - done} more ${goal.perWeek - done == 1 ? 'day' : 'days'}',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          for (var i = 0; i < goal.perWeek; i++)
            Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < done
                    ? context.colors.tertiary
                    : context.colors.tertiary.withValues(alpha: 0.18),
              ),
            ),
        ],
      ),
      onTap: onTap ?? () => context.push<void>(const GoalsPage()),
    );
  }
}

/// Shown after several low days.
class SupportNudge extends StatelessWidget {
  const SupportNudge({super.key});

  @override
  Widget build(BuildContext context) => InfoRow(
    leading: TintedIcon(
      Icons.volunteer_activism_rounded,
      color: context.colors.primary,
    ),
    title: 'It has been heavy lately',
    subtitle: 'Your own support plan is here when you want it.',
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(const SupportPage()),
  );
}
