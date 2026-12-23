import 'package:mathsprint/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/daily.dart';
import '../../domain/player.dart';
import '../../domain/run.dart';
import '../pages/skill_page.dart';
import '../train_context.dart';
import 'style.dart';
import 'track_view.dart';

/// Today's set on a track that fills with the streak of the week.
class DailyCard extends StatelessWidget {
  const DailyCard({super.key, required this.player, required this.runs});

  final Player player;
  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final done = dailyRunOn(runs, now);
    final streak = dailyStreak(runs, now);
    final week = runsThisWeek(runs, now);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily set', style: context.text.headlineSmall),
                    Text(
                      done == null
                          ? '20 problems, the same for everyone'
                          : '${done.correct} of $dailyCount right in '
                                '${raceTime(done.ms)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Pill(
                streak == 1 ? '1 day' : '$streak days',
                icon: Icons.local_fire_department_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          TrackView(player: player, progress: week / player.weeklyGoal),
          const SizedBox(height: 6),
          Text(
            '$week of ${player.weeklyGoal} runs this week',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: done == null ? context.startDaily : null,
            child: Text(done == null ? 'Start today\'s set' : 'Done for today'),
          ),
        ],
      ),
    );
  }
}

/// The most useful next step.
class CoachCard extends StatelessWidget {
  const CoachCard({super.key, required this.tip});

  final CoachTip tip;

  void _act(BuildContext context) {
    switch (tip.kind) {
      case TipKind.daily:
        context.startDaily();
      case TipKind.trouble:
        AppShell.goTo(context, 1);
      case TipKind.goal:
        AppShell.goTo(context, 3);
      case TipKind.start || TipKind.levelUp || TipKind.neglected:
        context.push<void>(SkillPage(skill: tip.skill!));
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    color: Color.alphaBlend(
      context.colors.tertiary.withValues(alpha: 0.10),
      context.colors.surfaceContainerLow,
    ),
    onTap: () => _act(context),
    child: Row(
      spacing: 12,
      children: [
        Icon(
          Icons.sports_rounded,
          size: 28,
          color: context.colors.brightness == Brightness.dark
              ? const Color(0xFF8FB3FF)
              : context.colors.tertiary,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tip.title, style: context.text.titleSmall),
              Text(tip.body, style: context.text.bodySmall),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
