import 'package:habitloop/core/core.dart';

import 'challenge.dart';
import 'habit.dart';
import 'insights.dart';
import 'schedule.dart';
import 'streaks.dart';

enum NudgeKind { atRisk, quota, challenge, milestone, won, checkIn }

/// An entry of the inbox, derived from today's state.
class Nudge extends Equatable {
  const Nudge({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.habitId,
    this.challengeId,
  });

  final String id;
  final NudgeKind kind;
  final String title;
  final String body;
  final String? habitId;
  final String? challengeId;

  @override
  List<Object?> get props => [id, kind, title, body, habitId, challengeId];
}

const milestoneDays = [7, 21, 30, 66, 100, 200, 365];

List<Nudge> buildNudges({
  required List<Habit> habits,
  required List<Challenge> challenges,
  required List<CheckIn> checkIns,
  required List<Pause> pauses,
  required DateTime now,
  required DateTime today,
}) {
  final stamp = CheckIn.idFor(today);
  final nudges = <Nudge>[];
  for (final habit in habits) {
    if (habit.isSkipped(today, pauses) || habit.isDone(today)) continue;
    final streak = currentStreak(habit, today, pauses);
    if (habit.schedule.type == ScheduleType.perWeek) {
      final (:needed, :left) = habit.weeklyQuota(today);
      if (needed > 0 && needed >= left) {
        nudges.add(
          Nudge(
            id: 'quota-${habit.id}-$stamp',
            kind: NudgeKind.quota,
            title: habit.name,
            body: needed > left
                ? 'This week is out of reach. A fresh one starts Monday.'
                : 'Needed every remaining day to reach ${habit.schedule.label.toLowerCase()}',
            habitId: habit.id,
          ),
        );
      }
      continue;
    }
    if (!habit.isDue(today)) continue;
    if (milestoneDays.contains(streak.length + 1)) {
      nudges.add(
        Nudge(
          id: 'milestone-${habit.id}-$stamp',
          kind: NudgeKind.milestone,
          title: habit.name,
          body: 'Today makes it ${streak.length + 1} in a row',
          habitId: habit.id,
        ),
      );
    } else if (streak.length >= 3) {
      nudges.add(
        Nudge(
          id: 'risk-${habit.id}-$stamp',
          kind: NudgeKind.atRisk,
          title: habit.name,
          body: '${streak.phrase}. Keep it alive.',
          habitId: habit.id,
        ),
      );
    }
  }
  for (final challenge in challenges) {
    final habit = habits.where((h) => h.id == challenge.habitId).firstOrNull;
    if (habit == null) continue;
    final status = ChallengeStatus.of(challenge, habit, today);
    if (status.state == ChallengeState.active && status.spare == 0) {
      nudges.add(
        Nudge(
          id: 'edge-${challenge.id}-$stamp',
          kind: NudgeKind.challenge,
          title: challenge.title,
          body: 'No misses left. ${status.goal - status.done} to go.',
          challengeId: challenge.id,
        ),
      );
    } else if (status.state == ChallengeState.won) {
      nudges.add(
        Nudge(
          id: 'won-${challenge.id}',
          kind: NudgeKind.won,
          title: '${challenge.title} completed',
          body: challenge.reward.isEmpty
              ? 'You did it ${status.done} times.'
              : 'Time for your reward: ${challenge.reward}',
          challengeId: challenge.id,
        ),
      );
    }
  }
  if (now.hour >= 18 && !checkIns.any((c) => c.day.isSameDay(today))) {
    nudges.add(
      Nudge(
        id: 'checkin-$stamp',
        kind: NudgeKind.checkIn,
        title: 'How was today?',
        body: 'A mood and one line are enough.',
      ),
    );
  }
  return nudges..sort((a, b) => a.kind.index.compareTo(b.kind.index));
}
