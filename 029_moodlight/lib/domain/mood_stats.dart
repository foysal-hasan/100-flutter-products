import 'package:moodlight/core/core.dart';

import 'activity.dart';
import 'mood_entry.dart';

/// Mean score from 1 to 5, or null without entries.
double? averageMood(Iterable<MoodEntry> entries) => entries.isEmpty
    ? null
    : entries.fold<int>(0, (sum, e) => sum + e.mood.score) / entries.length;

/// Entries of [day], earliest first.
List<MoodEntry> entriesOn(DateTime day, Iterable<MoodEntry> entries) =>
    entries.where((e) => e.at.isSameDay(day)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));

/// Average mood of every logged day.
Map<DateTime, double> dailyMood(Iterable<MoodEntry> entries) {
  final days = <DateTime, List<MoodEntry>>{};
  for (final entry in entries) {
    (days[entry.day] ??= []).add(entry);
  }
  return days.map((day, list) => MapEntry(day, averageMood(list)!));
}

List<MoodEntry> entriesSince(Iterable<MoodEntry> entries, DateTime from) =>
    entries.where((e) => !e.at.isBefore(from)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));

/// Consecutive logged days ending today, or yesterday if today is still open.
int checkInStreak(Iterable<MoodEntry> entries, DateTime today) {
  final days = {for (final e in entries) e.day};
  var cursor = today.dateOnly;
  if (!days.contains(cursor)) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// Mood on days with an activity against days without it.
class ActivityEffect extends Equatable {
  const ActivityEffect({
    required this.activityId,
    required this.days,
    required this.withIt,
    required this.withoutIt,
  });

  final String activityId;
  final int days;
  final double withIt;
  final double withoutIt;

  double get effect => withIt - withoutIt;

  @override
  List<Object?> get props => [activityId, days, withIt, withoutIt];
}

/// Fewest days on each side before a comparison is shown.
const minimumDays = 3;

/// Effects from most uplifting to most draining. Activities seen on fewer
/// than [minimumDays] days are left out.
List<ActivityEffect> activityEffects(Iterable<MoodEntry> entries) {
  final moods = dailyMood(entries);
  final daysOf = <String, Set<DateTime>>{};
  for (final entry in entries) {
    for (final id in entry.activities) {
      (daysOf[id] ??= {}).add(entry.day);
    }
  }
  double mean(Iterable<double> values) =>
      values.reduce((a, b) => a + b) / values.length;
  return [
    for (final MapEntry(key: id, value: days) in daysOf.entries)
      if (days.length >= minimumDays &&
          moods.length - days.length >= minimumDays)
        ActivityEffect(
          activityId: id,
          days: days.length,
          withIt: mean(days.map((d) => moods[d]!)),
          withoutIt: mean([
            for (final MapEntry(key: day, value: mood) in moods.entries)
              if (!days.contains(day)) mood,
          ]),
        ),
  ]..sort((a, b) => b.effect.compareTo(a.effect));
}

/// Average mood for Monday to Sunday; null for weekdays without entries.
List<double?> moodByWeekday(Iterable<MoodEntry> entries) {
  final days = dailyMood(entries);
  return [
    for (var weekday = 1; weekday <= 7; weekday++)
      () {
        final values = [
          for (final MapEntry(key: day, value: mood) in days.entries)
            if (day.weekday == weekday) mood,
        ];
        return values.isEmpty
            ? null
            : values.reduce((a, b) => a + b) / values.length;
      }(),
  ];
}

enum SleepBand {
  short('Under 6 h'),
  medium('6 to 7.5 h'),
  long('8 h or more');

  const SleepBand(this.label);

  final String label;

  static SleepBand of(double hours) => hours < 6
      ? short
      : hours < 8
      ? medium
      : long;
}

/// Average mood per sleep band, for bands with [minimumDays] entries.
Map<SleepBand, double> moodBySleep(Iterable<MoodEntry> entries) => {
  for (final band in SleepBand.values)
    if (entries
            .where(
              (e) =>
                  e.sleepHours != null && SleepBand.of(e.sleepHours!) == band,
            )
            .toList()
        case final matching when matching.length >= minimumDays)
      band: averageMood(matching)!,
};

/// Emotions by frequency, most common first.
List<(String, int)> topEmotions(Iterable<MoodEntry> entries, {int count = 5}) {
  final counts = <String, int>{};
  for (final entry in entries) {
    for (final emotion in entry.emotions) {
      counts[emotion] = (counts[emotion] ?? 0) + 1;
    }
  }
  final sorted = counts.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  return [for (final e in sorted.take(count)) (e.key, e.value)];
}

/// Monday of the week containing [day].
DateTime weekOf(DateTime day) =>
    DateTime(day.year, day.month, day.day - day.weekday + 1);

/// Days in the week of [week] on which the goal's activity was logged.
int goalDays(Goal goal, Iterable<MoodEntry> entries, DateTime week) {
  final start = weekOf(week);
  final end = DateTime(start.year, start.month, start.day + 7);
  return {
    for (final e in entries)
      if (!e.at.isBefore(start) &&
          e.at.isBefore(end) &&
          e.activities.contains(goal.activityId))
        e.day,
  }.length;
}

/// Weeks in a row the goal was met. The running week counts once it is met and
/// does not break the streak before that.
int goalStreak(Goal goal, Iterable<MoodEntry> entries, DateTime now) {
  var week = weekOf(now);
  var streak = 0;
  if (goalDays(goal, entries, week) >= goal.perWeek) streak++;
  while (true) {
    week = DateTime(week.year, week.month, week.day - 7);
    if (goalDays(goal, entries, week) < goal.perWeek) return streak;
    streak++;
  }
}
