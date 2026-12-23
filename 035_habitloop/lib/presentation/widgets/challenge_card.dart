import 'package:habitloop/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/habit.dart';
import '../../domain/schedule.dart';
import '../pages/challenge_page.dart';
import 'habit_visuals.dart';

extension ChallengeStateVisuals on ChallengeState {
  String get label => switch (this) {
    ChallengeState.upcoming => 'Upcoming',
    ChallengeState.active => 'Running',
    ChallengeState.won => 'Won',
    ChallengeState.lost => 'Not this time',
  };

  Color get color => switch (this) {
    ChallengeState.upcoming => const Color(0xFF2563EB),
    ChallengeState.active => const Color(0xFFEA580C),
    ChallengeState.won => const Color(0xFF16A34A),
    ChallengeState.lost => const Color(0xFF64748B),
  };
}

class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    super.key,
    required this.challenge,
    required this.habit,
  });

  final Challenge challenge;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final status = ChallengeStatus.of(challenge, habit, today);
    final color = Color(habit.color);
    final left = daysBetween(today, challenge.end);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        onTap: () =>
            context.push<void>(ChallengePage(challengeId: challenge.id)),
        child: Row(
          children: [
            ProgressRing(
              value: status.progress,
              size: 64,
              thickness: 7,
              color: color,
              child: Icon(
                status.state == ChallengeState.won
                    ? Icons.emoji_events_rounded
                    : habit.icon.data,
                color: context.readable(color),
              ),
            ),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(challenge.title, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${status.done} of ${status.goal}${status.state == ChallengeState.active ? ', $left ${left == 1 ? 'day' : 'days'} left' : ''}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: Gap.sm),
                  Pill(
                    status.state == ChallengeState.active
                        ? switch (status.spare) {
                            0 => 'No misses left',
                            1 => '1 miss left',
                            final n => '$n misses left',
                          }
                        : status.state.label,
                    color: context.readable(
                      status.state == ChallengeState.active && status.spare > 1
                          ? const Color(0xFF16A34A)
                          : status.state.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
