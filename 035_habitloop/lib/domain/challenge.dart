import 'package:habitloop/core/core.dart';

import 'habit.dart';
import 'schedule.dart';

enum ChallengeState { upcoming, active, won, lost }

/// "Do this habit [goal] times within [days] days."
class Challenge extends Entity {
  const Challenge({
    required this.id,
    required this.habitId,
    required this.title,
    required this.start,
    required this.days,
    required this.goal,
    this.reward = '',
  });

  @override
  final String id;
  final String habitId;
  final String title;
  final DateTime start;
  final int days;
  final int goal;

  /// What the user promised themselves.
  final String reward;

  DateTime get end => addDays(start, days - 1);

  @override
  List<Object?> get props => [id, habitId, title, start, days, goal, reward];
}

class ChallengeStatus extends Equatable {
  const ChallengeStatus({
    required this.state,
    required this.done,
    required this.chances,
    required this.goal,
  });

  factory ChallengeStatus.of(Challenge challenge, Habit habit, DateTime today) {
    var done = 0;
    var chances = 0;
    for (var i = 0; i < challenge.days; i++) {
      final day = addDays(challenge.start, i);
      if (day.isAfter(today.dateOnly)) {
        if (canCount(habit, day)) chances++;
      } else if (habit.isDone(day) && canCount(habit, day)) {
        done++;
      } else if (day == today.dateOnly && canCount(habit, day)) {
        chances++;
      }
    }
    final state = done >= challenge.goal
        ? ChallengeState.won
        : done + chances < challenge.goal
        ? ChallengeState.lost
        : challenge.start.dateOnly.isAfter(today.dateOnly)
        ? ChallengeState.upcoming
        : ChallengeState.active;
    return ChallengeStatus(
      state: state,
      done: done,
      chances: chances,
      goal: challenge.goal,
    );
  }

  final ChallengeState state;
  final int done;

  /// Days left on which the habit can still be done.
  final int chances;
  final int goal;

  double get progress => (done / goal).clamp(0, 1);

  /// Days that can be missed without losing.
  int get spare => done + chances - goal;

  @override
  List<Object?> get props => [state, done, chances, goal];
}

/// Whether [day] can add to a challenge. With a weekly quota every day can.
bool canCount(Habit habit, DateTime day) => switch (habit.schedule.type) {
  ScheduleType.perWeek => true,
  ScheduleType.weekdays => habit.schedule.days.contains(day.weekday),
  ScheduleType.interval =>
    daysBetween(habit.createdAt, day) % habit.schedule.count == 0,
};

/// The most a challenge of [days] days starting on [start] can ask for.
int possibleDays(Habit habit, DateTime start, int days) => [
  for (var i = 0; i < days; i++)
    if (canCount(habit, addDays(start, i))) i,
].length;
