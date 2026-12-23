import 'package:daybook/core/core.dart' show DateOnly;

import 'diary_entry.dart';

DateTime _previousDay(DateTime d) => DateTime(d.year, d.month, d.day - 1);

/// Consecutive days written, ending today or yesterday.
int writingStreak(Iterable<DiaryEntry> entries, DateTime today) {
  final days = {for (final e in entries) e.date.dateOnly};
  var day = today.dateOnly;
  if (!days.contains(day)) day = _previousDay(day);
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = _previousDay(day);
  }
  return streak;
}

int longestStreak(Iterable<DiaryEntry> entries) {
  final days = {for (final e in entries) e.date.dateOnly}.toList()..sort();
  var longest = 0;
  var run = 0;
  DateTime? last;
  for (final day in days) {
    run = last != null && _previousDay(day) == last ? run + 1 : 1;
    if (run > longest) longest = run;
    last = day;
  }
  return longest;
}

/// Mean mood of [entries] from 1 to 5, or null when none has a mood.
double? averageMood(Iterable<DiaryEntry> entries) {
  final scores = [for (final e in entries) ?e.mood?.score];
  return scores.isEmpty
      ? null
      : scores.fold(0, (sum, s) => sum + s) / scores.length;
}

/// Mean mood per weekday, Monday first.
List<double?> moodByWeekday(Iterable<DiaryEntry> entries) => [
  for (var day = 1; day <= 7; day++)
    averageMood(entries.where((e) => e.date.weekday == day)),
];

/// How much better or worse days with a tag feel than the overall average.
/// Tags need [minimum] rated entries. Best first.
List<(String, double)> moodByTag(List<DiaryEntry> entries, {int minimum = 3}) {
  final overall = averageMood(entries);
  if (overall == null) return const [];
  final result = <(String, double)>[];
  for (final (tag, _) in tagCounts(entries)) {
    final rated = entries.where((e) => e.tags.contains(tag) && e.mood != null);
    if (rated.length < minimum) continue;
    result.add((tag, averageMood(rated)! - overall));
  }
  return result..sort((a, b) => b.$2.compareTo(a.$2));
}

/// Words written in each of the [months] months up to [now], oldest first.
List<(DateTime, int)> wordsByMonth(
  Iterable<DiaryEntry> entries,
  DateTime now, {
  int months = 6,
}) => [
  for (var i = months - 1; i >= 0; i--)
    (
      DateTime(now.year, now.month - i),
      entries
          .where(
            (e) =>
                DateTime(e.date.year, e.date.month) ==
                DateTime(now.year, now.month - i),
          )
          .fold(0, (sum, e) => sum + e.wordCount),
    ),
];

/// A goal with its current progress.
class Milestone {
  const Milestone(this.title, this.description, this.current, this.target);

  final String title;
  final String description;
  final int current;
  final int target;

  bool get reached => current >= target;
  double get progress => (current / target).clamp(0, 1);
}

List<Milestone> milestones(List<DiaryEntry> entries, {int letters = 0}) {
  final words = entries.fold(0, (sum, e) => sum + e.wordCount);
  final longest = longestStreak(entries);
  final answered = {
    for (final e in entries)
      if (e.prompt.isNotEmpty) e.prompt,
  }.length;
  final years = {for (final e in entries) e.date.year}.length;
  return [
    Milestone('First page', 'Write an entry', entries.length, 1),
    Milestone('Small book', 'Write 25 entries', entries.length, 25),
    Milestone('Thick book', 'Write 100 entries', entries.length, 100),
    Milestone('Five in a row', 'Write five days running', longest, 5),
    Milestone('A whole month', 'Write 30 days running', longest, 30),
    Milestone('Thousand words', 'Write 1,000 words', words, 1000),
    Milestone('Novella', 'Write 20,000 words', words, 20000),
    Milestone('Good questions', 'Answer ten prompts', answered, 10),
    Milestone('Time traveller', 'Write to your future self', letters, 1),
    Milestone('Long view', 'Write in three different years', years, 3),
  ];
}
