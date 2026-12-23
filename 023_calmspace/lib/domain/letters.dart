import 'package:calmspace/core/core.dart';

import 'course.dart';
import 'practice.dart';

enum LetterKind { lesson, milestone, streak, recap }

/// A gentle note computed from the practice log.
class Letter extends Equatable {
  const Letter({
    required this.kind,
    required this.date,
    required this.title,
    required this.body,
    this.courseId,
  });

  final LetterKind kind;
  final DateTime date;
  final String title;
  final String body;

  /// Course to open when tapped.
  final String? courseId;

  @override
  List<Object?> get props => [kind, date, title, body, courseId];
}

List<Letter> buildLetters({
  required List<Sitting> sittings,
  required List<Course> courses,
  required DateTime now,
  required int goalMinutes,
  bool grace = true,
}) {
  final letters = <Letter>[];
  final today = now.dateOnly;
  for (final course in courses) {
    final progress = CourseProgress(course, sittings, now);
    final next = progress.next;
    if (progress.started &&
        next != null &&
        progress.status(next) == LessonStatus.open) {
      letters.add(
        Letter(
          kind: LetterKind.lesson,
          date: today.add(const Duration(hours: 6)),
          title: 'Your next lesson is open',
          body: '${course.title}: ${course.lessons[next].title}',
          courseId: course.id,
        ),
      );
    }
  }
  final streak = practiceStreak(sittings, now, grace: grace);
  if (streak >= 2 && minutesOn(sittings, now) == 0) {
    letters.add(
      Letter(
        kind: LetterKind.streak,
        date: today,
        title: '$streak days and counting',
        body: 'Three quiet minutes today keep it going.',
      ),
    );
  }
  // Weekly recaps are written on Mondays about the week before.
  final monday = daysBefore(today, today.weekday - 1);
  for (var week = 0; week < 5; week++) {
    final end = daysBefore(monday, week * 7);
    final start = daysBefore(end, 7);
    final done = [
      for (final s in sittings)
        if (!s.date.isBefore(start) && s.date.isBefore(end)) s,
    ];
    if (done.isEmpty) continue;
    final minutes = done.fold<int>(0, (s, x) => s + x.minutes);
    final days = {for (final s in done) s.date.dateOnly}.length;
    letters.add(
      Letter(
        kind: LetterKind.recap,
        date: end.add(const Duration(hours: 8)),
        title: '$minutes minutes last week',
        body: '${done.length} practices on $days days.',
      ),
    );
  }
  // The practice that carried the total over each hundred minutes.
  var total = 0;
  for (final s in [...sittings]..sort((a, b) => a.date.compareTo(b.date))) {
    final before = total ~/ 100;
    total += s.minutes;
    if (total ~/ 100 > before) {
      letters.add(
        Letter(
          kind: LetterKind.milestone,
          date: s.date,
          title: '${total ~/ 100 * 100} minutes of quiet',
          body: 'You passed it with ${s.title}.',
        ),
      );
    }
  }
  return letters
    ..removeWhere((l) => l.date.isAfter(now))
    ..sort((a, b) => b.date.compareTo(a.date));
}
