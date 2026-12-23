import 'dart:math' as math;

import 'package:bookclub/core/core.dart';

import 'book.dart';

/// Null when a session may end on [toPage], otherwise the reason.
String? pageProblem(int? toPage, ShelfEntry entry, Book book) {
  if (toPage == null) return 'Enter a page number';
  if (toPage <= entry.page) return 'You are already on page ${entry.page}';
  if (toPage > book.pages) return 'The book has ${book.pages} pages';
  return null;
}

/// Moves the bookmark to [page]. Reaching the last page finishes the book;
/// moving back from it reopens the book.
ShelfEntry moveTo(ShelfEntry entry, Book book, int page, DateTime now) {
  final target = page.clamp(0, book.pages);
  final isDone = target >= book.pages;
  return entry.copyWith(
    page: target,
    status: isDone ? ShelfStatus.finished : ShelfStatus.reading,
    finishedAt: () => isDone ? entry.finishedAt ?? now : null,
  );
}

double progressOf(ShelfEntry? entry, Book book) =>
    entry == null || book.pages <= 0
    ? 0
    : (entry.page / book.pages).clamp(0.0, 1.0);

/// Pages a day needed to read [pagesLeft] before [due]. On the last day, or
/// when it has passed, everything is due at once.
int dailyTarget(int pagesLeft, DateTime due, DateTime now) {
  final days = due.dateOnly.difference(now.dateOnly).inDays;
  final left = math.max(0, pagesLeft);
  return days <= 0 ? left : (left / days).ceil();
}

/// Reading speed from timed sessions, in pages per hour. Null without any.
double? pagesPerHour(Iterable<ReadingSession> sessions) {
  final timed = sessions.where((s) => s.minutes > 0);
  final minutes = timed.fold(0, (sum, s) => sum + s.minutes);
  if (minutes == 0) return null;
  return timed.fold(0, (sum, s) => sum + s.pages) / minutes * 60;
}

/// Day the book is finished if the pace of the last two weeks holds.
DateTime? projectedFinish(
  int pagesLeft,
  Iterable<ReadingSession> sessions,
  DateTime now,
) {
  if (pagesLeft <= 0) return null;
  final recent = sessions
      .where((s) => now.difference(s.at).inDays < 14)
      .toList();
  if (recent.isEmpty) return null;
  final first = recent.map((s) => s.at).reduce((a, b) => a.isBefore(b) ? a : b);
  final days = now.dateOnly.difference(first.dateOnly).inDays + 1;
  final perDay = recent.fold(0, (sum, s) => sum + s.pages) / days;
  if (perDay <= 0) return null;
  return DateTime(now.year, now.month, now.day + (pagesLeft / perDay).ceil());
}

Map<DateTime, int> pagesByDay(Iterable<ReadingSession> sessions) {
  final result = <DateTime, int>{};
  for (final s in sessions) {
    final day = s.at.dateOnly;
    result[day] = (result[day] ?? 0) + s.pages;
  }
  return result;
}

/// Days in a row with reading. Today only counts once something was read, but
/// does not break the chain before it is over.
int readingStreak(Iterable<ReadingSession> sessions, DateTime now) {
  final days = pagesByDay(sessions).keys.toSet();
  var day = now.dateOnly;
  if (!days.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

class YearGoal {
  const YearGoal({required this.done, required this.goal, required this.lead});

  final int done;
  final int goal;

  /// Books ahead of schedule; negative when behind.
  final int lead;

  double get progress => goal <= 0 ? 0 : (done / goal).clamp(0.0, 1.0);

  String get summary {
    if (done >= goal) return 'Goal reached';
    if (lead == 0) return 'Right on schedule';
    final books = lead.abs() == 1 ? '1 book' : '${lead.abs()} books';
    return lead > 0 ? '$books ahead of schedule' : '$books behind schedule';
  }
}

YearGoal yearGoal(Iterable<ShelfEntry> shelf, int goal, DateTime now) {
  final done = shelf
      .where(
        (e) =>
            e.status == ShelfStatus.finished && e.finishedAt?.year == now.year,
      )
      .length;
  final start = DateTime(now.year);
  final length = DateTime(now.year + 1).difference(start).inDays;
  final passed = now.dateOnly.difference(start).inDays + 1;
  return YearGoal(
    done: done,
    goal: goal,
    lead: done - (goal * passed / length).floor(),
  );
}
