import 'package:habitloop/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/habit.dart';
import '../../domain/schedule.dart';
import '../widgets/challenge_card.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/log_sheet.dart';
import 'challenge_form_page.dart';
import 'habit_page.dart';

class ChallengePage extends StatelessWidget {
  const ChallengePage({super.key, required this.challengeId});

  final String challengeId;

  void _delete(BuildContext context, Challenge challenge) {
    final cubit = context.read<CollectionCubit<Challenge>>()
      ..remove(challenge.id);
    context
      ..undoToast('Challenge deleted', () => cubit.add(challenge))
      ..pop<void>();
  }

  String _summary(
    ChallengeStatus status,
    int daysLeft,
  ) => switch (status.state) {
    ChallengeState.upcoming =>
      'Starts in ${-daysLeft} ${daysLeft == -1 ? 'day' : 'days'}',
    ChallengeState.active when status.spare == 0 =>
      'Every remaining day counts now.',
    ChallengeState.active =>
      '${status.goal - status.done} more to win. You can miss ${status.spare}.',
    ChallengeState.won => 'You made it.',
    ChallengeState.lost =>
      'You got ${status.done} of ${status.goal}. That is still ${status.done} more than none.',
  };

  @override
  Widget build(BuildContext context) {
    final challenge = context.watch<CollectionCubit<Challenge>>().byId(
      challengeId,
    );
    final habit = context.watch<CollectionCubit<Habit>>().byId(
      challenge?.habitId ?? '',
    );
    if (challenge == null || habit == null) return const Scaffold();
    final today = context.today;
    final status = ChallengeStatus.of(challenge, habit, today);
    final color = Color(habit.color);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Delete challenge',
            onPressed: () => _delete(context, challenge),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: status.state == ChallengeState.active
            ? FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => showLogSheet(context, habit, today),
                child: Text(
                  habit.isDone(today) ? 'Done today, change' : 'Log today',
                ),
              )
            : OutlinedButton(
                onPressed: () => context.push<void>(
                  ChallengeFormPage(habitId: habit.id, template: challenge),
                ),
                child: const Text('Run it again'),
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Center(
            child: ProgressRing(
              value: status.progress,
              size: 180,
              thickness: 18,
              color: color,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${status.done}', style: context.text.displayMedium),
                  Text(
                    'of ${status.goal}',
                    style: context.text.bodyLarge?.copyWith(
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text(
            challenge.title,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            _summary(status, daysBetween(challenge.start, today)),
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(color: context.muted),
          ),
          const SizedBox(height: Gap.xl),
          _DayGrid(challenge: challenge, habit: habit, today: today),
          const SizedBox(height: Gap.xl),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: HabitBadge(habit: habit, size: 38),
                  title: Text(habit.name),
                  subtitle: Text(habit.schedule.label),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(HabitPage(habitId: habit.id)),
                ),
                const Divider(indent: 16),
                ListTile(
                  leading: const Icon(Icons.date_range_rounded),
                  title: Text(
                    '${Fmt.dayMonth(challenge.start)} to ${Fmt.dayMonth(challenge.end)}',
                  ),
                  trailing: Pill(
                    status.state.label,
                    color: context.readable(status.state.color),
                  ),
                ),
                if (challenge.reward.isNotEmpty) ...[
                  const Divider(indent: 16),
                  ListTile(
                    leading: const Icon(Icons.card_giftcard_rounded),
                    title: Text(challenge.reward),
                    subtitle: Text(
                      status.state == ChallengeState.won
                          ? 'You earned it'
                          : 'Your reward',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One dot per day of the challenge.
class _DayGrid extends StatelessWidget {
  const _DayGrid({
    required this.challenge,
    required this.habit,
    required this.today,
  });

  final Challenge challenge;
  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.color);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 7,
      runSpacing: 7,
      children: [
        for (var i = 0; i < challenge.days; i++)
          Builder(
            builder: (context) {
              final day = addDays(challenge.start, i);
              final done = !day.isAfter(today) && habit.isDone(day);
              final missed =
                  day.isBefore(today) &&
                  !done &&
                  habit.schedule.type != ScheduleType.perWeek &&
                  canCount(habit, day);
              return Tooltip(
                message: Fmt.weekday(day),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? color
                        : missed
                        ? context.colors.error.withValues(alpha: 0.15)
                        : context.colors.outlineVariant,
                    border: day == today
                        ? Border.all(color: color, width: 2.5)
                        : null,
                  ),
                  child: done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: Colors.white,
                        )
                      : missed
                      ? Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: context.colors.error,
                        )
                      : null,
                ),
              );
            },
          ),
      ],
    );
  }
}
