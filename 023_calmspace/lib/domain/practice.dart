import 'package:calmspace/core/core.dart';

/// A finished period of practice.
class Sitting extends Entity {
  const Sitting({
    required this.id,
    required this.title,
    required this.date,
    required this.minutes,
    this.meditationId,
    this.courseId,
    this.lesson,
    this.before,
    this.after,
  });

  @override
  final String id;
  final String title;
  final DateTime date;
  final int minutes;
  final String? meditationId;
  final String? courseId;

  /// Zero-based lesson of [courseId].
  final int? lesson;

  /// Mood from 1 to 5 before and after, when recorded.
  final int? before;
  final int? after;

  int? get lift => before == null || after == null ? null : after! - before!;

  Sitting copyWith({int? after}) => Sitting(
    id: id,
    title: title,
    date: date,
    minutes: minutes,
    meditationId: meditationId,
    courseId: courseId,
    lesson: lesson,
    before: before,
    after: after ?? this.after,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    date,
    minutes,
    meditationId,
    courseId,
    lesson,
    before,
    after,
  ];
}

DateTime daysBefore(DateTime day, int count) =>
    DateTime(day.year, day.month, day.day - count);

int minutesOn(List<Sitting> sittings, DateTime day) => sittings
    .where((s) => s.date.isSameDay(day))
    .fold(0, (sum, s) => sum + s.minutes);

/// Minutes practised on each of the seven days ending on [today].
List<(DateTime, int)> minutesByDay(List<Sitting> sittings, DateTime today) => [
  for (var i = 6; i >= 0; i--)
    (daysBefore(today, i), minutesOn(sittings, daysBefore(today, i))),
];

/// Days in a row with practice. An unfinished today does not break the streak.
/// With [grace], one missed day is forgiven for every seven practised.
int practiceStreak(
  List<Sitting> sittings,
  DateTime today, {
  bool grace = true,
}) {
  final days = {for (final s in sittings) s.date.dateOnly};
  var count = 0;
  var sinceGrace = 7;
  for (var i = days.contains(today.dateOnly) ? 0 : 1; ; i++) {
    if (days.contains(daysBefore(today, i))) {
      count++;
      sinceGrace++;
    } else if (grace &&
        count > 0 &&
        sinceGrace >= 7 &&
        days.contains(daysBefore(today, i + 1))) {
      sinceGrace = 0;
    } else {
      return count;
    }
  }
}

class Milestone extends Equatable {
  const Milestone(this.title, this.detail, this.current, this.target);

  final String title;
  final String detail;
  final int current;
  final int target;

  bool get reached => current >= target;
  double get progress => (current / target).clamp(0, 1);

  @override
  List<Object?> get props => [title, detail, current, target];
}

List<Milestone> milestones(
  List<Sitting> sittings,
  DateTime today, {
  required int journalEntries,
  required int coursesFinished,
  bool grace = true,
}) {
  final minutes = sittings.fold<int>(0, (s, x) => s + x.minutes);
  final streak = practiceStreak(sittings, today, grace: grace);
  final dawn = sittings.where((s) => s.date.hour < 8).length;
  final lifted = sittings.where((s) => (s.lift ?? 0) > 0).length;
  final longest = sittings.fold<int>(
    0,
    (m, s) => s.minutes > m ? s.minutes : m,
  );
  return [
    Milestone('First breath', 'Finish one practice', sittings.length, 1),
    Milestone('Settled', 'Practise 7 days in a row', streak, 7),
    Milestone('Five hours', 'Sit for 300 minutes in total', minutes, 300),
    Milestone('Long sit', 'Stay for 20 minutes at once', longest, 20),
    Milestone('Dawn', 'Practise before 8 am five times', dawn, 5),
    Milestone('Lighter', 'Feel better after 10 practices', lifted, 10),
    Milestone('On paper', 'Write 10 journal entries', journalEntries, 10),
    Milestone('Whole path', 'Finish a course', coursesFinished, 1),
  ];
}
