import 'package:classmate/core/core.dart';

import '../../domain/assignment.dart';
import '../../domain/attendance.dart';
import '../../domain/course.dart';
import '../../domain/exam.dart';
import '../../domain/gpa.dart';
import '../../domain/gradebook.dart';
import '../../domain/planner.dart';
import '../../domain/study.dart';
import '../planner_context.dart';
import '../widgets/assignment_tile.dart';
import '../widgets/exam_tile.dart';
import '../widgets/labeled_value.dart';
import 'assignment_form_page.dart';
import 'attendance_page.dart';
import 'course_form_page.dart';
import 'exam_form_page.dart';
import 'focus_page.dart';
import 'gradebook_page.dart';

class CoursePage extends StatelessWidget {
  const CoursePage({super.key, required this.courseId});

  final String courseId;

  Future<void> _delete(BuildContext context, Planner planner) async {
    final tasks = planner.assignments.where((a) => a.courseId == courseId);
    final exams = planner.exams.where((e) => e.courseId == courseId);
    final grades = planner.grades.where((g) => g.courseId == courseId);
    final marks = planner.attendance.where((m) => m.courseId == courseId);
    final sessions = planner.sessions.where((s) => s.courseId == courseId);
    final ok = await context.confirm(
      title: 'Delete this course?',
      message:
          '${tasks.length} tasks, ${exams.length} exams and ${grades.length} marks are deleted too. This cannot be undone.',
      action: 'Delete',
    );
    if (!ok || !context.mounted) return;
    final assignmentCubit = context.read<CollectionCubit<Assignment>>();
    final examCubit = context.read<CollectionCubit<Exam>>();
    final gradeCubit = context.read<CollectionCubit<GradeItem>>();
    final markCubit = context.read<CollectionCubit<AttendanceMark>>();
    final sessionCubit = context.read<CollectionCubit<StudySession>>();
    final courseCubit = context.read<CollectionCubit<Course>>();
    context.pop();
    for (final t in tasks) {
      await assignmentCubit.remove(t.id);
    }
    for (final e in exams) {
      await examCubit.remove(e.id);
    }
    for (final g in grades) {
      await gradeCubit.remove(g.id);
    }
    for (final m in marks) {
      await markCubit.remove(m.id);
    }
    for (final s in sessions) {
      await sessionCubit.remove(s.id);
    }
    await courseCubit.remove(courseId);
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final course = planner.course(courseId);
    if (course == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'Course deleted',
        ),
      );
    }
    final tone = context.courseTone(course.color);
    final book = planner.gradebook(course);
    final attendance = planner.attendanceOf(courseId);
    final minimum = context.settings.minimumAttendance;
    final tasks = planner.openAssignments
        .where((a) => a.courseId == courseId)
        .toList();
    final exams = planner.upcomingExams
        .where((e) => e.courseId == courseId)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(course.code),
        actions: [
          IconButton(
            tooltip: 'Edit course',
            onPressed: () => context.push<void>(CourseFormPage(course: course)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete course',
            onPressed: () => _delete(context, planner),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _Header(course: course, planner: planner),
          const SizedBox(height: 12),
          _LinkCard(
            icon: Icons.school_outlined,
            tone: tone,
            title: 'Gradebook',
            subtitle: book.score == null
                ? 'No marks yet'
                : '${book.score!.toStringAsFixed(1)}% so far, ${book.openWeight}% of the grade is open',
            trailing: book.score == null ? '--' : gradeFor(book.score!).letter,
            onTap: () => context.push<void>(GradebookPage(courseId: courseId)),
          ),
          const SizedBox(height: 10),
          _LinkCard(
            icon: Icons.how_to_reg_outlined,
            tone: attendance.isBelow(minimum) ? context.colors.error : tone,
            title: 'Attendance',
            subtitle: attendance.counted == 0
                ? 'No lessons marked'
                : attendance.isBelow(minimum)
                ? 'Below the $minimum% minimum'
                : 'You can miss ${attendance.skippable(minimum)} more',
            trailing: attendance.rate == null
                ? '--'
                : Fmt.percent(attendance.rate!),
            onTap: () => context.push<void>(AttendancePage(courseId: courseId)),
          ),
          const SizedBox(height: 10),
          _LinkCard(
            icon: Icons.timer_outlined,
            tone: tone,
            title: 'Study time',
            subtitle: 'Start a focus session',
            trailing: durationLabel(planner.studiedMinutes(courseId)),
            onTap: () => context.push<void>(FocusPage(courseId: courseId)),
          ),
          SectionHeader(
            'Open tasks',
            actionLabel: 'Add',
            onAction: () =>
                context.push<void>(AssignmentFormPage(courseId: courseId)),
          ),
          if (tasks.isEmpty) const _Quiet('Everything is handed in.'),
          for (final a in tasks) AssignmentTile(assignment: a, course: course),
          SectionHeader(
            'Exams',
            actionLabel: 'Add',
            onAction: () =>
                context.push<void>(ExamFormPage(courseId: courseId)),
            padding: const EdgeInsets.only(top: 14, bottom: 12),
          ),
          if (exams.isEmpty) const _Quiet('No upcoming exams.'),
          for (final e in exams) ExamTile(exam: e, course: course),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.course, required this.planner});

  final Course course;
  final Planner planner;

  @override
  Widget build(BuildContext context) {
    final light = context.text.bodyMedium?.copyWith(
      color: Colors.white.withValues(alpha: 0.9),
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(course.color),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.name,
            style: context.text.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(course.teacher, style: light),
          const SizedBox(height: 14),
          for (final m in course.meetings)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      weekdayNames[m.weekday - 1],
                      style: context.text.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${clockLabel(m.startMinute)} to ${clockLabel(m.endMinute)}',
                      style: light,
                    ),
                  ),
                  Text(m.room.isEmpty ? course.room : m.room, style: light),
                ],
              ),
            ),
          Divider(height: 28, color: Colors.white.withValues(alpha: 0.3)),
          FigureRow([
            ('${course.credits}', 'credits'),
            ('${course.meetings.length}', 'lessons a week'),
            ('${course.target}%', 'target'),
          ], onDark: true),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String subtitle;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: tone, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleSmall),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(trailing, style: context.text.titleMedium?.copyWith(color: tone)),
        const Icon(Icons.chevron_right_rounded, size: 20),
      ],
    ),
  );
}

class _Quiet extends StatelessWidget {
  const _Quiet(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}
