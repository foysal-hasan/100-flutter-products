import 'package:classmate/core/core.dart';

import 'assignment.dart';
import 'exam.dart';
import 'planner.dart';
import 'planner_settings.dart';

enum NoticeKind { overdue, due, exam, attendance, grade, plan }

/// An inbox entry derived from planner data. [id] changes when the situation
/// does, so a read notice can become unread again.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.targetId,
    required this.courseId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;

  /// Assignment, exam or course to open.
  final String targetId;
  final String courseId;

  @override
  List<Object?> get props => [id, kind, title, body, targetId, courseId];
}

/// Most urgent first.
List<Notice> buildNotices(Planner planner, PlannerSettings settings) {
  final now = planner.now;
  String course(String id) => planner.course(id)?.name ?? 'Course';
  final notices = <Notice>[];
  for (final a in planner.openAssignments) {
    final late = a.isOverdue(now);
    if (!late && dayGap(now, a.due) > settings.remindDays) continue;
    notices.add(
      Notice(
        id: '${late ? 'late' : 'due'}_${a.id}',
        kind: late ? NoticeKind.overdue : NoticeKind.due,
        title: a.title,
        body: '${course(a.courseId)}. ${dueLabel(a.due, now)}.',
        targetId: a.id,
        courseId: a.courseId,
      ),
    );
  }
  for (final e in planner.upcomingExams) {
    final days = e.daysUntil(now);
    if (days > settings.remindDays + 7) continue;
    final open = e.topics.where((t) => !t.isDone).length;
    notices.add(
      Notice(
        id: 'exam_${e.id}_${days <= settings.remindDays}',
        kind: NoticeKind.exam,
        title: e.title,
        body:
            '${switch (days) {
              0 => 'Today',
              1 => 'Tomorrow',
              _ => 'In $days days',
            }}, ${e.room}. ${open == 0 ? 'All topics revised.' : '$open ${open == 1 ? 'topic' : 'topics'} left to revise.'}',
        targetId: e.id,
        courseId: e.courseId,
      ),
    );
  }
  for (final c in planner.courses) {
    final summary = planner.attendanceOf(c.id);
    if (summary.counted == 0 || !summary.isBelow(settings.minimumAttendance)) {
      continue;
    }
    final recovery = summary.recovery(settings.minimumAttendance);
    notices.add(
      Notice(
        id: 'attendance_${c.id}_${summary.attended}_${summary.counted}',
        kind: NoticeKind.attendance,
        title: '${c.name} attendance is ${Fmt.percent(summary.rate!)}',
        body: recovery == null
            ? 'Below your ${settings.minimumAttendance}% minimum.'
            : 'Attend the next ${recovery == 1 ? 'lesson' : '$recovery lessons'} to get back to ${settings.minimumAttendance}%.',
        targetId: c.id,
        courseId: c.id,
      ),
    );
  }
  for (final s in planner.sessions) {
    if (s.isDone || !s.start.isSameDay(now)) continue;
    notices.add(
      Notice(
        id: 'plan_${s.id}',
        kind: NoticeKind.plan,
        title: 'Study today: ${s.title}',
        body: '${course(s.courseId)}, ${Fmt.time(s.start)}, ${s.minutes} min.',
        targetId: s.id,
        courseId: s.courseId,
      ),
    );
  }
  for (final g in planner.grades) {
    if (now.difference(g.date).inDays > 7) continue;
    notices.add(
      Notice(
        id: 'grade_${g.id}',
        kind: NoticeKind.grade,
        title: '${g.title}: ${g.percent.round()}%',
        body: 'New ${g.category.toLowerCase()} mark in ${course(g.courseId)}.',
        targetId: g.courseId,
        courseId: g.courseId,
      ),
    );
  }
  return notices;
}
