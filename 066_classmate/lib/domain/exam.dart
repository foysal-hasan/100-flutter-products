import 'package:classmate/core/core.dart';

import 'study.dart';

class Topic extends Equatable {
  const Topic(this.title, {this.isDone = false});

  final String title;
  final bool isDone;

  @override
  List<Object?> get props => [title, isDone];
}

class Exam extends Entity {
  const Exam({
    required this.id,
    required this.courseId,
    required this.title,
    required this.start,
    required this.duration,
    required this.room,
    this.seat = '',
    this.topics = const [],
  });

  @override
  final String id;
  final String courseId;
  final String title;
  final DateTime start;
  final int duration;
  final String room;
  final String seat;
  final List<Topic> topics;

  DateTime get end => start.add(Duration(minutes: duration));
  bool isPast(DateTime now) => end.isBefore(now);
  int daysUntil(DateTime now) => dayGap(now, start);

  double get readiness =>
      topics.isEmpty ? 0 : topics.where((t) => t.isDone).length / topics.length;

  Exam withTopics(List<Topic> topics) => Exam(
    id: id,
    courseId: courseId,
    title: title,
    start: start,
    duration: duration,
    room: room,
    seat: seat,
    topics: topics,
  );

  @override
  List<Object?> get props => [
    id,
    courseId,
    title,
    start,
    duration,
    room,
    seat,
    topics,
  ];
}

/// Calendar days from [a] to [b]. Rounded from hours so daylight-saving days
/// still count as one day.
int dayGap(DateTime a, DateTime b) =>
    (b.dateOnly.difference(a.dateOnly).inHours / 24).round();

/// Spreads the open topics of [exam] evenly over the days before it and adds a
/// final review on the last day. Empty when the exam is today or past, or when
/// no topic is open.
List<StudySession> planRevision(
  Exam exam,
  DateTime now, {
  int minutes = 45,
  int hour = 18,
  String Function() createId = newId,
}) {
  final open = exam.topics.where((t) => !t.isDone).toList();
  final days = exam.daysUntil(now);
  if (open.isEmpty || days < 1) return const [];
  DateTime at(int offset) =>
      DateTime(now.year, now.month, now.day + offset, hour);
  // Study days are tomorrow up to the day before; the last one is for review
  // when there is more than one.
  final studyDays = days <= 2 ? 1 : days - 2;
  final firstDay = days == 1 ? 0 : 1;
  final perDay = <int, int>{};
  final plan = <StudySession>[];
  for (final (i, topic) in open.indexed) {
    final offset = firstDay + i * studyDays ~/ open.length;
    final slot = perDay.update(offset, (n) => n + 1, ifAbsent: () => 0);
    plan.add(
      StudySession(
        id: createId(),
        courseId: exam.courseId,
        examId: exam.id,
        title: topic.title,
        start: at(offset).add(Duration(minutes: slot * (minutes + 10))),
        minutes: minutes,
      ),
    );
  }
  if (days > 1) {
    final slot = perDay[days - 1];
    plan.add(
      StudySession(
        id: createId(),
        courseId: exam.courseId,
        examId: exam.id,
        title: 'Full review: ${exam.title}',
        start: at(days - 1).add(
          Duration(minutes: slot == null ? 0 : (slot + 1) * (minutes + 10)),
        ),
        minutes: minutes,
      ),
    );
  }
  return plan;
}
