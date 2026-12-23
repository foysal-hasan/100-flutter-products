import 'package:classmate/core/core.dart';

import 'assignment.dart';
import 'attendance.dart';
import 'course.dart';
import 'exam.dart';
import 'gpa.dart';
import 'gradebook.dart';
import 'study.dart';
import 'term.dart';

/// Read-only snapshot of everything the student planned, with the queries that
/// span several collections.
class Planner {
  Planner({
    required this.now,
    this.allCourses = const [],
    this.assignments = const [],
    this.grades = const [],
    this.attendance = const [],
    this.exams = const [],
    this.sessions = const [],
    this.terms = const [],
    this.breaks = const [],
  });

  final DateTime now;
  final List<Course> allCourses;
  final List<Assignment> assignments;
  final List<GradeItem> grades;
  final List<AttendanceMark> attendance;
  final List<Exam> exams;
  final List<StudySession> sessions;
  final List<Term> terms;
  final List<SchoolBreak> breaks;

  late final Term? term = activeTerm(terms, now);

  /// Courses of the active term.
  late final List<Course> courses = coursesIn(term?.id);

  List<Course> coursesIn(String? termId) =>
      allCourses.where((c) => c.termId == termId).toList();

  Course? course(String id) => allCourses.where((c) => c.id == id).firstOrNull;

  SchoolBreak? breakOn(DateTime day) =>
      breaks.where((b) => b.contains(day)).firstOrNull;

  /// Lessons on [day]; none outside the term or during a break.
  List<Lesson> lessonsOn(DateTime day) {
    if (term == null || !term!.contains(day) || breakOn(day) != null) {
      return const [];
    }
    return [
      for (final c in courses)
        for (final m in c.meetings)
          if (m.weekday == day.weekday) Lesson(c, m, day.dateOnly),
    ]..sort((a, b) => a.start.compareTo(b.start));
  }

  /// The running lesson, else the next one within two weeks.
  Lesson? get nextLesson {
    for (var i = 0; i < 14; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      for (final lesson in lessonsOn(day)) {
        if (lesson.end.isAfter(now)) return lesson;
      }
    }
    return null;
  }

  /// Past lessons of [course], newest first, back to the start of the term.
  List<Lesson> pastLessons(Course course, {int limit = 30}) {
    final result = <Lesson>[];
    final from = term?.start ?? now;
    for (var i = 0; result.length < limit; i++) {
      final day = DateTime(now.year, now.month, now.day - i);
      if (day.isBefore(from.dateOnly)) break;
      result.addAll(
        lessonsOn(day).reversed.where(
          (l) => l.course.id == course.id && !l.start.isAfter(now),
        ),
      );
    }
    return result.take(limit).toList();
  }

  Gradebook gradebook(Course course) => Gradebook(course, grades);

  AttendanceSummary attendanceOf(String courseId) =>
      AttendanceSummary.of(attendance.where((m) => m.courseId == courseId));

  Presence? presenceIn(Lesson lesson) =>
      attendance.where((m) => m.id == lesson.key).firstOrNull?.presence;

  List<CourseResult> resultsIn(String? termId) => [
    for (final c in coursesIn(termId))
      (credits: c.credits, score: gradebook(c).score),
  ];

  double? gpaIn(Term term) => term.recordedGpa ?? gpaOf(resultsIn(term.id));

  int creditsIn(Term term) => term.recordedGpa != null
      ? term.recordedCredits
      : coursesIn(term.id).fold(0, (s, c) => s + c.credits);

  double? get overallGpa => cumulativeGpa([
    for (final t in terms)
      if (gpaIn(t) case final gpa?) (gpa: gpa, credits: creditsIn(t)),
  ]);

  List<Exam> get upcomingExams =>
      exams.where((e) => !e.isPast(now)).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  List<Assignment> get openAssignments =>
      assignments.where((a) => !a.isDone).toList()
        ..sort((a, b) => a.due.compareTo(b.due));

  int studiedMinutes(String courseId) => sessions
      .where((s) => s.isDone && s.courseId == courseId)
      .fold(0, (sum, s) => sum + s.minutes);
}
