import 'package:fastwindow/core/core.dart';

import 'challenge.dart';
import 'fast.dart';
import 'fast_stats.dart';
import 'intake.dart';
import 'schedule.dart';

enum UpdateKind { goal, longFast, planned, water, challenge, recap }

class FastUpdate extends Equatable {
  const FastUpdate({
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.targetId,
  });

  final UpdateKind kind;
  final String title;
  final String body;
  final DateTime at;

  /// Fast or challenge id, depending on [kind].
  final String? targetId;

  @override
  List<Object?> get props => [kind, title, body, at, targetId];
}

/// Events of the last two weeks, newest first.
List<FastUpdate> buildUpdates({
  required List<Fast> fasts,
  required List<DayPlan> schedule,
  required List<Drink> drinks,
  required List<Meal> meals,
  required List<Challenge> challenges,
  required int waterGoal,
  required DateTime now,
}) {
  final updates = <FastUpdate>[];
  void add(
    UpdateKind kind,
    String title,
    String body,
    DateTime at, [
    String? targetId,
  ]) => updates.add(
    FastUpdate(
      kind: kind,
      title: title,
      body: body,
      at: at,
      targetId: targetId,
    ),
  );
  final active = fasts.where((f) => f.isActive).firstOrNull;
  if (active != null) {
    if (active.elapsed(now).inHours >= longFastHours) {
      add(
        UpdateKind.longFast,
        'Still fasting?',
        'The timer passed $longFastHours hours. End it if you have eaten.',
        active.start.add(const Duration(hours: longFastHours)),
        active.id,
      );
    } else if (active.reachedGoal(now)) {
      add(
        UpdateKind.goal,
        'You reached ${active.goalHours} hours',
        'End the fast whenever you are ready.',
        active.goalTime,
        active.id,
      );
    }
  } else {
    final planned = currentPlanned(schedule, now);
    if (planned != null) {
      add(
        UpdateKind.planned,
        'Your ${planned.hours} hour fast was planned',
        'It was due at ${Fmt.time(planned.start)}. Start now, or leave it today.',
        planned.start,
      );
    }
  }
  if (now.hour >= 17) {
    final water = waterOn(now, drinks);
    if (water < waterGoal / 2) {
      add(
        UpdateKind.water,
        'Less than half of your water goal',
        '${Fmt.percent(water / waterGoal)} so far today.',
        DateTime(now.year, now.month, now.day, 17),
      );
    }
  }
  for (final challenge in challenges) {
    final hits = challengeHits(
      challenge,
      fasts: fasts,
      drinks: drinks,
      meals: meals,
      waterGoal: waterGoal,
    );
    if (hits.length >= challenge.target) {
      add(
        UpdateKind.challenge,
        'Challenge complete: ${challenge.title}',
        '${challenge.target} of ${challenge.target} ${challenge.kind.unit}.',
        hits[challenge.target - 1],
        challenge.id,
      );
    }
  }
  final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
  for (var i = 0; i < 2; i++) {
    final end = DateTime(monday.year, monday.month, monday.day - 7 * i);
    final start = DateTime(end.year, end.month, end.day - 7);
    final week = endedSince(
      fasts,
      start,
    ).where((f) => f.end!.isBefore(end)).toList();
    final average = averageHours(week);
    if (average == null) continue;
    add(
      UpdateKind.recap,
      'Week of ${Fmt.dayMonth(start)}',
      '${week.length} fasts, ${average.toStringAsFixed(1)} hours on average, ${Fmt.percent(goalRate(week)!)} of goals reached.',
      DateTime(end.year, end.month, end.day, 8),
    );
  }
  final oldest = DateTime(now.year, now.month, now.day - 14);
  return updates
      .where((u) => !u.at.isBefore(oldest) && !u.at.isAfter(now))
      .toList()
    ..sort((a, b) => b.at.compareTo(a.at));
}
