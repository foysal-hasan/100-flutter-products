import 'package:quizarena/core/core.dart';

import '../../domain/career.dart';
import '../../domain/scoring.dart';
import '../arena_context.dart';
import '../pages/daily_page.dart';
import 'arena_rays.dart';
import 'category_style.dart';

/// Overall level with the way to the next one.
class LevelBar extends StatelessWidget {
  const LevelBar({super.key, required this.career});

  final Career career;

  @override
  Widget build(BuildContext context) {
    final left = xpForLevel(career.level + 1) - career.xp;
    return InkWell(
      onTap: () => AppShell.goTo(context, 4),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: const ShapeDecoration(
              color: arenaPurple,
              shape: StarBorder.polygon(sides: 6, pointRounding: 0.3),
            ),
            child: Text(
              '${career.level}',
              style: context.text.titleMedium?.copyWith(color: Colors.white),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Level ${career.level}',
                        style: context.text.titleSmall,
                      ),
                    ),
                    Text(
                      '$left XP to level ${career.level + 1}',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: levelProgress(career.xp),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: context.colors.outlineVariant,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Today's challenge with the current streak.
class DailyCard extends StatelessWidget {
  const DailyCard({super.key, required this.career});

  final Career career;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = career.dailyOn(now);
    final streak = career.dailyStreak(now);
    return ArenaRays(
      color: arenaPurple,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Daily\nchallenge',
                  style: context.text.headlineLarge?.copyWith(
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
              Column(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: coinColor,
                    size: 44,
                  ),
                  Text(
                    '$streak ${streak == 1 ? 'day' : 'days'}',
                    style: context.text.titleSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            today == null
                ? 'Seven questions, the same for everyone. One attempt.'
                : 'Done with ${today.correct} of ${today.total} right. New '
                      'questions at midnight.',
            style: context.text.bodyMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: coinColor,
                  foregroundColor: const Color(0xFF2A0F4A),
                ),
                onPressed: today == null
                    ? context.playDaily
                    : () => context.push<void>(const DailyPage()),
                child: Text(today == null ? 'Play today' : 'See results'),
              ),
              if (today == null)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => context.push<void>(const DailyPage()),
                  child: const Text('Calendar'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
