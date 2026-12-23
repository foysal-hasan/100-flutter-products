import 'package:stridemap/core/core.dart';

import 'gear.dart';
import 'race.dart';
import 'run.dart';
import 'run_stats.dart';
import 'workout.dart';

enum ActivityKind { record, weeklyGoal, shoe, missed, race }

/// Something worth telling the runner, derived from their data.
class ActivityItem extends Equatable {
  const ActivityItem({
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    required this.targetId,
  });

  final ActivityKind kind;
  final String title;
  final String body;
  final DateTime at;

  /// Run, shoe, workout or race id, depending on [kind].
  final String targetId;

  @override
  List<Object?> get props => [kind, title, body, at, targetId];
}

/// Events of the last 60 days, newest first.
List<ActivityItem> buildActivity({
  required List<Run> runs,
  required List<Shoe> shoes,
  required List<Workout> workouts,
  required List<Race> races,
  required double weeklyGoalKm,
  required int firstDay,
  required DistanceUnit unit,
  required DateTime now,
}) {
  final items = <ActivityItem>[];
  for (final km in recordDistances) {
    for (final record in recordHistory(runs, km).skip(1)) {
      items.add(
        ActivityItem(
          kind: ActivityKind.record,
          title: 'New $km km best',
          body:
              '${Fmt.clock(Duration(seconds: record.seconds))} in ${record.run.title}',
          at: record.run.startedAt,
          targetId: record.run.id,
        ),
      );
    }
  }
  final ordered = [...runs]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  final weeks = <DateTime, double>{};
  for (final run in ordered) {
    final week = weekStart(run.startedAt, firstDay);
    final before = weeks[week] ?? 0;
    final after = weeks[week] = before + run.distanceKm;
    if (before < weeklyGoalKm && after >= weeklyGoalKm) {
      items.add(
        ActivityItem(
          kind: ActivityKind.weeklyGoal,
          title: 'Weekly goal reached',
          body:
              '${unit.distance(weeklyGoalKm, decimals: 0)} done with ${run.title}',
          at: run.startedAt,
          targetId: run.id,
        ),
      );
    }
  }
  for (final shoe in shoes.where((s) => !s.retired)) {
    var km = shoe.startKm;
    for (final run in ordered.where((r) => r.shoeId == shoe.id)) {
      final before = shoeWear(shoe, km);
      km += run.distanceKm;
      final after = shoeWear(shoe, km);
      if (after != before) {
        items.add(
          ActivityItem(
            kind: ActivityKind.shoe,
            title: after == ShoeWear.replace
                ? '${shoe.name} reached its limit'
                : '${shoe.name} is wearing out',
            body:
                '${unit.distance(km, decimals: 0)} of ${unit.distance(shoe.limitKm, decimals: 0)}',
            at: run.startedAt,
            targetId: shoe.id,
          ),
        );
      }
    }
  }
  final matches = matchWorkouts(workouts, runs);
  for (final workout in workouts) {
    if (workoutStatus(workout, matches[workout.id], now) ==
        WorkoutStatus.missed) {
      items.add(
        ActivityItem(
          kind: ActivityKind.missed,
          title: 'Missed ${workout.type.label.toLowerCase()} run',
          body: '${unit.distance(workout.distanceKm)} was planned. Move it?',
          at: DateTime(
            workout.date.year,
            workout.date.month,
            workout.date.day,
            23,
            59,
          ),
          targetId: workout.id,
        ),
      );
    }
  }
  for (final race in races) {
    final notice = DateTime(
      race.date.year,
      race.date.month,
      race.date.day - 14,
      8,
    );
    if (race.daysLeft(now) >= 0 && !notice.isAfter(now)) {
      items.add(
        ActivityItem(
          kind: ActivityKind.race,
          title: '${race.name} is coming up',
          body: 'Target ${Fmt.clock(Duration(seconds: race.targetSeconds))}',
          at: notice,
          targetId: race.id,
        ),
      );
    }
  }
  final oldest = DateTime(now.year, now.month, now.day - 60);
  return items.where((i) => i.at.isAfter(oldest) && !i.at.isAfter(now)).toList()
    ..sort((a, b) => b.at.compareTo(a.at));
}
