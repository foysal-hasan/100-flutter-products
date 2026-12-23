import 'package:moodlight/core/core.dart';

import 'activity.dart';
import 'mood_entry.dart';
import 'mood_stats.dart';

enum MomentKind { recap, goal, streak, memory, support }

/// Something worth looking at, derived from the journal.
class Moment extends Equatable {
  const Moment({
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.targetId,
  });

  final MomentKind kind;
  final String title;
  final String body;
  final DateTime at;

  /// Entry or activity id, depending on [kind].
  final String? targetId;

  @override
  List<Object?> get props => [kind, title, body, at, targetId];
}

const _streakSteps = [7, 30, 100, 365];

/// A bright entry from an earlier month on the same day number, else the
/// latest favourite older than two weeks.
MoodEntry? memoryFor(Iterable<MoodEntry> entries, DateTime now) {
  final old =
      entries
          .where((e) => now.difference(e.at).inDays > 14 && e.note.isNotEmpty)
          .toList()
        ..sort((a, b) => b.at.compareTo(a.at));
  return old
          .where((e) => e.at.day == now.day && e.mood.score >= 4)
          .firstOrNull ??
      old.where((e) => e.isFavorite).firstOrNull;
}

/// True when each of the last three logged days averaged low or worse.
bool hasHardStretch(Iterable<MoodEntry> entries, DateTime now) {
  final days = dailyMood(
    entriesSince(entries, DateTime(now.year, now.month, now.day - 7)),
  );
  final latest = days.keys.toList()..sort((a, b) => b.compareTo(a));
  return latest.length >= 3 && latest.take(3).every((d) => days[d]! <= 2);
}

/// Moments of the last weeks, newest first.
List<Moment> buildMoments({
  required List<MoodEntry> entries,
  required List<Goal> goals,
  required List<Activity> activities,
  required DateTime now,
}) {
  final moments = <Moment>[];
  final names = {for (final a in activities) a.id: a.name};
  if (hasHardStretch(entries, now)) {
    moments.add(
      Moment(
        kind: MomentKind.support,
        title: 'A few heavy days',
        body: 'Your support plan is one tap away.',
        at: now,
      ),
    );
  }
  final thisWeek = weekOf(now);
  for (var i = 1; i <= 4; i++) {
    final start = DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7 * i);
    final end = DateTime(start.year, start.month, start.day + 7);
    final week = entries.where(
      (e) => !e.at.isBefore(start) && e.at.isBefore(end),
    );
    final average = averageMood(week);
    if (average == null) continue;
    final previous = averageMood(
      entries.where(
        (e) =>
            !e.at.isBefore(DateTime(start.year, start.month, start.day - 7)) &&
            e.at.isBefore(start),
      ),
    );
    final change = previous == null ? 0 : average - previous;
    moments.add(
      Moment(
        kind: MomentKind.recap,
        title: 'Week of ${Fmt.dayMonth(start)}',
        body:
            'Average ${average.toStringAsFixed(1)}, ${change.abs() < 0.15
                ? 'much like the week before'
                : change > 0
                ? 'brighter than the week before'
                : 'heavier than the week before'}.',
        at: DateTime(end.year, end.month, end.day, 8),
      ),
    );
    for (final goal in goals) {
      if (goalDays(goal, entries, start) >= goal.perWeek) {
        moments.add(
          Moment(
            kind: MomentKind.goal,
            title: 'Goal met: ${names[goal.activityId] ?? 'Activity'}',
            body:
                '${goal.perWeek} ${goal.perWeek == 1 ? 'day' : 'days'} in the week of ${Fmt.dayMonth(start)}.',
            at: DateTime(end.year, end.month, end.day, 7),
            targetId: goal.activityId,
          ),
        );
      }
    }
  }
  final streak = checkInStreak(entries, now);
  final reached = _streakSteps.where((s) => streak >= s).lastOrNull;
  if (reached != null) {
    moments.add(
      Moment(
        kind: MomentKind.streak,
        title: '$reached days of checking in',
        body: 'You noticed how you feel, day after day.',
        at: DateTime(now.year, now.month, now.day - (streak - reached)),
      ),
    );
  }
  final memory = memoryFor(entries, now);
  if (memory != null) {
    moments.add(
      Moment(
        kind: MomentKind.memory,
        title: 'Remember ${Fmt.date(memory.at)}?',
        body: memory.note,
        at: DateTime(now.year, now.month, now.day),
        targetId: memory.id,
      ),
    );
  }
  return moments..sort((a, b) => b.at.compareTo(a.at));
}
