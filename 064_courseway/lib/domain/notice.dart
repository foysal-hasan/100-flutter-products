import 'package:courseway/core/core.dart';

import 'community.dart';
import 'course.dart';
import 'enrolment.dart';
import 'study_plan.dart';

enum NoticeKind { plan, reply, project, quiz, certificate, update }

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.targetId,
    required this.at,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;

  /// Course or thread to open.
  final String targetId;
  final DateTime at;

  @override
  List<Object?> get props => [id, kind, title, body, targetId, at];
}

/// Inbox entries, newest first.
List<Notice> noticesFor({
  required DateTime now,
  required String userName,
  required List<Course> courses,
  required List<Enrolment> enrolments,
  required List<Thread> threads,
  required Map<String, String> teacherNames,
  required Set<String> following,
  required PlannedDay? today,
}) {
  final byId = {for (final c in courses) c.id: c};
  final notices = <Notice?>[
    if (today != null)
      Notice(
        id: 'plan:${Fmt.pattern('y-MM-dd', now)}',
        kind: NoticeKind.plan,
        title: '${today.minutes} minutes planned for today',
        body: today.lessons.map((l) => l.lesson.title).join(', '),
        targetId: today.lessons.first.course.id,
        at: now.dateOnly,
      ),
    for (final e in enrolments)
      if (byId[e.id] case final course?)
        switch (e.stage(course)) {
          CourseStage.project => Notice(
            id: 'project:${e.id}',
            kind: NoticeKind.project,
            title: 'All lessons of ${course.title} done',
            body: 'Hand in the project to unlock the final quiz.',
            targetId: e.id,
            at: _latest(e) ?? e.enrolledAt,
          ),
          CourseStage.quiz => Notice(
            id: 'quiz:${e.id}',
            kind: NoticeKind.quiz,
            title: 'The final quiz is open',
            body: '${course.title}: ${Fmt.percent(passMark)} to pass.',
            targetId: e.id,
            at: e.project.submittedAt!,
          ),
          CourseStage.certified => Notice(
            id: 'certificate:${e.id}',
            kind: NoticeKind.certificate,
            title: 'You earned a certificate',
            body: course.title,
            targetId: e.id,
            at: e.certifiedAt!,
          ),
          CourseStage.learning => null,
        },
    for (final thread in threads)
      if (thread.author == userName)
        for (final reply in thread.replies)
          if (reply.author != userName)
            Notice(
              id: 'reply:${reply.id}',
              kind: NoticeKind.reply,
              title: '${reply.author} answered your question',
              body: reply.text,
              targetId: thread.id,
              at: reply.at,
            ),
    for (final course in courses)
      if (following.contains(course.teacherId) &&
          now.difference(course.updatedAt).inDays < 30)
        Notice(
          id: 'update:${course.id}:${course.updatedAt.toIso8601String()}',
          kind: NoticeKind.update,
          title: '${teacherNames[course.teacherId]} updated a course',
          body: course.title,
          targetId: course.id,
          at: course.updatedAt,
        ),
  ].nonNulls.toList();
  return notices..sort((a, b) => b.at.compareTo(a.at));
}

DateTime? _latest(Enrolment e) => e.completed.isEmpty
    ? null
    : e.completed.values.reduce((a, b) => a.isAfter(b) ? a : b);
